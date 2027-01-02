// ignore_for_file: non_constant_identifier_names

import 'dart:core';

import '../models/armor.dart';

List<T> flatten<T>(Iterable<Iterable<T>> list) =>
    [for (var sublist in list) ...sublist];

Armor findArmorFromData(String name) {
  return listofarmor.firstWhere((armor) => armor.name == name);
}

// Battle armor is Large, like a horse or a car (p. 178); power armor (light)
// stays Medium.

List<BattleArmor> listOfBattleArmor = [
  
 BattleArmor(
  name: 'Afreet (Clan)',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 5, melee: 7, bal: 7, energy: 6, explosive: 6),
),

/*
Afreet (Clan) - Equipment Ratings: F/D/F
Cost: 557,300 C-Bills
Armor Values: 7/7/6/6
Coverage: Full
Attribute Modifiers: STR +4, DEX –1, REF –1 Melee AP: 2
Target Size Modifier: -1
Movement Modifier: Full, Jump Capable
*/

BattleArmor(
  name: 'Elemental (Clan)',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 9, melee: 9, bal: 8, energy: 7, explosive: 7),
),
/*
Clan Battle Armor - Equipment Ratings: F/D/F
Cost: 560,500 C-bills
Armor Value: 9/8/7/7
Coverage: Full
Attribute Modifiers: STR +4; DEX –1; REF –1
Melee AP: 2
Target Size Modifier: –1
Movement Modifier: –1/–2/–3, Jump Capable
*/

BattleArmor(
  name: 'Corona (Clan)',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 8, melee: 9, bal: 7, energy: 7, explosive: 7),
),
/*
Corona (Clan) - Equipment Ratings: F/D/F
Cost: 412,500 C-Bills
Armor Values: 9/7/7/7
Coverage: Full
Attribute Modifiers: STR +4; DEX –1; RFL –3 Melee AP: 2
Target Size Modifier: –2
Movement Modifier: Full
*/

BattleArmor(
  name: 'Golem',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 16, melee: 10, bal: 10, energy: 9, explosive: 9),
),
/*
Golem - Equipment Ratings: F/D/F
Cost: 790,300 C-bills
Armor Values: 10/10/9 (10)/9
Coverage: Full
Attribute Modifiers: STR +5; DEX –1; RFL –4 Melee AP: 3 (+2D6 damage)
Target Size Modifier: –2
Movement Modifier: half normal
*/

BattleArmor(
  name: 'Grenadier',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 9, melee: 9, bal: 8, energy: 7, explosive: 7),
),
/*
Grenadier (IS) - Equipment Ratings: E/E/E
Cost: 606,310 C-Bills
Armor Values: 9/8/7/7
Coverage: Full
Attribute Modifiers: STR +4; DEX –1; RFL –4
Melee AP: 3 (+2D6 damage)
Target Size Modifier: –2
Movement Modifier: half normal
*/

BattleArmor(
  name: 'Hauberk',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 11, melee: 9, bal: 8, energy: 8, explosive: 8),
),
/*
Hauberk (IS) - Equipment Ratings: E/F/F
Cost: 674,750 C-bills
Armor Value: 9/8/8/8
Coverage: Full
Attribute Modifiers: STR +4; DEX –2; REF –4 Melee AP: 3 (+2D6 damage)
Target Size Modifier: –3
Movement Modifier: half normal
*/

BattleArmor(
  name: 'Kobold',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 5, melee: 7, bal: 7, energy: 6, explosive: 6),
),
/*
Kobold (IS) - Equipment Ratings: E/E/F Cost:
w/ Sup. Las. & Lght. TAG (Sqd. Sup. Wpn.):
293,750 C-bills
w/ Auto. Gren. Lauch. & Sup. Pulse Las. (Sqd. Sup Wpn.): 278,200 C-bills
Armor Value: 7/7/6/6
Coverage: Full
Attribute Modifiers: STR +2; REF –1 Melee AP: 1
Target Size Modifier: 0
Movement Modifier: Full, Jump Capable
*/

BattleArmor(
  name: 'Nighthawk PAL',
  size: 'Medium',
  armor: createBattleArmorLocations(
      integrity: 2, melee: 4, bal: 5, energy: 6, explosive: 5),
),
/*
Nighthawk PAL (IS) - Equipment Ratings: E/E/F
Cost: 295,000 C-bills + Hand Weapons Armor Value: 4/5/6/5
Coverage: Full
Attribute Modifiers: None
Melee AP: 0
Target Size Modifier: 0
Movement Modifier: Full, Jump Capable
*/

BattleArmor(
  name: 'Phalanx',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 6, melee: 8, bal: 7, energy: 6, explosive: 6),
),
/*
Phalanx (IS) - Equipment Ratings: E/E/F
Cost:
FWL Var. (with “King David” Lt. Gauss): 439,910
C-bills
WoB Var. (with ’Mech Taser Rifle): 419,660 C-bills
Armor Value: 8/7/6/6
Coverage: Full
Attribute Modifiers: STR +3, DEX –2, RFL –3 Melee AP: 2 (left hand), 1 (right hand) 
Target Size Modifier: –3
Movement Modifier: –2/–4/–6
*/

BattleArmor(
  name: 'Rottweiler QUAD',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 6, melee: 8, bal: 7, energy: 6, explosive: 6),
),
/*
Rottweiler QUAD (IS) - Equipment Ratings: E/E/F Cost: 306,850 C-bills 
Armor Value: 8/7/6/6 
Coverage: Full
Attribute Modifiers: STR +2; DEX –4
Melee AP: 1
Target Size Modifier: 0
Movement Modifier: 60 m/turn (54 kph)
Notes: +2 TN on ranged attacks made against Rottweiler units due to quad configuration.
*/

BattleArmor(
  name: 'Tornado PAL',
  size: 'Medium',
  armor: createBattleArmorLocations(
      integrity: 2, melee: 4, bal: 5, energy: 6, explosive: 5),
),
/*
Tornado PAL (IS) - Equipment Ratings: E/E/F
Cost: 279,000 C-bills + Hand Weapons Armor Value: 4/5/6/5
Coverage: Full
Attribute Modifiers: None
Melee AP: 0
Target Size Modifier: 0
Movement Modifier: Full
*/

