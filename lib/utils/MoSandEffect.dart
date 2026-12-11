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
      Inputdamage.shotsFired);

  int myDamage = Inputdamage.damage;
  int myShots = Inputdamage.shotsFired!;
  int myMoS = Inputdamage.MoS!;
/* 
continuous: zie pagina 180 (damage zonder MoS)
subduing: standaard damage maar als fatigue
splash: standaard damage (want hit rules zijn in effect) --> -1 AP, lowest BAR of all body locations adjeacent to the location struck
'', A, B, C, D, S,
BS, BSC, CS, AS, BCS
*/
  if (Inputdamage.damageEffect == null ||
      Inputdamage.damageEffect == ' ' ||
      Inputdamage.damageEffect == '') {
    myDamageValue.damage = Inputdamage.damage + (Inputdamage.MoS! ~/ 4);
    return myDamageValue;
  }

  if (Inputdamage.damageEffect == 'A') {
    myDamageValue.damage = max(Inputdamage.damage - distance, 0);
    myDamageValue.armorPiercing = max(Inputdamage.armorPiercing - distance, 0);
    return myDamageValue;
  }

  if (Inputdamage.damageEffect == 'B') {
    if (Inputdamage.shotsFired == null || Inputdamage.MoS == null) {
      return myDamageValue;
    }

    if (Inputdamage.fireMode == 'Select Mode' ||
        Inputdamage.fireMode == 'Single' || Inputdamage.fireMode == null || Inputdamage.fireMode == '') {
      myDamageValue.damage = Inputdamage.damage + (Inputdamage.MoS! ~/ 4);
      return myDamageValue;
    }

    if (Inputdamage.fireMode == 'Burst' ||
        Inputdamage.fireMode == 'Controlled') {
      if (myShots < myMoS) {
        int myNewDamage = (myDamage + myShots);
        myDamageValue.damage = myNewDamage;
        return myDamageValue;
      }
      if (Inputdamage.shotsFired! >= Inputdamage.MoS!) {
        myDamageValue.damage = (Inputdamage.damage + Inputdamage.MoS!);
        return myDamageValue;
      }
      return myDamageValue;
    }
  }
  if (Inputdamage.fireMode == 'Suppression') {
    myDamageValue.damage = Inputdamage.damage + (Inputdamage.MoS! ~/ 4);
    return myDamageValue;
  }

  if (Inputdamage.damageEffect == 'S') {
    myDamageValue.armorPiercing = max(Inputdamage.armorPiercing - 1, 0);
    return myDamageValue;
  }
  return myDamageValue;
}
