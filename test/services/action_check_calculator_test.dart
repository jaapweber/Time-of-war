import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/services/action_check_calculator.dart';

void main() {
  final calculator = ActionCheckCalculator();

  group('getLinkModifier', () {
    test('returns the correct modifier for every attribute tier', () {
      expect(calculator.getLinkModifier(0), -4);
      expect(calculator.getLinkModifier(1), -2);
      expect(calculator.getLinkModifier(3), -1);
      expect(calculator.getLinkModifier(5), 0);
      expect(calculator.getLinkModifier(7), 1);
      expect(calculator.getLinkModifier(10), 2);
      expect(calculator.getLinkModifier(12), 4);
      expect(calculator.getLinkModifier(18), 5);
    });
  });

  test('trained skill applies skill, link, specialty, difficulty, and edge modifiers', () {
    final skill = Skill(
      skillName: 'Piloting',
      skillLevel: 3,
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA',
    );
    final setup = calculator.buildSkillCheck(
      skill: skill,
      attributeScores: const {'RFL': 7, 'DEX': 5},
      isTrained: true,
      specialtyMatch: SpecialtyMatch.applies,
      difficulty: ActionDifficulty.difficult,
      edgeBurnedBeforeRoll: 2,
    );

    expect(setup.targetNumber, 8);
    expect(setup.modifierBreakdown['Skill level'], 3);
    expect(setup.modifierBreakdown['Link: RFL'], 1);
    expect(setup.modifierBreakdown['Link: DEX'], 0);
    expect(setup.modifierBreakdown['Specialty'], 1);
    expect(setup.modifierBreakdown['Difficulty'], -1);
    expect(setup.modifierBreakdown['Edge burned before roll'], 4);
    expect(setup.totalModifier, 8);
  });

  test('untrained double-linked skill uses TN 18 and attribute scores', () {
    final skill = Skill(
      skillName: 'Piloting',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA',
    );
    final setup = calculator.buildSkillCheck(
      skill: skill,
      attributeScores: const {'RFL': 7, 'DEX': 5},
      isTrained: false,
    );

    expect(setup.targetNumber, 18);
    expect(setup.modifierBreakdown['Attr: RFL'], 7);
    expect(setup.modifierBreakdown['Attr: DEX'], 5);
    expect(setup.modifierBreakdown['Untrained'], -4);
    expect(setup.totalModifier, 8);
    expect(setup.minimumDiceRollNeeded, 10);
  });

  test('attribute checks apply TN and injury/fatigue modifiers', () {
    final single = calculator.buildAttributeCheck(
      attributeName: 'BOD',
      attributeScore: 5,
      hitPoints: 10,
      damageReceived: 3,
      fatigue: 8,
      wil: 5,
    );
    expect(single.targetNumber, 12);
    expect(single.modifierBreakdown['Attribute: BOD'], 5);
    expect(single.modifierBreakdown['Injury'], -2);
    expect(single.modifierBreakdown['Fatigue'], -3);

    final doubleAttribute = calculator.buildAttributeCheck(
      attributeName: 'RFL',
      attributeScore: 7,
      secondAttributeName: 'DEX',
      secondAttributeScore: 5,
    );
    expect(doubleAttribute.targetNumber, 18);
  });

  test('natural 2 is always a fumble and natural 30 is miraculous', () {
    final setup = ActionCheckSetup(
      title: 'Test',
      targetNumber: 12,
      modifierBreakdown: const {'Modifier': 20},
    );

    final fumble = calculator.evaluateRoll(setup: setup, naturalRoll: 2);
    expect(fumble.isFumble, isTrue);
    expect(fumble.isSuccess, isFalse);

    final miraculous = calculator.evaluateRoll(setup: setup, naturalRoll: 30);
    expect(miraculous.isMiraculousFeat, isTrue);
    expect(miraculous.isSuccess, isTrue);
  });

  test('edge burned after the roll adds 1 per point and can flip success', () {
    final setup = ActionCheckSetup(
      title: 'Test',
      targetNumber: 12,
      modifierBreakdown: const {'Modifier': 0},
    );

    final failed = calculator.evaluateRoll(setup: setup, naturalRoll: 10);
    expect(failed.isSuccess, isFalse);

    final helped = calculator.evaluateRoll(
      setup: setup,
      naturalRoll: 10,
      edgeBurnedAfterRoll: 2,
    );
    expect(helped.modifiedRoll, 12);
    expect(helped.isSuccess, isTrue);
  });
}
