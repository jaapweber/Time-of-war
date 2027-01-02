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
  // support field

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
  });
}
