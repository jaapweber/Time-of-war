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

  ActionCheckSetup({
    required this.title,
    required this.targetNumber,
    required this.modifierBreakdown,
    int? totalModifier,
    this.isUntrained = false,
  }) : totalModifier =
           totalModifier ??
           modifierBreakdown.values.fold<int>(0, (sum, v) => sum + v);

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

  static int linkModifierForScore(int attributeValue) {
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

  static int injuryModifierForValues({
    required int hitPoints,
    required int damageReceived,
  }) {
    if (damageReceived <= 0 || hitPoints <= 0) return 0;
    if (damageReceived < (hitPoints / 4).ceil()) return 1;
    if (damageReceived < (hitPoints / 2).ceil()) return 2;
    if (damageReceived < (hitPoints * 0.75).ceil()) return 3;
    if (damageReceived < hitPoints) return 4;
    return 1000;
  }

  static int getInjuryModifier(Person person) => injuryModifierForValues(
    hitPoints: person.condition.hitPoints,
    damageReceived: person.condition.damageReceived,
  );

  static int getFatigueModifier(Person person) {
    final wil = getAttributeScore(person, 'WIL');
    return max(person.condition.fatigue - wil, 0);
  }

  static ActionCheckSetup createSkillCheck({
    required Person person,
    required Skill skill,
    bool? isTrained,
    SpecialtyMatch specialtyMatch = SpecialtyMatch.notSpecialized,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
    (String, int)? equipment,
  }) {
    return const ActionCheckCalculator().buildSkillCheck(
      skill: skill,
      person: person,
      isTrained: isTrained,
      specialtyMatch: specialtyMatch,
      difficulty: difficulty,
      condition: condition,
      edgeBurnedBeforeRoll: edgeBurnedBeforeRoll,
      customModifier: customModifier,
      equipment: equipment,
    );
  }

  static ActionCheckSetup createAttributeCheck({
    required Person person,
    required String attribute1,
    String? attribute2,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
  }) {
    return const ActionCheckCalculator().buildAttributeCheck(
      attributeName: attribute1,
      secondAttributeName: attribute2,
      person: person,
      difficulty: difficulty,
      condition: condition,
      edgeBurnedBeforeRoll: edgeBurnedBeforeRoll,
      customModifier: customModifier,
    );
  }

  static ActionCheckResult evaluateActionRoll({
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

  // --- Instance methods ---

  int getLinkModifier(int attributeValue) =>
      linkModifierForScore(attributeValue);

  ActionCheckSetup buildSkillCheck({
    required Skill skill,
    Map<String, int> attributeScores = const {},
    Person? person,
    bool? isTrained,
    SpecialtyMatch specialtyMatch = SpecialtyMatch.notSpecialized,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int? hitPoints,
    int? damageReceived,
    int? fatigue,
    int? wil,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
    (String, int)? equipment,
  }) {
    final bool trained = isTrained ?? (skill.skillLevel != null);
    final breakdown = <String, int>{};
    int tn;

    int scoreFor(String stat) {
      if (attributeScores.containsKey(stat)) return attributeScores[stat]!;
      if (person != null) return getAttributeScore(person, stat);
      return 0;
    }

    if (trained && skill.skillLevel != null) {
      tn = skill.targetNumber;
      breakdown['Skill level'] = skill.skillLevel!;
      breakdown['Link: ${skill.link1}'] = linkModifierForScore(
        scoreFor(skill.link1),
      );

      if (skill.link2 != null && skill.link2!.isNotEmpty) {
        breakdown['Link: ${skill.link2}'] = linkModifierForScore(
          scoreFor(skill.link2!),
        );
      }

      if (specialtyMatch.modifier != 0) {
        breakdown['Specialty'] = specialtyMatch.modifier;
      }
    } else {
      final hasSecondLink = skill.link2 != null && skill.link2!.isNotEmpty;
      tn = hasSecondLink ? 18 : 12;

      breakdown['Attr: ${skill.link1}'] = scoreFor(skill.link1);
      if (hasSecondLink) {
        breakdown['Attr: ${skill.link2}'] = scoreFor(skill.link2!);
      }
      breakdown['Untrained'] = -4;
    }

    // One item per check; the book has no rule for stacking them.
    if (equipment case (final name, final bonus)) {
      breakdown['Gear: $name'] = bonus;
    }

    _appendCommonModifiers(
      breakdown: breakdown,
      person: person,
      hitPoints: hitPoints,
      damageReceived: damageReceived,
      fatigue: fatigue,
      wil: wil,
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
      isUntrained: !trained || skill.skillLevel == null,
    );
  }

  ActionCheckSetup buildAttributeCheck({
    required String attributeName,
    int? attributeScore,
    String? secondAttributeName,
    int? secondAttributeScore,
    Map<String, int> attributeScores = const {},
    Person? person,
    ActionDifficulty difficulty = ActionDifficulty.average,
    ActionCondition condition = ActionCondition.normal,
    int? hitPoints,
    int? damageReceived,
    int? fatigue,
    int? wil,
    int edgeBurnedBeforeRoll = 0,
    int customModifier = 0,
  }) {
    int scoreFor(String stat, int? explicitScore) {
      if (explicitScore != null) return explicitScore;
      if (attributeScores.containsKey(stat)) return attributeScores[stat]!;
      if (person != null) return getAttributeScore(person, stat);
      return 0;
    }

    final breakdown = <String, int>{};
    final hasSecond =
        secondAttributeName != null && secondAttributeName.isNotEmpty;
    final tn = hasSecond ? 18 : 12;

    breakdown['Attribute: $attributeName'] = scoreFor(
      attributeName,
      attributeScore,
    );
    if (hasSecond) {
      breakdown['Attribute: $secondAttributeName'] = scoreFor(
        secondAttributeName,
        secondAttributeScore,
      );
    }

    _appendCommonModifiers(
      breakdown: breakdown,
      person: person,
      hitPoints: hitPoints,
      damageReceived: damageReceived,
      fatigue: fatigue,
      wil: wil,
      difficulty: difficulty,
      condition: condition,
      edgeBurnedBeforeRoll: edgeBurnedBeforeRoll,
      customModifier: customModifier,
    );

    final totalMod = breakdown.values.fold<int>(0, (sum, v) => sum + v);
    return ActionCheckSetup(
      title: hasSecond
          ? '$attributeName + $secondAttributeName Check'
          : '$attributeName Check',
      targetNumber: tn,
      modifierBreakdown: breakdown,
      totalModifier: totalMod,
      isUntrained: true,
    );
  }

  void _appendCommonModifiers({
    required Map<String, int> breakdown,
    Person? person,
    int? hitPoints,
    int? damageReceived,
    int? fatigue,
    int? wil,
    required ActionDifficulty difficulty,
    required ActionCondition condition,
    required int edgeBurnedBeforeRoll,
    required int customModifier,
  }) {
    final int injury;
    if (hitPoints != null || damageReceived != null) {
      injury = injuryModifierForValues(
        hitPoints: hitPoints ?? person?.condition.hitPoints ?? 0,
        damageReceived: damageReceived ?? person?.condition.damageReceived ?? 0,
      );
    } else if (person != null) {
      injury = getInjuryModifier(person);
    } else {
      injury = 0;
    }
    if (injury > 0) breakdown['Injury'] = -injury;

    final int fatiguePenalty;
    if (fatigue != null || wil != null) {
      final f = fatigue ?? person?.condition.fatigue ?? 0;
      final w = wil ?? (person != null ? getAttributeScore(person, 'WIL') : 0);
      fatiguePenalty = max(f - w, 0);
    } else if (person != null) {
      fatiguePenalty = getFatigueModifier(person);
    } else {
      fatiguePenalty = 0;
    }
    if (fatiguePenalty > 0) breakdown['Fatigue'] = -fatiguePenalty;

    if (difficulty.modifier != 0) {
      breakdown['Difficulty'] = difficulty.modifier;
    }
    if (condition.modifier != 0) {
      breakdown['Conditions'] = condition.modifier;
    }
    if (edgeBurnedBeforeRoll > 0) {
      breakdown['Edge burned before roll'] = edgeBurnedBeforeRoll * 2;
    }
    if (customModifier != 0) {
      breakdown['Other / GM Mod'] = customModifier;
    }
  }

  ActionCheckResult evaluateRoll({
    required ActionCheckSetup setup,
    required int naturalRoll,
    int edgeBurnedAfterRoll = 0,
  }) => evaluateActionRoll(
    setup: setup,
    naturalRoll: naturalRoll,
    edgeBurnedAfterRoll: edgeBurnedAfterRoll,
  );
}
