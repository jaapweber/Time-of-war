import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/traits.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/ranged.dart';

Person _person(
  String name, {
  List<Weapon> weapons = const [],
  List<Armor> armor = const [],
  List<Trait> traits = const [],
}) => Person(
  id: name,
  name: name,
  isNPC: false,
  handedNess: HandedNess.right,
  attributes: [
    for (final stat in ['STR', 'BOD', 'DEX', 'RFL', 'INT', 'WIL', 'CHA', 'EDG'])
      Stat(stat, 8),
  ],
  skills: [],
  weapons: weapons,
  armor: armor,
  traits: traits,
  movement: Movement(
    walk: 10,
    run: 20,
    sprint: 40,
    climb: 5,
    crawl: 3,
    swim: 10,
    evade: 10,
  ),
  condition: Condition(hitPoints: 16),
);

/// A vest that never stops an AP 4 attack, so only the MoS bonus can change
/// the damage.
Armor _thinVest(int layer) => Armor(
  name: 'Vest $layer',
  melee: 1,
  ballistic: 1,
  energy: 1,
  explosive: 1,
  chest: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Fires a rifle with BD 4 at Bravo with MoS 4 and applies it to [location].
  Future<Person> shootBravo(
    WidgetTester tester, {
    required String location,
    String damageEffect = ' ',
    List<Armor> armor = const [],
    List<Trait> traits = const [],
  }) async {
    final rifle = Weapon(
      weaponName: 'TEST RIFLE',
      weaponSkill: 'Small Arms',
      armorPiercing: 4,
      damageType: 'B',
      damage: 4,
      damageEffect: damageEffect,
      rangeShort: 50,
      rangeMedium: 100,
      rangeLong: 200,
      rangeExtreme: 400,
    );
    SharedPreferences.setMockInitialValues({
      'time_of_war_characters_v1': jsonEncode([
        _person('Alpha', weapons: [rifle]).toJson(),
        _person('Bravo', armor: armor, traits: traits).toJson(),
      ]),
    });
    tester.view.physicalSize = const Size(1400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(personsNotifierProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RangedCombatFire()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byKey(const ValueKey('weapon_Alpha_Select Weapon')));
    await tap(find.text('TEST RIFLE').last);
    // Untrained: 8 + 1 (point-blank) - 4 = +5 against TN 12, so 11 is MoS 4.
    await tap(find.byKey(const Key('ranged_roll_11')));
    expect(find.text('SUCCESS (MoS +4)'), findsOneWidget);
    expect(
      find.textContaining('Modified Outgoing Damage: 4B/5'),
      findsOneWidget,
    );

    await tap(find.text('Select Hit Location'));
    await tap(find.text(location).last);
    await tap(find.text('Apply hit'));
    return container.read(personsNotifierProvider)[1];
  }

  for (final layers in [0, 1, 2]) {
    testWidgets('MoS bonus counts once against $layers armor layers (#13)', (
      tester,
    ) async {
      final bravo = await shootBravo(
        tester,
        location: '6 / 8: Chest [1–4] (-2)',
        armor: [for (var i = 1; i <= layers; i++) _thinVest(i)],
      );
      expect(bravo.condition.damageReceived, 5);
    });
  }

  testWidgets('subduing damage is scaled by location as Fatigue (#42)', (
    tester,
  ) async {
    final bravo = await shootBravo(
      tester,
      location: '5: Left arm (-3)',
      damageEffect: 'D',
    );
    expect(bravo.condition.fatigue, 3); // 5 * 0.5 = 2.5
    expect(bravo.condition.stunned, isTrue);
    expect(bravo.condition.damageReceived, 0);
  });

  testWidgets('Toughness is not applied twice to subduing hits (#42)', (
    tester,
  ) async {
    final bravo = await shootBravo(
      tester,
      location: '2 / 12: Head (-5)',
      damageEffect: 'D',
      traits: [Trait(traitName: 'Toughness')],
    );
    expect(bravo.condition.fatigue, 5); // 5 * 2 * 0.5
  });

  testWidgets('a subduing hit stopped by armor does not stun', (tester) async {
    final bravo = await shootBravo(
      tester,
      location: '6 / 8: Chest [1–4] (-2)',
      damageEffect: 'D',
      armor: [
        Armor(
          name: 'Plate',
          melee: 10,
          ballistic: 10,
          energy: 10,
          explosive: 10,
          chest: true,
        ),
      ],
    );
    expect(bravo.condition.fatigue, 0);
    expect(bravo.condition.stunned, isFalse);
  });
}
