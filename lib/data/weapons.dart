import '../models/weapon.dart';
/*
List<Weapon> weapons = [
Weapon(
      weaponName: weaponName,
      armorPiercing: armorPiercing,
      damage: damage,
      damageType: damageType,
      rangeShort: rangeShort:
      rangeMedium: x,
      rangeLong: x,
      rangeExtreme: x,
      damageEffect: x, // B = Burst (Burst, Single, Controlled Burst - 2/3 shots, -1 Mod, Suppressionfire), S = Splash, D = Subduing, A = Area of Effect / Blast 
      weaponSkill: weaponSkill,
      mass: x.x,
      notes: 'xx')
];

    weaponSpecialisation: 'Pistols',
        weaponSpecialisation: 'SMG',
            weaponSpecialisation: 'Rifles',




*/

List<T> flatten<T>(Iterable<Iterable<T>> list) =>
    [for (var sublist in list) ...sublist];

Weapon findWeaponFromData(String name) {
  return listofWeapons.firstWhere((weapon) => weapon.weaponName == name);
}

Weapon addThrowingWeaponFromData(
    {required String name, required int str, required int dex}) {
  Weapon newWeapon =
      listofWeapons.firstWhere((weapon) => weapon.weaponName == name);
  (newWeapon.weaponSkill == 'Thrown Weapons')
      ? {
          newWeapon.rangeShort = (str + dex) * 1,
          newWeapon.rangeMedium = (str + dex) * 2,
          newWeapon.rangeLong = (str + dex) * 3,
          newWeapon.rangeExtreme = (str + dex) * 4,
        }
      : {newWeapon = findWeaponFromData(name)};
  return newWeapon;
}

List<Weapon> listofWeapons = flatten([
  thrown,
  support,
  archaicMelee,
  archaicRanged,
  modernMelee,
  pistols,
  pistolsLaser,
  pistolsNeedler,
  rifles,
  riflesLaser,
  riflesNeedler,
  smg,
  gauss,
  gyrojet,
  miscRange,
  battleArmorWeapons,
]);

// *The effective range for these thrown weapons is equal to the character’s STR + DEX scores, x1 for Short Range, x2 for Medium Range, x3 for Long Range and x4 for Extreme Range.
List<Weapon> thrown = [
  Weapon(
      weaponName: 'DART',
      armorPiercing: 1,
      damageType: 'M',
      damage: 1,
      rangeShort: 1000,
      weaponSkill: 'Thrown Weapons',
      mass: 0.01,
      notes: '+1 TO-HIT; HALF THROWN WEAPON RANGE (ROUND DOWN)'),
  Weapon(
      weaponName: 'SHURIKEN',
      armorPiercing: 2,
      damageType: 'M',
      damage: 1,
      rangeShort: 1000,
      weaponSkill: 'Thrown Weapons',
      mass: 0.1,
      notes: 'EXTREME RANGE = 6X SHORT'),
  Weapon(
      weaponName: 'KNIFE, THROWING',
      armorPiercing: 2,
      damageType: 'M',
      damage: 1,
      rangeShort: 1000,
      weaponSkill: 'Thrown Weapons',
      mass: 0.250,
      notes: ''),
  Weapon(
      weaponName: 'HATCHET/TOMAHAWK',
      armorPiercing: 3,
      damageType: 'M',
      damage: 1,
      rangeShort: 1000,
      weaponSkill: 'Thrown Weapons',
      mass: 1.0,
      notes: ''),
  Weapon(
      weaponName: 'SPEAR',
      armorPiercing: 2,
      damageType: 'M',
      damage: 2,
      rangeShort: 1000,
      weaponSkill: 'Thrown Weapons',
      mass: 5.0,
      notes: 'DOUBLE THROWN WEAPON RANGE')
];

List<Weapon> archaicRanged = [
  Weapon(
      weaponName: 'SHORT BOW',
      armorPiercing: 2,
      damageType: 'B',
      damage: 1,
      rangeShort: 8,
      rangeMedium: 20,
      rangeLong: 50,
      rangeExtreme: 100,
      weaponSkill: 'Archery',
      mass: 0.8,
      notes: 'SIMPLE ACTION TO RELOAD'),
  Weapon(
      weaponName: 'LONGBOW',
      armorPiercing: 2,
      damageType: 'B',
      damage: 2,
      rangeShort: 10,
      rangeMedium: 30,
      rangeLong: 80,
      rangeExtreme: 175,
      weaponSkill: 'Archery',
      mass: 1.5,
      notes: 'SIMPLE ACTION TO RELOAD'),
  Weapon(
      weaponName: 'COMPOUND BOW',
      armorPiercing: 2,
      damageType: 'B',
      damage: 2,
      rangeShort: 10,
      rangeMedium: 25,
      rangeLong: 70,
      rangeExtreme: 160,
      weaponSkill: 'Archery',
      mass: 1.0,
      notes: 'SIMPLE ACTION TO RELOAD; +1 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'HANKYU',
      armorPiercing: 2,
      damageType: 'B',
      damage: 1,
      rangeShort: 8,
      rangeMedium: 20,
      rangeLong: 55,
      rangeExtreme: 110,
      weaponSkill: 'Archery',
      mass: 0.8,
      notes: 'SIMPLE ACTION TO RELOAD'),
  Weapon(
      weaponName: 'DAIKYU',
      armorPiercing: 2,
      damageType: 'B',
      damage: 2,
      rangeShort: 10,
      rangeMedium: 25,
      rangeLong: 60,
      rangeExtreme: 125,
      weaponSkill: 'Archery',
      mass: 1.0,
      notes: 'SIMPLE ACTION TO RELOAD'),
  Weapon(
      weaponName: 'CROSSBOW, BASIC',
      armorPiercing: 3,
      damageType: 'B',
      damage: 2,
      rangeShort: 5,
      rangeMedium: 16,
      rangeLong: 30,
      rangeExtreme: 70,
      weaponSkill: 'Archery',
      mass: 2.0,
      notes: 'SIMPLE ACTION TO RELOAD'),
  Weapon(
      weaponName: 'CROSSBOW, HEAVY',
      armorPiercing: 3,
      damageType: 'B',
      damage: 3,
      rangeShort: 5,
      rangeMedium: 20,
      rangeLong: 40,
      rangeExtreme: 100,
      weaponSkill: 'Archery',
      mass: 4.0,
      notes: 'SIMPLE ACTION TO RELOAD'),
];

List<Weapon> archaicMelee = [
  Weapon(
      weaponName: 'AXE',
      armorPiercing: 3,
      damageType: 'M',
      damage: 2,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 4.0,
      notes: '-2 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'BLACKJACK/SAP',
      armorPiercing: 0,
      damageType: 'M',
      damage: 3,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      damageEffect: 'D',
      mass: 0.2,
      notes: '-2 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'BOKKEN',
      armorPiercing: 0,
      damageType: 'M',
      damage: 2,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 2.0,
      notes: '+1 TO ATTACK ROLL'),
  Weapon(
    weaponName: 'CLUB OR IMPROVISED',
    armorPiercing: 1,
    damageType: 'M',
    damage: 1,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 2.0,
  ),
  Weapon(
      weaponName: 'DAO',
      armorPiercing: 1,
      damageType: 'M',
      damage: 2,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 3.0,
      notes: '+1 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'FINGERNAILS,CARBON- FIBER REINFORCED',
      armorPiercing: 1,
      damageType: 'M',
      damage: 1,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      notes: 'NO EFFECT VS. BAR 3+'),
  Weapon(
      weaponName: 'HATCHET/TOMAHAWK',
      armorPiercing: 2,
      damageType: 'M',
      damage: 1,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 1.0,
      notes: '-2 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'KATANA',
      armorPiercing: 2,
      damageType: 'M',
      damage: 2,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 2.5,
      notes: '+1 TO ATTACK ROLL'),
  Weapon(
    weaponName: 'KNIFE',
    armorPiercing: 1,
    damageType: 'M',
    damage: 1,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 0.25,
  ),  Weapon(
    weaponName: 'DAGGER',
    armorPiercing: 1,
    damageType: 'M',
    damage: 1,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 0.25,
  ),  Weapon(
    weaponName: 'TANTO',
    armorPiercing: 1,
    damageType: 'M',
    damage: 1,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 0.25,
  ),  Weapon(
    weaponName: 'BAYONET',
    armorPiercing: 1,
    damageType: 'M',
    damage: 1,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 0.25,
  ),
  Weapon(
    weaponName: 'NO-DACHI',
    armorPiercing: 1,
    damageType: 'M',
    damage: 3,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 4.5,
  ),
  Weapon(
      weaponName: 'NUNCHAKU',
      armorPiercing: 1,
      damageType: 'M',
      damage: 1,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 1.5,
      notes: 'OPPONENT -2 TO DEFENSE ROLL'),
  Weapon(
    weaponName: 'POLE ARM',
    armorPiercing: 1,
    damageType: 'M',
    damage: 2,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 6.0,
  ),
  Weapon(
      weaponName: 'SCIMITAR',
      armorPiercing: 2,
      damageType: 'M',
      damage: 2,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 2.5,
      notes: '+1 TO ATTACK ROLL'),
  Weapon(
    weaponName: 'STAFF',
    armorPiercing: 0,
    damageType: 'M',
    damage: 2,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 2.5,
  ),
  Weapon(
    weaponName: 'SWORD',
    armorPiercing: 2,
    damageType: 'M',
    damage: 2,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 3.0,
  ),
  Weapon(
      weaponName: 'WAKIZASHI',
      armorPiercing: 1,
      damageType: 'M',
      damage: 1,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 1.0,
      notes: '+1 TO ATTACK ROLL'),
];

