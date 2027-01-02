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
import 'package:timeofwar/models/traits.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/provider/persons_provider.dart';

const attributeNames = ['STR', 'BOD', 'DEX', 'RFL', 'INT', 'WIL', 'CHA', 'EDG'];

/// A character with every attribute at 5, unless [scores] says otherwise.
Person character(
  String name, {
  Map<String, int> scores = const {},
  List<Skill> skills = const [],
  List<Weapon> weapons = const [],
  List<Armor> armor = const [],
  List<String> traits = const [],
}) => Person(
  id: name,
  name: name,
  isNPC: false,
  handedNess: HandedNess.right,
  attributes: [for (final a in attributeNames) Stat(a, scores[a] ?? 5)],
  skills: [...skills],
  weapons: [...weapons],
  armor: [...armor],
  traits: [for (final t in traits) Trait(traitName: t, traitValue: 1)],
  movement: Movement(
    walk: 10,
    run: 20,
    sprint: 40,
    climb: 5,
    crawl: 3,
    swim: 10,
    evade: 20,
  ),
  condition: Condition(hitPoints: (scores['BOD'] ?? 5) * 2),
);

Skill skill(String name, int level, {String? specialisation}) => Skill(
  skillName: name,
  skillLevel: level,
  specialisation: specialisation,
  complexity: 'SB',
  link1: 'DEX',
  targetNumber: 7,
);

Weapon sword() => Weapon(
  weaponName: 'TEST SWORD',
  weaponSkill: 'Melee Weapons',
  armorPiercing: 2,
  damageType: 'M',
  damage: 2,
  rangeShort: 1,
);

Weapon pistol() => Weapon(
  weaponName: 'TEST PISTOL',
  weaponSkill: 'Small Arms',
  armorPiercing: 3,
  damageType: 'B',
  damage: 4,
  shots: 10,
  rangeShort: 5,
  rangeMedium: 20,
  rangeLong: 45,
  rangeExtreme: 105,
);

/// Shows [home] with [persons] loaded as the saved characters.
Future<ProviderContainer> pumpWithCharacters(
  WidgetTester tester,
  List<Person> persons,
  Widget home, {
  Size size = const Size(1400, 4000),
}) async {
  SharedPreferences.setMockInitialValues({
    'time_of_war_characters_v1': jsonEncode([
      for (final person in persons) person.toJson(),
    ]),
  });
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.read(personsNotifierProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: home),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