BattleArmor(
  name: 'Trinity',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 8, melee: 9, bal: 7, energy: 7, explosive: 7),
),
/*
Trinity (IS) - Equipment Ratings: E/E/F
Cost
Ying Long (w/ Mim. Armor and Plasma Rifle):
319,020 C-bills
Theseus/Asterion (with Std. Armor and Medium Recoilless Rifle): 255,200 C-bills
Armor Values: 9/7/7/7
Coverage: Full
Attribute Modifiers: STR +3, DEX –1 Melee AP: 2
Target Size Modifier: –1
Movement Modifier: +3/+6/+9
*/

BattleArmor(
  name: 'Void',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 5, melee: 7, bal: 7, energy: 6, explosive: 6),
),
/*
Void (IS) - Equipment Ratings: E/E/E
Cost: 517,000 C-bills
Armor Value: 7/7/6/6
Coverage: Full
Attribute Modifiers: STR +3; DEX –1; RFL –1
Melee AP: 2
Target Size Modifier: –2
Movement Modifier: –1/–2/–3, Jump Capable
*/

BattleArmor(
  name: 'Achileus',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 6, melee: 8, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Grey Death Scout',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 4, melee: 6, bal: 6, energy: 6, explosive: 5),
),

BattleArmor(
  name: 'Infiltrator Mk. I',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 6, melee: 8, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Kage',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 5, melee: 7, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Cavalier',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 9, melee: 9, bal: 8, energy: 7, explosive: 7),
),

BattleArmor(
  name: 'Fa Shih',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 7, melee: 8, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Grey Death Standard',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 9, melee: 9, bal: 8, energy: 7, explosive: 7),
),

BattleArmor(
  name: 'Infiltrator Mk. II',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 6, melee: 8, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Inner Sphere Standard',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 9, melee: 9, bal: 8, energy: 7, explosive: 7),
),

BattleArmor(
  name: 'Longinus',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 9, melee: 9, bal: 8, energy: 7, explosive: 7),
),

BattleArmor(
  name: 'Purifier Adaptive',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 6, melee: 8, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Raiden',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 9, melee: 9, bal: 8, energy: 7, explosive: 7),
),

BattleArmor(
  name: 'Sloth',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 5, melee: 7, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Fenrir',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 5, melee: 7, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Kanzuchi',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 15, melee: 10, bal: 9, energy: 9, explosive: 9),
),

BattleArmor(
  name: 'Sylph (Clan)',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 5, melee: 7, bal: 7, energy: 6, explosive: 6),
),

BattleArmor(
  name: 'Salamander (Clan)',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 7, melee: 8, bal: 7, energy: 7, explosive: 7),
),

BattleArmor(
  name: 'Undine (Clan)',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 8, melee: 9, bal: 7, energy: 7, explosive: 7),
),

BattleArmor(
  name: 'Gnome (Clan)',
  size: 'Large',
  armor: createBattleArmorLocations(
      integrity: 14, melee: 10, bal: 9, energy: 9, explosive: 8),
),
];

List<Armor> listofarmor = flatten([
  FreeWorld,
  flak,
  ablative,
  ablativeFlak,
  concealed,
  plate,
  neoChain,
  myomer,
  helmets,
  gloves,
  boots,
  shields,
  loadBearing,
  gripper,
  Exotic,
  Faction, Stealth, 
  hostileEnvironment
]);

List<Armor> flak = // 1/5/1/3
    [
  Armor(
      name: 'Flak Jacket',
      mass: 3.5,
      material: 'flak',
      melee: 1,
      ballistic: 5,
      energy: 1,
      explosive: 3,
      arms: true,
      head: false,
      chest: true,
      legs: false,
      feet: false),
  Armor(
      name: 'Flak Pants',
      mass: 5.5,
      material: 'flak',
      melee: 1,
      ballistic: 5,
      energy: 1,
      explosive: 3,
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Flak Shorts',
      mass: 3.5,
      material: 'flak',
      melee: 1,
      ballistic: 5,
      energy: 1,
      explosive: 3,
      notes: '+1 Attack\'s AP',
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Flak Suit',
      mass: 8.6,
      material: 'flak',
      melee: 1,
      ballistic: 5,
      energy: 1,
      explosive: 3,
      arms: true,
      head: false,
      chest: true,
      legs: true,
      feet: false),
  Armor(
      name: 'Flak Vest',
      mass: 2.8,
      material: 'flak',
      melee: 1,
      ballistic: 5,
      energy: 1,
      explosive: 3,
      arms: false,
      head: false,
      chest: true,
      legs: false,
      feet: false),
];