List<Weapon> modernMelee = [
  Weapon(
      weaponName: 'MEDUSA WHIP',
      armorPiercing: 0,
      damageType: 'E',
      damage: 1,
      damageEffect: 'D',
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 0.45,
      notes:
          '+1 TO-HIT; MAY ADD +1D BD PER +0.25 PPS, TO MAX OF 9D AT 3PPS; DO NOT ADD STR DAMAGE'),
  Weapon(
      weaponName: 'MINI STUNSTICK',
      armorPiercing: 0,
      damageType: 'E',
      damage: 3,
      damageEffect: 'D',
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 0.150,
      notes: 'DO NOT ADD STR DAMAGE'),
  Weapon(
      weaponName: 'NEURAL LASH',
      armorPiercing: 0,
      damageType: 'E',
      damage: 5,
      damageEffect: 'D',
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 0.100,
      notes: 'DO NOT ADD STR DAMAGE'),
  Weapon(
      weaponName: 'NEURAL WHIP',
      armorPiercing: 0,
      damageType: 'E',
      damage: 5,
      damageEffect: 'D',
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 0.300,
      notes: 'DO NOT ADD STR DAMAGE'),
  Weapon(
      weaponName: 'STUNSTICK',
      armorPiercing: 0,
      damageType: 'E',
      damage: 4,
      damageEffect: 'D',
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 0.200,
      notes: 'DO NOT ADD STR DAMAGE'),
  Weapon(
      weaponName: 'STUN-STAFF, SINGLE-END',
      armorPiercing: 0,
      damageType: 'E',
      damage: 4,
      damageEffect: 'D',
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 3.0,
      notes: ''),
  Weapon(
      weaponName: 'STUN-STAFF, DOUBLE-END',
      armorPiercing: 0,
      damageType: 'E',
      damage: 4,
      damageEffect: 'D',
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 3.0,
      notes: ''),
  Weapon(
      weaponName: 'MONOWIRE',
      armorPiercing: 4,
      damageType: 'M',
      damage: 5,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 0.25,
      notes: '-2 TO ATTACK ROLL; REQUIRES AIMED SHOT HIT TO HEAD'),
  Weapon(
      weaponName: 'VIBROAXE',
      armorPiercing: 6,
      damageType: 'M',
      damage: 4,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 5.0,
      notes: '-1 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'VIBROBLADE/VIBRODAGGER',
      armorPiercing: 6,
      damageType: 'M',
      damage: 2,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 0.350,
      notes: ''),
  Weapon(
      weaponName: 'VIBROKATANA',
      armorPiercing: 6,
      damageType: 'M',
      damage: 3,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 1.0,
      notes: '+1 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'VIBROMACE',
      armorPiercing: 3,
      damageType: 'M',
      damage: 5,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 6.0,
      notes: '-2 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'VIBROSWORD',
      armorPiercing: 6,
      damageType: 'M',
      damage: 3,
      rangeShort: 1,
      weaponSkill: 'Melee Weapons',
      mass: 2.5,
      notes: ''),
  Weapon(
    weaponName: 'VIBROSWORD, CLAN',
    armorPiercing: 7,
    damageType: 'M',
    damage: 3,
    rangeShort: 1,
    weaponSkill: 'Melee Weapons',
    mass: 0.250,
  ),
];

List<Weapon> pistolsLaser = [
  Weapon(
    weaponName: 'LASER PISTOL',
    armorPiercing: 4,
    damageType: 'E',
    damage: 3,
    rangeShort: 15,
    rangeMedium: 35,
    rangeLong: 80,
    rangeExtreme: 225,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.000,
    notes: '2 PPS',
  ),
  Weapon(
      weaponName: 'BLAZER PISTOL',
      armorPiercing: 5,
      damageType: 'E',
      damage: 3,
      rangeShort: 15,
      rangeMedium: 40,
      rangeLong: 90,
      rangeExtreme: 240,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 3.000,
      notes: '8 PPS'),
  Weapon(
      weaponName: 'ER LASER PISTOL',
      armorPiercing: 4,
      damageType: 'E',
      damage: 3,
      rangeShort: 20,
      rangeMedium: 50,
      rangeLong: 125,
      rangeExtreme: 300,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 1.000,
      notes: '3 PPS'),
  Weapon(
      weaponName: 'HOLDOUT LASER PISTOL',
      armorPiercing: 4,
      damageType: 'E',
      damage: 2,
      rangeShort: 10,
      rangeMedium: 22,
      rangeLong: 50,
      rangeExtreme: 120,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 0.050,
      notes: '3 PPS'),
  Weapon(
      weaponName: 'LASER PISTOL (WHITE DWARF)',
      armorPiercing: 4,
      damageType: 'E',
      damage: 3,
      rangeShort: 10,
      rangeMedium: 25,
      rangeLong: 60,
      rangeExtreme: 150,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 0.250,
      notes: 'ONE SHOT, -3 TO PERCEPTION CHECK ROLL TO NOTICE BEAM'),
  Weapon(
      weaponName: 'NAKJIMA HAND LASER',
      armorPiercing: 5,
      damageType: 'E',
      damage: 2,
      rangeShort: 20,
      rangeMedium: 40,
      rangeLong: 100,
      rangeExtreme: 250,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 1.000,
      notes: '1 PPS'),
  Weapon(
      weaponName: 'NOVA LASER PISTOL',
      armorPiercing: 3,
      damageType: 'E',
      damage: 5,
      rangeShort: 8,
      rangeMedium: 20,
      rangeLong: 40,
      rangeExtreme: 100,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 1.500,
      notes: '10 PPS'),
  Weapon(
      weaponName: 'SUNBEAM LASER PISTOL',
      armorPiercing: 4,
      damageType: 'E',
      damage: 4,
      rangeShort: 15,
      rangeMedium: 30,
      rangeLong: 65,
      rangeExtreme: 200,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 1.000,
      notes: '4 PPS'),
  Weapon(
    weaponName: 'PULSE LASER PISTOL',
    armorPiercing: 3,
    damageType: 'E',
    damage: 2,
    damageEffect: 'B',
    rangeShort: 12,
    rangeMedium: 30,
    rangeLong: 70,
    rangeExtreme: 195,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.000,
    notes: '2 PPS',
    burst: 5,
    recoil: 0,
  ),
  Weapon(
    weaponName: 'PULSE LASER PISTOL, CLAN',
    armorPiercing: 3,
    damageType: 'E',
    damage: 3,
    damageEffect: 'B',
    rangeShort: 15,
    rangeMedium: 35,
    rangeLong: 80,
    rangeExtreme: 200,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.000,
    burst: 5,
    recoil: 0,
    notes: '3 PPS',
  ),
];

List<Weapon> pistols = [
  Weapon(
    weaponName: 'AUTO-PISTOL',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    shots: 10,
    rangeShort: 5,
    rangeMedium: 20,
    rangeLong: 45,
    rangeExtreme: 105,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.500,
    notes: 'JOF',
  ),
  Weapon(
    weaponName: 'AUTO-PISTOL (HAWK EAGLE)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    damageEffect: 'B',
    shots: 15,
    rangeShort: 5,
    rangeMedium: 20,
    rangeLong: 50,
    rangeExtreme: 100,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.500,
    burst: 3,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'AUTO-PISTOL (MAGNUM)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 5,
    shots: 8,
    rangeShort: 5,
    rangeMedium: 20,
    rangeLong: 50,
    rangeExtreme: 120,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.500,
    notes: '–1 TO ATTACK ROLL, JOF',
  ),
  Weapon(
    weaponName: 'AUTO-PISTOL (M&G SERVICE AUTO)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    shots: 8,
    rangeShort: 5,
    rangeMedium: 20,
    rangeLong: 40,
    rangeExtreme: 85,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.650,
  ),
  Weapon(
    weaponName: 'AUTO-PISTOL (NAMBU)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    shots: 12,
    rangeShort: 5,
    rangeMedium: 25,
    rangeLong: 50,
    rangeExtreme: 110,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.450,
    notes: 'JOF',
  ),
  Weapon(
    weaponName: 'AUTO-PISTOL (SERREK 7875D)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 3,
    shots: 16,
    rangeShort: 5,
    rangeMedium: 25,
    rangeLong: 50,
    rangeExtreme: 120,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.400,
    notes: '+1 TO ATTACK AND SERVICE ROLLS',
  ),
  Weapon(
    weaponName: 'AUTO-PISTOL (STERNSACHT PYTHON)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    shots: 12,
    rangeShort: 5,
    rangeMedium: 15,
    rangeLong: 40,
    rangeExtreme: 80,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.750,
    notes: 'JOF',
  ),
  Weapon(
    weaponName: 'SEMI-AUTO (TK ENFORCER)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 3,
    shots: 20,
    damageEffect: 'B',
    rangeShort: 7,
    rangeMedium: 25,
    rangeLong: 55,
    rangeExtreme: 140,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.600,
    burst: 4,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'PISTOL (HOLD-OUT)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 3,
    shots: 2,
    rangeShort: 2,
    rangeMedium: 5,
    rangeLong: 8,
    rangeExtreme: 20,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.200,
  ),
  Weapon(
    weaponName: 'PISTOL (STERNSNACHT CLAYMORE)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 6,
    shots: 3,
    rangeShort: 5,
    rangeMedium: 15,
    rangeLong: 38,
    rangeExtreme: 70,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 2.500,
    notes: 'RANGE MODIFIERS: +0/–3/–6/–11',
  ),
  Weapon(
    weaponName: 'PISTOL (MAKESHIFT)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    shots: 1,
    rangeShort: 5,
    rangeMedium: 15,
    rangeLong: 30,
    rangeExtreme: 65,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.000,
    notes:
        '-1 TO ATTACK ROLL, Misfire on Fumble (delivers 1X/1S damage to user)',
  ),
  Weapon(
      weaponName: 'REVOLVER',
      armorPiercing: 4,
      damageType: 'B',
      damage: 4,
      shots: 6,
      rangeShort: 8,
      rangeMedium: 18,
      rangeLong: 40,
      rangeExtreme: 90,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 0.500),
  Weapon(
    weaponName: 'REVOLVER (MAGNUM)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 5,
    shots: 5,
    rangeShort: 8,
    rangeMedium: 18,
    rangeLong: 45,
    rangeExtreme: 100,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.500,
    notes: '-1 TO ATTACK ROLL',
  ),
  Weapon(
      weaponName: 'HARPOON GUN (PEQUOD, MK. 1)',
      armorPiercing: 3,
      damageType: 'B',
      damage: 3,
      shots: 1,
      rangeShort: 8,
      rangeMedium: 12,
      rangeLong: 25,
      rangeExtreme: 30,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Pistols',
      mass: 2.300,
      notes:
          'FIRES GRAPPLING CABLE; +4 TO CLIMBING SKILL W/ CABLE ENGAGED; SIMPLE ACTION TO DISENGAGE CABLE; NO MODIFIER TO USE UNDERWATER'),
];

