import 'dart:math';
import '../models/person.dart';
import '../models/skills.dart';

enum ActionDifficulty {
  veryEasy('Very Easy', 3),
  easy('Easy', 1),
  average('Average', 0),
  difficult('Difficult', -1),
  veryDifficult('Very Difficult', -3),
  extremelyDifficult('Extremely Difficult', -5);

  final String label;
  final int modifier;
  const ActionDifficulty(this.label, this.modifier);
}

enum ActionCondition {
  good('Good', 1),
  normal('Normal', 0),
  poor('Poor', -1),
  bad('Bad', -2);

  final String label;
  final int modifier;
  const ActionCondition(this.label, this.modifier);
}

enum SpecialtyMatch {
  notSpecialized('None', 0),
  applies('Specialty Applies', 1),
  doesNotApply('Specialty Does Not Apply', -1);

  final String label;
  final int modifier;
  const SpecialtyMatch(this.label, this.modifier);
}

class ActionCheckSetup {
  final String title;
  final int targetNumber;
  final Map<String, int> modifierBreakdown;
  final int totalModifier;
  final bool isUntrained;

  const ActionCheckSetup({
    required this.title,
    required this.targetNumber,
    required this.modifierBreakdown,
    required this.totalModifier,
    required this.isUntrained,
  });

  int get minimumDiceRollNeeded => max(3, targetNumber - totalModifier);
}

class ActionCheckResult {
  final int naturalRoll;
  final int modifiedRoll;
  final int targetNumber;
  final int margin;
  final bool isSuccess;
  final bool isFumble;
  final bool isStunningSuccess;
  final bool isMiraculousFeat;
  final String qualityLabel;

  const ActionCheckResult({
    required this.naturalRoll,
    required this.modifiedRoll,
    required this.targetNumber,
    required this.margin,
    required this.isSuccess,
    required this.isFumble,
    required this.isStunningSuccess,
    required this.isMiraculousFeat,
    required this.qualityLabel,
  });
}

class ActionCheckCalculator {
  const ActionCheckCalculator();

  static int getLinkModifier(int attributeValue) {
    if (attributeValue <= 0) return -4;
    if (attributeValue == 1) return -2;
    if (attributeValue <= 3) return -1;
    if (attributeValue <= 6) return 0;
    if (attributeValue <= 9) return 1;
    if (attributeValue == 10) return 2;
    return min(attributeValue ~/ 3, 5);
  }

  static int getAttributeScore(Person person, String statName) {
    final index = person.attributes.indexWhere((a) => a.statName == statName);
    return index != -1 ? person.attributes[index].statValue : 0;
  }

  static int getInjuryModifier(Person person) {
    final hp = person.condition.hitPoints;
    final dmg = person.condition.damageReceived;
    if (dmg <= 0 || hp <= 0) return 0;
    if (dmg < (hp / 4).ceil()) return 1;
    if (dmg < (hp / 2).ceil()) return 2;
    if (dmg < (hp * 0.75).ceil()) return 3;
    if (dmg < hp) return 4;
    return 1000;
  }

  static int getFatigueModifier(Person person) {
    final wil = getAttributeScore(person, 'WIL');
    return max(person.condition.fatigue - wil, 0);
  }

  static ActionCheckSetup buildSkillCheck({
    required Person person,
    required Skill skill,
    required bool isTrained,
    SpecialtyMatch specialtyMatch = SpecialtyMatch.notSpecialized,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
  }) {
    final breakdown = <String, int>{};
    int tn;

    if (isTrained && skill.skillLevel != null) {
      tn = skill.targetNumber;
      breakdown['Skill Level'] = skill.skillLevel!;

      final link1Score = getAttributeScore(person, skill.link1);
      breakdown['Link (${skill.link1})'] = getLinkModifier(link1Score);

      if (skill.link2 != null && skill.link2!.isNotEmpty) {
        final link2Score = getAttributeScore(person, skill.link2!);
        breakdown['Link (${skill.link2})'] = getLinkModifier(link2Score);
      }

      if (specialtyMatch.modifier != 0) {
        breakdown[specialtyMatch.label] = specialtyMatch.modifier;
      }
    } else {
      final hasSecondLink = skill.link2 != null && skill.link2!.isNotEmpty;
      tn = hasSecondLink ? 18 : 12;

      breakdown['Attribute (${skill.link1})'] =
          getAttributeScore(person, skill.link1);
      if (hasSecondLink) {
        breakdown['Attribute (${skill.link2})'] =
            getAttributeScore(person, skill.link2!);
      }
    }

    _addCommonModifiers(
      person: person,
      breakdown: breakdown,
      difficulty: difficulty,
      condition: condition,
      edgeBurnedBeforeRoll: edgeBurnedBeforeRoll,
      customModifier: customModifier,
    );

    final totalMod = breakdown.values.fold<int>(0, (sum, v) => sum + v);
    return ActionCheckSetup(
      title: skill.skillName,
      targetNumber: tn,
      modifierBreakdown: breakdown,
      totalModifier: totalMod,
      isUntrained: !isTrained || skill.skillLevel == null,
    );
  }