List<Armor> ablative = // 3/1/6/1
    [
  Armor(
      name: 'Ablative Jacket',
      mass: 2.6,
      material: 'ablative',
      melee: 3,
      ballistic: 1,
      energy: 6,
      explosive: 1,
      arms: true,
      head: false,
      chest: true,
      legs: false,
      feet: false),
  Armor(
      name: 'Ablative Pants',
      mass: 4,
      material: 'ablative',
      melee: 3,
      ballistic: 1,
      energy: 6,
      explosive: 1,
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Ablative Shorts',
      mass: 2.5,
      material: 'ablative',
      melee: 3,
      ballistic: 1,
      energy: 6,
      explosive: 1,
      notes: '+1 Attack\'s AP',
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Ablative Suit',
      mass: 6.3,
      material: 'ablative',
      melee: 3,
      ballistic: 1,
      energy: 6,
      explosive: 1,
      arms: true,
      head: false,
      chest: true,
      legs: true,
      feet: false),
  Armor(
      name: 'Ablative Vest',
      mass: 2.1,
      material: 'ablative',
      melee: 3,
      ballistic: 1,
      energy: 6,
      explosive: 1,
      arms: false,
      head: false,
      chest: true,
      legs: false,
      feet: false),
];
List<Armor> hostileEnvironment = [
  // Masks and Respirators
  Armor(
    name: 'Filter Mask',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 0.42,
    head: true,
    notes: 'Reload: 2 per 5 filters (change every 72 hrs); BAR 5 vs. inhaled toxins/poisons.',
  ),
  Armor(
    name: 'Respirator',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 2.5,
    head: true,
    notes: '4 hrs breathable air per tank (max 3 tanks; tank cost: 2); BAR 10 vs. inhaled toxins/poisons as filter.',
  ),
  Armor(
    name: 'Humidifier Mask',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 0.5,
    head: true,
    notes: '8 hrs comfortable breathing in arid climates (Thick-Skinned in desert); 10 min refill at water source.',
  ),
  // Hostile Weather Gear
  Armor(
    name: 'Heat Suit',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 1,
    explosive: 0,
    mass: 3.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: 'Desert survival gear; includes filter mask and protective goggles; requires power pack (1 PPD).',
  ),
  Armor(
    name: 'Parka',
    material: 'hostileEnvironment',
    melee: 1,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 2.0,
    head: true,
    chest: true,
    arms: true,
    notes: 'Cold weather gear; encumbering.',
  ),
  Armor(
    name: 'Snow Suit',
    material: 'hostileEnvironment',
    melee: 1,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 4.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: 'Cold weather gear; encumbering.',
  ),
  Armor(
    name: 'Wetsuit (Scuba Suit)',
    material: 'hostileEnvironment',
    melee: 1,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 5.5,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: '4 hrs life support (reload: 2); immune vs. inhaled toxins; max depth 150m; encumbering on land.',
  ),
  Armor(
    name: 'Underwater Operations Gear',
    material: 'hostileEnvironment',
    melee: 1,
    ballistic: 1,
    energy: 1,
    explosive: 1,
    mass: 30.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: '8 hrs life support (reload: 4); immune vs. inhaled toxins; max depth 360m; encumbering on land.',
  ),
  // Environment Suits
  Armor(
    name: 'Engineering Suit',
    material: 'hostileEnvironment',
    melee: 1,
    ballistic: 4,
    energy: 2,
    explosive: 3,
    mass: 14.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: 'Encumbering; civilian comm, intercom link, polarized goggles, 36-hr life support; -2 DEX rolls.',
  ),
  Armor(
    name: 'Environment Suit (Heavy)',
    material: 'hostileEnvironment',
    melee: 5,
    ballistic: 4,
    energy: 3,
    explosive: 3,
    mass: 18.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: 'Encumbering; BAR 5 vs. Flash; military comm, 6-hr life support.',
  ),
  Armor(
    name: 'Environment Suit (Light)',
    material: 'hostileEnvironment',
    melee: 4,
    ballistic: 1,
    energy: 3,
    explosive: 1,
    mass: 5.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: 'Encumbering; 6-hr life support.',
  ),
  Armor(
    name: 'Space Suit',
    material: 'hostileEnvironment',
    melee: 1,
    ballistic: 2,
    energy: 1,
    explosive: 1,
    mass: 12.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: 'Encumbering; military comm, thruster pack, polarized visor, 48-hr life support.',
  ),
  Armor(
    name: 'Patchwork Enviro-Suit',
    material: 'hostileEnvironment',
    melee: 3,
    ballistic: 2,
    energy: 3,
    explosive: 2,
    mass: 20.0,
    head: true,
    chest: true,
    arms: true,
    legs: true,
    feet: true,
    hands: true,
    notes: 'MH; encumbering; self-healing bio-polymer recovers 1 BAR/type per 10 turns (30-yr shelf life).',
  ),
  // Accessories
  Armor(
    name: 'Grip Shoes/Slips',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 1.0,
    feet: true,
    notes: '+1 to Zero-G Operations skill.',
  ),
  Armor(
    name: 'Engineer\'s Helmet',
    material: 'hostileEnvironment',
    melee: 3,
    ballistic: 3,
    energy: 0,
    explosive: 2,
    mass: 1.0,
    head: true,
    notes: '-2 Perception; BAR 5 vs. Flash; intercom link, IR scanner, rangefinder; HC Micro Pack (2 PPH).',
  ),
  Armor(
    name: 'Protective Goggles/Visor',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 0.1,
    head: true,
    notes: 'BAR 0 vs. Flash.',
  ),
  Armor(
    name: 'Polarized Goggles/Visor',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 0.1,
    head: true,
    notes: 'BAR 5 vs. Flash.',
  ),
  Armor(
    name: 'Sunglasses',
    material: 'hostileEnvironment',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    mass: 0.1,
    head: true,
    notes: 'BAR 1 vs. Flash.',
  ),
];
List<Armor> ablativeFlak = // 2/4/5/2
    [
  Armor(
      name: 'Ablative Flak Jacket',
      mass: 4.1,
      material: 'ablativeFlak',
      melee: 2,
      ballistic: 4,
      energy: 5,
      explosive: 2,
      arms: true,
      head: false,
      chest: true,
      legs: false,
      feet: false),
  Armor(
      name: 'Ablative Flak Pants',
      mass: 6.3,
      material: 'ablativeFlak',
      melee: 2,
      ballistic: 4,
      energy: 5,
      explosive: 2,
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Ablative Flak Shorts',
      mass: 4.2,
      material: 'ablativeFlak',
      melee: 2,
      ballistic: 4,
      energy: 5,
      explosive: 2,
      notes: '+1 Attack\'s AP',
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Ablative Flak Suit',
      mass: 9.8,
      material: 'ablativeFlak',
      melee: 2,
      ballistic: 4,
      energy: 5,
      explosive: 2,
      arms: true,
      head: false,
      chest: true,
      legs: true,
      feet: false),
  Armor(
      name: 'Ablative Flak Vest',
      mass: 3.2,
      material: 'ablativeFlak',
      melee: 2,
      ballistic: 4,
      energy: 5,
      explosive: 2,
      arms: false,
      head: false,
      chest: true,
      legs: false,
      feet: false),
];

/// Thinner versions to wear under clothes: a lower BAR, and 0.75 or 0.8 of the
/// mass (p. 289).
final List<Armor> concealed = [
  for (final (name, source, bar, mass) in [
    ('Concealed Flak', flak, (1, 4, 1, 2), 0.75),
    ('Concealed Ablative', ablative, (2, 1, 4, 1), 0.75),
    ('Concealed Ablative Flak', ablativeFlak, (2, 3, 3, 2), 0.8),
  ])
    for (final armor in source)
      if (!armor.name!.contains('Shorts'))
        armor.copy()
          ..name = '$name ${armor.name!.split(' ').last}'
          ..melee = bar.$1
          ..ballistic = bar.$2
          ..energy = bar.$3
          ..explosive = bar.$4
          ..mass = armor.mass! * mass
          ..notes =
              '-4 TO PERCEPTION AND -2 TO SENSOR OPERATIONS ROLLS TO SPOT '
              'UNDER CLOTHING',
];

List<Armor> plate = // 4/6/5/4
    [
  Armor(
      name: 'Plate Suit',
      mass: 22,
      notes: 'ENCUMBERING',
      material: 'plate',
      melee: 4,
      ballistic: 6,
      energy: 5,
      explosive: 4,
      arms: true,
      head: false,
      chest: true,
      legs: true,
      feet: false),
  Armor(
      name: 'Plate Vest',
      mass: 8.8,
      material: 'plate',
      melee: 4,
      ballistic: 6,
      energy: 5,
      explosive: 4,
      arms: false,
      head: false,
      chest: true,
      legs: false,
      feet: false),
];

