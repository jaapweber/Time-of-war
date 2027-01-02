import 'dart:math';

import '../data/weapons.dart';
import '../models/person.dart';
import '../models/weapon.dart';
import 'combat_calculator.dart';

/// Short, Medium, Long and Extreme range in meters.
typedef WeaponRanges = ({int short, int medium, int long, int extreme});

enum RangeBand {
  pointBlank('Point-Blank', 1),
  short('Short', 0),
  medium('Medium', -2),
  long('Long', -4),
  extreme('Extreme', -6),
  outOfRange('Out of range', 0);

  final String label;
  final int modifier;
  const RangeBand(this.label, this.modifier);
}

enum FireMode {
  single('Single'),
  controlled('Controlled'),
  burst('Burst'),
  suppression('Suppression');

  final String label;
  const FireMode(this.label);
}

/// What kind of Special (`S`) attack this is; each has its own rule against
/// battle armor (pp. 186, 269, 282-284, 318).
enum SpecialDamage { sonic, flash, gas, stun, radium }

class WeaponRules {
  static String _notes(Weapon weapon) => (weapon.notes ?? '').toUpperCase();

  /// Demolition charges that may also be thrown as a grenade.
  static bool _isThrowableCharge(Weapon weapon) =>
      weapon.weaponSkill == 'Demolitions' &&
      _notes(weapon).contains('THROWN AS GRENADE');

  /// Whether the weapon can attack at a distance. Mines and charges are
  /// placed, not fired.
  static bool isRanged(Weapon weapon) => switch (weapon.weaponSkill) {
    'Melee Weapons' || 'Martial Arts' => false,
    'Demolitions' => _isThrowableCharge(weapon),
    _ => true,
  };

  /// Ranges in meters, or `null` for a weapon without any. Thrown weapons
  /// depend on the thrower: STR + DEX, or only STR for grenades.
  static WeaponRanges? rangesFor(Person person, Weapon weapon) {
    final str = CombatCalculator.attributeScore(person, 'STR');
    final dex = CombatCalculator.attributeScore(person, 'DEX');
    final notes = _notes(weapon);

    if (_isThrowableCharge(weapon)) {
      // STR x 0.5/1/1.5/2, rounded down.
      return (short: str ~/ 2, medium: str, long: str * 3 ~/ 2, extreme: str * 2);
    }
    if (weapon.weaponSkill == 'Thrown Weapons') {
      if (RegExp(r'RANGE:?\s*STR X').hasMatch(notes)) {
        return (short: str, medium: str * 2, long: str * 3, extreme: str * 4);
      }
      int step(int multiplier) {
        final meters = (str + dex) * multiplier;
        if (notes.contains('HALF THROWN')) return meters ~/ 2;
        if (notes.contains('DOUBLE THROWN')) return meters * 2;
        return meters;
      }

      return (
        short: step(1),
        medium: step(2),
        long: step(3),
        extreme: notes.contains('EXTREME RANGE = 6X') ? step(6) : step(4),
      );
    }

    final medium = weapon.rangeMedium;
    final long = weapon.rangeLong;
    final extreme = weapon.rangeExtreme;
    if (!isRanged(weapon) || medium == null || long == null) return null;
    return (
      short: weapon.rangeShort,
      medium: medium,
      long: long,
      extreme: extreme ?? long,
    );
  }

  /// Range modifiers (pp. 171, 178). Beyond Extreme no attack is allowed.
  static RangeBand bandFor(int distance, WeaponRanges? ranges) {
    if (ranges == null) {
      return distance <= 1 ? RangeBand.pointBlank : RangeBand.outOfRange;
    }
    if (distance <= 1) return RangeBand.pointBlank;
    if (distance <= ranges.short) return RangeBand.short;
    if (distance <= ranges.medium) return RangeBand.medium;
    if (distance <= ranges.long) return RangeBand.long;
    if (distance <= ranges.extreme) return RangeBand.extreme;
    return RangeBand.outOfRange;
  }

  static String _plainNotes(Weapon weapon) =>
      _notes(weapon).replaceAll('–', '-');

