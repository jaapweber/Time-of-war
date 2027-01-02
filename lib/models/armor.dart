import 'dart:convert';

class Armor {
  late String id;
  late String coverLevel;
  late String? name;
  late String? material;
  late int melee;
  late int ballistic;
  late int energy;
  late int explosive;
  late num? mass;
  late String? notes;
  late bool head;
  late bool chest;
  late bool arms;
  late bool legs;
  late bool feet;
  late bool hands;
  late bool? larm;
  late bool? rarm;
  late bool? lleg;
  late bool? rleg;
  late String type; // Personal, Tactical, Battle Armor or Barrier
  late int? integrity;
  late int? maxIntegrity;
  late int? armorIndex;
  // Battle armor options (p. 187)
  late bool exoskeleton;
  late bool extendedLifeSupport;
  late bool fireResistant;

  Armor({
    String? id,
    this.coverLevel = 'moderate',
    this.name,
    this.material,
    required this.melee,
    required this.ballistic,
    required this.energy,
    required this.explosive,
    this.mass,
    this.notes,
    this.head = false,
    this.chest = false,
    this.arms = false,
    this.legs = false,
    this.feet = false,
    this.hands = false,
    this.larm = false,
    this.rarm = false,
    this.lleg = false,
    this.rleg = false,
    this.type = 'Personal',
    this.integrity,
    this.maxIntegrity,
    this.armorIndex,
    this.exoskeleton = false,
    this.extendedLifeSupport = false,
    this.fireResistant = false,
  }) : id = id ?? '';

  Map toJson() => {
    'id': id,
    'coverLevel': coverLevel,
    'name': name,
    'material': material,
    'melee': melee,
    'ballistic': ballistic,
    'energy': energy,
    'explosive': explosive,
    'mass': mass,
    'notes': notes,
    'head': head,
    'chest': chest,
    'arms': arms,
    'legs': legs,
    'feet': feet,
    'hands': hands,
    'larm': larm,
    'rarm': rarm,
    'lleg': lleg,
    'rleg': rleg,
    'type': type,
    'integrity': integrity,
    'maxIntegrity': maxIntegrity,
    'armorIndex': armorIndex,
    'exoskeleton': exoskeleton,
    'extendedLifeSupport': extendedLifeSupport,
    'fireResistant': fireResistant,
  };

  Armor.fromJson(Map<String, dynamic> json) {
    id = json['id'] is String ? json['id'] as String : '';
    coverLevel = json['coverLevel'] is String
        ? json['coverLevel'] as String
        : 'moderate';
    name = json['name'];
    material = json['material'];
    melee = json['melee'];
    ballistic = json['ballistic'];
    energy = json['energy'];
    explosive = json['explosive'];
    mass = json['mass'];
    notes = json['notes'];
    head = json['head'];
    chest = json['chest'];
    arms = json['arms'];
    legs = json['legs'];
    feet = json['feet'];
    hands = json['hands'];
    larm = json['larm'];
    rarm = json['rarm'];
    lleg = json['lleg'];
    rleg = json['rleg'];
    type = json['type'];
    integrity = json['integrity'];
    maxIntegrity = json['maxIntegrity'];
    armorIndex = json['armorIndex'];
    exoskeleton = json['exoskeleton'] == true;
    extendedLifeSupport = json['extendedLifeSupport'] == true;
    fireResistant = json['fireResistant'] == true;
  }

  /// Deep copy, so wear never reaches the catalogue.
  Armor copy() => Armor.fromJson(jsonDecode(jsonEncode(toJson())));
}

class BattleArmor {
  String? name;
  String? material;
  num? mass;
  String? notes;
  String type;
  String? size;
  List<Armor> armor;

  BattleArmor({
    this.name,
    this.material,
    this.mass,
    this.notes,
    this.size,
    this.type = 'Battle Armor',
    required this.armor, // Used to store barrier information + armor location data
  });

  factory BattleArmor.fromJson(Map<String, dynamic> json) {
    if (json['armor'] != null) {
      var tagObjsJson = json['armor'] as List;
      List<Armor> armor = tagObjsJson.map((e) => Armor.fromJson(e)).toList();

      return BattleArmor(
        name: json['name'],
        material: json['material'],
        mass: json['mass'],
        notes: json['notes'],
        type: json['type'],
        size: json['size'],
        armor: armor,
      );
    } else {
      return BattleArmor(
        name: json['name'],
        material: json['material'],
        mass: json['mass'],
        notes: json['notes'],
        type: json['type'],
        size: json['size'],
        armor: [],
      );
    }
  }
  /// Deep copy, so characters never share armor points with the catalog.
  BattleArmor copy() =>
      BattleArmor.fromJson(jsonDecode(jsonEncode(toJson())));

  Map toJson() {
    List<Map> armor;
    {
      armor = this.armor.map((i) => i.toJson()).toList();
    }

    return {
      'name': name,
      'material': material,
      'mass': mass,
      'notes': notes,
      'type': type,
      'size': size,
      'armor': armor,
    };
  }
}

List<Armor> createBattleArmorLocations({
  required int integrity,
  required melee,
  required bal,
  required energy,
  required explosive,
}) {
  Armor head = Armor(
    name: 'Head',
    melee: melee,
    ballistic: bal,
    energy: energy,
    explosive: explosive,
    type: 'Battle Armor',
    integrity: integrity,
    maxIntegrity: integrity,
    head: true,
  );

  Armor leftarm = Armor(
    name: 'Left arm',
    melee: melee,
    ballistic: bal,
    energy: energy,
    explosive: explosive,
    type: 'Battle Armor',
    integrity: integrity,
    maxIntegrity: integrity,
    larm: true,
  );

  Armor rightarm = Armor(
    name: 'Right arm',
    melee: melee,
    ballistic: bal,
    energy: energy,
    explosive: explosive,
    type: 'Battle Armor',
    integrity: integrity,
    maxIntegrity: integrity,
    rarm: true,
  );

  Armor leftleg = Armor(
    name: 'Left leg',
    melee: melee,
    ballistic: bal,
    energy: energy,
    explosive: explosive,
    type: 'Battle Armor',
    integrity: integrity,
    maxIntegrity: integrity,
    lleg: true,
  );

  Armor rightleg = Armor(
    name: 'Right leg',
    melee: melee,
    ballistic: bal,
    energy: energy,
    explosive: explosive,
    type: 'Battle Armor',
    integrity: integrity,
    maxIntegrity: integrity,
    rleg: true,
  );

  Armor chest = Armor(
    name: 'Chest',
    melee: melee,
    ballistic: bal,
    energy: energy,
    explosive: explosive,
    type: 'Battle Armor',
    integrity: integrity,
    maxIntegrity: integrity,
    chest: true,
  );

  return [head, chest, leftarm, leftleg, rightarm, rightleg];
  /*
  0 = head, 
  1 = chest, 
  2= leftarm, 
  3= leftleg, 
  4= rightarm, 
  5 = rightleg
*/
}
