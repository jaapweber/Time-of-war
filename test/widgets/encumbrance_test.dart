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
import 'package:timeofwar/screens/ranged.dart';
import 'package:timeofwar/widgets/encumbrance_dropdown.dart';

const _storageKey = 'time_of_war_characters_v1';

Person _fighter(String name) => Person(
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

  Future<ProviderContainer> pumpScreen(
    WidgetTester tester,
    Widget screen,
  ) async {
    SharedPreferences.setMockInitialValues({
      _storageKey: jsonEncode([
        _fighter('Alpha').toJson(),
        _fighter('Bravo').toJson(),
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
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> choose(WidgetTester tester, Finder dropdown, String label) async {
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('each melee fighter uses their own encumbrance (#10)', (
    tester,
  ) async {
    final container = await pumpScreen(tester, const MeleeSheet(0));
    final dropdowns = find.byType(EncumbranceDropdown);
    expect(dropdowns, findsNWidgets(2));
    expect(find.text('Encumbrance mod: 0'), findsNWidgets(2));
    expect(find.text('TN 8 | Net +5'), findsOneWidget);
    expect(find.text('TN 8 | Net +4'), findsOneWidget);

    await choose(tester, dropdowns.first, 'Encumbered (-1)');
    await choose(tester, dropdowns.last, 'Overloaded (-3)');

    expect(find.text('Encumbrance mod: -1'), findsOneWidget);
    expect(find.text('Encumbrance mod: -3'), findsOneWidget);
    // Attacker 5 - 1 = 4; defender 5 - 1 (defending) - 3 = 1.
    expect(find.text('TN 8 | Net +4'), findsOneWidget);
    expect(find.text('TN 8 | Net +1'), findsOneWidget);
    final persons = container.read(personsNotifierProvider);
    expect(persons[0].condition.encumberance, Encumberance.encumbered);
    expect(persons[1].condition.encumberance, Encumberance.overloaded);
  });

  testWidgets('ranged attacker encumbrance is shown and saved (#10)', (
    tester,
  ) async {
    await pumpScreen(tester, const RangedCombatFire());

    await choose(
      tester,
      find.byType(EncumbranceDropdown),
      'Very Encumbered (-2)',
    );

    expect(find.textContaining('Encumbrance mod: -2'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString(_storageKey)!) as List;
    expect(saved.first['condition']['encumberance'], 'veryEncumbered');
  });
}
