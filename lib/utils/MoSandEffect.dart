import 'dart:math';

import '../models/damage.dart';

Damage modifyDamageForMoSandEffect(Damage inputDamage, int distance) {
  Damage myDamageValue = Damage(
    inputDamage.armorPiercing,
    inputDamage.damageType,
    inputDamage.damage,
    inputDamage.damageEffect,
    inputDamage.range,
    inputDamage.mos,
    inputDamage.fireMode,
    inputDamage.shotsFired,
    incendiary: inputDamage.incendiary,
  );

  final int myDamage = inputDamage.damage;
  final int myShots = inputDamage.shotsFired ?? 0;
  final int myMoS = inputDamage.mos ?? 0;
  final String effect = (inputDamage.damageEffect ?? '').trim();
  final String fireMode = inputDamage.fireMode ?? '';

  if (effect.contains('A')) {
    myDamageValue.damage = max(myDamage - distance, 0);
    myDamageValue.armorPiercing = max(inputDamage.armorPiercing - distance, 0);
  } else if (effect.contains('B')) {
    if (fireMode == 'Burst' || fireMode == 'Controlled') {
      myDamageValue.damage = myDamage + min(myShots, myMoS);
    } else if (!effect.contains('C') ||
        fireMode == 'Select Mode' ||
        fireMode == 'Single' ||
        fireMode == 'Suppression' ||
        fireMode.isEmpty) {
      myDamageValue.damage = myDamage + (myMoS ~/ 4);
    }
  } else if (!effect.contains('C')) {
    // Standard, Subduing (D), and Splash (S) apply standard MoS damage bonus.
    myDamageValue.damage = myDamage + (myMoS ~/ 4);
  }

  if (effect.contains('S')) {
    myDamageValue.armorPiercing = max(myDamageValue.armorPiercing - 1, 0);
  }

  return myDamageValue;
}
