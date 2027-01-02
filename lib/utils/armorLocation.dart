import '../models/armor.dart';
import '../models/person.dart';

List<Armor> baHeadIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.head, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  //   printArmorProtectionNames(protection);
  Armor baLocation =
      person.battleArmor!.armor.firstWhere((element) => element.name == 'Head');
  List<Armor> baProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  baProtection.add(baLocation);
  return baProtection;
}

List<Armor> baChestIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.chest, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  Armor baLocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Chest');
  List<Armor> baProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  baProtection.add(baLocation);
  return baProtection;
}

List<Armor> baLeftLegIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.legs, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  Armor baLocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Left leg');
  List<Armor> baProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  baProtection.add(baLocation);
  return baProtection;
}

List<Armor> baRightLegIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.legs, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  Armor baLocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Right leg');
  List<Armor> baProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  baProtection.add(baLocation);
  return baProtection;
}

List<Armor> baRightArmIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.arms, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  //   printArmorProtectionNames(protection);
  Armor baLocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Right arm');
  List<Armor> baProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  baProtection.add(baLocation);
  return baProtection;
}

List<Armor> baLeftArmIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.arms, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  //   printArmorProtectionNames(protection);
  Armor baLocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Left arm');
  List<Armor> baProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  baProtection.add(baLocation);
  return baProtection;
}


List<Armor> headIndex(Person person) {
  List<Armor> protection = [];

  protection = [];
  var i = 0;
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.head, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  //   printArmorProtectionNames(protection);
  return protection;
}

List<Armor> chestIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.chest, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  return protection;
}

List<Armor> legsIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.legs, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  return protection;
}

List<Armor> armsIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.arms, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  //   printArmorProtectionNames(protection);

  return protection;
}

List<Armor> handsIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.hands, i);

    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  //   printArmorProtectionNames(protection);

  return protection;
}

List<Armor> feetIndex(Person person) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < person.armor.length) {
    int protectionIndex = person.armor.indexWhere((e) => e.feet, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = person.armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = person.armor.length;
  }
  return protection;
}



List<Armor> protectionForLocation(
  Person person,
  String location, {
  bool battleArmor = false,
}) {
  if (battleArmor && person.battleArmor != null) {
    switch (location) {
      case 'Head':
        return baHeadIndex(person);
      case 'Chest':
      case 'Abdomen':
        return baChestIndex(person);
      case 'Left arm':
      case 'Left hand':
        return baLeftArmIndex(person);
      case 'Right arm':
      case 'Right hand':
        return baRightArmIndex(person);
      case 'Left leg':
      case 'Left foot':
        return baLeftLegIndex(person);
      case 'Right leg':
      case 'Right foot':
        return baRightLegIndex(person);
      default:
        return [];
    }
  }

  switch (location) {
    case 'Head':
      return headIndex(person);
    case 'Chest':
    case 'Abdomen':
      return chestIndex(person);
    case 'Left arm':
    case 'Right arm':
      return armsIndex(person);
    case 'Left leg':
    case 'Right leg':
      return legsIndex(person);
    case 'Left foot':
    case 'Right foot':
      return feetIndex(person);
    case 'Left hand':
    case 'Right hand':
      return handsIndex(person);
    default:
      return [];
  }
}

List<Armor> environmentArmorForLocation(List<Armor> armor, String? location) {
  switch (location) {
    case 'Head':
      return headArmor(armor);
    case 'Chest':
    case 'Abdomen':
      return chestArmor(armor);
    case 'Left arm':
    case 'Right arm':
      return armsArmor(armor);
    case 'Left leg':
    case 'Right leg':
      return legsArmor(armor);
    case 'Left foot':
    case 'Right foot':
      return feetArmor(armor);
    case 'Left hand':
    case 'Right hand':
      return handsArmor(armor);
    default:
      return [];
  }
}

List<Armor> headArmor(List<Armor> armor) {
  List<Armor> protection = [];

  protection = [];
  var i = 0;
  while (i < armor.length) {
    int protectionIndex = armor.indexWhere((e) => e.head, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = armor.length;
  }
  //   printArmorProtectionNames(protection);
  return protection;
}
List<Armor> chestArmor(List<Armor> armor) {
  List<Armor> protection = [];
  var i = 0;
  protection = [];
  while (i < armor.length) {
    int protectionIndex = armor.indexWhere((e) => e.chest, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = armor.length;
  }
  return protection;
}

List<Armor> legsArmor(List<Armor> armor) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < armor.length) {
    int protectionIndex = armor.indexWhere((e) => e.legs, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = armor.length;
  }
  return protection;
}

List<Armor> armsArmor(List<Armor> armor) {

  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < armor.length) {
    int protectionIndex = armor.indexWhere((e) => e.arms, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = armor.length;
  }
  //   printArmorProtectionNames(protection);

  return protection;
}

List<Armor> handsArmor(List<Armor> armor) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < armor.length) {
    int protectionIndex = armor.indexWhere((e) => e.hands, i);

    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = armor.length;
  }
  //   printArmorProtectionNames(protection);

  return protection;
}

List<Armor> feetArmor(List<Armor> armor) {
  List<Armor> protection = [];

  var i = 0;
  protection = [];
  while (i < armor.length) {
    int protectionIndex = armor.indexWhere((e) => e.feet, i);
    Armor newArmor;
    (protectionIndex != -1)
        ? {
            i = protectionIndex + 1,
            newArmor = armor[protectionIndex],
            newArmor.armorIndex = protectionIndex,
            protection.add(newArmor),
          }
        : i = armor.length;
  }
  return protection;
}
