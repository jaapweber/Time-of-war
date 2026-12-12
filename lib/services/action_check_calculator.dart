import 'dart:math';

import '../models/skills.dart';

enum ActionDifficulty {
  veryEasy(3),
  easy(1),
  average(0),
  difficult(-1),
  veryDifficult(-3),
  extremelyDifficult(-5);

  const ActionDifficulty(this.modifier);
  final int modifier;
}

enum ActionCondition {
  good(1),
  normal(0),
  poor(-1),
  bad(-2);

  const ActionCondition(this.modifier);
  final int modifier;
}

enum SpecialtyMatch {
  notSpecialized(0),
  applies(1),
  doesNotApply(-1);

  const SpecialtyMatch(this.modifier);
  final int modifier;
}

class ActionCheckSetup {
  ActionCheckSetup({
    required this.title,
    required this.targetNumber,
    required this.modifierBreakdown,
    this.isUntrained = false,
  }) : totalModifier = modifierBreakdown.values.fold(
         0,
         (sum, modifier) => sum + modifier,
       );

  final String title;
  final int targetNumber;
  final Map<String, int> modifierBreakdown;
  final int totalModifier;
  final bool isUntrained;

  int get minimumDiceRollNeeded => max(3, targetNumber - totalModifier);
}

class ActionCheckResult {
  ActionCheckResult({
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

  final int naturalRoll;
  final int modifiedRoll;
  final int targetNumber;
  final int margin;
  final bool isSuccess;
  final bool isFumble;
  final bool isStunningSuccess;
  final bool isMiraculousFeat;
  final String qualityLabel;
}

class ActionCheckCalculator {
  int getLinkModifier(int attributeValue) {
    if (attributeValue <= 0) return -4;
    if (attributeValue == 1) return -2;
    if (attributeValue >= 2 && attributeValue <= 3) return -1;
    if (attributeValue >= 4 && attributeValue <= 6) return 0;
    if (attributeValue >= 7 && attributeValue <= 9) return 1;
    if (attributeValue == 10) return 2;
    return min(attributeValue ~/ 3, 5);
  }

  int getInjuryModifier(int damageReceived, int hitPoints) {
    if (damageReceived <= 0) return 0;
    if (hitPoints <= 0) return -1000;
    if (damageReceived >= hitPoints) return -1000;
    if (damageReceived < (hitPoints / 4).ceil()) return -1;
    if (damageReceived < (hitPoints / 2).ceil()) return -2;
    if (damageReceived < (hitPoints * 0.75).ceil()) return -3;
    if (damageReceived < hitPoints) return -4;
    return -1000;
  }

  int getFatigueModifier(int fatigue, int wil) {
    return -max(fatigue - wil, 0);
  }

  ActionCheckSetup buildSkillCheck({
    required Skill skill,
    required Map<String, int> attributeScores,
    bool isTrained = true,
    SpecialtyMatch specialtyMatch = SpecialtyMatch.notSpecialized,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int hitPoints = 0,
    int damageReceived = 0,
    int fatigue = 0,
    int wil = 0,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
    String title = 'Skill Check',
  }) {
    final breakdown = <String, int>{};
    var targetNumber = 12;
    var untrained = false;

    if (isTrained && skill.skillLevel != null) {
      targetNumber = skill.targetNumber;
      breakdown['Skill level'] = skill.skillLevel!;
      breakdown['Link: ${skill.link1}'] = getLinkModifier(
        attributeScores[skill.link1] ?? 0,
      );
      if (skill.link2 != null) {
        breakdown['Link: ${skill.link2}'] = getLinkModifier(
          attributeScores[skill.link2!] ?? 0,
        );
      }
      breakdown['Specialty'] = specialtyMatch.modifier;
    } else {
      untrained = true;
      if (skill.link2 != null) {
        targetNumber = 18;
        breakdown['Link: ${skill.link1}'] = attributeScores[skill.link1] ?? 0;
        breakdown['Link: ${skill.link2}'] = attributeScores[skill.link2!] ?? 0;
      } else {
        targetNumber = 12;
        breakdown['Link: ${skill.link1}'] = attributeScores[skill.link1] ?? 0;
      }
    }

    _addCommonModifiers(
      breakdown,
      hitPoints: hitPoints,
      damageReceived: damageReceived,
      fatigue: fatigue,
      wil: wil,
      difficulty: difficulty,
      condition: condition,
      edgeBurnedBeforeRoll: edgeBurnedBeforeRoll,
      customModifier: customModifier,
    );

    return ActionCheckSetup(
      title: title,
      targetNumber: targetNumber,
      modifierBreakdown: breakdown,
      isUntrained: untrained,
    );
  }

  ActionCheckSetup buildAttributeCheck({
    required String attributeName,
    required int attributeScore,
    String? secondAttributeName,
    int? secondAttributeScore,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int hitPoints = 0,
    int damageReceived = 0,
    int fatigue = 0,
    int wil = 0,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
    String title = 'Attribute Check',
  }) {
    final breakdown = <String, int>{};
    final targetNumber = secondAttributeName == null ? 12 : 18;

    breakdown['Attribute: $attributeName'] = attributeScore;
    if (secondAttributeName != null) {
      breakdown['Attribute: $secondAttributeName'] = secondAttributeScore ?? 0;
    }

    _addCommonModifiers(
      breakdown,
      hitPoints: hitPoints,
      damageReceived: damageReceived,
      fatigue: fatigue,
      wil: wil,
      difficulty: difficulty,
      condition: condition,
      edgeBurnedBeforeRoll: edgeBurnedBeforeRoll,
      customModifier: customModifier,
    );

    return ActionCheckSetup(
      title: title,
      targetNumber: targetNumber,
      modifierBreakdown: breakdown,
      isUntrained: false,
    );
  }

  void _addCommonModifiers(
    Map<String, int> breakdown, {
    required int hitPoints,
    required int damageReceived,
    required int fatigue,
    required int wil,
    required ActionDifficulty difficulty,
    required ActionCondition condition,
    required int edgeBurnedBeforeRoll,
    required int customModifier,
  }) {
    breakdown['Injury'] = getInjuryModifier(damageReceived, hitPoints);
    breakdown['Fatigue'] = getFatigueModifier(fatigue, wil);
    breakdown['Difficulty'] = difficulty.modifier;
    breakdown['Conditions'] = condition.modifier;
    breakdown['Edge burned before roll'] = edgeBurnedBeforeRoll * 2;
    if (customModifier != 0) {
      breakdown['Custom'] = customModifier;
    }
  }

  ActionCheckResult evaluateRoll({
    required ActionCheckSetup setup,
    required int naturalRoll,
    int edgeBurnedAfterRoll = 0,
  }) {
    final isFumble = naturalRoll == 2;
    final isStunningSuccess = naturalRoll >= 12;
    final isMiraculousFeat = naturalRoll >= 30;
    final modifiedRoll =
        naturalRoll + setup.totalModifier + edgeBurnedAfterRoll;
    final margin = modifiedRoll - setup.targetNumber;

    final isSuccess =
        isMiraculousFeat || (!isFumble && modifiedRoll >= setup.targetNumber);

    return ActionCheckResult(
      naturalRoll: naturalRoll,
      modifiedRoll: modifiedRoll,
      targetNumber: setup.targetNumber,
      margin: margin,
      isSuccess: isSuccess,
      isFumble: isFumble,
      isStunningSuccess: isStunningSuccess,
      isMiraculousFeat: isMiraculousFeat,
      qualityLabel: _qualityLabel(isFumble: isFumble, margin: margin),
    );
  }

  String _qualityLabel({required bool isFumble, required int margin}) {
    if (isFumble) {
      return 'Fumble! (Auto-fail, -1 on next action)';
    }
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