List<Weapon> smg = [
  Weapon(
    weaponName: 'AUTO-PISTOL (MYDRON)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 2,
    shots: 20,
    damageEffect: 'B',
    rangeShort: 6,
    rangeMedium: 22,
    rangeLong: 40,
    rangeExtreme: 90,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 1.500,
    burst: 6,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'AUTO-PISTOL (STETTA)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 2,
    shots: 100,
    damageEffect: 'B',
    rangeShort: 3,
    rangeMedium: 10,
    rangeLong: 20,
    rangeExtreme: 50,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 2.000,
    burst: 10,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'MACHINE PISTOL (MARTIAL EAGLE)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 3,
    shots: 30,
    damageEffect: 'B',
    rangeShort: 5,
    rangeMedium: 20,
    rangeLong: 50,
    rangeExtreme: 100,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 1.800,
    burst: 10,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'SUBMACHINE GUN',
    armorPiercing: 3,
    damageType: 'B',
    damage: 3,
    shots: 50,
    damageEffect: 'B',
    rangeShort: 5,
    rangeMedium: 16,
    rangeLong: 35,
    rangeExtreme: 80,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 3.000,
    burst: 10,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'SMG (GUNTHER MP-20)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 3,
    damageEffect: 'B',
    shots: 30,
    rangeShort: 4,
    rangeMedium: 12,
    rangeLong: 30,
    rangeExtreme: 50,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 2.500,
    burst: 10,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'SMG (IMPERATOR 2894A1)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 2,
    damageEffect: 'B',
    shots: 50,
    rangeShort: 5,
    rangeMedium: 18,
    rangeLong: 40,
    rangeExtreme: 85,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 4.000,
    burst: 10,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'SMG (KA-23 SUBGUN)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 2,
    damageEffect: 'B',
    shots: 40,
    rangeShort: 6,
    rangeMedium: 20,
    rangeLong: 45,
    rangeExtreme: 100,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 2.500,
    burst: 10,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'SMG (RORYNEX RM-3/ XXI)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 2,
    damageEffect: 'B',
    shots: 100,
    rangeShort: 3,
    rangeMedium: 12,
    rangeLong: 28,
    rangeExtreme: 60,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 3.000,
    burst: 15,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'SMG (RUGAN)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 2,
    damageEffect: 'B',
    shots: 80,
    rangeShort: 4,
    rangeMedium: 15,
    rangeLong: 30,
    rangeExtreme: 70,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 3.500,
    burst: 15,
    recoil: -1,
  ),
];

List<Weapon> rifles = [
  Weapon(
    weaponName: 'RIFLE (AUTOMATIC)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    damageEffect: 'B',
    shots: 30,
    rangeShort: 30,
    rangeMedium: 75,
    rangeLong: 170,
    rangeExtreme: 415,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 4.000,
    burst: 15,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'RIFLE (BOLT-ACTION)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    shots: 5,
    rangeShort: 40,
    rangeMedium: 115,
    rangeLong: 225,
    rangeExtreme: 500,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 3.000,
    notes: 'SIMPLE ACTION TO CHAMBER NEXT ROUND',
  ),
  Weapon(
    weaponName: 'RIFLE (FEDERATED LONG)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    shots: 10,
    rangeShort: 35,
    rangeMedium: 85,
    rangeLong: 205,
    rangeExtreme: 450,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 5.000,
  ),
  Weapon(
    weaponName: 'RIFLE (IMPERATOR AX-22 ASSAULT)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    damageEffect: 'B',
    shots: 15,
    rangeShort: 30,
    rangeMedium: 80,
    rangeLong: 185,
    rangeExtreme: 435,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 3.500,
    burst: 15,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'RIFLE (M&G G-150)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    damageEffect: 'B',
    shots: 9,
    rangeShort: 45,
    rangeMedium: 95,
    rangeLong: 215,
    rangeExtreme: 460,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 3.500,
    burst: 3,
    notes: 'DETACHABLE TELESCOPE',
  ),
  Weapon(
      weaponName: 'RIFLE (MAKESHIFT)',
      armorPiercing: 4,
      damageType: 'B',
      damage: 4,
      shots: 1,
      rangeShort: 20,
      rangeMedium: 65,
      rangeLong: 140,
      rangeExtreme: 300,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 6.000,
      notes:
          '1 TO ATTACK ROLL, Misfire on Fumble (delivers 1X/1S damage to user)'),
  Weapon(
    weaponName: 'RIFLE (TK ASSAULT)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    damageEffect: 'B',
    shots: 20,
    rangeShort: 25,
    rangeMedium: 70,
    rangeLong: 160,
    rangeExtreme: 410,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 5.500,
    burst: 10,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'RIFLE (ZEUS HEAVY)',
    armorPiercing: 5,
    damageType: 'B',
    damage: 5,
    shots: 9,
    rangeShort: 35,
    rangeMedium: 80,
    rangeLong: 190,
    rangeExtreme: 420,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 8.000,
  ),
  Weapon(
      weaponName: 'ELEPHANT GUN',
      armorPiercing: 5,
      damageType: 'B',
      damage: 6,
      shots: 2,
      rangeShort: 20,
      rangeMedium: 60,
      rangeLong: 160,
      rangeExtreme: 400,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      notes: '-2 TO ATTACK ROLL'),
  Weapon(
      weaponName: 'FEDERATED-BARRETT M42B (Standard)',
      armorPiercing: 4,
      damageType: 'B',
      damage: 5,
      damageEffect: 'B',
      shots: 50,
      rangeShort: 30,
      rangeMedium: 75,
      rangeLong: 180,
      rangeExtreme: 430,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 6.000,
      burst: 10,
      recoil: -1,
      notes:
          '2 COMPLEX ACTIONS AND SKILL CHECK TO RECONFIGURE, LASER SIGHT AND GRENADE LAUNCHER'),
  Weapon(
      weaponName: 'FEDERATED-BARRETT M42B (Close-in)',
      armorPiercing: 3,
      damageType: 'B',
      damage: 4,
      damageEffect: 'B',
      shots: 50,
      rangeShort: 20,
      rangeMedium: 50,
      rangeLong: 120,
      rangeExtreme: 280,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 5.000,
      burst: 5,
      recoil: -1,
      notes:
          '2 COMPLEX ACTIONS AND SKILL CHECK TO RECONFIGURE, SOUND/FLASH SUPPRESSOR, LASER SIGHT AND GRENADE LAUNCHER'),
  Weapon(
      weaponName: 'SNIPER RIFLE',
      armorPiercing: 5,
      damageType: 'B',
      damage: 4,
      shots: 5,
      rangeShort: 45,
      rangeMedium: 150,
      rangeLong: 340,
      rangeExtreme: 700,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 10.000,
      notes: 'SIMPLE ACTION TO CHAMBER NEXT ROUND'),
  Weapon(
    weaponName: 'SNIPER RIFLE (MINOLTA 9000)',
    armorPiercing: 5,
    damageType: 'B',
    damage: 4,
    shots: 10,
    rangeShort: 50,
    rangeMedium: 160,
    rangeLong: 360,
    rangeExtreme: 730,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 6.000,
  ),
  Weapon(
      weaponName: 'HARPOON GUN (PEQUOD, MK. 2)',
      armorPiercing: 4,
      damageType: 'B',
      damage: 4,
      shots: 2,
      rangeShort: 18,
      rangeMedium: 35,
      rangeLong: 65,
      rangeExtreme: 90,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 4.100,
      notes: 'WIRELESS; NO MODIFIER TO USE UNDERWATER'),
];

