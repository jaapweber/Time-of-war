// Damage Absorbtion AP vs BAR p185
// Trigger ArmorDegradation
// Supply new AP, Damage to next layer
import 'dart:math';

import '../models/armor.dart';
import '../models/damage.dart';
import '../services/weapon_rules.dart';

List damageBarrier(Armor inputArmor, Damage inputDamage) {
  Armor protection = Armor(
    name: inputArmor.name,
    melee: inputArmor.melee,
    ballistic: inputArmor.ballistic,
    energy: inputArmor.energy,
    explosive: inputArmor.explosive,
    arms: inputArmor.arms,
    head: inputArmor.head,
    chest: inputArmor.chest,
    legs: inputArmor.legs,
    feet: inputArmor.feet,
    hands: inputArmor.hands,
    type: inputArmor.type,
    integrity: inputArmor.integrity,
    maxIntegrity: inputArmor.maxIntegrity,
    armorIndex: inputArmor.armorIndex,
  );
  Damage damage = inputDamage.copy();

  if (protection.type != 'Barrier') {
    return [protection, damage];
  }
  if (protection.type == 'Barrier') {
    if ((protection.integrity ?? 0) == 0) {
      return [protection, damage];
    } //Barrier destroyed

    final bar = protection.ballistic;
    final integrity = protection.integrity!;
    if (damage.isStoppedBy(bar)) {
      damage.damage = 0;
      return [protection, damage];
    }
    final penalty = max(bar - damage.barrierArmorPiercing, 0);
    damage.damage = max(damage.damage - penalty, 0);
    damage.armorPiercing = max(damage.armorPiercing - penalty, 0);

    // What gets past the BAR wears the barrier down, divided by its BAR and
    // rounded normally. BAR 0 is gone after any damaging hit (pp. 186-188).
    final loss = bar > 0
        ? (damage.damage / bar).round()
        : (damage.damage > 0 ? integrity : 0);
    protection.integrity = max(integrity - loss, 0);
  }
  return [protection, damage];
}

List damagePersonalArmor(Armor inputArmor, Damage inputDamage) {
  Armor protection = Armor(
    name: inputArmor.name,
    melee: inputArmor.melee,
    ballistic: inputArmor.ballistic,
    energy: inputArmor.energy,
    explosive: inputArmor.explosive,
    arms: inputArmor.arms,
    head: inputArmor.head,
    chest: inputArmor.chest,
    legs: inputArmor.legs,
    feet: inputArmor.feet,
    hands: inputArmor.hands,
    type: inputArmor.type,
    integrity: inputArmor.integrity,
    maxIntegrity: inputArmor.maxIntegrity,
    armorIndex: inputArmor.armorIndex,
  );
  Damage damage = inputDamage.copy();

  int bar = 0;
  (damage.damageType == 'B') ? bar = protection.ballistic : {};
  (damage.damageType == 'X') ? bar = protection.explosive : {};
  (damage.damageType == 'M') ? bar = protection.melee : {};
  (damage.damageType == 'E') ? bar = protection.energy : {};

  int newDamage;
  int newAP;

  if (protection.type != 'Personal') {
    return [protection, damage];
  }

  if (damage.isStoppedBy(bar)) {
    damage.damage = 0;
    return [protection, damage];
  }
  if (damage.armorPiercing < bar) {
    // AP minder dan BAR --> damage en AP verlagen met mate van superioriteit BAR.
    newDamage = max((damage.damage + damage.armorPiercing) - bar, 0);
    newAP = max(damage.armorPiercing + damage.armorPiercing - bar, 0);
    final isSubduingDamage = (damage.damageEffect ?? '').toUpperCase().contains(
      'D',
    );
    if (!isSubduingDamage && newDamage >= 5) {
      protection.melee = max(protection.melee - 1, 0);
      protection.ballistic = max(protection.ballistic - 1, 0);
      protection.explosive = max(protection.explosive - 1, 0);
      protection.energy = max(protection.energy - 1, 0);
    }
    damage.armorPiercing = newAP;
    damage.damage = newDamage;
    return [protection, damage];
  }
  if (damage.armorPiercing >= bar) {
    // -> Full damage on next layer
    final isSubduingDamage = (damage.damageEffect ?? '').toUpperCase().contains(
      'D',
    );
    if (!isSubduingDamage && damage.damage >= 5) {
      protection.melee = max(protection.melee - 1, 0);
      protection.ballistic = max(protection.ballistic - 1, 0);
      protection.explosive = max(protection.explosive - 1, 0);
      protection.energy = max(protection.energy - 1, 0);
    }
    return [protection, damage];
  }
  return [protection, damage];
}

