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

Person mechwarrior2 = Person(
  id: uuid.v1().toString(),
  name: 'Riker',
  squad: 'Away Team',
  attributes: setAttributes(4, 5, 5, 6, 4, 4, 4, 3),
  skills: skillsMechwarrior,
  armor: [FlakVest, PlasteelBoots],
  battleArmor: BA1,
  weapons: [TKASSAULT, AutoPistol, Dart],
  movement: setMovement(
    str: 4,
    rfl: 6,
  ),
  traits: [
    setTrait('Dark Secret', -2, ""),
    setTrait('Equipped', 1 ,""),
    setTrait('In For Life', -3, ""),
    setTrait('Vehicle', 4 ,""),
    setTrait('Poor Vision', -1, ""),
    setTrait('Patient', 1, ""),
    setTrait('Enemy', 2, "That evil guy")
  ],
  condition: setCondition(bdy: 5),
  handedNess: HandedNess.ambidextrous,
  isNPC: true,
);

Armor FlakVest = findArmorFromData('Flak Vest');
Armor PlasteelBoots = findArmorFromData('Plasteel Boots');
Weapon TKASSAULT = findWeaponFromData('RIFLE (TK ASSAULT)');
Weapon AutoPistol = findWeaponFromData('AUTO-PISTOL (MAGNUM)');
Weapon Dart = addThrowingWeaponFromData(name: 'DART', str: 4, dex: 5);

List<Skill> skillsMechwarrior = [
  setSkill(name: 'Art', skillLevel: 0, subskill: 'Painting'),
  setSkill(name: 'Career', skillLevel: 3, subskill: 'Soldier'),
  setSkill(name: 'Computers', skillLevel: 1),
  setSkill(
    name: 'Gunnery / \'Mech (Laser)',
    skillLevel: 3,
  ),
  setSkill(
    name: 'Gunnery / \'Mech (Ballistic)',
    skillLevel: 3,
  ),
  setSkill(
    name: 'Gunnery / \'Mech (Missile)',
    skillLevel: 3,
  ),
  setSkill(name: 'Gunnery / BA', skillLevel: 4),
  setSkill(name: 'Interest', skillLevel: 1, subskill: 'Battlemechs'),
  setSkill(name: 'Language', skillLevel: 1, subskill: 'English'),
  setSkill(name: 'Language', skillLevel: 0, subskill: 'French'),
  setSkill(name: 'Leadership', skillLevel: 1),
  setSkill(
    name: 'Martial Arts',
    skillLevel: 3,
  ),
  setSkill(
    name: 'MedTech',
    skillLevel: 2,
  ),
  setSkill(name: 'Melee Weapons', skillLevel: 2),
  setSkill(name: 'Navigation', skillLevel: 2, subskill: 'Ground'),
  setSkill(name: 'Perception', skillLevel: 2),
  setSkill(name: 'Piloting', skillLevel: 3, subskill: 'Mech'),
  setSkill(name: 'Protocol', skillLevel: 3, subskill: 'FedSuns'),
  setSkill(name: 'Sensor Operations', skillLevel: 2),
  setSkill(name: 'Small Arms', skillLevel: 3),
  setSkill(name: 'Streetwise', skillLevel: 2, subskill: 'FedSuns'),
  setSkill(name: 'Tactics', skillLevel: 2, subskill: 'Land'),
  setSkill(name: 'Technician', skillLevel: 1, subskill: 'Weapons'),
  setSkill(
    name: 'Acrobatics',
    skillLevel: 3,
  ),
];

BattleArmor BA1 = BattleArmor(
  name: 'Clan Elemental',
  armor: createBattleArmorLocations(integrity: 10, melee: 9, bal: 8, energy: 8, explosive: 8),
);
