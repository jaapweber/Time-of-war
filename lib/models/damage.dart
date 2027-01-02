import 'dart:math';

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

  /// How the AP changes against a barrier, for needlers (p. 268) and special
  /// ammunition (p. 285).
  final double barrierApFactor;
  final int barrierApPenalty;

  /// A BAR from which the attack does nothing at all.
  final int? uselessFromBar;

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
    this.barrierApFactor = 1,
    this.barrierApPenalty = 0,
    this.uselessFromBar,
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
    barrierApFactor: barrierApFactor,
    barrierApPenalty: barrierApPenalty,
    uselessFromBar: uselessFromBar,
    ratedArmorPiercing: ratedArmorPiercing,
    ratedDamage: ratedDamage,
  );

  int get barrierArmorPiercing =>
      max((armorPiercing * barrierApFactor).floor() - barrierApPenalty, 0);

  bool isStoppedBy(int bar) => uselessFromBar != null && bar >= uselessFromBar!;

  bool get isSubduing => (damageEffect ?? '').toUpperCase().contains('D');
  bool get isContinuous => (damageEffect ?? '').toUpperCase().contains('C');
}