  static ActionCheckSetup buildAttributeCheck({
    required Person person,
    required String attribute1,
    String? attribute2,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
  }) {
    final breakdown = <String, int>{};
    final hasSecond = attribute2 != null && attribute2.isNotEmpty;
    final tn = hasSecond ? 18 : 12;

    breakdown['Attribute ($attribute1)'] = getAttributeScore(person, attribute1);
    if (hasSecond) {
      breakdown['Attribute ($attribute2)'] =
          getAttributeScore(person, attribute2);
    }

    _addCommonModifiers(
      person: person,
      breakdown: breakdown,
      difficulty: difficulty,
      condition: condition,
      edgeBurnedBeforeRoll: edgeBurnedBeforeRoll,
      customModifier: customModifier,
    );

    final totalMod = breakdown.values.fold<int>(0, (sum, v) => sum + v);
    return ActionCheckSetup(
      title:
          hasSecond ? '$attribute1 + $attribute2 Check' : '$attribute1 Check',
      targetNumber: tn,
      modifierBreakdown: breakdown,
      totalModifier: totalMod,
      isUntrained: true,
    );
  }

  static void _addCommonModifiers({
    required Person person,
    required Map<String, int> breakdown,
    required ActionDifficulty difficulty,
    required ActionCondition condition,
    required int edgeBurnedBeforeRoll,
    required int customModifier,
  }) {
    final injury = getInjuryModifier(person);
    if (injury > 0) breakdown['Injury'] = -injury;

    final fatigue = getFatigueModifier(person);
    if (fatigue > 0) breakdown['Fatigue'] = -fatigue;

    if (difficulty.modifier != 0) {
      breakdown['Difficulty (${difficulty.label})'] = difficulty.modifier;
    }
    if (condition.modifier != 0) {
      breakdown['Conditions (${condition.label})'] = condition.modifier;
    }
    if (edgeBurnedBeforeRoll > 0) {
      breakdown['Edge (Before Roll)'] = edgeBurnedBeforeRoll * 2;
    }
    if (customModifier != 0) {
      breakdown['Other / GM Mod'] = customModifier;
    }
  }

  static ActionCheckResult evaluateRoll({
    required ActionCheckSetup setup,
    required int naturalRoll,
    int edgeBurnedAfterRoll = 0,
  }) {
    final isFumble = naturalRoll == 2;
    final isStunningSuccess = naturalRoll >= 12;
    final isMiraculousFeat = naturalRoll >= 30;

    final modifiedRoll = naturalRoll + setup.totalModifier + edgeBurnedAfterRoll;
    final margin = modifiedRoll - setup.targetNumber;

    final bool isSuccess;
    if (isFumble) {
      isSuccess = false;
    } else if (isMiraculousFeat) {
      isSuccess = true;
    } else {
      isSuccess = modifiedRoll >= setup.targetNumber;
    }

    return ActionCheckResult(
      naturalRoll: naturalRoll,
      modifiedRoll: modifiedRoll,
      targetNumber: setup.targetNumber,
      margin: margin,
      isSuccess: isSuccess,
      isFumble: isFumble,
      isStunningSuccess: isStunningSuccess,
      isMiraculousFeat: isMiraculousFeat,
      qualityLabel: _qualityLabel(margin, isFumble),
    );
  }

  static String _qualityLabel(int margin, bool isFumble) {
    if (isFumble) return 'Fumble! (Auto-fail, -1 on next action)';
    if (margin >= 7) return 'Spectacular';
    if (margin >= 5) return 'Extraordinary';
    if (margin >= 3) return 'Good';
    if (margin >= 1) return "It'll do...";
    if (margin == 0) return 'Barely made it!';
    if (margin >= -2) return 'Almost...';
    if (margin >= -4) return 'Bad';
    if (margin >= -6) return 'Terrible';
    return 'Disastrous';
  }
}