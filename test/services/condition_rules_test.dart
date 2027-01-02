import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/continuous_effect.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/weapon_rules.dart';
import 'package:timeofwar/services/condition_rules.dart';
import 'package:timeofwar/services/end_phase.dart';
import 'package:timeofwar/services/movement_rules.dart';
import 'package:timeofwar/utils/TakePersonalDamage.dart';

import '../support/characters.dart';

void main() {
  Person hurt(
    int damage, {
    int fatigue = 0,
    Map<String, int> scores = const {},
    List<String> traits = const [],
  }) {
    final person = character('A', scores: scores, traits: traits);
    person.condition.damageReceived = damage;
    person.condition.fatigue = fatigue;
    return person;
  }

  group('Injury modifier (p. 182)', () {
    // Gavin, BOD 5: 3 of 10 points is -2.
    for (final (damage, modifier) in [
      (0, 0),
      (1, -1),
      (2, -1),
      (3, -2),
      (5, -2),
      (6, -3),
      (7, -3),
      (8, -4),
      (10, -4),
    ]) {
      test('$damage of 10 gives $modifier', () {
        expect(ConditionRules.injuryModifier(hurt(damage)), modifier);
      });
    }

    test('Jaylen (p. 183): BOD 3 with 3 points is -2', () {
      final jaylen = hurt(3, scores: {'BOD': 3});
      expect(ConditionRules.injuryModifier(jaylen), -2);
    });

    test('Pain Resistance takes off one point and never helps', () {
      const traits = ['Pain Resistance'];
      expect(ConditionRules.injuryModifier(hurt(0, traits: traits)), 0);
      expect(ConditionRules.injuryModifier(hurt(1, traits: traits)), 0);
      expect(ConditionRules.injuryModifier(hurt(8, traits: traits)), -3);
    });
  });

  test('Gavin (p. 184) needs 5 or better to stay conscious', () {
    final gavin = hurt(3, fatigue: 1, scores: {'BOD': 5, 'WIL': 4});
    final check = ConditionRules.consciousnessCheck(gavin);
    expect(check.totalModifier, 7);
    expect(check.neededRoll, 5);
    expect(check.passes(4), isFalse);
    expect(check.passes(5), isTrue);
  });

  test('a natural 2 fails and a natural 12 may add its bonus die', () {
    const easy = AttributeCheck(title: 'x', modifiers: [('BOD', 20)]);
    expect(easy.passes(2), isFalse);
    const hard = AttributeCheck(title: 'x', modifiers: [('BOD', -3)]);
    expect(hard.passes(12), isFalse);
    expect(hard.passes(12, bonus: 2), isFalse);
    expect(hard.passes(12, bonus: 3), isTrue);
    expect(hard.passes(11, bonus: 6), isFalse);
  });

  test('Knockdown counts Injury and Fatigue, Bleeding counts neither', () {
    final person = hurt(3, fatigue: 7);
    expect(ConditionRules.knockdownCheck(person).totalModifier, 5 - 2 - 2);
    expect(ConditionRules.bleedingCheck(person).totalModifier, 5);
  });

  group('limits (pp. 179, 184)', () {
    test('exactly 2 x BOD is alive, one more is dead', () {
      expect(ConditionRules.isDead(hurt(10)), isFalse);
      expect(ConditionRules.isDead(hurt(11)), isTrue);
    });

    test('Fatigue above 2 x WIL becomes Standard damage', () {
      expect(ConditionRules.addFatigue(hurt(0, fatigue: 8), 2), (
        fatigue: 10,
        overflow: 0,
      ));
      expect(ConditionRules.addFatigue(hurt(0, fatigue: 8), 5), (
        fatigue: 10,
        overflow: 3,
      ));
    });

    test('Pain Resistance ignores Stun only below BOD', () {
      const traits = ['Pain Resistance'];
      expect(
        ConditionRules.ignoresStun(hurt(2, fatigue: 2, traits: traits)),
        isTrue,
      );
      expect(
        ConditionRules.ignoresStun(hurt(3, fatigue: 2, traits: traits)),
        isFalse,
      );
      expect(ConditionRules.ignoresStun(hurt(1)), isFalse);
    });
  });

  group('1D6 location effects (p. 191)', () {
    List<LocationEffect> all(String location) => [
      for (int roll = 1; roll <= 6; roll++) locationEffectFor(location, roll),
    ];
    const none = LocationEffect.none;
    const dazed = LocationEffect.dazed;

    test('Chest', () {
      expect(all('Chest'), [
        none,
        none,
        none,
        dazed,
        LocationEffect.knockdown,
        LocationEffect.internal,
      ]);
    });
    test('Abdomen', () {
      expect(all('Abdomen'), [
        none,
        none,
        dazed,
        dazed,
        LocationEffect.knockdown,
        LocationEffect.internal,
      ]);
    });
    test('Head', () {
      expect(all('Head'), [
        dazed,
        dazed,
        dazed,
        dazed,
        LocationEffect.deafened,
        LocationEffect.blinded,
      ]);
    });
  });

  group('movement (p. 168)', () {
    test('rates follow attributes and skills', () {
      final person = character(
        'A',
        scores: {'STR': 5, 'RFL': 6},
        skills: [skill('Running', 3), skill('Climbing', 2)],
      );
      final rates = MovementRules.ratesFor(person);
      expect(rates.walk, 11);
      expect(rates.run, 24);
      expect(rates.sprint, 48);
      expect(rates.evade, 24);
      expect(rates.crawl, 3);
      expect(rates.climb, 8); // ceil(11 / 2) + 2
      expect(rates.swim, 5); // no skill: half, rounded down
    });

    test('a leg wound costs 2 meters, and below 0 cannot happen', () {
      final person = character('A', scores: {'STR': 1, 'RFL': 2});
      expect(MovementRules.ratesFor(person, penalty: 2).walk, 1);
      expect(MovementRules.ratesFor(person, penalty: 4).walk, 0);
      expect(MovementRules.ratesFor(person, penalty: 4).run, 0);
    });
  });

  group('barrier wear (pp. 186-188)', () {
    Armor barrier(int bar, int integrity) => Armor(
      name: 'Wall',
      type: 'Barrier',
      melee: bar,
      ballistic: bar,
      energy: bar,
      explosive: bar,
      integrity: integrity,
    );
    int left(int bar, int ap, int bd) =>
        (damageBarrier(barrier(bar, 10), Damage(ap, 'B', bd, '', 0, 0, '', 0))[0]
                as Armor)
            .integrity!;

    test('uses the damage left after the BAR', () => expect(left(4, 2, 6), 9));
    test('rounds small damage down to nothing', () => expect(left(8, 8, 3), 10));
    test('BAR 0 is destroyed by any damage', () => expect(left(0, 0, 1), 0));
    test('BAR 1 wears normally', () => expect(left(1, 1, 3), 7));
  });

  group('Continuous damage (pp. 180-181)', () {
    List<int> course(ContinuousEffect first, {int max = 6}) {
      final values = <int>[];
      ContinuousEffect? effect = first;
      while (effect != null && values.length < max) {
        values.add(effect.damage);
        effect = effect.next();
      }
      return values;
    }

    ContinuousEffect hit(Damage damage) => ContinuousEffect.fromHit(
      damage,
      source: 'Test',
      location: 'Chest',
      battleArmor: false,
    );

    test('a weapon halves every turn until 1', () {
      final effect = hit(Damage(4, 'E', 13, 'C', 0, 3, '', 0, ratedDamage: 10));
      expect(course(effect), [5, 3, 2, 1]);
      expect(effect.armorPiercing, 4);
    });

    test('inferno never drops below 5E/4C', () {
      final effect = hit(Damage(2, 'X', 6, 'C', 0, 0, '', 0, incendiary: true));
      expect(effect.armorPiercing, 5);
      expect(course(effect), [4, 4, 4, 4, 4, 4]);
    });

    test('poison deals half its Strength for its Duration', () {
      expect(course(ContinuousEffect.poison(strength: 5, duration: 3)), [
        3,
        3,
        3,
      ]);
    });

    test('effects survive saving', () {
      final person = character('A');
      person.condition.continuousEffects = [
        const ContinuousEffect.fire(location: 'Left leg'),
      ];
      final loaded = Person.fromJson(person.toJson());
      final effect = loaded.condition.continuousEffects.single;
      expect(effect.kind, ContinuousKind.fire);
      expect(effect.location, 'Left leg');
    });

    test('fire meets armor, suffocation does not', () {
      final vest = Armor(
        name: 'Vest',
        melee: 5,
        ballistic: 5,
        energy: 5,
        explosive: 5,
        chest: true,
      );
      final person = character('A', armor: [vest]);
      person.condition.continuousEffects = [
        const ContinuousEffect.fire(),
        const ContinuousEffect.suffocation(),
      ];
      final outcome = EndPhase.resolve(person);
      expect(outcome.standardDamage, 0); // 3E/2 against BAR 5
      expect(outcome.fatigue, 2);
      expect(outcome.remainingEffects, hasLength(2));
    });

    test('bleeding costs 1 Standard damage and 1 Fatigue', () {
      final person = character('A')..condition.bleeding = true;
      final outcome = EndPhase.resolve(person);
      expect(outcome.standardDamage, 1);
      expect(outcome.fatigue, 1);
    });

    test('Fit halves the Fatigue, Handicap doubles it (p. 184)', () {
      for (final (trait, fatigue) in [('Fit', 1), ('Handicap', 4)]) {
        final person = character('A', traits: [trait]);
        person.condition.continuousEffects = [
          const ContinuousEffect.suffocation(),
        ];
        expect(EndPhase.resolve(person).fatigue, fatigue);
      }
    });
  });

  group('area-effect and splash modifier (p. 178)', () {
    for (final (effect, modifier) in [
      (null, 0),
      ('B', 0),
      ('C', 0),
      ('A', 2),
      ('S', 2),
      ('BS', 2),
      ('CS', 2),
      ('BCS', 2),
      ('AS', 2),
    ]) {
      test('$effect gives $modifier', () {
        int total(String? code) =>
            CombatCalculator.calculateRangedToHitModifiers(
              attacker: character(
                'A',
                weapons: [pistol()..damageEffect = code],
              ),
              selectedWeaponIndex: 0,
              range: 5,
              moveAttacker: 'Stand',
              defenderCover: 'none',
              lineOfFire: false,
              aimed: false,
              hitLocation: 'Location',
              offhand: false,
              vsMelee: false,
              secondTarget: false,
              friendlyInMelee: false,
              fromBehind: false,
              fireMode: FireMode.single,
              shotsPerMeter: 0,
              defenderTN: 0,
              skillModifiers: 0,
              carefulAim: 0,
            ).totalModifier;
        expect(total(effect) - total(null), modifier);
      });
    }
  });
}
