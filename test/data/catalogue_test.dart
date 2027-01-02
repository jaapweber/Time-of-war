import 'package:flutter_test/flutter_test.dart';
import 'package:timeofwar/data/armor.dart';
import 'package:timeofwar/data/catalogue_sync.dart';
import 'package:timeofwar/data/vehicles.dart';
import 'package:timeofwar/data/weapons.dart';
import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/models/vehicle.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/condition_rules.dart';

import '../support/characters.dart';

Weapon weapon(String name) =>
    listofWeapons.firstWhere((w) => w.weaponName == name);

String stats(Weapon w) =>
    '${w.armorPiercing}${w.damageType}/${w.damage}${w.damageEffect ?? ''}';

void main() {
  test('flechette and Gauss weapons follow the third printing (#64)', () {
    expect(stats(weapon('NEEDLER PISTOL')), '2B/5S');
    expect(weapon('NEEDLER PISTOL').burst, isNull);
    expect(stats(weapon('NEEDLER PISTOL (HOLD-OUT)')), '2B/5S');
    expect(stats(weapon('COMBAT SHOTGUN')), '3B/5S');
    expect(stats(weapon('GAUSS SUBMACHINE GUN')), '5B/4B');
    expect(weapon('PULSE LASER RIFLE, CLAN').rangeExtreme, 800);
    expect(stats(weapon('PUMP SHOTGUN')), '1B/6S');
    expect(stats(weapon('PUMP SHOTGUN (SAWED-OFF)')), '1B/6S');
    expect(stats(weapon('M&G FLECHETTE RIFLE')), '1B/4BS');
  });

  test('weapon errata v4.0 (#77)', () {
    expect(weapon('GRENADE LAUNCHER').shots, 10);
    expect(weapon('GRENADE LAUNCHER, AUTOMATIC').shots, 20);
    expect(weapon('SRM LAUNCHER (LIGHT)').shots, 1);
    expect(weapon('SRM LAUNCHER (HEAVY)').shots, 2);
    expect(weapon('NEURAL LASH').rangeShort, 2);
    expect(weapon('VIBROSWORD, CLAN').mass, 4);
    expect(weapon('FEDERATED-BARRETT M42B (Close-in)').burst, 10);
    expect(
      weapon('MK 2 MAN-PORTABLE AA WEAPON').notes,
      isNot(contains('ENCUMBERING')),
    );
    expect(stats(weapon('Light Machine Gun')), '6B/5B');
  });

  test('vehicle errata v4.0 (#78)', () {
    List<int> armor(String name) {
      final v = vehicleCatalogue.firstWhere((v) => v.name.startsWith(name));
      return [
        v.armor[VehicleSide.front]!,
        v.armor[VehicleSide.side]!,
        v.armor[VehicleSide.rear]!,
        v.bar,
      ];
    }

    expect(armor('Crimson Streak'), [2, 2, 1, 8]);
    expect(armor('Air Car'), [2, 1, 2, 3]);
    expect(armor('Feicui'), [3, 1, 1, 3]);
    expect(armor('Hurricane'), [2, 1, 1, 2]);
    expect(armor('Jeep'), [2, 2, 1, 5]);
    expect(armor('Jet Sled'), [1, 1, 1, 2]);
    expect(armor('Atlantia'), [25, 16, 10, 3]);
  });

  test('armor data (#79)', () {
    final suit = findArmorFromData('COMBAT SPACE SUIT');
    expect(
      [suit.melee, suit.ballistic, suit.energy, suit.explosive],
      [1, 5, 1, 3],
    );
    final vest = findArmorFromData('Concealed Flak Vest');
    expect([vest.melee, vest.ballistic, vest.energy, vest.explosive], [1, 4, 1, 2]);
    expect(vest.mass, closeTo(2.1, 0.001));
    expect(listofarmor.map((a) => a.name), contains('SNEAK SUIT, ECM'));
    expect(listofarmor.map((a) => a.name), isNot(contains('Fed Suns Elite JACKET')));
  });

  test('saved copies get corrected values but keep ammo and wear', () {
    final person = character(
      'Old save',
      weapons: [
        weapon('COMBAT SHOTGUN').copy()
          ..damage = 4
          ..shots = 3,
        pistol(),
      ],
      armor: [
        findArmorFromData('COMBAT SPACE SUIT').copy()
          ..melee = 2
          ..ballistic = 2
          ..energy = 3
          ..explosive = 1,
        findArmorFromData('Flak Vest').copy()
          ..ballistic = 2
          ..mass = null,
      ],
    );
    syncWithCatalogue(person);
    expect(stats(person.weapons[0]), '3B/5S');
    expect(person.weapons[0].shots, 3);
    expect(person.weapons[1].weaponName, 'TEST PISTOL');
    expect(person.armor[0].ballistic, 5);
    expect(person.armor[1].ballistic, 2);
    expect(person.armor[1].mass, 2.8);
  });

  test('a saved Laser gunnery specialty loads as Energy (#91)', () {
    final json = skill("Gunnery / 'Mech (Laser)", 3).toJson();
    expect(Skill.fromJson(json).skillName, "Gunnery / 'Mech (Energy)");
  });

  test('target movement bands (p. 178, #72)', () {
    const bands = {
      9: 0, 10: -1, 45: -1, 46: -2, 75: -2, 76: -3, 105: -3, //
      106: -4, 150: -4, 151: -5,
    };
    bands.forEach(
      (moved, modifier) =>
          expect(CombatCalculator.targetMovementModifier(moved), modifier),
    );
  });

  test('Toughness drops a half point of Fatigue (errata for p. 189, #76)', () {
    final tough = character('Tough', traits: ['Toughness']);
    expect(ConditionRules.continuousFatigue(tough, 1), 0);
    expect(ConditionRules.continuousFatigue(tough, 3), 1);
  });
}