List<Weapon> riflesLaser = [
  Weapon(
      weaponName: 'LASER RIFLE',
      armorPiercing: 4,
      damageType: 'E',
      damage: 4,
      rangeShort: 60,
      rangeMedium: 205,
      rangeLong: 465,
      rangeExtreme: 1100,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 5.000,
      notes: '5 PPS'),
  Weapon(
      weaponName: 'LASER RIFLE (MAXELL PL-10)',
      armorPiercing: 5,
      damageType: 'E',
      damage: 3,
      rangeShort: 55,
      rangeMedium: 200,
      rangeLong: 460,
      rangeExtreme: 1050,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 6.500,
      notes: '9 PPS'),
  Weapon(
      weaponName: 'BLAZER RIFLE',
      armorPiercing: 5,
      damageType: 'E',
      damage: 4,
      rangeShort: 65,
      rangeMedium: 220,
      rangeLong: 485,
      rangeExtreme: 1180,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 7.000,
      notes: '10 PPS'),
  Weapon(
      weaponName: 'MARX XX LASER RIFLE',
      armorPiercing: 5,
      damageType: 'E',
      damage: 3,
      rangeShort: 75,
      rangeMedium: 250,
      rangeLong: 500,
      rangeExtreme: 1150,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 6.000,
      notes: '6 PPS'),
  Weapon(
      weaponName: 'EBONY ASSAULT RIFLE (Standard Mode)',
      armorPiercing: 4,
      damageType: 'E',
      damage: 3,
      rangeShort: 65,
      rangeMedium: 200,
      rangeLong: 475,
      rangeExtreme: 1000,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 10.000,
      notes: '8PPs, SIMPLE ACTION TO CHANGE SETTING'),
  Weapon(
      weaponName: 'EBONY ASSAULT RIFLE (HIGH POWER MODE)',
      armorPiercing: 5,
      damageType: 'E',
      damage: 4,
      rangeShort: 50,
      rangeMedium: 160,
      rangeLong: 350,
      rangeExtreme: 700,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 10.000,
      notes: '12 PPS, SIMPLE ACTION TO CHANGE SETTING'),
  Weapon(
      weaponName: 'EBONY ASSAULT RIFLE (ER MODE)',
      armorPiercing: 3,
      damageType: 'E',
      damage: 2,
      rangeShort: 80,
      rangeMedium: 260,
      rangeLong: 610,
      rangeExtreme: 1200,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 10.000,
      notes: '4 PPS, SIMPLE ACTION TO CHANGE SETTING'),
  Weapon(
      weaponName: 'INTEK LASER RIFLE',
      armorPiercing: 4,
      damageType: 'E',
      damage: 3,
      rangeShort: 80,
      rangeMedium: 275,
      rangeLong: 550,
      rangeExtreme: 1200,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 5.000,
      notes: '2 PPS'),
  Weapon(
      weaponName: 'MAGNA LASER RIFLE',
      armorPiercing: 3,
      damageType: 'E',
      damage: 5,
      rangeShort: 50,
      rangeMedium: 190,
      rangeLong: 440,
      rangeExtreme: 1000,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 6.000,
      notes: '5 PPS'),
  Weapon(
      weaponName: 'M61A COMBAT SYSTEM',
      armorPiercing: 4,
      damageType: 'E',
      damage: 4,
      rangeShort: 70,
      rangeMedium: 225,
      rangeLong: 480,
      rangeExtreme: 1100,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 9.000,
      notes: '5 PPS, INCLUDES LASER SIGHT AND COMPACT GRENADE LAUNCHER'),
  Weapon(
      weaponName: 'MAUSER 960 ASSAULT SYSTEM',
      armorPiercing: 3,
      damageType: 'E',
      damage: 3,
      damageEffect: 'B',
      rangeShort: 55,
      rangeMedium: 170,
      rangeLong: 365,
      rangeExtreme: 740,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 10.500,
      recoil: 0,
      burst: 10,
      notes:
          '2 PPS, INCLUDES A DETACHABLE VIBROBLADE†† AND A COMPACT GRENADE LAUNCHER'),
  Weapon(
      weaponName: 'MAUSER 1200 LSS',
      armorPiercing: 4,
      damageType: 'E',
      damage: 4,
      damageEffect: 'B',
      rangeShort: 55,
      rangeMedium: 170,
      rangeLong: 365,
      rangeExtreme: 740,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 11.000,
      burst: 5,
      recoil: 0,
      notes:
          '5 PPS, INCLUDES A DETACHABLE VIBROBLADE†† AND A COMPACT GRENADE LAUNCHER'),
  Weapon(
      weaponName: 'MAUSER IIC IAS',
      armorPiercing: 4,
      damageType: 'E',
      damage: 5,
      rangeShort: 90,
      rangeMedium: 300,
      rangeLong: 700,
      rangeExtreme: 1400,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 12.000,
      notes:
          '5 PPS, ENCUMBERING; INCLUDES DETACHABLE VIBROBLADE†† AND A GRENADE LAUNCHER'),
  Weapon(
      weaponName: 'ER LASER RIFLE',
      armorPiercing: 4,
      damageType: 'E',
      damage: 4,
      rangeShort: 90,
      rangeMedium: 300,
      rangeLong: 700,
      rangeExtreme: 1400,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 5.000,
      notes: '5 PPS'),
  Weapon(
      weaponName: 'PULSE LASER RIFLE, CLAN',
      armorPiercing: 3,
      damageType: 'E',
      damage: 4,
      damageEffect: 'B',
      rangeShort: 60,
      rangeMedium: 180,
      rangeLong: 400,
      rangeExtreme: 1000,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 6.000,
      recoil: 0,
      burst: 10,
      notes: '5 PPS'),
  Weapon(
      weaponName: 'PULSE LASER RIFLE',
      armorPiercing: 3,
      damageType: 'E',
      damage: 3,
      damageEffect: 'B',
      rangeShort: 40,
      rangeMedium: 130,
      rangeLong: 275,
      rangeExtreme: 595,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      burst: 10,
      recoil: 0,
      mass: 5.000,
      notes: '4 PPS'),
  Weapon(
      weaponName: 'STARFIRE ER LASER RIFLE',
      armorPiercing: 4,
      damageType: 'E',
      damage: 4,
      rangeShort: 85,
      rangeMedium: 285,
      rangeLong: 625,
      rangeExtreme: 1300,
      weaponSkill: 'Small Arms',
      weaponSpecialisation: 'Rifles',
      mass: 5.000,
      notes: '6 PPS, RECHARGE: 1; -3 TO PERCEPTION CHECK ROLL TO NOTICE BEAM')
];

List<Weapon> pistolsNeedler = [
  Weapon(
    weaponName: 'NEEDLER PISTOL',
    armorPiercing: 2,
    damageType: 'B',
    damage: 4,
    damageEffect: 'BS',
    shots: 10,
    rangeShort: 2,
    rangeMedium: 6,
    rangeLong: 12,
    rangeExtreme: 20,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.300,
    burst: 5,
    recoil: -1,
    notes: '-2AP vs barriers and tactical armor',
  ),
  Weapon(
    weaponName: 'NEEDLER PISTOL (HOLD-OUT)',
    armorPiercing: 2,
    damageType: 'B',
    damage: 4,
    damageEffect: 'S',
    shots: 5,
    rangeShort: 2,
    rangeMedium: 4,
    rangeLong: 6,
    rangeExtreme: 12,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.050,
    notes: '-2AP vs barriers and tactical armor, CANNOT BE RELOADED',
  ),
  Weapon(
    weaponName: 'NEEDLER PISTOL (SEA EAGLE)',
    armorPiercing: 1,
    damageType: 'B',
    damage: 4,
    damageEffect: 'BS',
    shots: 10,
    rangeShort: 2,
    rangeMedium: 5,
    rangeLong: 10,
    rangeExtreme: 20,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.350,
    burst: 5,
    recoil: -1,
    notes: '-2AP vs barriers and tactical armor',
  ),
  Weapon(
    weaponName: 'M&G FLECHETTE PISTOL',
    armorPiercing: 1,
    damageType: 'B',
    damage: 4,
    damageEffect: 'BS',
    shots: 15,
    rangeShort: 2,
    rangeMedium: 5,
    rangeLong: 10,
    rangeExtreme: 20,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.650,
    burst: 5,
    recoil: -1,
    notes: '-2AP vs barriers and tactical armor',
  ),
];

List<Weapon> riflesNeedler = [
  Weapon(
    weaponName: 'AUTOMATIC SHOTGUN',
    armorPiercing: 2,
    damageType: 'B',
    damage: 5,
    damageEffect: 'BS',
    shots: 12,
    rangeShort: 4,
    rangeMedium: 10,
    rangeLong: 20,
    rangeExtreme: 45,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 5.000,
    burst: 5,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'COMBAT SHOTGUN',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    damageEffect: 'S',
    shots: 8,
    rangeShort: 5,
    rangeMedium: 12,
    rangeLong: 24,
    rangeExtreme: 50,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 4.500,
  ),
  Weapon(
    weaponName: 'DOUBLE-BARRELED SHOTGUN',
    armorPiercing: 1,
    damageType: 'B',
    damage: 6,
    damageEffect: 'BS',
    shots: 2,
    rangeShort: 3,
    rangeMedium: 8,
    rangeLong: 16,
    rangeExtreme: 45,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 4.000,
    burst: 2,
    recoil: -1,
  ),
  Weapon(
    weaponName: 'DOUBLE-BARRELED SHOTGUN (SAWED OFF)',
    armorPiercing: 1,
    damageType: 'B',
    damage: 6,
    damageEffect: 'BS',
    shots: 2,
    rangeShort: 1,
    rangeMedium: 4,
    rangeLong: 8,
    rangeExtreme: 22,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 3.000,
    burst: 2,
    recoil: -1,
    notes: ' -1 TO ATTACK ROLL, Complex action to reload',
  ),
  Weapon(
    weaponName: 'AVENGER CCW',
    armorPiercing: 2,
    damageType: 'B',
    damage: 6,
    damageEffect: 'BS',
    shots: 15,
    rangeShort: 7,
    rangeMedium: 18,
    rangeLong: 28,
    rangeExtreme: 62,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 5.500,
    burst: 3,
    recoil: -1,
    notes: 'JOF',
  ),
  Weapon(
    weaponName: 'AVENGER CCW WITH SOLID AMMO',
    armorPiercing: 5,
    damageType: 'B',
    damage: 6,
    damageEffect: 'B',
    shots: 15,
    rangeShort: 7,
    rangeMedium: 18,
    rangeLong: 28,
    rangeExtreme: 62,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 5.500,
    burst: 3,
    recoil: -1,
    notes: 'JOF',
  ),
  Weapon(
    weaponName: 'NEEDLER RIFLE',
    armorPiercing: 2,
    damageType: 'B',
    damage: 5,
    damageEffect: 'S',
    shots: 20,
    rangeShort: 5,
    rangeMedium: 14,
    rangeLong: 30,
    rangeExtreme: 40,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 1.000,
    notes: '-2AP vs barriers and tactical armor',
  ),
  Weapon(
    weaponName: 'SHREDDER HEAVY NEEDLER RIFLE',
    armorPiercing: 3,
    damageType: 'B',
    damage: 5,
    damageEffect: 'S',
    shots: 10,
    rangeShort: 3,
    rangeMedium: 8,
    rangeLong: 15,
    rangeExtreme: 30,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 1.000,
    notes: '-2AP vs barriers and tactical armor',
  ),
];

List<Weapon> gauss = [
  Weapon(
    weaponName: 'GAUSS PISTOL',
    armorPiercing: 4,
    damageType: 'B',
    damage: 5,
    shots: 4,
    rangeShort: 5,
    rangeMedium: 20,
    rangeLong: 60,
    rangeExtreme: 150,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.500,
    notes: '1PPS',
  ),
  Weapon(
    weaponName: 'GAUSS PISTOL (MANDRAKE)',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    shots: 1,
    rangeShort: 3,
    rangeMedium: 10,
    rangeLong: 35,
    rangeExtreme: 80,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.100,
  ),
  Weapon(
    weaponName: 'GAUSS RIFLE (THUNDERSTROKE)',
    armorPiercing: 5,
    damageType: 'B',
    damage: 6,
    shots: 5,
    rangeShort: 30,
    rangeMedium: 80,
    rangeLong: 250,
    rangeExtreme: 700,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 7.000,
    notes: '2PPS, ENCUMBERING',
  ),
  Weapon(
    weaponName: 'GAUSS RIFLE (THUNDERSTROKE II)',
    armorPiercing: 5,
    damageType: 'B',
    damage: 6,
    shots: 20,
    rangeShort: 3,
    rangeMedium: 8,
    rangeLong: 15,
    rangeExtreme: 30,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 6.500,
    notes: '1PPS',
  ),
  Weapon(
    weaponName: 'GAUSS SUBMACHINE GUN',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    damageEffect: 'B',
    shots: 30,
    rangeShort: 30,
    rangeMedium: 80,
    rangeLong: 250,
    rangeExtreme: 700,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'SMG',
    mass: 4.500,
    burst: 3,
    recoil: -1,
    notes: 'JAM ON FUMBLE',
  ),
];

