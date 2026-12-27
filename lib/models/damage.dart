class Damage {
  int armorPiercing;
  String damageType;
  int damage;
  String? damageEffect;
  int? range;
  int? MoS;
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
    this.MoS,
    this.fireMode,
    this.shotsFired, {
    this.incendiary = false,
  });
}
