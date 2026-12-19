import '../models/condition.dart';
import '../models/movement.dart';
import '../models/traits.dart';
import '../models/weapon.dart';
import '../models/attributes.dart';
import '../models/skills.dart';
import '../models/armor.dart';
import '../utils/json_validation.dart';
import '../data/equipment.dart';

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
  String? activeBarrierId;
  String coverLevel;
  List<EquipmentItem> equipment;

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
    List<Trait>? traits,
    this.handedNess = HandedNess.right,
    this.meleeState,
    required this.isNPC,
    this.activeBarrierId,
    this.coverLevel = 'none',
    List<EquipmentItem>? equipment,
  })  : traits = traits != null ? [...traits] : [],
        equipment = equipment != null ? [...equipment] : [];

  int findSkillIndex(String skillName) {
    return skills.indexWhere((element) => element.skillName == skillName);
  }

  Map toJson() {
    List? armor = this.armor.map((i) => i.toJson()).toList();
    List? attributes = this.attributes.map((i) => i.toJson()).toList();
    List? skills = this.skills.map((i) => i.toJson()).toList();
    List? weapons = this.weapons.map((i) => i.toJson()).toList();
    List? traits = this.traits.map((i) => i.toJson()).toList();
    List? equipment = this.equipment.map((i) => i.toJson()).toList();

    Map? battleArmor = this.battleArmor?.toJson();

    Map? movement = this.movement.toJson();

    Map? condition = this.condition.toJson();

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
      'handedNess': handedNess?.name,
      'isNPC': isNPC,
      'activeBarrierId': activeBarrierId,
      'coverLevel': coverLevel,
      'equipment': equipment,
    };
  }

  factory Person.fromJson(dynamic input) {
    final json = requireJsonObject(input, 'character');

    final attributes = requireJsonList(json, 'attributes')
        .map((value) => Stat.fromJson(requireJsonObject(value, 'attribute')))
        .toList();
    final skills = requireJsonList(json, 'skills')
        .map((value) => Skill.fromJson(requireJsonObject(value, 'skill')))
        .toList();
    final armor = requireJsonList(json, 'armor')
        .map((value) => Armor.fromJson(requireJsonObject(value, 'armor')))
        .toList();
    final weapons = requireJsonList(json, 'weapons')
        .map((value) => Weapon.fromJson(requireJsonObject(value, 'weapon')))
        .toList();
    final traits = requireJsonList(json, 'traits')
        .map((value) => Trait.fromJson(requireJsonObject(value, 'trait')))
        .toList();
    final equipment = (json['equipment'] as List<dynamic>?)
            ?.map(
              (value) => EquipmentItem.fromJson(
                requireJsonObject(value, 'equipment'),
              ),
            )
            .toList() ??
        [];

    final isNPC = json['isNPC'];
    if (isNPC is! bool) {
      throw const FormatException('isNPC must be a boolean.');
    }

    final name = json['name'];
    if (name != null && name is! String) {
      throw const FormatException('name must be a string or null.');
    }

    final squad = json['squad'];
    if (squad != null && squad is! String) {
      throw const FormatException('squad must be a string or null.');
    }

    final handedNess = json['handedNess'] == null
        ? null
        : requireJsonEnum(
            json,
            'handedNess',
            HandedNess.values,
            (value) => value.name,
          );

    return Person(
      id: requireJsonString(json, 'id'),
      name: name as String?,
      squad: squad as String?,
      attributes: attributes,
      skills: skills,
      armor: armor,
      battleArmor: json['battleArmor'] == null
          ? null
          : BattleArmor.fromJson(
              requireJsonObject(json['battleArmor'], 'battleArmor'),
            ),
      weapons: weapons,
      movement: Movement.fromJson(
        requireJsonObject(json['movement'], 'movement'),
      ),
      condition: Condition.fromJson(
        requireJsonObject(json['condition'], 'condition'),
      ),
      traits: traits,
      handedNess: handedNess,
      isNPC: isNPC,
      activeBarrierId: json['activeBarrierId'] as String?,
      coverLevel: json['coverLevel'] is String
          ? json['coverLevel'] as String
          : 'none',
      equipment: equipment,
    );
  }
}