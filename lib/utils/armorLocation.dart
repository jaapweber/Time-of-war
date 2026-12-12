import '../models/armor.dart';
import '../models/person.dart';

List<Armor> BAheadIndex(Person person) {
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
  Armor BAlocation =
      person.battleArmor!.armor.firstWhere((element) => element.name == 'Head');
  List<Armor> BAProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  BAProtection.add(BAlocation);
  return BAProtection;
}

List<Armor> BAchestIndex(Person person) {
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
  Armor BAlocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Chest');
  List<Armor> BAProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  BAProtection.add(BAlocation);
  return BAProtection;
}

List<Armor> BAllegIndex(Person person) {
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
  Armor BAlocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Left leg');
  List<Armor> BAProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  BAProtection.add(BAlocation);
  return BAProtection;
}

List<Armor> BArlegIndex(Person person) {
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
  Armor BAlocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Right leg');
  List<Armor> BAProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  BAProtection.add(BAlocation);
  return BAProtection;
}

List<Armor> BArarmIndex(Person person) {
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
  Armor BAlocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Right arm');
  List<Armor> BAProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  BAProtection.add(BAlocation);
  return BAProtection;
}

List<Armor> BAlarmIndex(Person person) {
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
  Armor BAlocation = person.battleArmor!.armor
      .firstWhere((element) => element.name == 'Left arm');
  List<Armor> BAProtection =
      protection.where((element) => element.type == 'Barrier').toList();
  BAProtection.add(BAlocation);
  return BAProtection;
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
        return BAheadIndex(person);
      case 'Chest':
      case 'Abdomen':
        return BAchestIndex(person);
      case 'Left arm':
      case 'Left hand':
        return BAlarmIndex(person);
      case 'Right arm':
      case 'Right hand':
        return BArarmIndex(person);
      case 'Left leg':
      case 'Left foot':
        return BAllegIndex(person);
      case 'Right leg':
      case 'Right foot':
        return BArlegIndex(person);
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
