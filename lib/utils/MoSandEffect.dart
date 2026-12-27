import 'dart:math';

import '../models/damage.dart';

Damage modifyDamageForMoSandEffect(Damage Inputdamage, int distance) {
  Damage myDamageValue = Damage(
    Inputdamage.armorPiercing,
    Inputdamage.damageType,
    Inputdamage.damage,
    Inputdamage.damageEffect,
    Inputdamage.range,
    Inputdamage.MoS,
    Inputdamage.fireMode,
    Inputdamage.shotsFired,
    incendiary: Inputdamage.incendiary,
  );

  final int myDamage = Inputdamage.damage;
  final int myShots = Inputdamage.shotsFired ?? 0;
  final int myMoS = Inputdamage.MoS ?? 0;
  final String effect = (Inputdamage.damageEffect ?? '').trim();
  final String fireMode = Inputdamage.fireMode ?? '';

  if (effect.contains('A')) {
    myDamageValue.damage = max(myDamage - distance, 0);
    myDamageValue.armorPiercing = max(Inputdamage.armorPiercing - distance, 0);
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