List<Armor> neoChain = // 3/3/2/2
    [
  Armor(
      name: 'Neochain Jacket unhooded',
      mass: 1.9,
      material: 'neoChain',
      melee: 3,
      ballistic: 3,
      energy: 2,
      explosive: 2,
      arms: true,
      head: false,
      chest: true,
      legs: false,
      feet: false),
  Armor(
      name: 'Neochain Jacket hooded',
      mass: 2.1,
      material: 'neoChain',
      melee: 3,
      ballistic: 3,
      energy: 2,
      explosive: 2,
      arms: true,
      head: true,
      chest: true,
      legs: false,
      feet: false),
  Armor(
      name: 'Neochain Pants',
      mass: 2.8,
      material: 'neoChain',
      melee: 3,
      ballistic: 3,
      energy: 2,
      explosive: 2,
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Neochain Shorts',
      mass: 1.8,
      material: 'neoChain',
      melee: 3,
      ballistic: 3,
      energy: 2,
      explosive: 2,
      notes: '+1 Attack\'s AP',
      arms: false,
      head: false,
      chest: false,
      legs: true,
      feet: false),
  Armor(
      name: 'Neochain Suit',
      mass: 4.7,
      material: 'neoChain',
      melee: 3,
      ballistic: 3,
      energy: 2,
      explosive: 2,
      arms: true,
      head: false,
      chest: true,
      legs: true,
      feet: false),
  Armor(
      name: 'Neochain Vest',
      mass: 1.7,
      material: 'neoChain',
      melee: 3,
      ballistic: 3,
      energy: 2,
      explosive: 2,
      arms: false,
      head: false,
      chest: true,
      legs: false,
      feet: false),
];

List<Armor> myomer = //3/5/4/5
    [
  Armor(
      name: 'Myomer Suit',
      mass: 18,
      notes: 'ENCUMBERING',
      material: 'myomer',
      melee: 3,
      ballistic: 5,
      energy: 4,
      explosive: 5,
      arms: true,
      head: false,
      chest: true,
      legs: true,
      feet: false),
  Armor(
      name: 'Myomer Vest',
      mass: 7.5,
      material: 'myomer',
      melee: 3,
      ballistic: 5,
      energy: 4,
      explosive: 5,
      arms: false,
      head: false,
      chest: true,
      legs: false,
      feet: false),
];

List<Armor> helmets = [
  Armor(
      name: 'Flak Helmet',
      material: 'flak',
//C/A-A-A/B
      melee: 1,
      ballistic: 5,
      energy: 1,
      explosive: 3,
//25/10
      mass: 1.0,
      arms: false,
      head: true,
      chest: false,
      legs: false,
      feet: false,
      notes: '+0 TO PERCEPTION; BAR 2 VS. FLASH'),
  Armor(
      name: 'Ablative Helmet',
      material: 'ablative',
//D/A-B-A/C
      melee: 3,
      ballistic: 1,
      energy: 6,
      explosive: 1,
//200/20
      mass: 0.8,
      arms: false,
      head: true,
      chest: false,
      legs: false,
      feet: false,
      notes: '+0 TO PERCEPTION; BAR 3 VS. FLASH'),
  Armor(
      name: 'Ablative Flak Helmet',
      material: 'ablativeFlak',
//D/B-C-B/C
//150/15
      melee: 2,
      ballistic: 4,
      energy: 5,
      explosive: 2,
      mass: 0.8,
      arms: false,
      head: true,
      chest: false,
      legs: false,
      feet: false,
      notes: '+0 TO PERCEPTION; BAR 3 VS. FLASH'),
 

  Armor(
      name: 'Standard Combat Helmet',
//C/A-A-A/B
      melee: 3,
      ballistic: 4,
      energy: 3,
      explosive: 1,
//100/15
      mass: 3.0,
      arms: false,
      head: true,
      chest: false,
      legs: false,
      feet: false,
      notes: '–2 TO PERCEPTION; BAR 3 VS. FLASH'),
  Armor(
      name: 'Advanced Combat Helmet',
//D/D-C-B/C
      melee: 5,
      ballistic: 6,
      energy: 5,
      explosive: 2,
//200/25
      mass: 2.0,
      arms: false,
      head: true,
      chest: false,
      legs: false,
      feet: false,
      notes: '–1 TO PERCEPTION; BAR 7 VS. FLASH; INCLUDES MILITARY COMM.'),
];

List<Armor> gloves = [
  Armor(
      name: 'Heavy Combat Gloves',
//E/D-F-E/C
//125/15
      melee: 3,
      ballistic: 4,
      energy: 4,
      explosive: 3,
      mass: 1.0,
      hands: true,
      notes: '-1 TO DEX-RELATED ROLLS'),
  Armor(
      name: 'Draconis Combine Kit Gloves',
      melee: 1,
      ballistic: 1,
      energy: 1,
      explosive: 1,
      mass: 0.5,
      hands: true),
];

List<Armor> boots = [
  Armor(
    name: 'Combat Boots',
//B/A-A-A/A
//48/10
    melee: 2, ballistic: 3, energy: 3, explosive: 1,
    mass: 2.0,
    feet: true,
  ),
  Armor(
    name: 'Plasteel Boots',
//D/D-F-C/A
//175/50
    melee: 4, ballistic: 6, energy: 4, explosive: 4,
    mass: 3.0,
    feet: true,
  ),
];

List<Armor> shields = [
  Armor(
      name: 'Riot Shield',
//C/B-B-B/B
//100

      melee: 2,
      ballistic: 2,
      energy: 2,
      explosive: 2,
      mass: 2.0,
      arms: true,
      head: true,
      chest: true,
      legs: true,
      feet: true,
      hands: true,
      type: 'Barrier',
      integrity: 5,
      notes: 'PROVIDES FULL COVER WHEN CROUCHED; BARRIER INTEGRITY: 5'),
  Armor(
      name: 'Bullet Shield',
//D/B-B-B/B
//300
      melee: 4,
      ballistic: 4,
      energy: 4,
      explosive: 4,
      mass: 4.0,
      arms: true,
      head: true,
      chest: true,
      legs: true,
      feet: true,
      hands: true,
      type: 'Barrier',
      integrity: 8,
      notes: 'PROVIDES FULL COVER WHEN CROUCHED; BARRIER INTEGRITY: 8'),
  Armor(
      name: 'Heavy Shield',
//D/C-C-C/C
//500
      melee: 6,
      ballistic: 6,
      energy: 6,
      explosive: 6,
      mass: 6.0,
      arms: true,
      head: true,
      chest: true,
      legs: true,
      feet: true,
      hands: true,
      integrity: 12,
      type: 'Barrier',
      notes:
          'PROVIDES FULL COVER WHEN CROUCHED; ENCUMBERING; BARRIER INTEGRITY: 12')
];

