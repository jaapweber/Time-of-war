
  import 'dart:math';

import '../models/person.dart';

int rightMod(Person person) {
    final int rightHandMod = person.condition.rightHandModifier;
    final int rightArmMod = person.condition.rightArmModifier;

    return (rightArmMod + rightHandMod) * -1;
  }


  int leftMod(Person person) {
    final int leftHandMod = person.condition.leftHandModifier;
    final int leftArmMod = person.condition.leftArmModifier;

    return (leftArmMod + leftHandMod) * -1;
  }
 

  int fatigueMod(Person person) {
    int fatigueModifier = 0;

    var wilIndex = person
        .attributes
        .indexWhere((element) => element.statName == "WIL");
    int fatigue;
    int wil = person.attributes[wilIndex].statValue;

    (fatigue = person.condition.fatigue);

    (fatigue - wil > 0)
        ? fatigueModifier = (fatigue - wil) * -1
        : fatigueModifier = 0;
    return fatigueModifier;
  }

  int acrobaticsMod(Person person) {
    int evadeMod = 0;
    int index = person.skills
        .indexWhere((element) => element.skillName == 'Acrobatics');
    (index != -1)
        ? evadeMod = min(person.skills[index].skillLevel!, 4) * -1
        : evadeMod = 0;
    return evadeMod;
  }

