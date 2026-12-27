// Damage Absorbtion AP vs BAR p185
// Trigger ArmorDegradation
// Supply new AP, Damage to next layer
import 'dart:math';

import '../models/armor.dart';
import '../models/damage.dart';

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
  Damage damage = Damage(
    inputDamage.armorPiercing,
    inputDamage.damageType,
    inputDamage.damage,
    inputDamage.damageEffect,
    inputDamage.range,
    inputDamage.MoS,
    inputDamage.fireMode,
    inputDamage.shotsFired,
    incendiary: inputDamage.incendiary,
  );

  if (protection.type != 'Barrier') {
    return [protection, damage];
  }
  if (protection.type == 'Barrier') {
    if (protection.integrity == 0) {
      return [protection, damage];
    } //Barrier destroyed

    final barrierBar = protection.ballistic;
    int integrityLoss;
    if (barrierBar <= 1) {
      integrityLoss = damage.damage > 0 ? damage.damage : 0;
    } else {
      integrityLoss = (damage.damage / barrierBar).round();
    }
    if (damage.armorPiercing >= barrierBar && damage.damage > 0) {
      integrityLoss = integrityLoss < 1 ? 1 : integrityLoss;
    }
    if (integrityLoss > 0) {
      protection.integrity = max(protection.integrity! - integrityLoss, 0);
    }

    if (damage.armorPiercing < protection.ballistic) {
      // Barrier absorbs damage
      int newDamage = max(
        (damage.damage + damage.armorPiercing) - protection.ballistic,
        0,
      );
      int newAP = max(
        damage.armorPiercing + damage.armorPiercing - protection.ballistic,
        0,
      );
      damage.damage = newDamage;
      damage.armorPiercing = newAP;
      if (protection.integrity! <= 0) {
        protection.integrity = 0;
      }
      // Degrade barrier integrity

      return [protection, damage];
    }
    if (damage.armorPiercing >= protection.ballistic) {
      // -> Damage flies through barrier (full damage)
      return [protection, damage];
    }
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
  Damage damage = Damage(
    inputDamage.armorPiercing,
    inputDamage.damageType,
    inputDamage.damage,
    inputDamage.damageEffect,
    inputDamage.range,
    inputDamage.MoS,
    inputDamage.fireMode,
    inputDamage.shotsFired,
    incendiary: inputDamage.incendiary,
  );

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

  if (damage.armorPiercing < bar) {
    // AP minder dan BAR --> damage en AP verlagen met mate van superioriteit BAR.
    newDamage = max((damage.damage + damage.armorPiercing) - bar, 0);
    newAP = max(damage.armorPiercing + damage.armorPiercing - bar, 0);
    final isStandardDamage = damage.damageType == 'B';
    final isSubduingDamage = (damage.damageEffect ?? '').toUpperCase().contains(
      'D',
    );
    if (isStandardDamage && !isSubduingDamage && newDamage >= 5) {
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
    final isStandardDamage = damage.damageType == 'B';
    final isSubduingDamage = (damage.damageEffect ?? '').toUpperCase().contains(
      'D',
    );
    if (isStandardDamage && !isSubduingDamage && damage.damage >= 5) {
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
  Damage damage = Damage(
    inputDamage.armorPiercing,
    inputDamage.damageType,
    inputDamage.damage,
    inputDamage.damageEffect,
    inputDamage.range,
    inputDamage.MoS,
    inputDamage.fireMode,
    inputDamage.shotsFired,
    incendiary: inputDamage.incendiary,
  );

  if (protection.type != 'Battle Armor') {
    return [protection, damage];
  }
  if (protection.integrity == 0 || protection.integrity == null) {
    return [protection, damage];
  } // No Armor on location --> Apply personal damage

  // Subduing and Fatigue-only attacks do not harm tactical armor (p. 186).
  final isSubduing = (damage.damageEffect ?? '').toUpperCase().contains('D');
  // Special damage (gas, sonic, radium) has no BAR column, so the suit takes no
  // tactical damage; its effects on the wearer are up to the gamemaster.
  final hasBar = const {'M', 'B', 'E', 'X'}.contains(damage.damageType);
  if (isSubduing || !hasBar) {
    damage.damage = 0;
    return [protection, damage];
  }

  final bar = battleArmorBar(protection, damage);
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

List DamageOnPerson({required int damageOnLocation, required dropdownvalue}) {
  if (damageOnLocation == 0) {
    return [0, 'No Damage'];
  }
  if (dropdownvalue == null || dropdownvalue == 'Location') {
    return [0, 'No location selected'];
  }
  int newDamage = 0;
  String text = '';
  var v = dropdownvalue;

  (v == 'Head')
      ? {
          newDamage = damageOnLocation * 2,
          text = 'Roll 1D6\n1-4: 1D6 Fatigue damage\n5: Level 3 Poor hearing\n6: Level 3 Poor Vision',
        }
      : (v == 'Chest' || v == 'Abdomen')
      ? {
          newDamage = damageOnLocation,
          text = '1-3:No effect\n4: 1D6 Fatigue damage\n5: Knockdown check\n6: 1D6 standard damage & check for Internal beelding',
        }
      : (v == 'Left arm')
      ? {
          newDamage = (damageOnLocation * 0.5).ceil(),
          text = 'To hit modifier -1 with left, if shatted then check for bleeding',
        }
      : (v == 'Right arm')
      ? {
          newDamage = (damageOnLocation * 0.5).ceil(),
          text = 'To hit modifier -1 with right, if shatted then check for bleeding',
        }
      : (v == 'Left leg' || v == 'Right leg')
      ? {
          newDamage = (damageOnLocation * 0.75).ceil(),
          text = 'Knockdown check, reduce all movement by 2 meters/turn, if movement 0 check for bleeding',
        }
      : (v == 'Left foot' || v == 'Right foot')
      ? {
          newDamage = (damageOnLocation * 0.25).ceil(),
          text = 'Knockdown check, reduce all movement by 1 meters/turn, if movement 0 check for bleeding',
        }
      : (v == 'Right hand')
      ? {
          newDamage = (damageOnLocation * 0.25).ceil(),
          text = 'To hit modifier -2 with right, if shatted then check for bleeding',
        }
      : (v == 'Left hand')
      ? {
          newDamage = (damageOnLocation * 0.25).ceil(),
          text = 'To hit modifier -2 with left, if shatted then check for bleeding',
        }
      : print('no selection');

  /*
Effect
Dazed Character suff ers 1D6 additional Fatigue damage points
Deafened Character suff ers critical damage to ear equal to Level 3 Poor Hearing (see p. 122)*
Blinded Character suff ers critical damage to eye equal to Level 3 Poor Vision (see p. 122)*
Internal Damage Character suff ers 1D6 additional Standard damage points (check for bleeding)*
Knockdown Character must make a RFL Attribute Check to avoid falling, applying Injury modifiers
Shattered Limb Character cannot use the affected limb (check for bleeding)*

*Surgery Skill required to stabilize/repair this wound type; apply a –2 modifier to all Surgery Checks
*/

  return [newDamage, text];
}