List<Weapon> gyrojet = [
  Weapon(
    weaponName: 'COVENTRY HANDROCKET',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    shots: 5,
    rangeShort: 15,
    rangeMedium: 30,
    rangeLong: 75,
    rangeExtreme: 180,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 3.100,
    notes: 'Gyrojet',
  ),
  Weapon(
    weaponName: 'GYROJET PISTOL',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    shots: 2,
    rangeShort: 8,
    rangeMedium: 25,
    rangeLong: 70,
    rangeExtreme: 165,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 2.500,
    notes: 'Gyrojet',
  ),
  Weapon(
    weaponName: 'GYROJET PISTOL, HOLDOUT',
    armorPiercing: 3,
    damageType: 'B',
    damage: 4,
    shots: 2,
    rangeShort: 3,
    rangeMedium: 7,
    rangeLong: 12,
    rangeExtreme: 25,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.050,
    notes: 'Gyrojet',
  ),
  Weapon(
    weaponName: 'GYROJET RIFLE',
    armorPiercing: 4,
    damageType: 'B',
    damage: 5,
    shots: 10,
    rangeShort: 35,
    rangeMedium: 90,
    rangeLong: 275,
    rangeExtreme: 500,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 7.000,
    notes: 'Gyrojet',
  ),
  Weapon(
    weaponName: 'GYROJET GUN, HEAVY',
    armorPiercing: 4,
    damageType: 'B',
    damage: 6,
    shots: 5,
    rangeShort: 45,
    rangeMedium: 120,
    rangeLong: 300,
    rangeExtreme: 625,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 10.000,
    notes: 'Gyrojet, Encumbering',
  ),
  Weapon(
    weaponName: 'GYROSLUG CARBINE',
    armorPiercing: 4,
    damageType: 'B',
    damage: 4,
    shots: 20,
    rangeShort: 20,
    rangeMedium: 50,
    rangeLong: 120,
    rangeExtreme: 260,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 4.000,
    notes: 'Gyrojet',
  ),
  Weapon(
    weaponName: 'GYROSLUG CARBINE (STAR KING)',
    armorPiercing: 4,
    damageType: 'B',
    damage: 5,
    shots: 20,
    rangeShort: 23,
    rangeMedium: 65,
    rangeLong: 130,
    rangeExtreme: 285,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 5.200,
    notes: 'Gyrojet',
  ),
  Weapon(
    weaponName: 'GYROSLUG RIFLE',
    armorPiercing: 4,
    damageType: 'B',
    damage: 5,
    shots: 50,
    rangeShort: 25,
    rangeMedium: 60,
    rangeLong: 150,
    rangeExtreme: 315,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 8.000,
    notes: 'Gyrojet',
  ),
];

List<Weapon> miscRange = [
  Weapon(
    weaponName: 'DART GUN',
    armorPiercing: 1,
    damageType: 'B',
    damage: 3,
    damageEffect: 'D',
    shots: 1,
    rangeShort: 1,
    rangeMedium: 4,
    rangeLong: 6,
    rangeExtreme: 10,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.650,
  ),
  Weapon(
    weaponName: 'GAS CAPSULE PISTOL (“SPITBALL”)',
    armorPiercing: 0,
    damageType: 'B',
    damage: 0,
    shots: 25,
    rangeShort: 4,
    rangeMedium: 11,
    rangeLong: 19,
    rangeExtreme: 27,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.000,
    notes:
        '-1 TO ATTACK ROLL; GAS CARTRIDGES MUST BE REPLACED AFTER 200 SHOTS (1 C-BILL PER GAS CARTRIDGE),The BD for this weapon depends on its payload; gas capsules may contain contact/inhalation poisons up to 3 BD in damage (see Drugs and Poisons, p. 317).',
  ),
  Weapon(
    weaponName: 'LGB-46R “PAINT” GUN',
    armorPiercing: 0,
    damageType: 'B',
    damage: 0,
    shots: 15,
    rangeShort: 1,
    rangeMedium: 2,
    rangeLong: 3,
    rangeExtreme: 4,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.800,
    notes: 'FIRES LIQUID PAYLOAD (TYPICALLY PAINT OR WATER)',
  ),
  Weapon(
    weaponName: 'SONIC STUNNER',
    armorPiercing: 0,
    damageType: 'S',
    damage: 4,
    damageEffect: 'D',
    rangeShort: 2,
    rangeMedium: 5,
    rangeLong: 7,
    rangeExtreme: 10,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 0.600,
    notes:
        '1PPS, Sonic-based stun weapons are only effective at Atmospheric pressures of Thin or higher; Helmets provide BAR 1 protection vs sonic weapons; Fully-enclosed armor (such as battlesuits and enviro-suits) and earplugs provide BAR 5; Vehicle armor (and full deafness) provide BAR 10 vs sonic weapons',
  ),
  Weapon(
    weaponName: 'TRANQ GUN',
    armorPiercing: 2,
    damageType: 'B',
    damage: 4,
    damageEffect: 'D',
    shots: 10,
    rangeShort: 3,
    rangeMedium: 10,
    rangeLong: 18,
    rangeExtreme: 25,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Pistols',
    mass: 1.500,
    notes:
        'ONLY DELIVERS ITS BD IF THE WEAPON\'S AP (PLUS THE ATTACK\'S MOS ÷ 4, ROUND DOWN) EXCEEDS THE TARGET\'S BAR. OTHERWISE, NO BD IS APPLIED.',
  ),
  Weapon(
    weaponName: 'BUCCANEER GEL GUN',
    armorPiercing: 2,
    damageType: 'B',
    damage: 4,
    damageEffect: 'D',
    shots: 5,
    rangeShort: 3,
    rangeMedium: 10,
    rangeLong: 18,
    rangeExtreme: 25,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 2.500,
    notes:
        'AP 0 VS. BARRIERS/TACTICAL ARMOR; NO RECOIL IN ZERO-G; ON HIT, -2 TO KNOCKDOWN CHECK',
  ),
  Weapon(
    weaponName: 'CERES ARMS CROWDBUSTER',
    armorPiercing: 0,
    damageType: 'S',
    damage: 5,
    damageEffect: 'D',
    rangeShort: 2,
    rangeMedium: 6,
    rangeLong: 10,
    rangeExtreme: 15,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 1.000,
    notes:
        '2PPS, Sonic-based stun weapons are only effective at Atmospheric pressures of Thin or higher; Helmets provide BAR 1 protection vs sonic weapons; Fully-enclosed armor (such as battlesuits and enviro-suits) and earplugs provide BAR 5; Vehicle armor (and full deafness) provide BAR 10 vs sonic weapons',
  ),
  Weapon(
    weaponName: 'RADIUM SNIPER RIFLE',
    armorPiercing: 4,
    damageType: 'S',
    damage: 5,
    damageEffect: 'C',
    shots: 5,
    rangeShort: 93,
    rangeMedium: 350,
    rangeLong: 750,
    rangeExtreme: 1500,
    weaponSkill: 'Small Arms',
    weaponSpecialisation: 'Rifles',
    mass: 12.000,
    notes:
        '10PPS, ON SUCCESSFUL HIT THAT PENETRATES ARMOR, INJECTS TARGET WITH 1 DOSE OF RADIUM POISON (SEE DRUGS AND POISONS, P. 317)',
  ),
];
List<Weapon> support = [
  Weapon(
    weaponName: 'AUTOCANNON, BEARHUNTER',
    armorPiercing: 7,
    damageType: 'B',
    damage: 7,
    damageEffect: 'B',
    shots: 180,
    recoil: -3,
    rangeShort: 14,
    rangeMedium: 60,
    rangeLong: 120,
    rangeExtreme: 200,
    weaponSkill: 'Support Weapons',
    mass: 40.000,
    burst: 30,
    notes: 'CREW: 2; JAM ON FUMBLE',
  ),
  Weapon(
    weaponName: 'AUTOCANNON, SEMI-PORTABLE',
    armorPiercing: 6,
    damageType: 'B',
    damage: 3,
    damageEffect: 'B',
    shots: 200,
    rangeShort: 25,
    rangeMedium: 75,
    rangeLong: 200,
    rangeExtreme: 550,
    weaponSkill: 'Support Weapons',
    mass: 25.000,
    burst: 25,
    recoil: -2,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponName: 'FEDERATED-BARRETT M42B (LT. MACHINE GUN MODE)',
    armorPiercing: 4,
    damageType: 'S',
    damage: 5,
    damageEffect: 'C',
    shots: 5,
    rangeShort: 93,
    rangeMedium: 350,
    rangeLong: 750,
    rangeExtreme: 1500,
    weaponSkill: 'Support Weapons',
    mass: 7.000,
    burst: 15,
    recoil: -2,
    notes:
        'SEE BALLISTIC WEAPONS (P. 266) FOR STANDARD AND CLOSE-IN CONFIGURATIONS',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'MACHINE GUN, LIGHT',
//C/B-B-B/D
    armorPiercing: 5,
    damageType: 'B',
    damage: 3,
    damageEffect: 'B',
    rangeShort: 30,
    rangeMedium: 80,
    rangeLong: 190,
    rangeExtreme: 450,
    shots: 45,
//400/6
//—
    mass: 7.0,
    burst: 15, recoil: -2,
  ),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'MACHINE GUN, PORTABLE',
//C/B-B-B/D
      armorPiercing: 5,
      damageType: 'B',
      damage: 4,
      damageEffect: 'B',
      rangeShort: 30,
      rangeMedium: 85,
      rangeLong: 200,
      rangeExtreme: 460,
      shots: 75,
//1,000/10
//—
      mass: 11.5,
      burst: 15,
      recoil: -2,
      notes: 'ENCUMBERING'),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'MACHINE GUN, SEMI-PORTABLE',
//C/B-B-B/E
    armorPiercing: 5,
    damageType: 'B',
    damage: 4,
    damageEffect: 'B',
    rangeShort: 40,
    rangeMedium: 95,
    rangeLong: 225,
    rangeExtreme: 500,
    shots: 80,
//1,100/10
//—
    mass: 20,
    burst: 20, recoil: -2,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'MACHINE GUN, SUPPORT',
