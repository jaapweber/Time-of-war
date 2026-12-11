// ignore_for_file: non_constant_identifier_names, file_names

import '../data/archetypes.dart';
import '../data/armor.dart';
import '../data/skills.dart';
import '../data/weapons.dart';
import '../models/armor.dart';
import '../models/person.dart';
import '../models/skills.dart';
import '../models/weapon.dart';
import 'package:uuid/uuid.dart';

var uuid = const Uuid();

Person tanker = Person(
    id: uuid.v1().toString(),
    name: 'Tanker',
    //squad: 'Team A',
    attributes: setAttributes(5, 4, 3, 3, 4, 5, 3, 4),
    skills: skillsTanker,
    armor: [TankersMock, FWLBoots, FWLGloves, FWLHelmet, FWLSuit],
    //battleArmor: BA1,
    weapons: [SMG, AutoPistol],
    movement: setMovement(
      str: 5,
      rfl: 3,
      running: 1,
      swim: 0,
    ),
    traits: [
      setTrait('Enemy', -1, ""),
      setTrait('Equipped', 1, ""),
      setTrait('Fit', 2, ""),
      setTrait('Poor Hearing', -2, ""),
      setTrait('Vehicle', 4, "")
    ],
    condition: setCondition(bdy: 4),
    handedNess: HandedNess.left,
    isNPC: true,);

Armor FlakVest = findArmorFromData('Flak Vest');
Armor TankersMock = findArmorFromData('TANKER\'S SMOCK');

Armor FWLHelmet = findArmorFromData('FWL HELMET');
Armor FWLBoots = findArmorFromData('FWL BOOTS');
Armor FWLGloves = findArmorFromData('FLW GLOVES');
Armor FWLSuit = findArmorFromData('FWL SUIT');

Armor PlasteelBoots = findArmorFromData('Plasteel Boots');
Weapon SMG = findWeaponFromData('SUBMACHINE GUN');
Weapon AutoPistol = findWeaponFromData('AUTO-PISTOL (MAGNUM)');

List<Skill> skillsTanker = [
  setSkill(name: 'Artillery', skillLevel: 2),
  setSkill(name: 'Career', skillLevel: 3, subskill: 'Soldier'),
  setSkill(name: 'Driving', skillLevel: 3, subskill: 'Ground'),
  setSkill(name: 'Gunnery', skillLevel: 3, subskill: 'Ground'),
  setSkill(name: 'Language', skillLevel: 1, subskill: 'English'),
  setSkill(name: 'Language', skillLevel: 1, subskill: 'Romanian'),
  setSkill(name: 'Leadership', skillLevel: 0),
  setSkill(
    name: 'Martial Arts',
    skillLevel: 2,
  ),
  setSkill(name: 'MedTech', skillLevel: 2, subskill: 'General'),
  setSkill(name: 'Melee Weapons', skillLevel: 2),
  setSkill(name: 'Navigation', skillLevel: 3, subskill: 'Ground'),
  setSkill(name: 'Negotiation', skillLevel: 1),
  setSkill(name: 'Perception', skillLevel: 2),
  setSkill(name: 'Protocol', skillLevel: 1, subskill: 'Free Worlds'),
  setSkill(name: 'Running', skillLevel: 1),
  setSkill(name: 'Sensor Operations', skillLevel: 1),
  setSkill(name: 'Small Arms', skillLevel: 2),
  setSkill(
      name: 'Streetwise', skillLevel: 2, subskill: 'Free Worlds'),
  setSkill(name: 'Survival', skillLevel: 1, subskill: 'Forest'),
  setSkill(name: 'Swimming', skillLevel: 0),
  setSkill(name: 'Tactics', skillLevel: 1, subskill: 'Land'),
  setSkill(
      name: 'Technician', skillLevel: 1, subskill: 'Mechanical'),
  setSkill(name: 'Tracking', skillLevel: 0, subskill: 'Wilds'),
];


BattleArmor BA1 = BattleArmor(
  armor: createBattleArmorLocations(integrity: 10, melee: 9, bal: 8, energy: 8, explosive: 8),

);
