import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/data/armor.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/utils/armorLocation.dart';
import 'package:timeofwar/widgets/hit_location_resolution.dart';

Armor _layer(String name, {required int bar, String? type, int? integrity}) =>
    Armor(
      name: name,
      melee: bar,
      ballistic: bar,
      energy: bar,
      explosive: bar,
      chest: true,
      type: type ?? 'Personal',
      integrity: integrity,
      maxIntegrity: integrity,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<PersonsNotifier> notifierWith({
    List<Armor> armor = const [],
    BattleArmor? battleArmor,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final notifier = PersonsNotifier();
    addTearDown(notifier.dispose);
    // Let the saved characters load first, so they do not replace this state.
    await pumpEventQueue();
    notifier.state = [
      Person(
        id: 'target',
        name: 'Target',
        isNPC: false,
        attributes: [Stat('BOD', 5), Stat('WIL', 5)],
        skills: [],
        weapons: [],
        armor: armor,
        battleArmor: battleArmor,
        movement: Movement(
          walk: 10,
          run: 20,
          sprint: 40,
          climb: 5,
          crawl: 3,
          swim: 10,
          evade: 10,
        ),
        condition: Condition(hitPoints: 10),
      ),
    ];
    return notifier;
  }

  test('wear is stored exactly as resolved, from outside to inside', () async {
    final notifier = await notifierWith(
      armor: [_layer('Vest', bar: 5), _layer('Jacket', bar: 3)],
    );
    final layers = protectionForLocation(notifier.state.first, 'Chest');

    // 3E/7 against BAR 5 leaves 1E/5 and degrades the vest; BAR 3 leaves 0E/3.
    final result = applyArmorLayers(
      notifier: notifier,
      personIndex: 0,
      layers: layers,
      damage: Damage(3, 'E', 7, ' ', 1, 4, 'Single', 1),
    );

    expect(result.finalDamage.damage, 3);
    expect(notifier.state.first.armor[0].energy, 4);
    expect(notifier.state.first.armor[1].energy, 3);
  });

  test('a destroyed barrier is removed without touching other layers', () async {
    final notifier = await notifierWith(
      armor: [
        _layer('Door', bar: 1, type: 'Barrier', integrity: 1),
        _layer('Vest', bar: 1),
      ],
    );

    applyArmorLayers(
      notifier: notifier,
      personIndex: 0,
      layers: protectionForLocation(notifier.state.first, 'Chest'),
      damage: Damage(4, 'B', 6, ' ', 1, 0, 'Single', 1),
    );

    final armor = notifier.state.first.armor;
    expect(armor.map((a) => a.name), ['Vest']);
    expect(armor.single.ballistic, 0);
  });

  test('splash damages the battle armor location it was resolved on', () async {
    final suit = listOfBattleArmor
        .firstWhere((suit) => suit.name == 'Phalanx')
        .copy();
    // A lower BAR makes the left arm the weakest adjacent location.
    final leftArm = suit.armor.firstWhere((a) => a.name == 'Left arm');
    leftArm.ballistic = 3;
    final notifier = await notifierWith(battleArmor: suit);
    final person = notifier.state.first;
    final layers = CombatCalculator.splashProtectionForLocation(
      person,
      'Chest',
      'B',
      battleArmor: true,
    );
    expect(layers.single.name, 'Left arm');

    final points = leftArm.integrity!;
    final result = applyArmorLayers(
      notifier: notifier,
      personIndex: 0,
      layers: layers,
      damage: Damage(3, 'B', 6, 'S', 1, 0, 'Single', 1),
    );

    int integrityOf(String name) => notifier.state.first.battleArmor!.armor
        .firstWhere((a) => a.name == name)
        .integrity!;
    // 6 / 3 = 2 tactical damage, so 1 point reaches the wearer.
    expect(result.finalDamage.damage, 1);
    expect(integrityOf('Left arm'), points - 2);
    expect(integrityOf('Chest'), points);
  });
}
