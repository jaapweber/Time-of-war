import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/provider/environment_provider.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/melee.dart';
import 'package:timeofwar/widgets/melee_hit_card.dart';

import '../support/characters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Martial Arts and Melee Weapons 5: +5 against TN 8.
  Person fighter(String name) => character(
    name,
    skills: [skill('Martial Arts', 5), skill('Melee Weapons', 5)],
    weapons: [
      sword(),
      sword()
        ..weaponName = 'TEST VIBRO'
        ..pps = 2,
    ],
  );

  Future<ProviderContainer> pumpMelee(
    WidgetTester tester, {
    Person? attacker,
    Person? defender,
    Size size = const Size(1400, 5000),
  }) => pumpWithCharacters(tester, [
    attacker ?? fighter('Alpha'),
    defender ?? fighter('Bravo'),
  ], const MeleeSheet(0), size: size);

  List<Person> persons(ProviderContainer container) =>
      container.read(personsNotifierProvider);
  Finder weapon(String side, String name) => find.byKey(Key('${side}_wep_$name'));

  Future<void> roll(WidgetTester tester, int attacker, int defender) async {
    await tapOn(tester, find.byKey(Key('melee_att_roll_$attacker')));
    await tapOn(tester, find.byKey(Key('melee_def_roll_$defender')));
  }

  testWidgets('weapons show roll and damage before choosing (#53)', (
    tester,
  ) async {
    await pumpMelee(tester);
    // Unarmed is the default, and the whole list is open for both.
    for (final (side, name) in [('att', 'Alpha'), ('def', 'Bravo')]) {
      expect(weapon(side, '${name}_Unarmed'), findsOneWidget);
      expect(weapon(side, '${name}_TEST SWORD'), findsOneWidget);
    }
    expect(find.text('0M/2D'), findsNWidgets(2));
    expect(find.text('2M/4'), findsNWidgets(4)); // 2 + 2 for STR
    expect(find.text('+5 · TN 8'), findsNWidgets(6));
    await roll(tester, 9, 3);
    expect(find.text('Damage to defender: Bravo'), findsOneWidget);

    await tapOn(tester, weapon('att', 'Alpha_TEST SWORD'));
    expect(weapon('att', 'Alpha_Unarmed'), findsNothing);
    await tapOn(tester, find.text('Swap sides'));
    expect(weapon('def', 'Alpha_TEST SWORD'), findsOneWidget);
    expect(weapon('def', 'Alpha_Unarmed'), findsNothing);
    expect(weapon('att', 'Bravo_Unarmed'), findsOneWidget);

    await tapOn(tester, find.text('Change weapon'));
    await tapOn(tester, weapon('def', 'Alpha_Unarmed'));
    expect(weapon('def', 'Alpha_TEST SWORD'), findsNothing);
  });

  testWidgets('a powered weapon draws power once a turn (#5)', (tester) async {
    final container = await pumpMelee(tester);
    await tapOn(tester, weapon('att', 'Alpha_TEST VIBRO'));
    await roll(tester, 3, 3); // even on a miss
    await tapOn(tester, find.text('Alpha: use 1 power (10 left)'));
    expect(persons(container).first.weapons[1].shots, 9);
    expect(
      find.text('Alpha: power used this turn (9 left)'),
      findsOneWidget,
    );

    await tapOn(tester, find.text('Next turn'));
    await roll(tester, 3, 3);
    await tapOn(tester, find.text('Alpha: use 1 power (9 left)'));
    expect(persons(container).first.weapons[1].shots, 8);
  });

  testWidgets('a grapple is remembered, counted and broken (#6)', (
    tester,
  ) async {
    await pumpMelee(tester);
    expect(find.text('TN 8 | Net +5'), findsOneWidget);
    await tapOn(tester, find.byKey(const ValueKey('att_type_Standard')));
    await tapOn(tester, find.text('Grapple (-1)').last);
    await roll(tester, 9, 3);
    await tapOn(tester, find.text('Start grapple: Alpha holds'));

    expect(find.text('TN 8 | Net +7'), findsOneWidget); // grappler +2
    expect(find.text('TN 8 | Net +5'), findsOneWidget); // -1 and +1
    await tapOn(tester, find.byKey(const Key('grappler_roll_2')));
    await tapOn(tester, find.byKey(const Key('grappled_roll_5')));
    expect(find.textContaining('The grapple breaks'), findsOneWidget);
    await tapOn(tester, find.text('Apply grapple roll'));
    expect(find.text('TN 8 | Net +7'), findsNothing);
  });

  for (final (attackerRoll, knockdown) in [(5, false), (6, true)]) {
    testWidgets('optional knockdown with roll $attackerRoll: $knockdown (#8)', (
      tester,
    ) async {
      final container = await pumpMelee(tester);
      await tapOn(tester, find.byKey(const Key('rule_knockdown')));
      // Defender 3 is MoS 0, so the Net MoS is the attacker's own.
      await roll(tester, attackerRoll, 3 + 1);
      await tapOn(tester, find.text('Select Hit Location'));
      await tapOn(tester, find.text('5: Left arm (-3)').last);
      await tapOn(tester, find.text('Apply hit'));
      expect(
        find.text('Knockdown Check: Bravo'),
        knockdown ? findsOneWidget : findsNothing,
      );
      expect(persons(container)[1].condition.stunned, isTrue);
    });
  }

  testWidgets('striking through a barrier (#7)', (tester) async {
    final container = await pumpMelee(
      tester,
      defender: fighter('Bravo')..activeBarrierId = 'door',
    );
    container
        .read(environmentNotifierProvider.notifier)
        .addBarrier(
          Armor(
            id: 'door',
            name: 'Door',
            type: 'Barrier',
            melee: 3,
            ballistic: 3,
            energy: 3,
            explosive: 3,
            integrity: 10,
          ),
        );
    await tester.pumpAndSettle();
    await tapOn(
      tester,
      find.descendant(
        of: find
            .ancestor(
              of: find.text('Through Door (BAR 3)'),
              matching: find.byType(Row),
            )
            .first,
        matching: find.byType(Switch),
      ),
    );

    await roll(tester, 9, 3);
    expect(find.textContaining('cannot get through Door'), findsOneWidget);
    expect(find.byType(MeleeHitCard), findsNothing);

    await tapOn(tester, weapon('att', 'Alpha_TEST SWORD'));
    // 1M (hit locations) with 4 + 2 BD against BAR 3: 2 points less.
    expect(
      find.descendant(
        of: find.byType(MeleeHitCard),
        matching: find.text('0M/4'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('everything fits on a phone', (tester) async {
    await pumpMelee(tester, size: const Size(500, 9000));
    await roll(tester, 9, 3);
    expect(tester.takeException(), isNull);
  });
}
