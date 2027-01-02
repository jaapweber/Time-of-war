import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/services/action_check_calculator.dart';
import 'package:timeofwar/services/combat_calculator.dart';

import '../support/characters.dart';

void main() {
  // Attribute Link Modifier table, p. 41.
  const table = {
    0: -4,
    1: -2,
    2: -1,
    3: -1,
    4: 0,
    6: 0,
    7: 1,
    9: 1,
    10: 2,
    11: 3,
    12: 4,
    14: 4,
    15: 5,
    20: 5,
  };

  for (final MapEntry(key: score, value: modifier) in table.entries) {
    test('attribute $score gives link modifier $modifier', () {
      final person = character('A')..attributes = [Stat('DEX', score)];
      expect(ActionCheckCalculator.linkModifierForScore(score), modifier);
      expect(CombatCalculator.attributeModifier(person, 'DEX'), modifier);
    });
  }
}