List<Armor> loadBearing = [
  Armor(
      name: 'Loadbearing Vest',
//B/A-A-A/A
//20
      melee: 1,
      ballistic: 3,
      energy: 1,
      explosive: 1,
      mass: 0.4,
      chest: true,
      notes: '+1 STR (CARRY/ENCUMBRANCE ONLY)'),
  Armor(
      name: 'Loadbearing Pack',
//B/A-A-A/A
      melee: 0,
      ballistic: 0,
      energy: 0,
      explosive: 0,
      chest: true,
      mass: 0.1,
      notes:
          '+1 STR (CARRY/ENCUMBRANCE ONLY); SIMPLE ACTION TO DETACH; COMPLEX ACTION TO ATTACH'),
  Armor(
      name: 'Packframe',
//C/A-A-A/A
      melee: 0,
      ballistic: 0,
      energy: 0,
      explosive: 0,
      chest: true,
      mass: 1.0,
      notes:
          '+2 STR (CARRY/ENCUMBRANCE ONLY); COMPLEX ACTION TO ATTACH/DETACH'),
];

List<Armor> gripper = [
  Armor(
      name: 'Gripper Boots',
//E/E-E-E/B
//600
      melee: 2,
      ballistic: 2,
      energy: 1,
      explosive: 2,
      mass: 5.0,
      feet: true,
      notes:
          '+2 TO CLIMBING (+4 WITH GRIPPER GLOVES); REQUIRES STANDARD POWER PACK (1 PPM)'),
  Armor(
      name: 'Gripper Gloves',
//E/E-E-E/C
      melee: 2,
      ballistic: 2,
      energy: 1,
      explosive: 2,
      mass: 1.0,
      hands: true,
      notes:
          '+3 TO CLIMBING (+4 WITH GRIPPER BOOTS); -2 TO ALL OTHER DEX-RELATED ROLLS; +3 TO STR ROLLS WHERE GRIP IS A FACTOR ONLY; REQUIRES STANDARD POWER PACK (1 PPM)'),
  Armor(
      name: 'Microhook Boots',
//D/D-F-D/B
      melee: 0,
      ballistic: 0,
      energy: 0,
      explosive: 0,
      mass: 2.0,
      feet: true,
      notes:
          '+1 TO CLIMBING (+3 WITH MICROHOOK GLOVES); INEFFECTIVE ON SMOOTH SURFACES'),
  Armor(
      name: 'Microhook Gloves',
//D/D-F-C/B
      melee: 0,
      ballistic: 0,
      energy: 0,
      explosive: 0,
      mass: 0.4,
      hands: true,
      notes:
          '+2 TO CLIMBING (+3 WITH MICROHOOK GLOVES); INEFFECTIVE ON SMOOTH SURFACES'),
  Armor(
      name: 'Grapple Rod',
//D/C-D-A/B
      melee: 0,
      ballistic: 0,
      energy: 0,
      explosive: 0,
      mass: 3.0,
      feet: false,
      notes:
          'MAX RANGE: 20M; FIRE AS SUPPORT WEAPON (NO RANGE MODIFIER WHEN IN RANGE); ON SUCCESS, USER GAINS +3 CLIMBING ROLL TO ASCEND 20M IN ONE TURN; ONE-SHOT ONLY (50 C-BILLS TO RESET)'),
];

List<Armor> FreeWorld = [
  Armor(
    melee: 4,
    ballistic: 4,
    energy: 4,
    explosive: 3,
    name: 'FWL HELMET',
    // C/B-B-B/D
    // 250,
    // FW
    mass: 1,
    head: true,
    notes:
        'INCLUDES MILITARY COMM., IR SCANNER; REQUIRES HC MICRO POWER PACK (1 PPH); -1 TO PERCEPTION CHECKS; AV 7 VS. FLASH',
  ),
  Armor(
      name: 'FWL SUIT',
//B/B-B-B/D
      melee: 5,
      ballistic: 6,
      energy: 4,
      explosive: 3,
//1,500/30
//FW
      mass: 15,
      chest: true,
      arms: true,
      legs: true,
      notes: 'ENCUMBERING; 3/4/2/1 FOR ARMS AND LEGS'),
  Armor(
    melee: 2, ballistic: 3, energy: 3, explosive: 1, name: 'FWL BOOTS',
//B/A-A-A/A
//48/10
//—
    mass: 3,
    feet: true,
  ),
  Armor(
      ballistic: 1,
      melee: 1,
      energy: 1,
      explosive: 1,
      name: 'FWL GLOVES',
      mass: 0.5,
      hands: true),
  Armor(
      melee: 3,
      ballistic: 5,
      energy: 5,
      explosive: 3,
      name: 'TANKER\'S SMOCK',
      chest: true,
      notes:
          'Replaces Torso armor in standard infantry attirce, incorporates cooling systems'),
];


