import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/data/armor.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/ranged.dart';

const _storageKey = 'time_of_war_characters_v1';

Person _trooper(String name, {BattleArmor? battleArmor}) => Person(
  id: name,
  name: name,
  isNPC: false,
  handedNess: HandedNess.right,
  attributes: [
    for (final stat in ['STR', 'BOD', 'DEX', 'RFL', 'INT', 'WIL', 'CHA', 'EDG'])
      Stat(stat, 5),
  ],
  skills: [],
  weapons: [],
  armor: [],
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
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Finder switchFor(String label) => find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
    matching: find.byType(Switch),
  );

  testWidgets('battle armor options are set and saved (#11)', (tester) async {
    SharedPreferences.setMockInitialValues({
      _storageKey: jsonEncode([
        _trooper('Alpha').toJson(),
        _trooper(
          'Bravo',
          battleArmor: listOfBattleArmor.first.copy(),
        ).toJson(),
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

    Future<void> toggle(String label) async {
      await tester.ensureVisible(switchFor(label));
      await tester.tap(switchFor(label));
      await tester.pumpAndSettle();
    }

    // Somebody with a suit is wearing it by default (#83).
    expect(tester.widget<Switch>(switchFor('Battle Armor')).value, isTrue);
    expect(find.text('Extended Life Support'), findsNothing);
    await toggle('Exoskeleton');
    await toggle('Extended Life Support');
    await toggle('Fire-Resistant');

    final suit = container.read(personsNotifierProvider)[1].battleArmor!;
    for (final piece in suit.armor) {
      expect(piece.exoskeleton, isTrue);
      expect(piece.extendedLifeSupport, isTrue);
      expect(piece.fireResistant, isTrue);
    }
    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString(_storageKey)!) as List;
    expect(saved[1]['battleArmor']['armor'][0]['exoskeleton'], isTrue);
  });

  test('battle armor saved without the new options still loads', () {
    final json =
        jsonDecode(jsonEncode(listOfBattleArmor.first.toJson()))
            as Map<String, dynamic>;
    for (final piece in json['armor'] as List) {
      (piece as Map)
        ..remove('exoskeleton')
        ..remove('extendedLifeSupport')
        ..remove('fireResistant');
    }

    final suit = BattleArmor.fromJson(json);
    expect(suit.armor.first.exoskeleton, isFalse);
    expect(suit.armor.first.extendedLifeSupport, isFalse);
    expect(suit.armor.first.fireResistant, isFalse);
  });

  test('copied battle armor does not share damage with the catalog', () {
    final original = listOfBattleArmor.first;
    final points = original.armor.first.integrity;
    original.copy().armor.first.integrity = 0;
    expect(original.armor.first.integrity, points);
  });
}
