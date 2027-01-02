import '../services/weapon_rules.dart';

class Damage {
  int armorPiercing;
  String damageType;
  int damage;
  String? damageEffect;
  int? range;
  int? mos;
  String? fireMode;
  int? shotsFired;
  bool incendiary;

  /// Which Special (`S`) attack this is, for the rules against battle armor.
  final SpecialDamage? special;

  /// The weapon's own AP and BD, before MoS and armor. Continuous damage in
  /// later turns is based on these (p. 181).
  final int ratedArmorPiercing;
  final int ratedDamage;

  Damage(
    this.armorPiercing,
    this.damageType,
    this.damage,
    this.damageEffect,
    this.range,
    this.mos,
    this.fireMode,
    this.shotsFired, {
    this.incendiary = false,
    this.special,
    int? ratedArmorPiercing,
    int? ratedDamage,
  }) : ratedArmorPiercing = ratedArmorPiercing ?? armorPiercing,
       ratedDamage = ratedDamage ?? damage;

  Damage copy() => Damage(
    armorPiercing,
    damageType,
    damage,
    damageEffect,
    range,
    mos,
    fireMode,
    shotsFired,
    incendiary: incendiary,
    special: special,
    ratedArmorPiercing: ratedArmorPiercing,
    ratedDamage: ratedDamage,
  );

  bool get isSubduing => (damageEffect ?? '').toUpperCase().contains('D');
  bool get isContinuous => (damageEffect ?? '').toUpperCase().contains('C');
}
