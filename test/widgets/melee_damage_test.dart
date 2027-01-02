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
import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/melee.dart';
import 'package:timeofwar/widgets/melee_hit_card.dart';

Skill _advanced(String name) => Skill(
  skillName: name,
  tier: 'Advanced',
  skillLevel: 5,
  complexity: 'SA',
  link1: 'RFL',
  link2: 'DEX',
  targetNumber: 8,
);

/// All attributes 5: +5 to attack and +4 to defend against TN 8. The sword
/// does 2 + 2 (STR) damage at AP 2, or AP 1 with hit locations.
Person _fighter(String name, {List<Armor> armor = const []}) => Person(
  id: name,
  name: name,
  isNPC: false,
  handedNess: HandedNess.right,
  attributes: [
    for (final stat in ['STR', 'BOD', 'DEX', 'RFL', 'INT', 'WIL', 'CHA', 'EDG'])
      Stat(stat, 5),
  ],
  skills: [_advanced('Martial Arts'), _advanced('Melee Weapons')],
  weapons: [
    Weapon(
      weaponName: 'TEST SWORD',
      weaponSkill: 'Melee Weapons',
      armorPiercing: 2,
      damageType: 'M',
      damage: 2,
      rangeShort: 1,
    ),
  ],
  armor: armor,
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

  Future<ProviderContainer> pumpMelee(
    WidgetTester tester, {
    bool armed = false,
    double width = 1400,
    List<Armor> bravoArmor = const [],
  }) async {
    SharedPreferences.setMockInitialValues({
      'time_of_war_characters_v1': jsonEncode([
        _fighter('Alpha').toJson(),
        _fighter('Bravo', armor: bravoArmor).toJson(),
      ]),
    });
    tester.view.physicalSize = Size(width, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(personsNotifierProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MeleeSheet(0)),
      ),
    );
    await tester.pumpAndSettle();

    if (armed) {
      for (final key in ['att_wep_Alpha_Unarmed', 'def_wep_Bravo_Unarmed']) {
        await tap(tester, find.byKey(ValueKey(key)));
        await tap(tester, find.text('TEST SWORD').last);
      }
    }
    return container;
  }

  Future<void> roll(
    WidgetTester tester, {
    required int attacker,
    required int defender,
  }) async {
    await tap(tester, find.byKey(Key('melee_att_roll_$attacker')));
    await tap(tester, find.byKey(Key('melee_def_roll_$defender')));
  }

  Finder cardFor(String name) => find.ancestor(
    of: find.textContaining(RegExp('Damage to .*: $name')),
    matching: find.byType(MeleeHitCard),
  );

  Future<void> applyTo(
    WidgetTester tester,
    String name,
    String location,
  ) async {
    Finder inCard(String text) =>
        find.descendant(of: cardFor(name), matching: find.text(text));
    await tap(tester, inCard('Select Hit Location'));
    await tap(tester, find.text(location).last);
    await tap(tester, inCard('Apply hit'));
    // Every hit asks for a Consciousness Check; pass it.
    expect(find.textContaining('Consciousness Check: '), findsOneWidget);
    await tap(tester, find.byKey(const Key('check_roll_12')));
    await tap(tester, find.text('Apply Effect'));
  }

  testWidgets('an armed hit damages, stuns and fatigues the defender (#1)', (
    tester,
  ) async {
    final container = await pumpMelee(tester, armed: true);
    // MoS 6 against MoF 1: 4 + ceil(7 / 4) = 6 damage.
    await roll(tester, attacker: 9, defender: 3);
    expect(cardFor('Alpha'), findsNothing);
    await applyTo(tester, 'Bravo', '5: Left arm (-3)');

    final [alpha, bravo] = container.read(personsNotifierProvider);
    expect(bravo.condition.damageReceived, 3); // 6 * 0.5
    expect(bravo.condition.fatigue, 1);
    expect(bravo.condition.stunned, isTrue);
    expect(bravo.condition.unconsciousCheck, isFalse);
    expect(bravo.condition.unconscious, isFalse);
    expect(alpha.condition.damageReceived, 0);
    expect(alpha.condition.stunned, isFalse);

    // The hit can only be applied once.
    expect(find.text('Applied to Bravo.'), findsOneWidget);
    expect(find.text('Apply hit'), findsNothing);

    await tap(tester, find.text('New exchange'));
    expect(cardFor('Bravo'), findsNothing);
    expect(find.text('New exchange'), findsNothing);
  });

  testWidgets('armor reduces melee damage before it is applied (#1)', (
    tester,
  ) async {
    final container = await pumpMelee(
      tester,
      armed: true,
      bravoArmor: [
        Armor(
          name: 'Vest',
          melee: 4,
          ballistic: 4,
          energy: 4,
          explosive: 4,
          arms: true,
        ),
      ],
    );
    await roll(tester, attacker: 9, defender: 3);
    await applyTo(tester, 'Bravo', '5: Left arm (-3)');

    // AP 1 against BAR 4 stops 3 of the 6 points; 3 * 0.5 = 1.5.
    final bravo = container.read(personsNotifierProvider)[1];
    expect(bravo.condition.damageReceived, 2);
  });

  testWidgets('an unarmed counterstrike fatigues only the attacker (#1)', (
    tester,
  ) async {
    final container = await pumpMelee(tester);
    // MoF 1 against MoS 2: 2 + ceil(3 / 4) = 3 subduing damage.
    await roll(tester, attacker: 2, defender: 6);
    expect(cardFor('Bravo'), findsNothing);
    await applyTo(tester, 'Alpha', '5: Left arm (-3)');

    final [alpha, bravo] = container.read(personsNotifierProvider);
    expect(alpha.condition.fatigue, 2); // 3 * 0.5, without an extra point
    expect(alpha.condition.damageReceived, 0);
    expect(alpha.condition.stunned, isTrue);
    expect(bravo.condition.fatigue, 0);
  });

  testWidgets('a mutual hit is fixed once the first hit is applied (#1)', (
    tester,
  ) async {
    final container = await pumpMelee(tester, armed: true);
    // MoS 1 against MoS 3: 4 damage to Bravo, 4 + 1 to Alpha.
    await roll(tester, attacker: 4, defender: 7);
    expect(find.byType(MeleeHitCard), findsNothing);
    await tap(tester, find.text('Negate attack'));
    expect(find.byType(MeleeHitCard), findsNothing);
    await tap(tester, find.text('Both take damage'));
    expect(find.byType(MeleeHitCard), findsNWidgets(2));

    await applyTo(tester, 'Bravo', '5: Left arm (-3)');
    // Bravo is stunned now; that must not change this exchange.
    expect(find.text('Mutual Hit!'), findsOneWidget);
    expect(find.text('Negate attack'), findsNothing);
    await applyTo(tester, 'Alpha', '5: Left arm (-3)');

    final [alpha, bravo] = container.read(personsNotifierProvider);
    expect(bravo.condition.damageReceived, 2); // 4 * 0.5
    expect(alpha.condition.damageReceived, 3); // 5 * 0.5 = 2.5
    expect(find.text('Applied to Alpha.'), findsOneWidget);
    expect(find.text('Applied to Bravo.'), findsOneWidget);
  });

  for (final (width, sideBySide) in [(1400.0, true), (700.0, false)]) {
    testWidgets('each hit shows with the side it belongs to at $width wide', (
      tester,
    ) async {
      await pumpMelee(tester, armed: true, width: width);
      await roll(tester, attacker: 4, defender: 7);
      await tap(tester, find.text('Both take damage'));

      expect(find.text('Damage to attacker: Alpha'), findsOneWidget);
      expect(find.text('Damage to defender: Bravo'), findsOneWidget);
      final alpha = tester.getRect(cardFor('Alpha'));
      final bravo = tester.getRect(cardFor('Bravo'));
      if (sideBySide) {
        expect(alpha.top, bravo.top);
        expect(alpha.right, lessThan(width / 2));
        expect(bravo.left, greaterThan(width / 2));
      } else {
        expect(alpha.bottom, lessThanOrEqualTo(bravo.top));
      }
    });
  }

  testWidgets('a single hit stays in the column of the one who was hit', (
    tester,
  ) async {
    await pumpMelee(tester);
    await roll(tester, attacker: 9, defender: 3);
    expect(tester.getRect(cardFor('Bravo')).left, greaterThan(700));

    await roll(tester, attacker: 2, defender: 6);
    expect(tester.getRect(cardFor('Alpha')).right, lessThan(700));
  });

  testWidgets('a successful grapple deals no damage (#1)', (tester) async {
    final container = await pumpMelee(tester);
    await tap(tester, find.byKey(const ValueKey('att_type_Standard')));
    await tap(tester, find.text('Grapple (-1)').last);
    await roll(tester, attacker: 9, defender: 3);

    expect(find.text('Grapple Successful'), findsOneWidget);
    expect(find.byType(MeleeHitCard), findsNothing);
    expect(
      container.read(personsNotifierProvider)[1].condition.stunned,
      isFalse,
    );
  });
}