//C/C-C-C/E
    armorPiercing: 5,
    damageType: 'B',
    damage: 5,
    damageEffect: 'B',
    rangeShort: 45,
    rangeMedium: 100,
    rangeLong: 250,
    rangeExtreme: 625,
    shots: 100,
//1,750/50
//—
    mass: 44,
    burst: 20, recoil: -2,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SUPPORT NEEDLER, FIREDRAKE',
//D/X-X-C/F
    armorPiercing: 3,
    damageType: 'B',
    damage: 7,
    damageEffect: 'BCS',
    rangeMedium: 16,
    rangeShort: 35,
    rangeLong: 55,
    rangeExtreme: 80,
    shots: 30,
//500/10
    mass: 25,
//LA
    burst: 10, recoil: -2,
    notes: 'CREW: 2; NEEDLER',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'GRENADE LAUNCHER',
////C/A-B-B/D
    armorPiercing: 3,
    damageType: 'X',
    damage: 10,
    damageEffect: 'A',
    rangeShort: 20,
    rangeMedium: 55,
    rangeLong: 130,
    rangeExtreme: 200,
    shots: 20,
//465/*
//—
    mass: 5.0,
    notes: '—',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'GRENADE LAUNCHER, COMPACT',
//C/B-C-B/E
    armorPiercing: 2,
    damageType: 'X',
    damage: 8,
    damageEffect: 'A',
    rangeShort: 15,
    rangeMedium: 40,
    rangeLong: 90,
    rangeExtreme: 150,
    shots: 1,
//290/*
//—
    mass: 3,
    notes: 'SIMPLE ACTION TO RELOAD',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'GRENADE LAUNCHER, AUTOMATIC',
//C/B-B-B/E
    armorPiercing: 3,
    damageType: 'X',
    damage: 10,
    damageEffect: 'A',
    rangeShort: 20,
    rangeMedium: 45,
    rangeLong: 110,
    rangeExtreme: 180,
    shots: 10,
//975/*
//—
    mass: 12,
    notes: ' ',
    burst: 5,
    recoil: -2,
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'GRENADE LAUNCHER, HEAVY',
//C/X-X-D/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 10,
    damageEffect: 'A',
    rangeShort: 20,
    rangeMedium: 60,
    rangeLong: 150,
    rangeExtreme: 250,
    shots: 20,
//1,500/*
//—
    mass: 15,
    notes: ' ENCUMBERING',
    burst: 5, recoil: -2,
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'GRENADE LAUNCHER, HVY. AUTO',
//D/X-X-D/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 11,
    damageEffect: 'A',
    rangeShort: 25,
    rangeMedium: 65,
    rangeLong: 150,
    rangeExtreme: 240,
    shots: 20,
//4,500/*
//CLAN
    mass: 20,
    notes: 'ENCUMBERING',
    burst: 5, recoil: -2,
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'VLAW',
//C/A-B-B/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 10,
    damageEffect: 'A',
    rangeShort: 35,
    rangeMedium: 150,
    rangeLong: 295,
    rangeExtreme: 450,
    shots: 1,
//75
//—
    mass: 2.2,
    notes: 'CANNOT BE RELOADED',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'LAW',
//C/A-B-B/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 11,
    damageEffect: 'A',
    rangeShort: 55,
    rangeMedium: 200,
    rangeLong: 335,
    rangeExtreme: 560,
    shots: 1,
//350
//—
    mass: 4,
    notes: 'CANNOT BE RELOADED',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'LRM LAUNCHER',
//D/X-X-D/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 10,
    damageEffect: 'A',
    rangeMedium: 400,
    rangeShort: 75,
    rangeLong: 1000,
    rangeExtreme: 2100,
    shots: 1,
//2,000/*
//—
    mass: 30,
    notes: 'ENCUMBERING',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'MRM LAUNCHER',
//D/X-X-E/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 11,
    damageEffect: 'A',
    rangeMedium: 300,
    rangeShort: 65,
    rangeLong: 1100,
    rangeExtreme: 1500,
    shots: 1,
//2,500/*
    mass: 30,
    notes: 'ENCUMBERING',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SRM LAUNCHER (STANDARD)',
//C/B-D-D/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 12,
    damageEffect: 'A',
    rangeMedium: 225,
    rangeShort: 60,
    rangeLong: 425,
    rangeExtreme: 740,
    shots: 2,
//1,500/*
//—
    mass: 30,
    notes: 'ENCUMBERING',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SRM LAUNCHER (LIGHT)',
//C/C-C-C/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 12,
    damageEffect: 'A',
    rangeMedium: 180,
    rangeShort: 55,
    rangeLong: 270,
    rangeExtreme: 475,
    shots: 2,
//1,500/*
//—
    mass: 10,
    notes: '—',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SRM LAUNCHER (HEAVY)',
//C/C-D-D/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 12,
    damageEffect: 'A',
    rangeMedium: 235,
    rangeShort: 74,
    rangeLong: 353,
    rangeExtreme: 530,
    shots: 1,
//3,000/*
//—
    mass: 20,
    notes: 'ENCUMBERING',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'MK 1 LIGHT AA WEAPON',
//D/E-F-D/E
    armorPiercing: 5,
    damageType: 'B',
    damage: 6,
    damageEffect: 'S',
    rangeShort: 40,
    rangeMedium: 160,
    rangeLong: 320,
    rangeExtreme: 650,
    shots: 1,
//1,000,
//—
    mass: 5,
    notes:
        'CANNOT BE RELOADED; +2 TO ATTACK ROLL VS. AIRBORNE TARGETS; –5 VS. ALL OTHERS',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'MK 2 MAN-PORTABLE AA WEAPON',
//D/F-X-D/E
    armorPiercing: 6,
    damageType: 'B',
    damage: 8,
    damageEffect: 'S',
    rangeShort: 60,
    rangeMedium: 360,
    rangeLong: 900,
    rangeExtreme: 1800,
    shots: 4,
//3,500/1,000,
//—
    mass: 35,
    notes:
        'ENCUMBERING; CREW: 2; +2 TO ATTACK ROLL VS. AIRBORNE TARGETS; -5 VS. ALL OTHERS',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'RECOILLESS RIFLE, LIGHT',
//C/B-B-A/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 10,
    damageEffect: 'A',
    rangeMedium: 180,
    rangeShort: 50,
    rangeLong: 375,
    rangeExtreme: 600,
    shots: 1,
//300/*
    mass: 8,
    notes: 'ENCUMBERING; BACK-BLAST 2M',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'RECOILLESS RIFLE, MEDIUM',
//C/B-B-A/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 11,
    damageEffect: 'A',
    rangeShort: 60,
    rangeMedium: 200,
    rangeLong: 390,
    rangeExtreme: 640,
    shots: 1,
//2,000/*
    mass: 32,
    notes: 'CREW: 2; BACK-BLAST 5M',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'RECOILLESS RIFLE, HEAVY',
//C/B-B-A/E
    armorPiercing: 8,
    damageType: 'X',
    damage: 12,
    damageEffect: 'A',
    rangeShort: 70,
    rangeMedium: 225,
    rangeLong: 450,
    rangeExtreme: 700,
    shots: 1,
//4,000/*
    mass: 60,
    notes: 'CREW: 3; BACK-BLAST 10M',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'DRAGONSBANE PULSE LASER',
// E/X-X-D/E
    armorPiercing: 5,
    damageType: 'E',
    damage: 3,
    damageEffect: 'B',
    rangeShort: 60,
    rangeMedium: 230,
    rangeLong: 500,
    rangeExtreme: 1250,
    shots: 15,
//5,000
//DC
    mass: 7,
    burst: 15, recoil: 0,
    notes: 'MUST FIRE FULL burst: AND CANNOT BE RECHARGED',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'HELLBORE ASSAULT LASER',
//E/X-X-E/E
    armorPiercing: 6,
    damageType: 'E',
    damage: 6,
    damageEffect: '',
    rangeShort: 60,
    rangeMedium: 205,
    rangeLong: 465,
    rangeExtreme: 1100,
//shots: 10PPS
//2,500/†
    mass: 10,
    notes: 'ENCUMBERING',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SUPPORT LASER',
//D/C-D-D/E
    armorPiercing: 6,
    damageType: 'E',
    damage: 8,
    damageEffect: '',
    rangeShort: 100,
    rangeMedium: 325,
    rangeLong: 760,
    rangeExtreme: 1500,
//shots:
//10PPS
//10,000/
    mass: 72,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',
    weaponName: 'SUPPORT LASER, SEMI-PORTABLE',
//D/C-D-C/E
    armorPiercing: 5,
    damageType: 'E',
    damage: 7,
    damageEffect: '',
    rangeShort: 80,
    rangeMedium: 300,
    rangeLong: 700,
    rangeExtreme: 1450,
//shots:
//7PPS
//5,000/†
    mass: 40,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SUPPORT LASER, ER (NON-CLAN)',
//E/X-X-E/E
    armorPiercing: 6,
    damageType: 'E',
    damage: 8,
    damageEffect: '',
    rangeShort: 110,
    rangeMedium: 400,
    rangeLong: 800,
    rangeExtreme: 1650,
//shots:
//15PPS
//11,250/†
    mass: 110,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SUPPORT LASER, ER (CLAN)',
//F/X-X-D/E
    armorPiercing: 6,
    damageType: 'E',
    damage: 10,
    damageEffect: '',
    rangeShort: 125,
    rangeMedium: 450,
    rangeLong: 900,
    rangeExtreme: 1700,
//shots: 15PPS,
//11,250/†
//CLAN
    mass: 100,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SUPPORT LASER, ER (CLAN, SEMI-PORTABLE)',
//F/X-X-C/E
    armorPiercing: 5,
    damageType: 'E',
    damage: 8,
    damageEffect: '',
    rangeShort: 100,
    rangeMedium: 350,
    rangeLong: 775,
    rangeExtreme: 1575,
//shots:
//10PPS
//10,000/†
    mass: 25,
    notes: 'CREW: 2',
  ),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'SUPPORT LASER, HEAVY',
//D/D-F-D/E
    armorPiercing: 7,
    damageType: 'E',
    damage: 12,
    damageEffect: '',
    rangeShort: 150,
    rangeMedium: 500,
    rangeLong: 900,
    rangeExtreme: 1900,
//shots: 20PPS,
//40,000/†
//—
    mass: 140,
    notes: 'CREW: 3, RECHARGE: 1 TURN',
  ),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'SUPPORT PULSE LASER',
