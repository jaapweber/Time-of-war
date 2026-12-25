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
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/melee.dart';

/// STR 5 and Martial Arts 5 (Advanced): +5 against TN 8, unarmed base damage 2.
Person _brawler(String name) => Person(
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
      skillName: 'Martial Arts',
      tier: 'Advanced',
      skillLevel: 5,
      complexity: 'SA',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
    ),
  ],
  weapons: [],
  armor: [],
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

  Future<void> rollExchange(
    WidgetTester tester, {
    required int attackerRoll,
    required int defenderRoll,
  }) async {
    SharedPreferences.setMockInitialValues({
      'time_of_war_characters_v1': jsonEncode([
        _brawler('Alpha').toJson(),
        _brawler('Bravo').toJson(),
      ]),
    });
    tester.view.physicalSize = const Size(1400, 2400);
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
    expect(container.read(personsNotifierProvider).map((p) => p.name), [
      'Alpha',
      'Bravo',
    ]);

    for (final key in [
      'melee_att_roll_$attackerRoll',
      'melee_def_roll_$defenderRoll',
    ]) {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('defender fumble gives normal melee damage (#12)', (
    tester,
  ) async {
    // Attacker: 5 + 5 = 10 vs TN 8 => MoS 2.
    // Defender: 2 + 5 - 1 (defending) = 6 vs TN 8 => MoF 2.
    await rollExchange(tester, attackerRoll: 5, defenderRoll: 2);

    expect(find.text('Rolled 2 — FUMBLE!'), findsOneWidget);
    expect(
      find.text('Alpha hits Bravo (Net MoS 4). Inflicts 0M/3D.'),
      findsOneWidget,
    );
  });

  testWidgets('attacker fumble gives normal counterstrike damage (#12)', (
    tester,
  ) async {
    // Attacker: 2 + 5 = 7 vs TN 8 => MoF 1.
    // Defender: 6 + 5 - 1 (defending) = 10 vs TN 8 => MoS 2.
    await rollExchange(tester, attackerRoll: 2, defenderRoll: 6);

    expect(find.text('Rolled 2 — FUMBLE!'), findsOneWidget);
    expect(
      find.text('Bravo counterstrikes Alpha (Net MoS 3). Inflicts 0M/3D.'),
      findsOneWidget,
    );
  });
}
