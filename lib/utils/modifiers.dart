
  import 'dart:math';

import '../models/person.dart';

int rightMod(Person person) {
    int rightHandMod = 0;
    int rightArmMod = 0;

    (person.condition.rightHandModifier != null )
        ? rightHandMod = person.condition.rightHandModifier
        : rightHandMod = 0;
    (person.condition.rightArmModifier != null)
        ? rightArmMod = person.condition.rightArmModifier
        : rightArmMod = 0;

    return (rightArmMod + rightHandMod) * -1;
  }


  int leftMod(Person person) {
    int leftHandMod = 0;
    int leftArmMod = 0;

    (person.condition.leftHandModifier != null)
        ? leftHandMod = person.condition.leftHandModifier
        : leftHandMod = 0;
    (person.condition.leftArmModifier != null)
        ? leftArmMod = person.condition.leftArmModifier
        : leftArmMod = 0;

    return (leftArmMod + leftHandMod) * -1;
  }
 

  int fatigueMod(Person person) {
    int fatigueModifier = 0;

    var wilIndex = person
        .attributes
        .indexWhere((element) => element.statName == "WIL");
    int fatigue;
    int wil = person.attributes[wilIndex].statValue;

    (person.condition.fatigue != null
        ? fatigue = person.condition.fatigue
        : fatigue = 0);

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