  /// The modifier for [band], which some weapons have of their own.
  static int rangeModifier(Weapon weapon, RangeBand band) {
    final own = RegExp(
      r'RANGE MODIFIERS:\s*([+-]\d+)/([+-]\d+)/([+-]\d+)/([+-]\d+)',
    ).firstMatch(_plainNotes(weapon));
    if (own == null) return band.modifier;
    return switch (band) {
      RangeBand.short => int.parse(own.group(1)!),
      RangeBand.medium => int.parse(own.group(2)!),
      RangeBand.long => int.parse(own.group(3)!),
      RangeBand.extreme => int.parse(own.group(4)!),
      _ => band.modifier,
    };
  }

  static int? _number(Weapon weapon, String pattern) {
    final match = RegExp(pattern).firstMatch(_plainNotes(weapon));
    return match == null ? null : int.parse(match.group(1)!);
  }

  /// Mortars cannot hit anything closer than this (p. 274).
  static int minimumRange(Weapon weapon) =>
      _number(weapon, r'MINIMUM RANGE:\s*(\d+)') ?? 0;

  /// Turns the weapon cannot fire after a shot.
  static int rechargeTurns(Weapon weapon) =>
      _number(weapon, r'RECHARGE:\s*(\d+)') ?? 0;

  static bool isNeedler(Weapon weapon) => _notes(weapon).contains('NEEDLER:');

  static int? uselessFromBar(Weapon weapon) =>
      _number(weapon, r'NO EFFECT VS\. BAR (\d+)');

  /// What a fumble does to the weapon (pp. 265-268).
  static String? fumbleEffect(Weapon weapon) {
    final notes = _notes(weapon);
    if (notes.contains('MISFIRE')) {
      return 'The weapon misfires: 1X/1S damage to the shooter (p. 265).';
    }
    if (notes.contains('JOF') || notes.contains('JAM ON FUMBLE')) {
      return 'The weapon jams (p. 265).';
    }
    return null;
  }

  /// Ammo or power shots one attack uses (pp. 173-175).
  static int shotsUsed(
    FireMode mode, {
    required int shots,
    required int burstRating,
  }) => switch (mode) {
    FireMode.single => 1,
    FireMode.controlled => shots.clamp(2, 3),
    FireMode.burst => shots.clamp(1, max(burstRating, 1)),
    FireMode.suppression => 2 * max(burstRating, 1),
  };

  static const int powerPackCapacity = 20;

  /// Power points per shot, from the weapon or its notes (`5 PPS`, `1PPS`). An
  /// option like `+0.25 PPS` is not a price.
  static int? powerPerShot(Weapon weapon) {
    if (weapon.pps != null) return weapon.pps;
    final match = RegExp(
      r'(?<![+.\d])(\d+)\s*PPS',
    ).firstMatch(_notes(weapon));
    if (match != null) return int.parse(match.group(1)!);
    // Characters saved before PPS existed: use the catalogue.
    return listofWeapons
        .where((known) => known.weaponName == weapon.weaponName)
        .firstOrNull
        ?.pps;
  }

  /// Shots or turns left; a powered weapon without a count has a full standard
  /// Power Pack. `null` for weapons that use nothing.
  static int? shotsLeft(Weapon weapon) {
    if (weapon.shots != null) return weapon.shots;
    final pps = powerPerShot(weapon);
    return pps == null || pps == 0 ? null : powerPackCapacity ~/ pps;
  }

  static SpecialDamage? specialDamageOf(Weapon weapon) {
    if (weapon.damageType != 'S') return null;
    final text = '${weapon.weaponName} ${weapon.notes ?? ''}'.toUpperCase();
    if (text.contains('SONIC')) return SpecialDamage.sonic;
    if (text.contains('RADIUM')) return SpecialDamage.radium;
    if (text.contains('FLASH')) return SpecialDamage.flash;
    if (text.contains('GAS')) return SpecialDamage.gas;
    if (text.contains('STUN')) return SpecialDamage.stun;
    return null;
  }

  /// Direction of a scattered shot for a 1D6 (p. 174).
  static String scatterDirection(int roll) => switch (roll) {
    1 => 'directly away from the attacker',
    2 => '60° clockwise from straight ahead',
    3 => '120° clockwise from straight ahead',
    4 => 'straight back toward the attacker',
    5 => '240° clockwise from straight ahead',
    _ => '300° clockwise from straight ahead',
  };
}
