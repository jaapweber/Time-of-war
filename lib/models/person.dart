import '../models/condition.dart';
import '../models/movement.dart';
import '../models/traits.dart';
import '../models/weapon.dart';
import '../models/attributes.dart';
import '../models/skills.dart';
import '../models/armor.dart';
import 'package:uuid/uuid.dart';

enum HandedNess {
  left,
  right,
  ambidextrous;

  String toJson() => name;
  static HandedNess fromJson(String json) => values.byName(json);
}

var uuid = const Uuid();

class Person {
  String id = uuid.v1().toString();
  String? name;
  String? squad;
  List<Stat> attributes;
  List<Skill> skills;
  List<Weapon> weapons;
  List<Armor> armor;
  BattleArmor? battleArmor;
  Movement movement;
  Condition condition;
  List<Trait> traits;
  HandedNess? handedNess;
  List<bool>? meleeState;
  bool isNPC;

  Person({
    required this.id,
    this.name,
    this.squad,
    required this.attributes,
    required this.skills,
    required this.armor,
    this.battleArmor,
    required this.weapons,
    required this.movement,
    required this.condition,
    this.traits = const [],
    this.handedNess = HandedNess.right,
    this.meleeState,
    required this.isNPC,
  });

  int findSkillIndex(String skillName) {
    return skills.indexWhere((element) => element.skillName == skillName);
  }

  Map toJson() {
    List<Map>? armor =
        this.armor != null ? this.armor.map((i) => i.toJson()).toList() : null;
    List<Map>? attributes = this.attributes != null
        ? this.attributes.map((i) => i.toJson()).toList()
        : null;
    List<Map>? skills = this.skills != null
        ? this.skills.map((i) => i.toJson()).toList()
        : null;
    List<Map>? weapons = this.weapons != null
        ? this.weapons.map((i) => i.toJson()).toList()
        : null;
    List<Map>? traits = this.traits != null
        ? this.traits.map((i) => i.toJson()).toList()
        : null;

    Map? battleArmor =
        this.battleArmor != null ? this.battleArmor?.toJson() : null;

    Map? movement = this.movement != null ? this.movement.toJson() : null;

    Map? condition = this.condition != null ? this.condition.toJson() : null;

    return {
      'id': id,
      'name': name,
      'squad': squad,
      'attributes': attributes,
      'skills': skills,
      'armor': armor,
      'battleArmor': battleArmor,
      'weapons': weapons,
      'movement': movement,
      'condition': condition,
      'traits': traits,
      'handedNess': handedNess,
      'isNPC': isNPC,
    };
  }

  factory Person.fromJson(dynamic json) {
    var tagObjsJson = json["attributes"] as List;
    List<Stat> attributes = tagObjsJson.map((e) => Stat.fromJson(e)).toList();

    var tagObjsJson2 = json['skills'] as List;
    List<Skill> skills = tagObjsJson2.map((e) => Skill.fromJson(e)).toList();

    var tagObjsJson3 = json['armor'] as List;
    List<Armor> armor = tagObjsJson3.map((e) => Armor.fromJson(e)).toList();

    var tagObjsJson4 = json['weapons'] as List;
    List<Weapon> weapons = tagObjsJson4.map((e) => Weapon.fromJson(e)).toList();

    var tagObjsJson5 = json['traits'] as List;
    List<Trait> traits = tagObjsJson5.map((e) => Trait.fromJson(e)).toList();

    BattleArmor? battlArmor;
    (json['battleArmor'] != null)
        ? battlArmor = BattleArmor.fromJson(json['battleArmor'])
        : battlArmor = null;

    return Person(
        id: json['id'],
        name: json['name'],
        squad: json['squad'],
        attributes: attributes,
        skills: skills,
        armor: armor,
        battleArmor: battlArmor,
        weapons: weapons,
        movement: Movement.fromJson(json['movement']),
        condition: Condition.fromJson(json['condition']),
        traits: traits,
        handedNess: HandedNess.fromJson(json['handedNess']),
        isNPC: json['isNPC']);
  }
}