//E/D-F-D/E
      armorPiercing: 5,
      damageType: 'E',
      damage: 5,
      damageEffect: 'B',
      rangeShort: 85,
      rangeMedium: 310,
      rangeLong: 725,
      rangeExtreme: 1500,
//shots: 7PPS,
//16,000/†
//—
      mass: 150,
      burst: 15,
      recoil: 0,
      notes: 'CREW: 2'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'SUPPORT PULSE LASER, HEAVY',
//E/D-F-E/E
      armorPiercing: 6,
      damageType: 'E',
      damage: 5,
      damageEffect: 'B',
      rangeShort: 120,
      rangeMedium: 425,
      rangeLong: 850,
      rangeExtreme: 1750,
//shots: 8PPS,
//60,000/†
//—
      mass: 300,
      burst: 15,
      recoil: 0,
      notes: 'CREW: 4'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'SUPPORT PULSE LASER, SEMI-PORTABLE',
//F/X-X-D/E
      armorPiercing: 5,
      damageType: 'E',
      damage: 4,
      damageEffect: 'B',
      rangeShort: 70,
      rangeMedium: 250,
      rangeLong: 600,
      rangeExtreme: 1300,
//shots: 6PPS,
//12,500/†
//CLAN
      mass: 40,
      burst: 10,
      notes: 'CREW: 2'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'FLAMER, MAN-PACK',
//C/A-A-A/E
      armorPiercing: 3,
      damageType: 'E',
      damage: 5,
      damageEffect: 'CS',
      rangeShort: 8,
      rangeMedium: 20,
      rangeLong: 35,
      rangeExtreme: 70,
      mass: 15,
      notes: 'ENCUMBERING; INCENDIARY'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'FLAMER, HEAVY',
//C/A-B-B/E
      armorPiercing: 3,
      damageType: 'E',
      damage: 7,
      damageEffect: 'CS',
      rangeShort: 8,
      rangeMedium: 20,
      rangeLong: 35,
      rangeExtreme: 70,
      shots: 3,
//200/200
      mass: 25,
      notes: 'INCENDIARY; CREW: 2'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'PARTICLE CANNON, SEMI-PORTABLE',
//D/C-F-D/E
      armorPiercing: 4,
      damageType: 'E',
      damage: 8,
      damageEffect: 'S',
      rangeShort: 60,
      rangeMedium: 225,
      rangeLong: 475,
      rangeExtreme: 1200,
//shots: 6PPS,
//7,000/†
//—
      mass: 40,
      notes: 'CREW: 2; RECHARGE: 1 TURN'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'PARTICLE CANNON, SUPPORT',
//D/C-F-C/E
      armorPiercing: 5,
      damageType: 'E',
      damage: 14,
      damageEffect: 'S',
      rangeShort: 75,
      rangeMedium: 275,
      rangeLong: 650,
      rangeExtreme: 1400,
//shots: 10PPS
//45,000/†
      mass: 1800,
      notes: 'CREW: 5; RECHARGE: 2 TURNS'),
  Weapon(
    weaponSkill: 'Support Weapons',

    weaponName: 'PLASMA RIFLE, MAN-PORTABLE',
//E/X-X-D/F
    armorPiercing: 5,
    damageType: 'E',
    damage: 10,
    damageEffect: 'CS',
    rangeShort: 60,
    rangeMedium: 250,
    rangeLong: 500,
    rangeExtreme: 1000,
//shots: 10, 5PPS
//7,500/10‡
    mass: 30,
    notes: 'ENCUMBERING, INCENDIARY',
  ),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'TAG, LIGHT (MAN-PORTABLE)',
//E/F-X-E/D
      armorPiercing: 0,
      damageType: 'E',
      damage: 0,
      damageEffect: '',
      rangeShort: 150,
      rangeMedium: 500,
      rangeLong: 950,
      rangeExtreme: 1900,
//shots: 5PPS
//40,000/†
      mass: 20,
      notes: 'ENCUMBERING'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'DAVID LIGHT GAUSS RIFLE',
//E/X-X-E/E
      armorPiercing: 5,
      damageType: 'B',
      damage: 5,
      damageEffect: '',
      rangeShort: 90,
      rangeMedium: 330,
      rangeLong: 745,
      rangeExtreme: 1535,
      shots: 8,
//6,000/20†
      mass: 18,
      burst: 4,
      recoil: -1,
      notes: 'ENCUMBERING'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'GRAND MAULER GAUSS CANNON',
//E/X-X-D/E
      armorPiercing: 6,
      damageType: 'B',
      damage: 6,
      damageEffect: '',
      rangeShort: 45,
      rangeMedium: 120,
      rangeLong: 375,
      rangeExtreme: 1000,
//shots: 5, 6 PPS
//5,000/5†
      mass: 14,
      notes: 'ENCUMBERING'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'KING DAVID LIGHT GAUSS RIFLE',
//E/X-X-E/E
      armorPiercing: 6,
      damageType: 'B',
      damage: 5,
      damageEffect: '',
      rangeShort: 100,
      rangeMedium: 350,
      rangeLong: 775,
      rangeExtreme: 1575,
//shots: 80, 8 PPS
//8,000/200†
      mass: 30,
      burst: 5,
      recoil: -1,
      notes: 'CREW: 2'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'MAGSHOT GAUSS RIFLE',
//E/X-X-E/F
      armorPiercing: 6,
      damageType: 'B',
      damage: 7,
      damageEffect: '',
      rangeShort: 70,
      rangeMedium: 280,
      rangeLong: 600,
      rangeExtreme: 1250,
//shots: 20, 3 PPS
//8,500/10†
      mass: 45,
      notes: 'CREW: 2'),
  Weapon(
      weaponSkill: 'Support Weapons',
      weaponName: 'TSUNAMI HEAVY GAUSS RIFLE',
//E/X-X-D/E
      armorPiercing: 6,
      damageType: 'B',
      damage: 6,
      damageEffect: '',
      rangeShort: 45,
      rangeMedium: 135,
      rangeLong: 400,
      rangeExtreme: 1070,
//shots: 5, 8 PPS
//5,500/5†
      mass: 12.5,
      notes: 'ENCUMBERING'),
];

