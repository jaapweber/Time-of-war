import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/data/weapons.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/provider/combat_turn_provider.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/falling.dart';
import 'package:timeofwar/services/melee_rules.dart';
import 'package:timeofwar/services/weapon_rules.dart';

import '../support/characters.dart';

Armor _wall(int bar) => Armor(
  name: 'Wall',
  type: 'Barrier',
  melee: bar,
  ballistic: bar,
  energy: bar,
  explosive: bar,
  integrity: 10,
);

void main() {
  group('power packs (#5)', () {
    test('PPS comes from the data', () {
      for (final (name, pps, turns) in [
        ('MEDUSA WHIP', 1, 20),
        ('VIBROAXE', 2, 10),
        ('VIBROMACE', 3, 6),
      ]) {
        final weapon = findWeaponFromData(name);
        expect(WeaponRules.powerPerShot(weapon), pps, reason: name);
        expect(WeaponRules.shotsLeft(weapon), turns, reason: name);
      }
      expect(WeaponRules.shotsLeft(findWeaponFromData('SWORD')), isNull);
    });

    test('notes are read, but options are not a price', () {
      int? pps(String notes) =>
          WeaponRules.powerPerShot(sword()..notes = notes);
      expect(pps('5 PPS, SIMPLE ACTION'), 5);
      expect(pps('1PPS'), 1);
      expect(pps('8PPs, SIMPLE ACTION TO CHANGE SETTING'), 8);
      expect(pps('+1D PER +0.25 PPS'), isNull);
      expect(pps(''), isNull);
    });

    test('old saves without pps still load', () {
      final json = Map<String, dynamic>.from(sword().toJson())..remove('pps');
      expect(Weapon.fromJson(json).pps, isNull);

      final old = findWeaponFromData('VIBROAXE').copy()..pps = null;
      expect(WeaponRules.shotsLeft(old), 10);
    });
  });

  test('subduing with a blade takes Melee Weapons 2 (#23, p. 177)', () {
    bool can(int? level) => MeleeRules.canSubdue(
      character(
        'A',
        skills: [if (level != null) skill('Melee Weapons', level)],
        weapons: [sword()],
      ),
      'TEST SWORD',
    );
    expect(can(null), isFalse);
    expect(can(1), isFalse);
    expect(can(2), isTrue);
    expect(MeleeRules.canSubdue(character('A'), 'Unarmed'), isTrue);
  });

  test('the fifth attacker in a turn is over the limit (#23, p. 175)', () {
    final turn = CombatTurnNotifier();
    for (final id in ['a', 'b', 'c', 'd']) {
      expect(turn.state.isOverLimit(id, 'target'), isFalse);
      turn.registerAttack(id, 'target');
    }
    expect(turn.state.isOverLimit('a', 'target'), isFalse);
    expect(turn.state.isOverLimit('e', 'target'), isTrue);
    expect(turn.state.isOverLimit('e', 'other'), isFalse);
    turn.nextTurn();
    expect(turn.state.isOverLimit('e', 'target'), isFalse);
  });

  group('blind fighting and barriers (#7, p. 176)', () {
    int net({required bool blind, bool aimed = false}) =>
        CombatCalculator.evaluateMeleeSide(
          actor: character('A'),
          opponent: character('B'),
          selectedWeaponName: 'Unarmed',
          actorMove: 'Stand',
          opponentMove: 'Stand',
          opponentSize: 'Medium',
          opponentDistanceMoved: 0,
          isDefending: false,
          actorStunned: false,
          actorSurprised: false,
          opponentStunned: false,
          opponentSurprised: false,
          offhand: false,
          fromBehind: false,
          friendlyInMelee: false,
          aimed: aimed,
          hitLocation: aimed ? 'Head' : 'Location',
          isGrappleAttempt: false,
          isGrappler: false,
          isGrappled: false,
          customModifier: 0,
          blind: blind,
        ).totalModifier;

    test('-4, and no Aimed Shot', () {
      expect(net(blind: true) - net(blind: false), -4);
      expect(net(blind: true, aimed: true), net(blind: true));
    });

    test('AP 0 is stopped by BAR 1 or more', () {
      final fighter = character('A', weapons: [sword()]);
      expect(MeleeRules.stoppedByBarrier(fighter, 'Unarmed', _wall(1)), isTrue);
      expect(MeleeRules.stoppedByBarrier(fighter, 'Unarmed', _wall(0)), isFalse);
      expect(
        MeleeRules.stoppedByBarrier(fighter, 'TEST SWORD', _wall(3)),
        isFalse,
      );
    });

    test('1M through BAR 3 loses 2 AP and 2 BD', () {
      final result = CombatCalculator.resolveArmorLayers([
        _wall(3),
      ], Damage(1, 'M', 6, '', 1, 0, '', 0));
      expect(result.finalDamage.armorPiercing, 0);
      expect(result.finalDamage.damage, 4);
    });
  });

  group('grapple (#6, p. 176)', () {
    final strong = MeleeRules.grappleCheck(
      character('A', skills: [skill('Martial Arts', 3)]),
      isGrappler: true,
    );
    final weak = MeleeRules.grappleCheck(character('B'), isGrappler: false);

    test('STR, Martial Arts and the role count', () {
      expect(strong.totalModifier, 5 + 3 + 2);
      expect(weak.totalModifier, 5 + 1);
    });

    test('breaks on a failed grappler or a higher MoS of the grappled', () {
      GrappleOutcome roll(int grappler, int grappled) =>
          MeleeRules.resolveGrapple(
            grappler: strong,
            grapplerRoll: grappler,
            grappled: weak,
            grappledRoll: grappled,
          );
      expect(roll(2, 2), GrappleOutcome.broken);
      expect(roll(7, 5), GrappleOutcome.held);
      expect(roll(7, 11), GrappleOutcome.held); // 17 against 17
      expect(roll(7, 12), GrappleOutcome.broken);
    });

    test('only counts between these two, and a reversal swaps the roles', () {
      final turn = CombatTurnNotifier()
        ..startGrapple('a', 'b')
        ..startGrapple('c', 'b');
      expect(turn.state.grapplersOf('b'), ['a', 'c']);
      expect(turn.state.between('a', 'c'), isNull);
      turn.startGrapple('b', 'a');
      expect(turn.state.between('a', 'b'), (grappler: 'b', grappled: 'a'));
      turn
        ..nextTurn()
        ..endGrapple('a', 'b');
      expect(turn.state.grapples, [(grappler: 'c', grappled: 'b')]);
    });
  });

  group('falling (#21, pp. 181-182)', () {
    for (final (meters, soft, ap, bd) in [
      (5, false, 0, 0),
      (6, false, 1, 2),
      (6, true, 1, 1),
      (20, false, 2, 4),
      (35, true, 2, 4),
      (100, false, 10, 20),
      (150, false, 10, 30),
    ]) {
      test('$meters m, soft: $soft', () {
        final damage = Falling.damageFor(meters, softLanding: soft);
        expect(damage.armorPiercing, ap);
        expect(damage.damage, bd);
      });
    }

    test('one location per 5 points', () {
      expect(
        Falling.split(Falling.damageFor(60)).map((part) => part.damage),
        [5, 5, 2],
      );
    });
  });
}
