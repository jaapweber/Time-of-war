import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/widgets/action_check_dialog.dart';

Person _createPerson() {
  return Person(
    id: 'dialog-test',
    name: 'Test Pilot',
    attributes: [
      Stat('STR', 5),
      Stat('BOD', 5),
      Stat('DEX', 5),
      Stat('RFL', 7),
      Stat('INT', 5),
      Stat('WIL', 5),
      Stat('CHA', 5),
      Stat('EDG', 5),
    ],
    skills: [],
    armor: [],
    weapons: [],
    movement: Movement(
      walk: 10,
      climb: 5,
      crawl: 3,
      run: 20,
      sprint: 40,
      swim: 5,
      evade: 20,
    ),
    condition: Condition(hitPoints: 10),
    isNPC: false,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'trained skill displays TN, breakdown, and physical roll prompt',
    (tester) async {
      final notifier = PersonsNotifier();
      await notifier.resetAllToDefaults();
      notifier.addPerson(_createPerson());
      final personIndex = notifier.state.indexWhere(
        (person) => person.id == 'dialog-test',
      );
      final skill = Skill(
        skillName: 'Piloting',
        skillLevel: 3,
        specialisation: 'Ground',
        link1: 'RFL',
        link2: 'DEX',
        targetNumber: 8,
        complexity: 'SA',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [personsNotifierProvider.overrideWith((ref) => notifier)],
          child: MaterialApp(
            home: Scaffold(
              body: ActionCheckDialog(personIndex: personIndex, skill: skill),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TN 8'), findsOneWidget);
      expect(find.textContaining('Need'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('action_check_breakdown')),
      );
      await tester.tap(find.byKey(const Key('action_check_breakdown')));
      await tester.pumpAndSettle();
      expect(find.text('Skill level'), findsOneWidget);
    },
  );

  testWidgets('manual roll shows MoS, quality, and Fumble', (tester) async {
    final notifier = PersonsNotifier();
    await notifier.resetAllToDefaults();
    notifier.addPerson(_createPerson());
    final personIndex = notifier.state.indexWhere(
      (person) => person.id == 'dialog-test',
    );
    final skill = Skill(
      skillName: 'Piloting',
      skillLevel: 3,
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [personsNotifierProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          home: Scaffold(
            body: ActionCheckDialog(personIndex: personIndex, skill: skill),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('action_check_natural_roll')),
      '7',
    );
    await tester.pump();
    expect(find.textContaining('SUCCESS'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('action_check_natural_roll')),
      '2',
    );
    await tester.pump();
    expect(find.text('FUMBLE'), findsOneWidget);
  });

  testWidgets('Edge before and after apply separate modifiers and commit', (
    tester,
  ) async {
    final notifier = PersonsNotifier();
    await notifier.resetAllToDefaults();
    notifier.addPerson(_createPerson());
    final personIndex = notifier.state.indexWhere(
      (person) => person.id == 'dialog-test',
    );
    final skill = Skill(
      skillName: 'Perception',
      skillLevel: 2,
      link1: 'INT',
      targetNumber: 7,
      complexity: 'SB',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [personsNotifierProvider.overrideWith((ref) => notifier)],
        child: MaterialApp(
          home: Scaffold(
            body: ActionCheckDialog(personIndex: personIndex, skill: skill),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('action_check_natural_roll')),
      '8',
    );
    await tester.pump();

    final edgeAfterAdd = find.ancestor(
      of: find.byTooltip('Increase Edge'),
      matching: find.byType(Row),
    );
    expect(edgeAfterAdd, findsWidgets);
    await tester.ensureVisible(find.byTooltip('Increase Edge').last);
    await tester.tap(find.byTooltip('Increase Edge').last);
    await tester.pump();
    expect(find.text('Modified Roll: 11'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('action_check_commit_edge')),
    );
    await tester.tap(find.byKey(const Key('action_check_commit_edge')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(notifier.state[personIndex].condition.burnedEdge, 1);
  });
}
