import '../models/skills.dart';

/// Looks up the rules data for a skill.
///
/// Tiered skills (e.g. Martial Arts, Melee Weapons) have a Basic entry (levels
/// 0-3) and an Advanced entry (level 4+) with a different TN and links. Pass
/// [skillLevel] for a trained character to get the matching tier; without it
/// the Basic entry is returned, as used for untrained checks.
Skill findSkillFromData(String name, {int? skillLevel}) {
  if (skillLevel != null) {
    return skillList[findSkillInt(name, skillLevel)];
  }
  return skillList.firstWhere((element) => element.skillName == name);
}

int findSkillInt(String name, int skillLevel) {
  int hasTier = skillList.indexWhere(
      (element) => element.tier != null && element.skillName == name);

  if (hasTier != -1 && skillLevel > 3) {
    return skillList.indexWhere(
        (element) => element.skillName == name && element.tier == 'Advanced');
  }

  if (hasTier != -1 && skillLevel <= 3) {
    return skillList.indexWhere(
        (element) => element.skillName == name && element.tier == 'Basic');
  }

  if (hasTier == -1) {
    return skillList.indexWhere((element) => element.skillName == name);
  }
  return -1;
}

Skill setSkill({
  required String name,
  required int skillLevel,
  String? subskill,
  String? spec,
}) {
  int sInt = findSkillInt(name, skillLevel);

  Skill s = Skill(
    skillName: name,
    skillLevel: skillLevel,
    subSkill: subskill,
    specialisation: spec,
    targetNumber: skillList[sInt].targetNumber,
    complexity: skillList[sInt].complexity,
    link1: skillList[sInt].link1,
  );

  if (skillList[sInt].tier != null) {
    s.tier = skillList[sInt].tier;
  }

  if (skillList[sInt].link2 != null) {
    s.link2 = skillList[sInt].link2;
  }

  return s;
}

Skill createSkillFromData(
    {required String name, int? skillLevel, String? subskill, String? spec}) {
  Skill newSkill = skillList.firstWhere((element) => element.skillName == name);
  int newLevel;
  List<Skill> newSkills = [];
  (skillLevel != null) ? {newLevel = skillLevel} : newLevel = 0;
  (newSkill.tier != null && newLevel > 3)
      ? {
          newSkills = skillList
              .where((element) =>
                  element.skillName == name && element.tier == 'Advanced')
              .toList(),
          (newSkills.isNotEmpty) ? newSkill = newSkills[0] : {},
        }
      : {
          (newSkill.tier != null && newLevel <= 3)
              ? {
                  newSkills = skillList
                      .where((element) =>
                          element.skillName == name && element.tier == 'Basic')
                      .toList(),
                  (newSkills.isNotEmpty) ? newSkill = newSkills[0] : {},
                }
              : {},
        };
  newSkill.skillLevel = newLevel;
  (subskill != null) ? newSkill.subSkill = subskill : {};
  (spec != null) ? newSkill.specialisation = spec : {};
  return newSkill;
}

