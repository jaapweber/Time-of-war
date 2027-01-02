// Support weapons
// Ordanance
// Weapon attributes

class Weapon {
  String weaponName;
  int armorPiercing;
  String damageType; // Ballistic, Energy, Melee, Special, Explosive
  int damage;
  String?
      damageEffect; // Area-Effect, Burst-Fire, Continuous Daamge, Subduing/Disabling daamge, Splash Damage
  int? shots;
  int rangeShort;
  int? rangeMedium;
  int? rangeLong;
  int? rangeExtreme;
  String weaponSkill;
  String? weaponSpecialisation;
  String? notes;
  num? mass;
  int? burst;
  int? recoil;

  /// Power points one shot, or one turn of melee, takes from a power pack.
  int? pps;

  Weapon(
      {required this.weaponName,
      required this.armorPiercing,
      required this.damage,
      this.damageEffect,
      required this.damageType,
      this.rangeExtreme,
      this.rangeLong,
      this.rangeMedium,
      required this.rangeShort,
      this.shots,
      required this.weaponSkill,
      this.weaponSpecialisation,
      this.notes,
      this.mass,
      this.burst,
      this.recoil,
      this.pps});

  /// A separate copy, so ammo and edits never touch the weapon catalogue.
  Weapon copy() => Weapon.fromJson(toJson());

  Map toJson() => {
        'weaponName': weaponName,
        'armorPiercing': armorPiercing,
        'damage': damage,
        'damageEffect': damageEffect,
        'damageType': damageType,
        'rangeExtreme': rangeExtreme,
        'rangeLong': rangeLong,
        'rangeMedium': rangeMedium,
        'rangeShort': rangeShort,
        'shots': shots,
        'weaponSkill': weaponSkill,
        'weaponSpecialisation': weaponSpecialisation,
        'notes': notes,
        'mass': mass,
        'burst': burst,
        'recoil': recoil,
        'pps': pps
      };

  factory Weapon.fromJson(dynamic json) {
    return Weapon(
      weaponName: json['weaponName'],
      armorPiercing: json['armorPiercing'],
      damage: json['damage'],
      damageEffect: json['damageEffect'],
      damageType: json['damageType'],
      rangeExtreme: json['rangeExtreme'],
      rangeLong: json['rangeLong'],
      rangeMedium: json['rangeMedium'],
      rangeShort: json['rangeShort'],
      shots: json['shots'],
      weaponSkill: json['weaponSkill'],
      weaponSpecialisation: json['weaponSpecialisation'],
      notes: json['notes'],
      mass: json['mass'],
      burst: json['burst'],
      recoil: json['recoil'],
      pps: json['pps'],
    );
  }
}
