import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/ranged.dart';

Person _shooter(String name) => Person(
  id: name,
  name: name,
  isNPC: false,
  handedNess: HandedNess.right,
  attributes: [
    for (final stat in ['STR', 'BOD', 'DEX', 'RFL', 'INT', 'WIL', 'CHA', 'EDG'])
      Stat(stat, 5),
  ],
  skills: [
    Skill(
      skillName: 'Small Arms',
      skillLevel: 5,
      link1: 'DEX',
      targetNumber: 7,
      complexity: 'SB',
    ),
  ],
  weapons: [
    Weapon(
      weaponName: 'TEST SMG',
      weaponSkill: 'Small Arms',
      armorPiercing: 4,
      damageType: 'B',
      damage: 3,
      damageEffect: 'B',
      shots: 30,
      burst: 10,
      recoil: -1,
      rangeShort: 10,
      rangeMedium: 20,
      rangeLong: 30,
      rangeExtreme: 40,
    ),
  ],
  armor: const [],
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

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> pumpRanged(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'time_of_war_characters_v1': jsonEncode([
        _shooter('Alpha').toJson(),
        _shooter('Bravo').toJson(),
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

    await tap(
      tester,
      find.byKey(const ValueKey('weapon_Alpha_Select Weapon')),
    );
    await tap(tester, find.text('TEST SMG').last);
    return container;
  }

  Future<void> hitLeftArm(WidgetTester tester) async {
    await tap(tester, find.text('Select Hit Location'));
    await tap(tester, find.text('5: Left arm (-3)').last);
    await tap(tester, find.text('Apply hit'));
    while (find.byType(AlertDialog).evaluate().isNotEmpty) {
      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await tester.pumpAndSettle();
    }
  }

  testWidgets('the weapon and fire mode stay selected after a hit', (
    tester,
  ) async {
    final container = await pumpRanged(tester);
    await tap(tester, find.text('Select Mode'));
    await tap(tester, find.text('Controlled').last);
    await hitLeftArm(tester);

    expect(find.byKey(const ValueKey('weapon_Alpha_TEST SMG')), findsOneWidget);
    expect(find.text('Modified Outgoing Damage: 4B/3B'), findsOneWidget);
    expect(find.text('Controlled'), findsOneWidget);
    expect(find.text('Apply hit'), findsNothing);

    Person bravo() => container.read(personsNotifierProvider)[1];
    expect(bravo().condition.damageReceived, 2); // 3 * 0.5, rounded up

    await hitLeftArm(tester);
    expect(bravo().condition.damageReceived, 4);
  });

  testWidgets('the roll is cleared after a hit', (tester) async {
    await pumpRanged(tester);
    await tap(tester, find.byKey(const Key('ranged_roll_11')));
    await hitLeftArm(tester);

    expect(find.byKey(const Key('ranged_natural_roll')), findsNothing);
    expect(find.text('Modified Outgoing Damage: 4B/3B'), findsOneWidget);
  });

  testWidgets('Return Fire does not keep the damage of the old weapon', (
    tester,
  ) async {
    await pumpRanged(tester);
    await hitLeftArm(tester);
    await tap(tester, find.text('Return Fire'));

    expect(
      find.byKey(const ValueKey('weapon_Bravo_Select Weapon')),
      findsOneWidget,
    );
    expect(find.text('Modified Outgoing Damage: 0B/0 '), findsOneWidget);
  });

  testWidgets('another shooter does not keep the damage of the old weapon', (
    tester,
  ) async {
    await pumpRanged(tester);
    await tap(tester, find.byKey(const ValueKey('attacker_Alpha')));
    await tap(tester, find.text('Bravo').last);

    expect(find.text('Modified Outgoing Damage: 0B/0 '), findsOneWidget);
  });
}
