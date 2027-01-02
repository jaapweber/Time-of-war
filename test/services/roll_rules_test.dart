import 'package:flutter_test/flutter_test.dart';
import 'package:timeofwar/data/weapons.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/services/action_check_calculator.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/roll_rules.dart';
import 'package:timeofwar/services/weapon_rules.dart';

import '../support/characters.dart';

Weapon weapon(String name) =>
    listofWeapons.firstWhere((w) => w.weaponName == name);

void main() {
  group('bonus dice (pp. 41-42, #74)', () {
    test('another die only after a 6, up to a natural 30', () {
      expect(BonusDice.canAdd([]), isTrue);
      expect(BonusDice.canAdd([5]), isFalse);
      expect(BonusDice.canAdd([6]), isTrue);
      expect(BonusDice.canAdd([6, 6]), isTrue);
      expect(BonusDice.canAdd([6, 6, 6]), isFalse);
      expect(BonusDice.isMiracle(12, [6, 6, 6]), isTrue);
      expect(BonusDice.isMiracle(12, [6, 6, 5]), isFalse);
    });
  });

  group('Edge on a roll (pp. 42-43, #88)', () {
    test('2 per point before, 1 after, and against the roll', () {
      final before = const EdgeOnRoll().burn(2, roller: true, beforeRoll: true);
      expect(before.modifier, 4);
      final both = before.burn(3, roller: false, beforeRoll: false);
      expect(both.modifier, 1);
      expect(both.isDone(roller: true), isTrue);
    });

    test('a reroll drops all Edge modifiers, and nobody burns twice', () {
      final edge = const EdgeOnRoll()
          .burn(2, roller: true, beforeRoll: true)
          .reroll(roller: false);
      expect(edge.modifier, 0);
      expect(edge.isDone(roller: true), isTrue);
      expect(edge.isDone(roller: false), isTrue);
    });
  });

  group('wounds in Action Checks (pp. 183, 191, #73)', () {
    test('general damage does not count, arm wounds do when needed', () {
      final person = character('Hurt');
      person.condition.damageReceived = 8;
      person.condition.rightArmModifier = 2;
      Map<String, int> breakdown({required bool hands}) =>
          ActionCheckCalculator.createAttributeCheck(
            person: person,
            attribute1: 'DEX',
            woundedHands: hands,
          ).modifierBreakdown;

      expect(breakdown(hands: false).keys, ['Attribute: DEX']);
      expect(breakdown(hands: true)['Arm and hand wounds'], -2);
    });
  });

  group('weapon notes (#81)', () {
    test('needlers lose 2 AP against barriers only (p. 268)', () {
      final needler = weapon('NEEDLER PISTOL');
      expect(WeaponRules.isNeedler(needler), isTrue);
      final shot = Damage(
        2, 'B', 5, 'S', 5, 0, 'Single', 1, //
        barrierApPenalty: 2,
      );
      final wall = Armor(
        melee: 3, ballistic: 3, energy: 3, explosive: 3, //
        type: 'Barrier',
        integrity: 10,
        maxIntegrity: 10,
      );
      // AP 0 on BAR 3 costs 3 BD instead of 1.
      expect(
        CombatCalculator.resolveArmorLayers([wall], shot).finalDamage.damage,
        2,
      );
    });

    test('no effect from a BAR of 3', () {
      final nails = weapon('FINGERNAILS,CARBON- FIBER REINFORCED');
      expect(WeaponRules.uselessFromBar(nails), 3);
      Damage against(int bar) => CombatCalculator.resolveArmorLayers(
        [Armor(melee: bar, ballistic: 0, energy: 0, explosive: 0)],
        Damage(1, 'M', 9, ' ', 1, 0, 'Melee', 0, uselessFromBar: 3),
      ).finalDamage;
      expect(against(2).damage, 8);
      expect(against(3).damage, 0);
    });

    test('own range modifiers, minimum range and recharge', () {
      final claymore = weapon('PISTOL (STERNSNACHT CLAYMORE)');
      expect(
        [
          for (final band in RangeBand.values)
            WeaponRules.rangeModifier(claymore, band),
        ],
        [1, 0, -3, -6, -11, 0],
      );
      expect(WeaponRules.minimumRange(weapon('MORTAR, LIGHT')), 40);
      expect(WeaponRules.minimumRange(weapon('MORTAR, HEAVY')), 100);
      expect(WeaponRules.rechargeTurns(weapon('STARFIRE ER LASER RIFLE')), 1);
      expect(WeaponRules.rechargeTurns(weapon('PARTICLE CANNON, SUPPORT')), 2);
      expect(WeaponRules.rechargeTurns(weapon('LASER RIFLE')), 0);
    });

    test('fumbles jam or misfire', () {
      expect(
        WeaponRules.fumbleEffect(weapon('RIFLE (MAKESHIFT)')),
        contains('1X/1S'),
      );
      expect(
        WeaponRules.fumbleEffect(weapon('AVENGER CCW')),
        contains('jams'),
      );
      expect(WeaponRules.fumbleEffect(weapon('LASER RIFLE')), isNull);
    });
  });
}