List<Skill> skillList = [
// basic
  Skill(
    skillName: 'Prestidigitation',
    tier: 'Basic',
    link1: 'DEX',
    targetNumber: 7,
    complexity: 'SB',
  ),
  Skill(
    skillName: 'Melee Weapons',
    tier: 'Basic',
    link1: 'DEX',
    targetNumber: 7,
    complexity: 'SB',
  ),
  Skill(
    skillName: 'Art',
    tier: 'Basic',
    link1: 'DEX',
    targetNumber: 8,
    complexity: 'CB',
  ),
  Skill(
    skillName: 'Interest',
    tier: 'Basic',
    link1: 'INT',
    targetNumber: 8,
    complexity: 'CB',
  ),
  Skill(
    skillName: 'Computers',
    tier: 'Basic',
    link1: 'INT',
    targetNumber: 8,
    complexity: 'CB',
  ),
  Skill(
    skillName: 'Martial Arts',
    tier: 'Basic',
    link1: 'RFL',
    targetNumber: 7,
    complexity: 'SB',
  ),

// advanced
  Skill(
      skillName: 'Prestidigitation',
      tier: 'Advanced',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Martial Arts',
      tier: 'Advanced',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Art',
      tier: 'Advanced',
      link1: 'DEX',
      link2: 'INT',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Interest',
      tier: 'Advanced',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Computers',
      tier: 'Advanced',
      link1: 'DEX',
      link2: 'INT',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Melee Weapons',
      tier: 'Advanced',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),

//normal
  Skill(
      skillName: 'Acrobatics', link1: 'RFL', targetNumber: 7, complexity: 'SB'),
  Skill(skillName: 'MedTech', link1: 'INT', targetNumber: 7, complexity: 'SB'),
  Skill(skillName: 'Acting', link1: 'CHA', targetNumber: 8, complexity: 'CB'),
  Skill(
      skillName: 'Animal Handling',
      link1: 'WIL',
      targetNumber: 7,
      complexity: 'SB'),
  Skill(
      skillName: 'Navigation', link1: 'INT', targetNumber: 7, complexity: 'SB'),
  Skill(
      skillName: 'Appraisal', link1: 'INT', targetNumber: 8, complexity: 'CB'),
  Skill(
      skillName: 'Negotiation',
      link1: 'CHA',
      targetNumber: 8,
      complexity: 'CB'),
  Skill(skillName: 'Archery', link1: 'DEX', targetNumber: 7, complexity: 'SB'),
  Skill(
      skillName: 'Perception', link1: 'INT', targetNumber: 7, complexity: 'SB'),
  Skill(skillName: 'Career', link1: 'INT', targetNumber: 7, complexity: 'SB'),
  Skill(skillName: 'Climbing', link1: 'DEX', targetNumber: 7, complexity: 'SB'),
  Skill(skillName: 'Running', link1: 'RFL', targetNumber: 7, complexity: 'SB'),
  Skill(
      skillName: 'Communications',
      link1: 'INT',
      targetNumber: 7,
      complexity: 'SB'),
  Skill(
      skillName: 'Small Arms', link1: 'DEX', targetNumber: 7, complexity: 'SB'),
  Skill(skillName: 'Disguise', link1: 'CHA', targetNumber: 7, complexity: 'SB'),
  Skill(
      skillName: 'Support Weapons',
      link1: 'DEX',
      targetNumber: 7,
      complexity: 'SB'),
  Skill(
      skillName: 'Streetwise', link1: 'CHA', targetNumber: 8, complexity: 'CB'),
  Skill(skillName: 'Swimming', link1: 'STR', targetNumber: 7, complexity: 'SB'),
  Skill(
      skillName: 'Zero-G Operations',
      link1: 'RFL',
      targetNumber: 7,
      complexity: 'SB'),
  Skill(
      skillName: 'Thrown Weapons',
      link1: 'DEX',
      targetNumber: 7,
      complexity: 'SB'),
  Skill(
      skillName: 'Administration',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Piloting',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Artillery',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Protocol',
      link1: 'WIL',
      link2: 'CHA',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Science',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Security Systems',
      link1: 'DEX',
      link2: 'INT',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Sensor Operations',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Cryptography',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Demolitions',
      link1: 'DEX',
      link2: 'INT',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Stealth',
      link1: 'RFL',
      link2: 'INT',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Strategy',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Driving',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Escape Artist',
      link1: 'STR',
      link2: 'DEX',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Forgery',
      link1: 'DEX',
      link2: 'INT',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Surgery',
      link1: 'DEX',
      link2: 'INT',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Gunnery',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Gunnery / BA',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Gunnery / \'Mech (Energy)',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Gunnery / \'Mech (Ballistic)',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Gunnery / \'Mech (Missile)',
      link1: 'RFL',
      link2: 'DEX',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Survival',
      link1: 'BOD',
      link2: 'INT',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Tactics',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Interrogation',
      link1: 'WIL',
      link2: 'CHA',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Technician',
      link1: 'DEX',
      link2: 'INT',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Investigation',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 9,
      complexity: 'CA'),
  Skill(
      skillName: 'Language',
      link1: 'INT',
      link2: 'CHA',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Tracking',
      link1: 'INT',
      link2: 'WIL',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Leadership',
      link1: 'WIL',
      link2: 'CHA',
      targetNumber: 8,
      complexity: 'SA'),
  Skill(
      skillName: 'Training',
      link1: 'INT',
      link2: 'CHA',
      targetNumber: 9,
      complexity: 'CA'),
];

Skill findSkillbyName(String name) {
  return skillList.firstWhere((element) => element.skillName == name);
}

//Complexity Codes: CA = Complex-Advanced, CB = Complex-Basic; SA = Simple-Advanced; SB = Simple-Basic 
//Tiered Skill: Basic Tier has a Skill Level maximum of 3; Advanced Tier has a Skill Level minimum of 4.
       