List<Weapon> battleArmorWeapons = [
//As with vehicular units, battle armor may fire one, some or all of their weapons as a single Simple Action.
//However, ranged battle armor weapon attacks and battle armor melee attacks are considered two separate Simple Actions
//in a tactical combat turn.

  Weapon(
    weaponName: 'David Light Gauss Rifle', // 3,5,8,11
    armorPiercing: 6,
    damageType: 'B',
    damage: 5,
    damageEffect: '',
    rangeShort: 90,
    rangeMedium: 150,
    rangeLong: 240,
    rangeExtreme: 330,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 15',
  ),
  Weapon(
    weaponName: 'King David Light Gauss Rifle', // 3,6,9,12
    armorPiercing: 8,
    damageType: 'B',
    damage: 7,
    damageEffect: '',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 15',
  ),
  Weapon(
    weaponName: 'MagShot Gauss Rifle', // 3,6,9
    armorPiercing: 6,
    damageType: 'B',
    damage: 7,
    damageEffect: '',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 10',
  ),
  Weapon(
    weaponName: 'Grand Mauler/Tsunami Gauss Rifle', //2,4,5,6
    armorPiercing: 6,
    damageType: 'B',
    damage: 6,
    damageEffect: '',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 150,
    rangeExtreme: 180,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 5',
  ),
  Weapon(
    weaponName: 'Anti-Personnel (AP) Gauss Rifle', //3,6,9,12
    armorPiercing: 7,
    damageType: 'B',
    damage: 6,
    damageEffect: 'BS',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA',
    burst: 45,
    recoil: 0,
    notes: 'Bursts: 50',
  ),
  Weapon(
    weaponName: 'Micro Grenade Launcher', // 1,2,x,x
    armorPiercing: 5,
    damageType: 'X',
    damage: 8,
    damageEffect: 'S',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 61,
    rangeExtreme: 62,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20, Ordnance Type: B',
  ),
  Weapon(
    weaponName: 'Grenade/Heavy Grenade Launcher', //1,2,3,
    armorPiercing: 6,
    damageType: 'X',
    damage: 10,
    damageEffect: 'S',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20, Ordnance Type: C',
  ),
  Weapon(
    weaponName: 'Light Machine Gun', //2,4,6
    armorPiercing: 6,
    damageType: 'B',
    damage: 5,
    damageEffect: '',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    burst: 20, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 50',
  ),
  Weapon(
    weaponName: 'Machine Gun', // 1,2,3
    armorPiercing: 7,
    damageType: 'B',
    damage: 6,
    damageEffect: 'B',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    burst: 30, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 50',
  ),
  Weapon(
    weaponName: 'Heavy Machine Gun', // 1,2,
    armorPiercing: 8,
    damageType: 'B',
    damage: 6,
    damageEffect: 'B',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 61,
    rangeExtreme: 62,
    burst: 60, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 50',
  ),
  Weapon(
    weaponName: '“Bearhunter” Autocannon', //0,1,2,
    armorPiercing: 9,
    damageType: 'B',
    damage: 8,
    damageEffect: 'B',
    rangeShort: 1,
    rangeMedium: 30,
    rangeLong: 60,
    rangeExtreme: 61,
    burst: 90, recoil: -1,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 20',
  ),
  Weapon(
    weaponName: 'Light Mortar', //1,2,3
    armorPiercing: 6,
    damageType: 'X',
    damage: 11,
    damageEffect: 'AS',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20, Ordnance Type: D',
  ),
  Weapon(
    weaponName: 'Heavy Mortar', //2,4,6
    armorPiercing: 6,
    damageType: 'X',
    damage: 12,
    damageEffect: 'AS',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 40, Ordnance Type: E',
  ),
  Weapon(
    weaponName: 'Light Recoilless Rifle', //2,4,6
    armorPiercing: 6,
    damageType: 'X',
    damage: 10,
    damageEffect: 'S',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20, Ordnance Type: C',
  ),
  Weapon(
    weaponName: 'Medium Recoilless Rifle', //2,4,6,
    armorPiercing: 6,
    damageType: 'X',
    damage: 11,
    damageEffect: 'S',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20, Ordnance Type: D',
  ),
  Weapon(
    weaponName: 'Heavy Recoilless Rifle', //3,5,7,
    armorPiercing: 6,
    damageType: 'X',
    damage: 12,
    damageEffect: 'S',
    rangeShort: 90,
    rangeMedium: 150,
    rangeLong: 210,
    rangeExtreme: 270,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 20, Ordnance Type: E',
  ),
  Weapon(
    weaponName: 'Flamer', //1,2,3
    armorPiercing: 3,
    damageType: 'E',
    damage: 7,
    damageEffect: 'BCS',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    burst: 90, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 10',
  ),
  Weapon(
    weaponName: 'Support PPC', //2,5,7
    armorPiercing: 5,
    damageType: 'E',
    damage: 13,
    damageEffect: 'S',
    rangeShort: 60,
    rangeMedium: 150,
    rangeLong: 210,
    rangeExtreme: 270,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 15',
  ),
  Weapon(
    weaponName: 'Plasma Rifle', // 2,4,6
    armorPiercing: 5,
    damageType: 'E',
    damage: 10,
    damageEffect: 'CS',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20',
  ),
  Weapon(
    weaponName: 'Firedrake Support Needler', // 1,2,3
    armorPiercing: 3,
    damageType: 'B',
    damage: 6,
    damageEffect: 'BCS',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    burst: 50, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 30, ',
  ),
  Weapon(
    weaponName: 'Small Laser', // 1,2,3,
    armorPiercing: 6,
    damageType: 'E',
    damage: 8,
    damageEffect: '',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 30',
  ),
  Weapon(
    weaponName: 'Medium Laser', //3,6,9
    armorPiercing: 7,
    damageType: 'E',
    damage: 12,
    damageEffect: '',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 30',
  ),
  Weapon(
    weaponName: 'ER Micro Laser', // 1,2,4,
    armorPiercing: 5,
    damageType: 'E',
    damage: 8,
    damageEffect: '',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 120,
    rangeExtreme: 150,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 30',
  ),
  Weapon(
    weaponName: 'ER Small Laser', //2,4,5,
    armorPiercing: 6,
    damageType: 'E',
    damage: 8,
    damageEffect: '',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 150,
    rangeExtreme: 180,
    weaponSkill: 'Gunnery / BA', notes: ' Shots: 20',
  ),
  Weapon(
    weaponName: 'ER Small Laser (Clan)', //2,4,6,
    armorPiercing: 6,
    damageType: 'E',
    damage: 10,
    damageEffect: '',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    weaponSkill: 'Gunnery / BA', notes: ' Shots: 20',
  ),
  Weapon(
    weaponName: 'ER Medium Laser', //4,8,12
    armorPiercing: 7,
    damageType: 'E',
    damage: 10,
    damageEffect: '',
    rangeShort: 120,
    rangeMedium: 240,
    rangeLong: 360,
    rangeExtreme: 480,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 20',
  ),
  Weapon(
    weaponName: 'ER Medium Laser (Clan)', //5,10,15
    armorPiercing: 7,
    damageType: 'E',
    damage: 12,
    damageEffect: '',
    rangeShort: 150,
    rangeMedium: 300,
    rangeLong: 450,
    rangeExtreme: 600,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20',
  ),
  Weapon(
    weaponName: 'Micro Pulse Laser', //1,2,3
    armorPiercing: 5,
    damageType: 'E',
    damage: 4,
    damageEffect: 'B',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    burst: 20, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 17',
  ),
  Weapon(
    weaponName: 'Small Pulse Laser', //2,4,6,
    armorPiercing: 5,
    damageType: 'E',
    damage: 5,
    damageEffect: 'B',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    burst: 50, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 14',
  ),
  Weapon(
    weaponName: 'Medium Pulse Laser', //2,4,6
    armorPiercing: 6,
    damageType: 'E',
    damage: 7,
    damageEffect: 'B',
    rangeShort: 60,
    rangeMedium: 120,
    rangeLong: 180,
    rangeExtreme: 240,
    burst: 35, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 12',
  ),
  Weapon(
    weaponName: 'Medium Pulse Laser (Clan)', //4,8,12
    armorPiercing: 6,
    damageType: 'E',
    damage: 9,
    damageEffect: 'B',
    rangeShort: 120,
    rangeMedium: 240,
    rangeLong: 360,
    rangeExtreme: 480,
    burst: 35, recoil: 0,
    weaponSkill: 'Gunnery / BA', notes: 'Bursts: 12',
  ),

  Weapon(
    weaponName: 'Heavy Small Laser', //1,2,3
    armorPiercing: 6,
    damageType: 'E',
    damage: 10,
    damageEffect: '',
    rangeShort: 30,
    rangeMedium: 60,
    rangeLong: 90,
    rangeExtreme: 120,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20, -1 to attack roll',
  ),

  Weapon(
    weaponName: 'Heavy Medium Laser', //3,6,9
    armorPiercing: 7,
    damageType: 'E',
    damage: 14,
    damageEffect: '',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA', notes: 'Shots: 20, -1 to attack roll',
  ),

  Weapon(
    weaponName: 'SRM 2', //3,6,9
    armorPiercing: 6,
    damageType: 'X',
    damage: 12,
    damageEffect: 'S',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 1 per Tube (4 total); Ordnance Type: E',
  ),

  Weapon(
    weaponName: 'Advanced SRM // 4,8,12 (clan) 2', //3,6,9
    armorPiercing: 6,
    damageType: 'X',
    damage: 12,
    damageEffect: 'S',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 1 per Tube (4 total); Ordnance Type: E',
  ),

  Weapon(
    weaponName: 'Streak SRM // 4,8,12 (clan) 22', //3,6,9
    armorPiercing: 6,
    damageType: 'X',
    damage: 12,
    damageEffect: 'S',
    rangeShort: 90,
    rangeMedium: 180,
    rangeLong: 270,
    rangeExtreme: 360,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 1 per Tube (4 total); Ordnance Type: E',
  ),

  Weapon(
    weaponName: 'MRM', // 3,8,15
    armorPiercing: 6,
    damageType: 'X',
    damage: 11,
    damageEffect: 'S',
    rangeShort: 90,
    rangeMedium: 240,
    rangeLong: 450,
    rangeExtreme: 600,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 1 per Tube (4 Total); Ordnance Type: D',
  ),

  Weapon(
    weaponName: 'Rocket Launcher', // 3,7,12
    armorPiercing: 5,
    damageType: 'X',
    damage: 8,
    damageEffect: 'S',
    rangeShort: 90,
    rangeMedium: 210,
    rangeLong: 360,
    rangeExtreme: 450,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 1 per Tube (4 Total); Ordnance Type: C',
  ),

  Weapon(
    weaponName: 'LRM', // 7,14,21
    armorPiercing: 6,
    damageType: 'X',
    damage: 10,
    damageEffect: 'S',
    rangeShort: 210,
    rangeMedium: 420,
    rangeLong: 630,
    rangeExtreme: 900,
    weaponSkill: 'Gunnery / BA',
    notes: 'Shots: 1 per Tube (4 Total); Ordnance Type: D',
  ),
];

/*


weaponSkill: 'Artillery',
MORTAR, LIGHT
B/A-A-A/D
(D)
40/100/250/565
1
1,400/*
—
50 KG/2 KG
CREW: 2; INDIRECT; MINIMUM RANGE: 40**

MORTAR, HEAVY
B/A-A-A/D
(E)
100/180/400/900
1
5,000/*
—
220 KG/4 KG
CREW: 3; INDIRECT; MINIMUM RANGE:100**
  


SKILL: THROWN WEAPONS
ITEM
EQUIPMENT RATINGS
AP/BD
RANGE
SHOTS
COST/ RELOAD
AFF
MASS
NOTES



GRENADE, MICRO
C/B-C-C/E
(A)
STR X 1/2/3/4
1
2
—
200 G
INDIRECT



GRENADE, MINI
C/B-B-B/E
(B)
STR X 1/2/3/4
1
10
—
450 G
INDIRECT



GRENADE
C/A-A-A/E
(C)
STR X 1/2/3/4
1
20
—
600 G
INDIRECT



GRENADE, ROCKET- ASSISTED
C/X-X-D/E
5X/10A
STR X 1/2/3/4
1
50
—
600 G
INDIRECT; –2 TO ATTACK; RANGE X5 AND BD –2 IN ROCKET- ASSISTED MODE




MINE, ACTIVE
E/X-X-D/E
(D)
—
—
1,000
CC
5 KG
–4 TO DETONATION CHECK VS. JUMPING UNITS OR HOVERCRAFT IMMEDIATELY OVERHEAD



MINE, COMMAND- DETONATED
C/B-B-B/E
(E)
—
—
75
—
600 G
WILL NOT DETONATE UNLESS TRIGGERED BY FRIENDLY UNIT WITH WORKING COMMS.



MINE, STANDARD
B/A-A-A/E
(E)
—
—
50
—
500 G
+4 TO DETONATION CHECK VS. HOVERCRAFT; MAY NOT ATTACK JUMPING UNITS OVERHEAD



MINE, VIBRABOMB
D/B-D-C/E
(E)
—
—
500
—
1 KG
TRIGGERED BY TONNAGE SETTING (SEE P. 209, TACTICAL OPERATIONS)



SEA MINES
*
*
—
—
X2
—
X1
CAN BE DEPLOYED IN WATER UP TO 72 METERS DEEP.
LAND MINES
*
*
—
—
X1
—
X1
CAN BE DEPLOYED ON LAND OR UNDERWATER (ON THE FLOOR OF THE WATER FEATURE) TO A MAX DEPTH OF 15 METERS




C8, BLASTING BLOCK
D/B-B-B/D
7X/10A
—
1
50
—
1 KG
–4AP/–4BD PER METER



C8, SATCHEL CHARGE
D/B-D-C/E
8X/12A
STR X 0.5/1/1.5/2
1
210
—
4.5 KG
–2AP/–2BD PER METER; RANGE APPLIES WHEN THROWN AS A GRENADE



DEMOLITION KIT
C/A-C-B/D
—
—
12
200
—
2 KG
USED TO RIG UP TO 12 EXPLOSIVES FOR REMOTE OR TIMED EXPLOSIVES; +1 TO DEMOLITIONS ROLL TO RIG EXPLOSIVES



PENTAGLYCERINE
D/C-E-D/D
7X/10A
—
1
150

200 G
—
–2AP/–2BD PER METER
*/*/*/