List<Armor> Faction = [
  Armor(
    melee: 3,
    ballistic: 4,
    energy: 5,
    explosive: 3,
    name: 'Capellan HELMET',
    //C/B-B-B/D
    // 200,
    // FW
    mass: 2,
    head: true,
    notes:
        'INCLUDES MILITARY COMM.; -1 TO PERCEPTION CHECK ROLLS; AV 7 VS. FLASH',
  ),
  Armor(
    melee: 3,
    ballistic: 4,
    energy: 3,
    explosive: 2,
    name: 'Capellan SUIT',
// B/B-B-B/C
//3/4/3/2
//200/10
//CC
mass: 4.5, // KG
 chest: true,
      arms: true,
      legs: true,
      notes: '2/2/3/2 BAR FOR ARMS AND LEGS',),
Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Capellan BOOTS',
//B/A-A-A/A
//2/3/3/1
//48/10
//—
mass: 2, // KG
feet: true, 
//—
),
//CLANS (GENERIC)
Armor(
    melee: 5,
    ballistic: 6,
    energy: 5,
    explosive: 3,
    name: 'Clan HELMET',
//E/E-E-E/F
//5/6/5/3
//1,400
//CLAN
mass: 1, // KG
head: true, //HEAD
notes: 'INCLUDES MILITARY COMM., IR SCANNER, NIGHT VISION AND RANGEFINDER; REQUIRES HC MICRO- POWER PACK (3 PPH); +1 TO PERCEPTION ROLLS; AV 8 VS. FLASH',),
Armor(
    melee: 3,
    ballistic: 6,
    energy: 5,
    explosive: 3,
    name: 'Clan SUIT',
//E/E-E-E/F
//3/6/5/3
//4,000/150
//CLAN
mass: 6, // KG
 chest: true,
      arms: true,
      legs: true,
), Armor(
    melee: 3,
    ballistic: 5,
    energy: 5,
    explosive: 3,
    name: 'Clan BOOTS',
//C/E-E-E/F
//3/5/5/3
//100/20
//CLAN
mass: 2, // KG
feet: true, ),
Armor(
    melee: 1,
    ballistic: 1,
    energy: 3,
    explosive: 2,
    name: 'Clan GLOVES',
//C/E-E-E/F
//1/1/3/2
//60
//CLAN
mass: 0.5, // KG
hands: true, 
//—
),
//COMSTAR/WORD OF BLAKE
Armor(
    melee: 4,
    ballistic: 5,
    energy: 5,
    explosive: 3,
    name: 'Comstar HELMET',
//F/D-D-D/F
//4/5/5/3
//1,200
//CS
mass: 2, // KG
head: true,
notes: 'INCLUDES MILITARY COMM., IR SCANNER, NIGHT VISION, RANGEFINDER, AND ULTRASONIC DETECTOR (5M RANGE); REQUIRES HC MICRO POWER PACK (3 PPH); +1 TO PERCEPTION ROLLS; AV 8 VS. FLASH',),
Armor(
    melee: 4,
    ballistic: 6,
    energy: 5,
    explosive: 4,
    name: 'Comstar SUIT',
//D/E-E-E/E
//4/6/5/4
//3,000/120
//CS
mass: 8, // KG
 chest: true,
      arms: true,
      legs: true,
      notes: '—',),
Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Comstar BOOTS',
//B/A-A-A/A
//2/3/3/1
//48/10
//—
mass: 2, // KG
feet: true, //FEET
//—
),
Armor(
    melee: 1,
    ballistic: 1,
    energy: 1,
    explosive: 1,
    name: 'Comstar GLOVES',
//B/A-A-A/A
//1/1/1/1
//30
//—
mass: 0.5, // KG
hands: true, ),
//—
//DRACONIS COMBINE / FREE RASALHAGUE REPUBLIC
Armor(
    melee: 3,
    ballistic: 4,
    energy: 4,
    explosive: 2,
    name: 'DC HELMET',
//C/B-B-B/D
//3/4/4/2
//200
//DC/FR
mass: 1, // KG
head: true,//HEAD
notes: 'INCLUDES MILITARY COMM.; AV 7 VS. FLASH',),
Armor(
    melee: 2,
    ballistic: 2,
    energy: 3,
    explosive: 1,
    name: 'DC SUIT',
mass: 5, // KG
 chest: true,
      arms: true,
      legs: true,
      notes: '—',),
Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'DC BOOTS',
//B/A-A-A/A
//2/3/3/1
//48/10
//—
mass: 2, // KG
feet: true,),
//—
Armor(
    melee: 1,
    ballistic: 1,
    energy: 1,
    explosive: 1,
    name: 'DC GLOVES',
///B/A-A-A/A
//1/1/1/1
//30
//—
mass: 0.5, // KG
hands: true,
//—
),
//FEDERATED SUNS
Armor(
    melee: 4,
    ballistic: 5,
    energy: 5,
    explosive: 4,
    name: 'Fed Suns HELMET',
//C/B-B-B/D
//4/5/5/4
//500
//FS
mass: 1.5, // KG
head: true,
notes: 'INCLUDES MILITARY COMM., IR SCANNER AND RANGEFINDER; REQUIRES HC MICRO POWER PACK (2 PPH); –1 TO PERCEPTION ROLLS; AV 7 VS. FLASH',),
Armor(
    melee: 3,
    ballistic: 5,
    energy: 4,
    explosive: 3,
    name: 'Fed Suns JACKET',
mass: 5, // KG
 chest: true,
      arms: true,
      notes: '1/2/2/1 FOR ARMS',),
Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Fed Suns BOOTS',
//B/A-A-A/A
//2/3/3/1
//48/10
//—
mass: 2, // KG
feet: true,
),
//—
Armor(
    melee: 2,
    ballistic: 2,
    energy: 2,
    explosive: 2,
    name: 'Fed Suns GLOVES',
//A/B-B-B/B
//2/2/2/2
//40
//FS
mass: 1, // KG
hands: true,
//—
),

Armor(
    melee: 2,
    ballistic: 4,
    energy: 3,
    explosive: 3,
    name: 'Fed Suns Elite Arm Guards',
mass: 2, // KG
      arms: true,
      ),

Armor(
    melee: 2,
    ballistic: 4,
    energy: 4,
    explosive: 3,
    name: 'Fed Suns Elite Leg guards ',
mass: 3.5, // KG
 legs: true,
     ),

Armor(
    melee: 4,
    ballistic: 6,
    energy: 5,
    explosive: 4,
    name: 'Fed Suns Elite HELMET',
mass: 2, // KG
head: true,
notes: 'INCLUDES MILITARY COMM., IR SCANNER, NIGHT VISION, AND RANGEFINDER; REQUIRES HC MICRO POWER PACK (2 PPH); -1 TO PERCEPTION ROLLS; AV 7 VS. FLASH'),

Armor(
    melee: 4,
    ballistic: 6,
    energy: 5,
    explosive: 4,
    name: 'Fed Suns Elite Vest',
mass: 7.5, // KG
 chest: true,
      notes: '—',),

Armor(
    melee: 2,
    ballistic: 4,
    energy: 4,
    explosive: 3,
    name: 'Fed Suns Elite BOOTS',
mass: 2.5, // KG
feet: true,
),

Armor(
    melee: 2,
    ballistic: 2,
    energy: 3,
    explosive: 3,
    name: 'Fed Suns Elite GLOVES',
mass: 0.5, // KG
hands: true,
notes: 'DEX -1'
),