/// BAR of a battle armor location against [damage], including fire-resistant
/// armor and exoskeletons without extended life support (p. 187).
int battleArmorBar(Armor armor, Damage damage) {
  int bar = switch (damage.damageType) {
    'M' => armor.melee,
    'B' => armor.ballistic,
    'E' => armor.energy,
    'X' => armor.explosive,
    _ when damage.special == SpecialDamage.radium => armor.ballistic,
    _ => 0,
  };
  if (armor.fireResistant && damage.incendiary) bar = 10;
  if (armor.exoskeleton && !armor.extendedLifeSupport) bar = max(bar - 2, 0);
  return bar;
}

List damageBattleArmor(Armor inputArmor, Damage inputDamage) {
  // Armor should be the armor on the location that is hit e.g. BA Left Arm armor location
  Armor protection = Armor(
    name: inputArmor.name,
    melee: inputArmor.melee,
    ballistic: inputArmor.ballistic,
    energy: inputArmor.energy,
    explosive: inputArmor.explosive,
    arms: inputArmor.arms,
    head: inputArmor.head,
    chest: inputArmor.chest,
    legs: inputArmor.legs,
    feet: inputArmor.feet,
    hands: inputArmor.hands,
    type: inputArmor.type,
    integrity: inputArmor.integrity,
    maxIntegrity: inputArmor.maxIntegrity,
    armorIndex: inputArmor.armorIndex,
    exoskeleton: inputArmor.exoskeleton,
    extendedLifeSupport: inputArmor.extendedLifeSupport,
    fireResistant: inputArmor.fireResistant,
  );
  Damage damage = inputDamage.copy();

  if (protection.type != 'Battle Armor') {
    return [protection, damage];
  }
  if (protection.integrity == 0 || protection.integrity == null) {
    return [protection, damage];
  } // No Armor on location --> Apply personal damage

  // Sonic weapons meet BAR 5; what is left tires the wearer. The suit itself
  // is not harmed.
  if (damage.special == SpecialDamage.sonic) {
    damage.damage = max(damage.damage + damage.armorPiercing - 5, 0);
    damage.armorPiercing = 0;
    return [protection, damage];
  }

  // Subduing attacks do not harm tactical armor (p. 186). Flash, gas and stun
  // do nothing to a closed suit; only radium has a BAR to beat.
  final hasBar =
      const {'M', 'B', 'E', 'X'}.contains(damage.damageType) ||
      damage.special == SpecialDamage.radium;
  if (damage.isSubduing || !hasBar) {
    damage.damage = 0;
    return [protection, damage];
  }

  final bar = battleArmorBar(protection, damage);
  if (damage.isStoppedBy(bar)) {
    damage.damage = 0;
    return [protection, damage];
  }
  final integrity = protection.integrity!;
  final penalty = max(bar - damage.armorPiercing, 0);
  final penetrating = max(damage.damage - penalty, 0);
  damage.armorPiercing = max(damage.armorPiercing - penalty, 0);

  // BAR 0 follows the barrier rule (p. 188): any damage destroys the location.
  final int tacticalDamage = bar > 0
      ? (penetrating / bar).round()
      : (penetrating > 0 ? integrity : 0);

  protection.integrity = max(integrity - tacticalDamage, 0);
  // Every point after the first also hits the wearer (p. 186).
  damage.damage =
      max(tacticalDamage - 1, 0) * (protection.exoskeleton ? 3 : 1);
  return [protection, damage];
}

/// Why a Special attack does what it does against battle armor, for the
/// player. `null` for ordinary damage.
String? battleArmorSpecialNote(Damage damage) => switch (damage.special) {
  SpecialDamage.sonic =>
    'Sonic: the suit counts as BAR 5 and takes no damage. The rest tires the '
        'wearer. No effect in an atmosphere thinner than Thin (p. 269).',
  SpecialDamage.flash =>
    'Flash: battle armor has BAR 10 against it, so it has no effect '
        '(pp. 282-284).',
  SpecialDamage.gas =>
    'Gas: a closed suit keeps it out, so it has no effect (pp. 238, 318).',
  SpecialDamage.stun =>
    'Stun ordnance: no effect on battle armor, unless the GM decides '
        'otherwise.',
  SpecialDamage.radium =>
    'Radium: uses the Ballistic BAR. If damage gets through, the wearer also '
        'receives a dose of radium poison (p. 320).',
  null =>
    damage.damageType == 'S'
        ? 'Special damage has no BAR for battle armor: no effect.'
        : damage.isSubduing
        ? 'Subduing damage does not harm battle armor (p. 186).'
        : null,
};
