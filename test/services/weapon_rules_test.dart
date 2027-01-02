import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/data/weapons.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/weapon_rules.dart';
import 'package:timeofwar/utils/MoSandEffect.dart';
import 'package:timeofwar/utils/TakePersonalDamage.dart';

import '../support/characters.dart';

void main() {
  Weapon catalogue(String name) => findWeaponFromData(name);

  group('which weapons attack at a distance (#54)', () {
    for (final (name, ranged) in [
      ('AUTO-PISTOL', true),
      ('SWORD', false),
      ('KNIFE, THROWING', true),
      ('GRENADE', true),
      ('MINE, ACTIVE', false),
      ('C8, SATCHEL CHARGE', true),
    ]) {
      test(name, () => expect(WeaponRules.isRanged(catalogue(name)), ranged));
    }

    test('every ranged weapon in the catalogue has ranges', () {
      final person = character('A');
      for (final weapon in listofWeapons.where(WeaponRules.isRanged)) {
        expect(
          WeaponRules.rangesFor(person, weapon),
          isNotNull,
          reason: weapon.weaponName,
        );
      }
    });
  });

  group('thrown ranges follow the thrower (#56)', () {
    final weak = character('Weak', scores: {'STR': 3, 'DEX': 4});
    final strong = character('Strong', scores: {'STR': 7, 'DEX': 6});
    for (final (name, weakRanges, strongRanges) in [
      ('KNIFE, THROWING', [7, 14, 21, 28], [13, 26, 39, 52]),
      ('DART', [3, 7, 10, 14], [6, 13, 19, 26]),
      ('SPEAR', [14, 28, 42, 56], [26, 52, 78, 104]),
      ('SHURIKEN', [7, 14, 21, 42], [13, 26, 39, 78]),
      ('GRENADE', [3, 6, 9, 12], [7, 14, 21, 28]),
      ('C8, SATCHEL CHARGE', [1, 3, 4, 6], [3, 7, 10, 14]),
    ]) {
      test(name, () {
        List<int> ranges(Person person) {
          final r = WeaponRules.rangesFor(person, catalogue(name))!;
          return [r.short, r.medium, r.long, r.extreme];
        }

        expect(ranges(weak), weakRanges);
        expect(ranges(strong), strongRanges);
      });
    }
  });

  test('beyond Extreme range is out of range (p. 171)', () {
    const ranges = (short: 5, medium: 20, long: 45, extreme: 105);
    RangeBand band(int meters) => WeaponRules.bandFor(meters, ranges);
    expect(band(1), RangeBand.pointBlank);
    expect(band(5), RangeBand.short);
    expect(band(6), RangeBand.medium);
    expect(band(45), RangeBand.long);
    expect(band(105), RangeBand.extreme);
    expect(band(106), RangeBand.outOfRange);
  });

  test('ammo per fire mode (pp. 173-175)', () {
    int used(FireMode mode, int shots) =>
        WeaponRules.shotsUsed(mode, shots: shots, burstRating: 10);
    expect(used(FireMode.single, 7), 1);
    expect(used(FireMode.controlled, 2), 2);
    expect(used(FireMode.controlled, 3), 3);
    expect(used(FireMode.burst, 7), 7);
    expect(used(FireMode.suppression, 1), 20);
  });

  group('to-hit', () {
    RangedToHitResult shoot({
      FireMode mode = FireMode.single,
      int recoil = 0,
      bool aimed = false,
      int shotsPerMeter = 1,
      int range = 5,
      String cover = 'none',
      String los = 'direct',
      String? notes,
    }) => CombatCalculator.calculateRangedToHitModifiers(
      attacker: character(
        'A',
        skills: [skill('Small Arms', 4)],
        weapons: [
          pistol()
            ..damageEffect = 'B'
            ..burst = 10
            ..recoil = recoil
            ..notes = notes,
        ],
      ),
      selectedWeaponIndex: 0,
      range: range,
      moveAttacker: 'Stand',
      defenderCover: cover,
      lineOfFire: false,
      aimed: aimed,
      hitLocation: aimed ? 'Chest' : 'Location',
      offhand: false,
      vsMelee: false,
      secondTarget: false,
      friendlyInMelee: false,
      fromBehind: false,
      fireMode: mode,
      shotsPerMeter: shotsPerMeter,
      defenderTN: 0,
      skillModifiers: 0,
      carefulAim: 0,
      losMode: los,
    );

    test('Controlled Burst: Recoil, and -1 only when aimed (#44)', () {
      int total(int recoil, bool aimed) => shoot(
        mode: FireMode.controlled,
        recoil: recoil,
        aimed: aimed,
      ).totalModifier;
      expect(total(0, false), 4);
      expect(total(-2, false), 2);
      expect(total(0, true), 4 - 2 - 1); // Chest -2
      expect(total(-2, true), 4 - 2 - 1 - 2);
    });

    test('the Gunther MP-20 example (p. 173) has -1 in a burst', () {
      expect(shoot(mode: FireMode.burst, recoil: -1).totalModifier, 3);
      expect(shoot(recoil: -1).totalModifier, 4);
    });

    test('Suppression: -6 plus shots per meter plus Recoil (p. 174)', () {
      int total(int perMeter) => shoot(
        mode: FireMode.suppression,
        shotsPerMeter: perMeter,
      ).totalModifier;
      expect(total(1), 4 - 5);
      expect(total(5), 4 - 1);
    });

    test('out of range never turns into a bonus (#56)', () {
      expect(shoot(range: 105).totalModifier, 4 - 6);
      final far = shoot(range: 106);
      expect(far.isOutOfRange, isTrue);
      expect(far.totalModifier, 4);
    });

    test('indirect fire replaces cover (p. 174)', () {
      expect(
        shoot(cover: 'heavy', los: 'indirect_no_spotter').totalModifier,
        4 - 4,
      );
      expect(
        shoot(cover: 'heavy', los: 'indirect_spotter').totalModifier,
        4 - 2,
      );
    });

    test('attack modifiers in the weapon notes count', () {
      expect(shoot(notes: '+1 TO ATTACK ROLL').totalModifier, 5);
      expect(shoot(notes: '–1 TO ATTACK ROLL, JOF').totalModifier, 3);
    });
  });

  test('area-effect damage drops by 1 AP and BD per meter (p. 179)', () {
    final damage = modifyDamageForMoSandEffect(
      Damage(4, 'X', 12, 'A', 0, -3, '', 0),
      3,
    );
    expect(damage.armorPiercing, 1);
    expect(damage.damage, 9);
  });

  group('Special damage against battle armor (#38)', () {
    Armor suit() => Armor(
      name: 'Chest',
      type: 'Battle Armor',
      melee: 7,
      ballistic: 7,
      energy: 6,
      explosive: 6,
      integrity: 5,
      chest: true,
    );
    (int integrity, int damage) against(Damage damage) {
      final result = damageBattleArmor(suit(), damage);
      return (
        (result[0] as Armor).integrity!,
        (result[1] as Damage).damage,
      );
    }

    Damage special(SpecialDamage kind, int ap, int bd, String effect) =>
        Damage(ap, 'S', bd, effect, 0, 0, '', 0, special: kind);

    test('catalogue weapons are recognised', () {
      SpecialDamage? kind(String name) =>
          WeaponRules.specialDamageOf(catalogue(name));
      expect(kind('SONIC STUNNER'), SpecialDamage.sonic);
      expect(kind('CERES ARMS CROWDBUSTER'), SpecialDamage.sonic);
      expect(kind('RADIUM SNIPER RIFLE'), SpecialDamage.radium);
      expect(kind('AUTO-PISTOL'), isNull);
    });

    test('sonic: 6 points minus BAR 5 leaves 1 Fatigue', () {
      expect(against(special(SpecialDamage.sonic, 0, 6, 'D')), (5, 1));
      expect(against(special(SpecialDamage.sonic, 0, 4, 'D')), (5, 0));
    });
    test('flash, gas and stun do nothing', () {
      expect(against(special(SpecialDamage.flash, 7, 6, 'AD')), (5, 0));
      expect(against(special(SpecialDamage.gas, 1, 5, 'ACD')), (5, 0));
      expect(against(special(SpecialDamage.stun, 1, 14, 'AD')), (5, 0));
    });
    test('radium uses the Ballistic BAR and the normal rules', () {
      // 4S/17 against BAR 7: 14 left, 14 / 7 = 2 points, 1 to the wearer.
      expect(against(special(SpecialDamage.radium, 4, 17, 'C')), (3, 1));
      expect(against(special(SpecialDamage.radium, 4, 5, 'C')), (5, 0));
    });
  });
}