// LYRAN ALLIANCE
Armor(
    melee: 4,
    ballistic: 6,
    energy: 6,
    explosive: 4,
    name: 'Lyran HELMET',
mass: 1.2, // KG
 head: true,
      notes: 'INCLUDES MILITARY COMM., IR SCANNER AND NIGHT VISION; REQUIRES HC MICRO POWER PACK (1 PPH); –1 TO PERCEPTION ROLLS; AV 7 VS. FLASH',),

Armor(
    melee: 3,
    ballistic: 5,
    energy: 4,
    explosive: 3,
    name: 'Lyran JACKET',
mass: 3.5, // KG
 chest: true,
      arms: true,
      notes: '2/4/3/2 FOR ARMS',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Lyran BOOTS',
mass: 2, // KG
 feet: true,
      notes: '—',),

Armor(
    melee: 1,
    ballistic: 1,
    energy: 1,
    explosive: 1,
    name: 'Lyran GLOVES',
mass: 0.5, // KG
 hands: true,
      notes: '—',),

// MAGISTRACY OF CANOPUS

Armor(
    melee: 5,
    ballistic: 6,
    energy: 5,
    explosive: 2,
    name: 'Canopus HELMET',
mass: 1, // KG
 head: true,
      notes: 'INCLUDES MILITARY COMM. AND RANGEFINDER; REQUIRES HC MICRO POWER PACK (1 PPH); –2 TO PERCEPTION ROLLS; AV 7 VS. FLASH',),
Armor(
    melee: 1,
    ballistic: 5,
    energy: 2,
    explosive: 3,
    name: 'Canopus VEST',
mass: 3, // KG
 chest: true,
      notes: '—',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Canopus BOOTS',
mass: 2, // KG
 feet: true,
      notes: '—',),

Armor(
    melee: 1,
    ballistic: 1,
    energy: 1,
    explosive: 1,
    name: 'Canopus GLOVES',
mass: 0.5, // KG
 hands: true,
      notes: '—',),

// MARIAN HEGEMONY

Armor(
    melee: 5,
    ballistic: 6,
    energy: 5,
    explosive: 2,
    name: 'Marian HELMET',
mass: 1, // KG
 head: true,
      notes: 'INCLUDES MILITARY COMM., NIGHT VISION AND RANGEFINDERS; REQUIRES HC MICRO POWER PACK (1 PPH); –1 TO PERCEPTION ROLLS; AV 6 VS. FLASH',),

Armor(
    melee: 3,
    ballistic: 6,
    energy: 4,
    explosive: 3,
    name: 'Marian JACKET',
mass: 10, // KG
 chest: true,
      arms: true,
      notes: '-',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Marian BOOTS',
mass: 2, // KG
 feet: true,
      notes: '—',),

Armor(
    melee: 1,
    ballistic: 1,
    energy: 1,
    explosive: 1,
    name: 'Marian GLOVES',
mass: 0.5, // KG
 hands: true,
      notes: '—',),

// TAURIAN CONCORDAT/CALDERON PROTECTORATE
Armor(
    melee: 3,
    ballistic: 5,
    energy: 5,
    explosive: 3,
    name: 'Taurian HELMET',
mass: 1, // KG
 head: true,
      notes: '–1 TO PERCEPTION ROLLS; AV 7 VS. FLASH',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 2,
    name: 'Taurian JACKET',
mass: 3, // KG
 chest: true,
      arms: true,
      notes: '—',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Taurian BOOTS',
mass: 1.2, // KG
 feet: true,
      notes: '—',),

Armor(
    melee: 2,
    ballistic: 2,
    energy: 2,
    explosive: 2,
    name: 'Taurian GLOVES',
mass: 0.5, // KG
 hands: true,
      notes: 'INCLUDES MILITARY COMM.',),

// PERIPHERY/GENERIC
Armor(
    melee: 4,
    ballistic: 5,
    energy: 4,
    explosive: 2,
    name: 'Periphery HELMET',
mass: 1.8, // KG
 head: true,
      notes: '–1 TO PERCEPTION ROLLS; AV 5 VS. FLASH',),

Armor(
    melee: 1,
    ballistic: 5,
    energy: 1,
    explosive: 3,
    name: 'Periphery JACKET',
mass: 3.5, // KG
 chest: true,
      arms: true,
      notes: '-',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'Periphery BOOTS',
mass: 2, // KG
 feet: true,
      notes: '—',),

// MECHWARRIOR KITS
// MECHWARRIOR KIT (INNER SPHERE – REGULAR)
Armor(
    melee: 1,
    ballistic: 2,
    energy: 0,
    explosive: 1,
    name: 'IS COOLING VEST',
mass: 4, // KG
 chest: true,
      notes: '*',),

Armor(
    melee: 4,
    ballistic: 4,
    energy: 3,
    explosive: 2,
    name: 'NEUROHELMET, STANDARD',
mass: 6, // KG
 head: true,
      notes: '–2 TO PERCEPTION; ENCUMBERING**',),


Armor(
    melee: 4,
    ballistic: 6,
    energy: 4,
    explosive: 4,
    name: 'PLASTEEL BOOTS',
mass: 3, // KG
 feet: true,
      notes: '—',),

// MECHWARRIOR KIT (INNER SPHERE – ELITE OR COMSTAR/WORD OF BLAKE)
Armor(
    melee: 2,
    ballistic: 5,
    energy: 1,
    explosive: 3,
    name: 'MECHWARRIOR COMBAT SUIT',
mass: 10, // KG
 chest: true,
      arms: true,
      legs: true,
      notes: '1/4/0/2 BAR FOR ARMS, LEGS*',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 2,
    explosive: 1,
    name: 'NEUROHELMET, COMBAT',
mass: 5, // KG
 head: true,
      notes: '–1 TO PERCEPTION; ENCUMBERING; MAY BE SEALED IN HOSTILE ENVIRONMENTS (1-HOUR AIR SUPPLY)**',),


// MECHWARRIOR KIT (CLAN)

Armor(
    melee: 2,
    ballistic: 2,
    energy: 1,
    explosive: 1,
    name: 'CLAN COOLING SUIT',
mass: 2, // KG
 chest: true,
      arms: true,
      legs: true,
      notes: '1/1/1/1 BAR FOR ARMS, LEGS*',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 2,
    explosive: 1,
    name: 'NEUROHELMET, CLAN',
mass: 3, // KG
 head: true,
      notes: '–1 TO PERCEPTION**',),

Armor(
    melee: 3,
    ballistic: 5,
    energy: 5,
    explosive: 3,
    name: 'CLAN MECHWARRIOR BOOTS',
mass: 2, // KG
 feet: true,
      notes: '—',),

