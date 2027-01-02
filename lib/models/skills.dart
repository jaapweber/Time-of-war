class Skill {
  String skillName;
  int? skillLevel;
  String link1;
  String? link2;
  int targetNumber;
  String complexity;
  String? tier;
  String? subSkill;
  String? specialisation;

  Skill({
    required this.skillName,
    this.tier,
    this.skillLevel,
    required this.link1,
    this.link2,
    required this.complexity,
    required this.targetNumber,
    this.subSkill,
    this.specialisation,
  });

  Map toJson() => {
        'skillName': skillName,
        'tier': tier,
        'skillLevel': skillLevel,
        'link1': link1,
        'link2': link2,
        'complexity': complexity,
        'targetNumber': targetNumber,
        'subSkill': subSkill,
        'specialisation': specialisation,
      };

  factory Skill.fromJson(dynamic json) {
    return Skill(
      // Called Laser before errata v4.0 (p. 141).
      skillName: json['skillName'] == "Gunnery / 'Mech (Laser)"
          ? "Gunnery / 'Mech (Energy)"
          : json['skillName'],
      tier: json['tier'],
      skillLevel: json['skillLevel'],
      link1: json['link1'],
      link2: json['link2'],
      complexity: json['complexity'],
      targetNumber: json['targetNumber'],
      subSkill: json['subSkill'],
      specialisation: json['specialisation'],
    );
  }
}


//Complexity Codes: CA = Complex-Advanced, CB = Complex-Basic; SA = Simple-Advanced; SB = Simple-Basic 
//Tiered Skill: Basic Tier has a Skill Level maximum of 3; Advanced Tier has a Skill Level minimum of 4.