//AEROSPACE FIGHTER PILOT KIT

Armor(
    melee: 2,
    ballistic: 3,
    energy: 2,
    explosive: 2,
    name: 'COMBAT FLIGHT SUIT',
mass: 7, // KG
 chest: true,
      arms: true,
      legs: true,
      notes: 'MAY BE SEALED IN HOSTILE ENVIRONMENTS (WITH GLOVES, BOOTS AND PILOT’S HELMET; PROVIDES 48- HOUR LIFE SUPPORT)*',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 2,
    explosive: 2,
    name: 'PILOT’S NEUROHELMET',
mass: 5, // KG
 head: true,
      notes: 'MAY BE SEALED (WITH COMBAT FLIGHT SUIT); AV 10 VS. FLASH**',),

Armor(
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    name: 'FLIGHT GLOVES',
mass: 0.5, // KG
 hands: true,
      notes: 'REQUIRED TO SEAL COMBAT FLIGHT SUIT',),

Armor(
    melee: 2,
    ballistic: 3,
    energy: 3,
    explosive: 1,
    name: 'FLIGHT BOOTS',
mass: 3, // KG
 feet: true,
      notes: 'REQUIRED TO SEAL COMBAT FLIGHT SUIT',),

Armor(
    melee: 1,
    ballistic: 5,
    energy: 1,
    explosive: 3,
    name: 'COMBAT SPACE SUIT',
mass: 14, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'ENCUMBERING; MAY BE SEALED IN HOSTILE ENVIRONMENTS (PROVIDES 48-HOUR LIFE SUPPORT); AV 8 VS. FLASH',),

Armor(
    melee: 4,
    ballistic: 5,
    energy: 5,
    explosive: 2,
    name: 'MARINE COMBAT SUIT',
mass: 20, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: '+2 TO ZERO-G OPERATIONS; MAY BE SEALED IN HOSTILE ENVIRONMENTS (PROVIDES 18-HOUR LIFE SUPPORT); AV 10 VS. FLASH',),

];

List<Armor> Exotic = [
Armor(
    melee: 2,
    ballistic: 1,
    energy: 0,
    explosive: 1,
    name: 'BOGU (KENDO PRACTICE ARMOR)',
mass: 7, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: '-1 TO PERCEPTION CHECK ROLLS',),

Armor(
    melee: 3,
    ballistic: 1,
    energy: 1,
    explosive: 2,
    name: 'OYOROI (ANCIENT)',
mass: 20, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: '-2 TO PERCEPTION; ENCUMBERING',),

Armor(
    melee: 4,
    ballistic: 5,
    energy: 4,
    explosive: 4,
    name: 'OYOROI (MODERN)',
mass: 23, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: '-2 TO PERCEPTION; ENCUMBERING',),

Armor(
    melee: 3,
    ballistic: 1,
    energy: 1,
    explosive: 2,
    name: 'KNIGHT\'S PLATE (ANCIENT)',
mass: 19.5, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: '-2 TO PERCEPTION; ENCUMBERING',),

Armor(
    melee: 4,
    ballistic: 5,
    energy: 3,
    explosive: 3,
    name: 'KNIGHT\'S PLATE (MODERN)',
mass: 22, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: '-2 TO PERCEPTION; ENCUMBERING',),
];

List<Armor> Stealth = [
Armor(
    melee: 2,
    ballistic: 4,
    energy: 5,
    explosive: 2,
    name: 'DEST INFILTRATION SUIT',
mass: 9, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'E/I/C: 0/6/2; REQUIRES HC POWER PACK (1 PT PER 15 MIN WHEN ACTIVE); INCLUDES WRAPAROUND VISOR (BAR 8 VS. FLASH; +1 TO PERCEPTION, CANNOT BE SURPRISED)',),

  Armor(
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    name: 'GHILLIE SUIT',
    mass: 6,
    chest: true,
    arms: true,
    legs: true,
    head: true,
    feet: true,
    hands: true,
    notes: 'E/I/C: 0/0/6',
  ),

Armor(
    melee: 0,
    ballistic: 2,
    energy: 1,
    explosive: 2,
    name: 'SNEAK SUIT, CAMO',
mass: 4, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'E/I/C: 0/0/4; REQUIRES HC POWER PACK (1 PT PER 15 MIN WHEN ACTIVE)',),


Armor(
    melee: 0,
    ballistic: 2,
    energy: 1,
    explosive: 2,
    name: 'SNEAK SUIT, CAMO/ECM',
mass: 5, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'E/I/C: 6/0/4; REQUIRES HC POWER PACK (1 PT PER 10 MIN WHEN ACTIVE)',),

Armor(
   melee: 0,
    ballistic: 2,
    energy: 1,
    explosive: 2,
    name: 'SNEAK SUIT, CAMO/IR',
mass: 5, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'E/I/C: 0/6/4; REQUIRES HC POWER PACK (1 PT PER 10 MIN WHEN ACTIVE)',),



Armor(
    melee: 0,
    ballistic: 2,
    energy: 1,
    explosive: 2,
    name: 'SNEAK SUIT, ECM',
    mass: 4,
    chest: true,
    arms: true,
    legs: true,
    head: true,
    feet: true,
    hands: true,
    notes: 'E/I/C: 6/0/0; REQUIRES HC POWER PACK (1 PT PER 15 MIN WHEN ACTIVE)'),

Armor(
    melee: 0,
    ballistic: 2,
    energy: 1,
    explosive: 2,
    name: 'SNEAK SUIT, IR',
mass: 4, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'E/I/C: 0/6/0; REQUIRES HC POWER PACK (1 PT PER 15 MIN WHEN ACTIVE)',),

Armor(
    melee: 0,
    ballistic: 2,
    energy: 1,
    explosive: 2,
    name: 'SNEAK SUIT, IR/ECM/ CAMO',
mass: 6, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'E/I/C: 6/6/4; REQUIRES HC POWER PACK (1 PT PER 5 MIN WHEN ACTIVE)',),

Armor(
    melee: 0,
    ballistic: 2,
    energy: 1,
    explosive: 2,
    name: 'SNEAK SUIT, ECM/IR',
mass: 5, // KG
 chest: true,
      arms: true,
      legs: true,
      head: true,
      feet: true,
      hands: true,
      notes: 'E/I/C: 6/6/0; REQUIRES HC POWER PACK (1 PT PER 10 MIN WHEN ACTIVE)',),
 
];