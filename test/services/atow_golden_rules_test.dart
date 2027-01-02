import 'package:flutter_test/flutter_test.dart';
import 'package:timeofwar/data/armor.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/models/traits.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/weapon_rules.dart';

// =============================================================================
// TEST FACTORIES
// Pas indien nodig alleen deze 4 compacte helpers (_skill, _weapon, _armor,
// _trait) aan als de constructor-parameters in jouw models/ afwijken.
// =============================================================================

Person _person({
  String id = 'p1',
  String name = 'Test Character',
  int str = 5,
  int bod = 5,
  int rfl = 5,
  int dex = 5,
  int intStat = 5,
  int wil = 5,
  int cha = 5,
  int edg = 3,
  int fatigue = 0,
  bool stunned = false,
  Encumberance encumberance = Encumberance.normal,
  HandedNess handedNess = HandedNess.right,
  List<Skill> skills = const [],
  List<Weapon> weapons = const [],
  List<Armor> armor = const [],
  List<Trait> traits = const [],
}) {
  final walk = str + rfl;
  final run = 10 + str + rfl;

  return Person(
    id: id,
    name: name,
    isNPC: false,
    handedNess: handedNess,
    attributes: [
      Stat('STR', str),
      Stat('BOD', bod),
      Stat('RFL', rfl),
      Stat('DEX', dex),
      Stat('INT', intStat),
      Stat('WIL', wil),
      Stat('CHA', cha),
      Stat('EDG', edg),
    ],
    skills: skills,
    weapons: weapons,
    armor: armor,
    traits: traits,
    movement: Movement(
      walk: walk,
      run: run,
      sprint: run * 2,
      climb: (walk / 2).ceil(),
      crawl: (walk / 4).ceil(),
      swim: walk,
      evade: walk,
    ),
    condition: Condition(
      hitPoints: bod * 2,
      fatigue: fatigue,
      stunned: stunned,
      encumberance: encumberance,
    ),
  );
}

Skill _skill({
  required String name,
  required int? level,
  required String complexity,
  required String link1,
  String? link2,
  required int targetNumber,
  String? specialisation,
}) {
  return Skill(
    skillName: name,
    skillLevel: level,
    complexity: complexity,
    link1: link1,
    link2: link2,
    targetNumber: targetNumber,
    specialisation: specialisation,
  );
}

Weapon _weapon({
  required String name,
  required String skill,
  String? specialisation,
  required int ap,
  required String damageType,
  required int damage,
  String? damageEffect,
  int rangeShort = 1,
  int? rangeMedium,
  int? rangeLong,
  int? rangeExtreme,
  int? recoil,
  String? notes,
}) {
  return Weapon(
    weaponName: name,
    weaponSkill: skill,
    weaponSpecialisation: specialisation,
    armorPiercing: ap,
    damageType: damageType,
    damage: damage,
    damageEffect: damageEffect,
    rangeShort: rangeShort,
    rangeMedium: rangeMedium,
    rangeLong: rangeLong,
    rangeExtreme: rangeExtreme,
    recoil: recoil,
    notes: notes,
  );
}

Armor _armor({
  required String name,
  required String type,
  required int melee,
  required int ballistic,
  required int energy,
  required int explosive,
  int? integrity,
}) {
  return Armor(
    name: name,
    type: type,
    melee: melee,
    ballistic: ballistic,
    energy: energy,
    explosive: explosive,
    integrity: integrity,
  );
}

Trait _trait(String name) => Trait(traitName: name);

// =============================================================================
// GOLDEN RULE TESTS — BattleTech: A Time of War (pp. 171–189)
// =============================================================================

void main() {
  group('1. Ranged Combat Golden Rules (pp. 171–180)', () {
    test('Portia sniper example (p. 172): turn 1 and turn 2 with Careful Aim & Prone', () {
      final sniperRifle = _weapon(
        name: 'Sniper Rifle',
        skill: 'Small Arms',
        specialisation: 'Rifles',
        ap: 5,
        damageType: 'B',
        damage: 6,
        rangeShort: 50,
        rangeMedium: 150,
        rangeLong: 300,
        rangeExtreme: 600,
      );

      final portia = _person(
        name: 'Portia',
        dex: 7, // +1 Link modifier
        wil: 4,
        fatigue: 2, // < WIL 4 => 0 fatigue modifier
        skills: [
          _skill(
            name: 'Small Arms',
            level: 5,
            complexity: 'SB',
            link1: 'DEX',
            targetNumber: 7,
            specialisation: 'Rifles', // +1 matching spec
          ),
        ],
        weapons: [sniperRifle],
      );

      final target = _person(id: 't1', name: 'FedSuns Soldier');

      // Turn 1: Medium range (-2), heavy cover (-3), target moved 11m (-1), injury (-1)
      final turn1DefMod = CombatCalculator.calculateRangedOwnDefenseModifier(
        person: target,
        moveMode: 'Stand',
        size: 'Medium',
        distanceMoved: 11,
        stunned: false,
        surprised: false,
      );
      expect(turn1DefMod, -1);

      final turn1 = CombatCalculator.calculateRangedToHitModifiers(
        attacker: portia,
        selectedWeaponIndex: 0,
        range: 100, // Medium range (-2)
        moveAttacker: 'Stand',
        defenderCover: 'heavy', // -3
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
        defenderTN: turn1DefMod,
        skillModifiers: 0,
        carefulAim: 0,
        customModifier: -1, // Injury -1
      );

      // +5 skill +1 spec +1 DEX -2 medium -3 heavy cover -1 target move -1 injury = 0
      expect(turn1.targetNumber, 7);
      expect(turn1.totalModifier, 0);

      // Turn 2: Careful Aim (+1), target stationary (0) and drops prone (-1)
      final turn2DefMod = CombatCalculator.calculateRangedOwnDefenseModifier(
        person: target,
        moveMode: 'Prone',
        size: 'Medium',
        distanceMoved: 0,
        stunned: false,
        surprised: false,
      );
      expect(turn2DefMod, -1);

      final turn2 = CombatCalculator.calculateRangedToHitModifiers(
        attacker: portia,
        selectedWeaponIndex: 0,
        range: 100,
        moveAttacker: 'Stand',
        defenderCover: 'heavy',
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
        defenderTN: turn2DefMod,
        skillModifiers: 0,
        carefulAim: 1,
        customModifier: -1,
      );

      expect(turn2.targetNumber, 7);
      expect(turn2.totalModifier, 1); // Needs 6+ on 2D6 to hit TN 7
    });

    test('Extreme Range reduces AP by 1 except for Gyrojet weapons (p. 180)', () {
      expect(
        CombatCalculator.effectiveArmorPiercing(
          armorPiercing: 4,
          range: 120,
          weaponRangeLong: 100,
          weaponNotes: null,
        ),
        3,
      );
      expect(
        CombatCalculator.effectiveArmorPiercing(
          armorPiercing: 0,
          range: 120,
          weaponRangeLong: 100,
          weaponNotes: null,
        ),
        0,
      );
      expect(
        CombatCalculator.effectiveArmorPiercing(
          armorPiercing: 4,
          range: 120,
          weaponRangeLong: 100,
          weaponNotes: 'Gyrojet ammunition',
        ),
        4,
      );
    });

    test('Cover Hit detection when cover modifier causes the miss', () {
      const base = RangedToHitResult(
        totalModifier: -3,
        targetNumber: 7,
        coverModifierApplied: -3,
      );
      // Roll 8 + (-3) = 5 (< 7), without cover 8 >= 7 => Cover Hit!
      final coverHit = CombatCalculator.evaluateRangedRoll(
        result: base,
        naturalRoll: 8,
      );
      expect(coverHit.isCoverHit, isTrue);

      // Roll 5 + (-3) = 2 (< 7), without cover 5 < 7 => Clean Miss
      final cleanMiss = CombatCalculator.evaluateRangedRoll(
        result: base,
        naturalRoll: 5,
      );
      expect(cleanMiss.isCoverHit, isFalse);
    });

    test('Untrained skill checks apply -4 against TN 12/18 (p. 41, #64)', () {
      final p = _person(dex: 6, rfl: 5);

      final sb = CombatCalculator.untrainedSkillRoll(
        _skill(
          name: 'Small Arms',
          level: null,
          complexity: 'SB',
          link1: 'DEX',
          targetNumber: 7,
        ),
        p,
      );
      expect(sb.targetNumber, 12);
      expect(sb.rollModifier, 2); // DEX 6 - 4

      final ca = CombatCalculator.untrainedSkillRoll(
        _skill(
          name: 'Martial Arts',
          level: null,
          complexity: 'CA',
          link1: 'RFL',
          link2: 'DEX',
          targetNumber: 8,
        ),
        p,
      );
      expect(ca.targetNumber, 18);
      expect(ca.rollModifier, 7); // (5 + 6) - 4
    });
  });

  group('2. Melee Combat Golden Rules (pp. 175–180)', () {
    test('Connor unarmed example (p. 180): STR 6, MoS 4 vs 1 => 0M/3D Fatigue', () {
      final connor = _person(id: 'c1', name: 'Connor', str: 6);
      final opp = _person(id: 'o1', name: 'Opponent', str: 5);

      final res = CombatCalculator.resolveMeleeExchange(
        attacker: connor,
        defender: opp,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: 4,
        defenderMoS: 1,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: false,
        forceSubdue: false,
      );

      expect(res.outcome, MeleeExchangeOutcome.attackerHits);
      expect(res.netMoS, 3); // 4 - 1
      expect(res.damageToDefender, isNotNull);
      expect(res.damageToDefender!.armorPiercing, 0);
      expect(res.damageToDefender!.damageType, 'M');
      // ceil(6 / 4) = 2 + ceil(3 * 0.25) = 1 => 3
      expect(res.damageToDefender!.damage, 3);
      expect(CombatCalculator.isSubduingDamage(res.damageToDefender!), isTrue);
    });

    test('Rayne katana example (p. 180): 1M/2, STR 5, MoS 4 vs MoF -2 => 1M/6 Standard', () {
      final katana = _weapon(
        name: 'Katana',
        skill: 'Melee Weapons',
        ap: 1,
        damageType: 'M',
        damage: 2,
        notes: '+1 TO ATTACK ROLL',
      );
      final rayne = _person(
        id: 'r1',
        name: 'Rayne',
        str: 5,
        weapons: [katana],
      );
      final insurgent = _person(id: 'i1', name: 'Insurgent');

      final res = CombatCalculator.resolveMeleeExchange(
        attacker: rayne,
        defender: insurgent,
        attackerWeaponName: 'Katana',
        defenderWeaponName: 'Unarmed',
        attackerMoS: 4,
        defenderMoS: -2,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: false,
        forceSubdue: false,
      );

      expect(res.outcome, MeleeExchangeOutcome.attackerHits);
      expect(res.netMoS, 6); // 4 + abs(-2)
      expect(res.damageToDefender, isNotNull);
      expect(res.damageToDefender!.armorPiercing, 1);
      expect(res.damageToDefender!.damageType, 'M');
      // BD 2 + ceil(5 / 4) = 2 + ceil(6 * 0.25) = 2 => 6
      expect(res.damageToDefender!.damage, 6);
      expect(CombatCalculator.isSubduingDamage(res.damageToDefender!), isFalse);
    });

    test('Ivan vs Satosh example (p. 177): opposed modifiers & rolls', () {
      final knife = _weapon(
        name: 'Combat Knife',
        skill: 'Melee Weapons',
        ap: 1,
        damageType: 'M',
        damage: 1,
      );
      final ivan = _person(
        id: 'ivan',
        name: 'Ivan',
        skills: [
          _skill(
            name: 'Melee Weapons',
            level: 3,
            complexity: 'SB',
            link1: 'DEX',
            targetNumber: 7,
          ),
        ],
        weapons: [knife],
      );
      final satosh = _person(
        id: 'satosh',
        name: 'Satosh',
        encumberance: Encumberance.encumbered,
        skills: [
          _skill(
            name: 'Martial Arts',
            level: 6,
            complexity: 'SA',
            link1: 'RFL',
            link2: 'DEX',
            targetNumber: 8,
          ),
        ],
      );

      // Ivan: +3 skill -2 running +1 from behind = +2; rolls 10 => 12 - TN 7 = MoS 5
      final ivanEval = CombatCalculator.evaluateMeleeSide(
        actor: ivan,
        opponent: satosh,
        selectedWeaponName: 'Combat Knife',
        actorMove: 'Run',
        opponentMove: 'Run',
        opponentSize: 'Medium',
        opponentDistanceMoved: 7,
        isDefending: false,
        actorStunned: false,
        actorSurprised: false,
        opponentStunned: false,
        opponentSurprised: false,
        offhand: false,
        fromBehind: true,
        friendlyInMelee: false,
        aimed: false,
        hitLocation: 'Location',
        isGrappleAttempt: false,
        isGrappler: false,
        isGrappled: false,
        customModifier: 0,
        naturalRoll: 10,
      );
      expect(ivanEval.totalModifier, 2);
      expect(ivanEval.mos, 5);

      // Satosh: +6 skill -1 encumbered -2 running -1 defending = +2; rolls 9 => 11 - TN 8 = MoS 3
      final satoshEval = CombatCalculator.evaluateMeleeSide(
        actor: satosh,
        opponent: ivan,
        selectedWeaponName: 'Unarmed',
        opponentWeaponName: 'Combat Knife',
        actorMove: 'Run',
        opponentMove: 'Run',
        opponentSize: 'Medium',
        opponentDistanceMoved: 9,
        isDefending: true,
        actorStunned: false,
        actorSurprised: false,
        opponentStunned: false,
        opponentSurprised: false,
        offhand: false,
        fromBehind: false,
        friendlyInMelee: false,
        aimed: false,
        hitLocation: 'Location',
        isGrappleAttempt: false,
        isGrappler: false,
        isGrappled: false,
        customModifier: 0,
        naturalRoll: 9,
      );
      expect(satoshEval.totalModifier, 2);
      expect(satoshEval.mos, 3);
    });

    test('Encumbrance modifies ranged and melee attack rolls (p. 178)', () {
      const expected = {
        Encumberance.normal: 0,
        Encumberance.encumbered: -1,
        Encumberance.veryEncumbered: -2,
        Encumberance.overloaded: -3,
      };
      final pistol = _weapon(
        name: 'Pistol',
        skill: 'Small Arms',
        ap: 3,
        damageType: 'B',
        damage: 4,
        rangeShort: 10,
      );

      int rangedTotal(Encumberance level) {
        return CombatCalculator.calculateRangedToHitModifiers(
          attacker: _person(weapons: [pistol], encumberance: level),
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
      }

      int meleeTotal(Encumberance own, Encumberance other) {
        return CombatCalculator.evaluateMeleeSide(
          actor: _person(encumberance: own),
          opponent: _person(id: 'p2', encumberance: other),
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
          aimed: false,
          hitLocation: 'Location',
          isGrappleAttempt: false,
          isGrappler: false,
          isGrappled: false,
          customModifier: 0,
        ).totalModifier;
      }

      final rangedBase = rangedTotal(Encumberance.normal);
      final meleeBase = meleeTotal(Encumberance.normal, Encumberance.normal);
      for (final MapEntry(key: level, value: modifier) in expected.entries) {
        expect(rangedTotal(level) - rangedBase, modifier);
        expect(meleeTotal(level, Encumberance.normal) - meleeBase, modifier);
        // The opponent's encumbrance only affects the opponent's own roll.
        expect(meleeTotal(Encumberance.normal, level), meleeBase);
      }
    });

    test('Tiered melee skills switch from Basic (TN 7) to Advanced (TN 8) at level 4', () {
      final knife = _weapon(
        name: 'Combat Knife',
        skill: 'Melee Weapons',
        ap: 1,
        damageType: 'M',
        damage: 1,
      );

      // DEX 7 => +1 link; RFL 2 => -1 link, which only counts in the Advanced tier.
      SkillRollResult rollAt(String skill, String weapon, int level) {
        return CombatCalculator.meleeSkillRollForSelection(
          person: _person(
            dex: 7,
            rfl: 2,
            weapons: [knife],
            skills: [
              _skill(
                name: skill,
                level: level,
                complexity: level > 3 ? 'SA' : 'SB',
                link1: skill == 'Martial Arts' ? 'RFL' : 'DEX',
                targetNumber: level > 3 ? 8 : 7,
              ),
            ],
          ),
          selectedWeaponName: weapon,
        );
      }

      final weaponsBasic = rollAt('Melee Weapons', 'Combat Knife', 3);
      expect(weaponsBasic.targetNumber, 7);
      expect(weaponsBasic.rollModifier, 4); // 3 + DEX 1

      final weaponsAdvanced = rollAt('Melee Weapons', 'Combat Knife', 4);
      expect(weaponsAdvanced.targetNumber, 8);
      expect(weaponsAdvanced.rollModifier, 4); // 4 + RFL -1 + DEX 1

      final martialBasic = rollAt('Martial Arts', 'Unarmed', 3);
      expect(martialBasic.targetNumber, 7);
      expect(martialBasic.rollModifier, 2); // 3 + RFL -1

      final martialAdvanced = rollAt('Martial Arts', 'Unarmed', 4);
      expect(martialAdvanced.targetNumber, 8);
      expect(martialAdvanced.rollModifier, 4); // 4 + RFL -1 + DEX 1
    });

    test('Defender may negate the attack with a higher MoS (errata, p. 175)', () {
      MeleeExchangeResult resolve(
        int attackerMoS,
        int defenderMoS, {
        required bool negate,
      }) => CombatCalculator.resolveMeleeExchange(
        attacker: _person(id: 'a', name: 'Attacker', str: 4),
        defender: _person(id: 'd', name: 'Defender', str: 4),
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: attackerMoS,
        defenderMoS: defenderMoS,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: false,
        forceSubdue: false,
        defenderNegates: negate,
      );

      final negated = resolve(1, 3, negate: true);
      expect(negated.outcome, MeleeExchangeOutcome.attackNegated);
      expect(negated.damageToDefender, isNull);
      expect(negated.damageToAttacker, isNull);

      final mutual = resolve(1, 3, negate: false);
      expect(mutual.outcome, MeleeExchangeOutcome.mutualHit);

      // The choice changes nothing for the other outcomes, including a tie.
      for (final (attackerMoS, defenderMoS, outcome) in [
        (3, 3, MeleeExchangeOutcome.attackerHits),
        (3, 1, MeleeExchangeOutcome.attackerHits),
        (-1, 2, MeleeExchangeOutcome.defenderCounterstrike),
        (-1, -1, MeleeExchangeOutcome.bothMiss),
      ]) {
        expect(resolve(attackerMoS, defenderMoS, negate: true).outcome, outcome);
      }
    });

    test('All four official melee outcomes (p. 175): hit, mutual hit, counterstrike, miss', () {
      final a = _person(id: 'a', name: 'Attacker', str: 4);
      final d = _person(id: 'd', name: 'Defender', str: 4);

      final mutual = CombatCalculator.resolveMeleeExchange(
        attacker: a,
        defender: d,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: 1,
        defenderMoS: 3,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: false,
        forceSubdue: false,
      );
      expect(mutual.outcome, MeleeExchangeOutcome.mutualHit);
      expect(mutual.damageToDefender, isNotNull);
      expect(mutual.damageToAttacker, isNotNull);

      final counter = CombatCalculator.resolveMeleeExchange(
        attacker: a,
        defender: d,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: -2,
        defenderMoS: 2,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: false,
        forceSubdue: false,
      );
      expect(counter.outcome, MeleeExchangeOutcome.defenderCounterstrike);
      expect(counter.netMoS, 4); // 2 + abs(-2)
      expect(counter.damageToDefender, isNull);
      expect(counter.damageToAttacker, isNotNull);

      final miss = CombatCalculator.resolveMeleeExchange(
        attacker: a,
        defender: d,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: -1,
        defenderMoS: -2,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: false,
        forceSubdue: false,
      );
      expect(miss.outcome, MeleeExchangeOutcome.bothMiss);
      expect(miss.damageToDefender, isNull);
      expect(miss.damageToAttacker, isNull);
    });

    test('Fumble always fails and has the normal MoF, for both sides', () {
      final a = _person(id: 'a', name: 'A', str: 5);
      final d = _person(id: 'd', name: 'D', str: 5);

      MeleeSideEvaluation evaluate(int naturalRoll, {int modifier = 0}) {
        return CombatCalculator.evaluateMeleeSide(
          actor: a,
          opponent: d,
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
          aimed: false,
          hitLocation: 'Location',
          isGrappleAttempt: false,
          isGrappler: false,
          isGrappled: false,
          customModifier: modifier,
          naturalRoll: naturalRoll,
        );
      }

      // Untrained Martial Arts: RFL 5 - 4 = +1 vs TN 12, so a 2 gives MoF 9.
      expect(evaluate(2).isFumble, isTrue);
      expect(evaluate(2).mos, -9);
      expect(evaluate(2).isSuccess, isFalse);

      // A 2 fails even when the modifiers alone would reach the TN.
      expect(evaluate(3, modifier: 20).isSuccess, isTrue);
      expect(evaluate(2, modifier: 20).mos, 11);
      expect(evaluate(2, modifier: 20).isSuccess, isFalse);

      // (margin of the fumbled roll, Net MoS for a winner with MoS 2, damage)
      // Damage: ceil(5 / 4) = 2 + ceil(Net MoS * 0.25)
      for (final (fumbledMargin, netMoS, damage) in [
        (-9, 11, 5), // MoF 9
        (-1, 3, 3), // MoF 1
        (0, 2, 3), // Reached the TN, so there is no MoF to add
        (11, 2, 3),
      ]) {
        final defenderFumbles = CombatCalculator.resolveMeleeExchange(
          attacker: a,
          defender: d,
          attackerWeaponName: 'Unarmed',
          defenderWeaponName: 'Unarmed',
          attackerMoS: 2,
          defenderMoS: fumbledMargin,
          attackerFumbled: false,
          defenderFumbled: true,
          isGrapple: false,
          forceSubdue: false,
        );
        expect(defenderFumbles.outcome, MeleeExchangeOutcome.attackerHits);
        expect(defenderFumbles.netMoS, netMoS);
        expect(defenderFumbles.damageToDefender!.damage, damage);

        final attackerFumbles = CombatCalculator.resolveMeleeExchange(
          attacker: a,
          defender: d,
          attackerWeaponName: 'Unarmed',
          defenderWeaponName: 'Unarmed',
          attackerMoS: fumbledMargin,
          defenderMoS: 2,
          attackerFumbled: true,
          defenderFumbled: false,
          isGrapple: false,
          forceSubdue: false,
        );
        expect(
          attackerFumbles.outcome,
          MeleeExchangeOutcome.defenderCounterstrike,
        );
        expect(attackerFumbles.netMoS, netMoS);
        expect(attackerFumbles.damageToAttacker!.damage, damage);
      }

      final bothFumble = CombatCalculator.resolveMeleeExchange(
        attacker: a,
        defender: d,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: 0,
        defenderMoS: 0,
        attackerFumbled: true,
        defenderFumbled: true,
        isGrapple: false,
        forceSubdue: false,
      );
      expect(bothFumble.outcome, MeleeExchangeOutcome.bothMiss);
    });

    test('Grapple resolution (p. 176): succeeds, reverses, or stalemates with no damage', () {
      final a = _person(id: 'a', name: 'A');
      final d = _person(id: 'd', name: 'D');

      final success = CombatCalculator.resolveMeleeExchange(
        attacker: a,
        defender: d,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: 2,
        defenderMoS: -1,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: true,
        forceSubdue: false,
      );
      expect(success.outcome, MeleeExchangeOutcome.attackerHits);
      expect(success.damageToDefender, isNull);

      final reversed = CombatCalculator.resolveMeleeExchange(
        attacker: a,
        defender: d,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: -1,
        defenderMoS: 1,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: true,
        forceSubdue: false,
      );
      expect(reversed.outcome, MeleeExchangeOutcome.defenderCounterstrike);
      expect(reversed.damageToAttacker, isNull);

      final stalemate = CombatCalculator.resolveMeleeExchange(
        attacker: a,
        defender: d,
        attackerWeaponName: 'Unarmed',
        defenderWeaponName: 'Unarmed',
        attackerMoS: 3,
        defenderMoS: 1,
        attackerFumbled: false,
        defenderFumbled: false,
        isGrapple: true,
        forceSubdue: false,
      );
      expect(stalemate.outcome, MeleeExchangeOutcome.bothMiss);
    });

    test('Weapon notes (+1/-1/-2) & Nunchaku opponent defense penalty (-2)', () {
      expect(CombatCalculator.weaponAttackNoteModifier('+1 TO ATTACK ROLL'), 1);
      expect(CombatCalculator.weaponAttackNoteModifier('+1 TO-HIT'), 1);
      expect(CombatCalculator.weaponAttackNoteModifier('-1 TO ATTACK'), -1);
      expect(CombatCalculator.weaponAttackNoteModifier('-2 TO ATTACK ROLL'), -2);
      expect(
        CombatCalculator.opponentDefenseNoteModifier(
          'OPPONENT -2 TO DEFENSE ROLL',
        ),
        -2,
      );

      final nunchaku = _weapon(
        name: 'Nunchaku',
        skill: 'Melee Weapons',
        ap: 0,
        damageType: 'M',
        damage: 2,
        notes: 'OPPONENT -2 TO DEFENSE ROLL',
      );
      final attacker = _person(id: 'a', name: 'Monk', weapons: [nunchaku]);
      final defender = _person(
        id: 'd',
        name: 'Guard',
        skills: [
          _skill(
            name: 'Martial Arts',
            level: 4,
            complexity: 'SA',
            link1: 'RFL',
            link2: 'DEX',
            targetNumber: 8,
          ),
        ],
      );

      final defEval = CombatCalculator.evaluateMeleeSide(
        actor: defender,
        opponent: attacker,
        selectedWeaponName: 'Unarmed',
        opponentWeaponName: 'Nunchaku',
        actorMove: 'Stand',
        opponentMove: 'Stand',
        opponentSize: 'Medium',
        opponentDistanceMoved: 0,
        isDefending: true,
        actorStunned: false,
        actorSurprised: false,
        opponentStunned: false,
        opponentSurprised: false,
        offhand: false,
        fromBehind: false,
        friendlyInMelee: false,
        aimed: false,
        hitLocation: 'Location',
        isGrappleAttempt: false,
        isGrappler: false,
        isGrappled: false,
        customModifier: 0,
      );

      // +4 skill -1 defending -2 Nunchaku opponent penalty = +1
      expect(defEval.totalModifier, 1);
    });

    test('Ranged weapon used in melee applies -2 melee penalty +1 Point-Blank (pp. 176, 178)', () {
      final pistol = _weapon(
        name: 'Auto-Pistol',
        skill: 'Small Arms',
        ap: 2,
        damageType: 'B',
        damage: 4,
        rangeShort: 15,
        rangeMedium: 30,
        rangeLong: 60,
        rangeExtreme: 100,
      );
      final shooter = _person(
        id: 's',
        name: 'Shooter',
        skills: [
          _skill(
            name: 'Small Arms',
            level: 4,
            complexity: 'SB',
            link1: 'DEX',
            targetNumber: 7,
          ),
        ],
        weapons: [pistol],
      );
      final brawler = _person(id: 'b', name: 'Brawler');

      final eval = CombatCalculator.evaluateMeleeSide(
        actor: shooter,
        opponent: brawler,
        selectedWeaponName: 'Auto-Pistol',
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
        aimed: false,
        hitLocation: 'Location',
        isGrappleAttempt: false,
        isGrappler: false,
        isGrappled: false,
        customModifier: 0,
      );

      // +4 Small Arms -2 ranged in melee +1 Point-Blank = +3
      expect(eval.totalModifier, 3);
    });
  });

  group('3. Damage Effects, Fatigue & Traits (pp. 182–184)', () {
    test('Teddy fatigue example (p. 184): WIL 4 => Fatigue 1 is 0, Fatigue 6 is -2', () {
      final teddyFresh = _person(name: 'Teddy', wil: 4, fatigue: 1);
      final teddyHit = _person(name: 'Teddy', wil: 4, fatigue: 6);

      expect(CombatCalculator.fatigueModifier(teddyFresh), 0);
      expect(CombatCalculator.fatigueModifier(teddyHit), -2);
    });

    test('Location scaling + Glass Jaw (x1.5 ceil) and Toughness (x0.75 ceil) (p. 184)', () {
      final normal = _person(name: 'Normal');
      final glassJaw = _person(name: 'GlassJaw', traits: [_trait('Glass Jaw')]);
      final tough = _person(name: 'Tough', traits: [_trait('Toughness')]);

      expect(
        CombatCalculator.computeLocationDamage(
          damageOnLocation: 4,
          location: 'Head',
          person: normal,
        ),
        8,
      );
      expect(
        CombatCalculator.computeLocationDamage(
          damageOnLocation: 5,
          location: 'Left arm',
          person: normal,
        ),
        3, // ceil(5 * 0.5)
      );
      expect(
        CombatCalculator.computeLocationDamage(
          damageOnLocation: 5,
          location: 'Left leg',
          person: normal,
        ),
        4, // ceil(5 * 0.75)
      );
      expect(
        CombatCalculator.computeLocationDamage(
          damageOnLocation: 5,
          location: 'Chest',
          person: glassJaw,
        ),
        8, // ceil(5 * 1.5)
      );
      expect(
        CombatCalculator.computeLocationDamage(
          damageOnLocation: 5,
          location: 'Chest',
          person: tough,
        ),
        4, // ceil(5 * 0.75)
      );
    });

    test('Location damage is rounded up once, after Traits (p. 190)', () {
      final normal = _person(name: 'Normal');
      final glassJaw = _person(name: 'GlassJaw', traits: [_trait('Glass Jaw')]);
      final tough = _person(name: 'Tough', traits: [_trait('Toughness')]);

      int damage(Person person, String location) =>
          CombatCalculator.computeLocationDamage(
            damageOnLocation: 5,
            location: location,
            person: person,
          );
      int fatigue(Person person, String location) =>
          CombatCalculator.computeLocationFatigue(
            damageOnLocation: 5,
            location: location,
            person: person,
          );

      expect(damage(normal, 'Left leg'), 4); // Logan (p. 191): 3.75
      expect(damage(tough, 'Left arm'), 2); // 5 * 0.5 * 0.75 = 1.875
      expect(damage(glassJaw, 'Left hand'), 2); // 5 * 0.25 * 1.5 = 1.875

      expect(fatigue(normal, 'Head'), 10);
      expect(fatigue(normal, 'Left arm'), 3); // 2.5
      // Errata v4.0 for p. 189 (#76): half points are dropped.
      expect(fatigue(tough, 'Left arm'), 1); // 5 * 0.5 * 0.5 = 1.25
      expect(fatigue(tough, 'Chest'), 2); // 2.5
      expect(fatigue(glassJaw, 'Left arm'), 5); // 5 * 0.5 * 2
    });

    test('Melee weapons lose 1 AP with hit locations (p. 190)', () {
      int armorPiercing(int ap, {required bool useHitLocations}) {
        final actor = _person(
          weapons: [
            _weapon(
              name: 'Blade',
              skill: 'Melee Weapons',
              ap: ap,
              damageType: 'M',
              damage: 2,
            ),
          ],
        );
        return CombatCalculator.buildMeleeDamage(
          actor: actor,
          selectedWeaponName: 'Blade',
          netMoS: 0,
          forceSubdue: false,
          useHitLocations: useHitLocations,
        ).armorPiercing;
      }

      expect(armorPiercing(6, useHitLocations: false), 6);
      expect(armorPiercing(6, useHitLocations: true), 5);
      expect(armorPiercing(0, useHitLocations: true), 0);
    });
  });

  group('4. Armor, Barriers, Stacked Armor & Battle Armor (pp. 185–189)', () {
    test('Gunther MP-20 vs Personal Armor (p. 185): 4B/6 vs BAR 6 => 2B/4, no degradation', () {
      final vest = _armor(
        name: 'Ballistic Vest',
        type: 'Personal',
        melee: 2,
        ballistic: 6,
        energy: 2,
        explosive: 2,
      );
      final shot = Damage(4, 'B', 6, ' ', 10, 3, 'Burst', 3);

      final res = CombatCalculator.resolveArmorLayers([vest], shot);
      expect(res.finalDamage.armorPiercing, 2);
      expect(res.finalDamage.damage, 4);
      // < 5 penetrating damage => no degradation
      expect(res.updatedLayers.first.ballistic, 6);
    });

    test('Nick vibroaxe vs Cherry Tree barrier (p. 188): 6M/8 vs BAR 4 (int 5) => 2 integrity dmg', () {
      final tree = _armor(
        name: 'Cherry Tree',
        type: 'Barrier',
        melee: 4,
        ballistic: 4,
        energy: 4,
        explosive: 4,
        integrity: 5,
      );
      final chop = Damage(6, 'M', 8, ' ', 1, 8, 'Melee', 0);

      final res = CombatCalculator.resolveArmorLayers([tree], chop);
      expect(res.steps.first.tacticalDamage, 2);
      expect(res.updatedLayers.first.integrity, 3);
      // AP 6 >= BAR 4 => damage passes through unreduced
      expect(res.finalDamage.damage, 8);
    });

    test('Shannon stacked armor example (pp. 188–189): Window -> Flak Vest -> Neo-Chain', () {
      final window = _armor(
        name: 'Standard Glass',
        type: 'Barrier',
        melee: 1,
        ballistic: 1,
        energy: 1,
        explosive: 1,
        integrity: 2,
      );
      final flakVest = _armor(
        name: 'Flak Vest',
        type: 'Personal',
        melee: 1,
        ballistic: 5,
        energy: 1,
        explosive: 3,
      );
      final neoChain = _armor(
        name: 'Neo-Chain Jacket',
        type: 'Personal',
        melee: 3,
        ballistic: 3,
        energy: 2,
        explosive: 2,
      );

      // Sternsnacht Claymore 3B/6 + 1 MoS = 3B/7
      final claymore = Damage(3, 'B', 7, ' ', 20, 4, 'Single', 1);

      final res = CombatCalculator.resolveArmorLayers(
        [window, flakVest, neoChain],
        claymore,
      );

      // Step 0: Window shatters, damage stays 3B/7
      expect(res.updatedLayers[0].integrity, 0);
      expect(res.steps[0].damageAfter.armorPiercing, 3);
      expect(res.steps[0].damageAfter.damage, 7);

      // Step 1: Flak Vest (BAR 5) reduces 3B/7 by 2 -> 1B/5 and degrades all BARs by 1 (5 >= 5)
      expect(res.steps[1].damageAfter.armorPiercing, 1);
      expect(res.steps[1].damageAfter.damage, 5);
      expect(res.updatedLayers[1].melee, 0);
      expect(res.updatedLayers[1].ballistic, 4);
      expect(res.updatedLayers[1].energy, 0);
      expect(res.updatedLayers[1].explosive, 2);

      // Step 2: Neo-Chain (BAR 3) reduces 1B/5 by 2 -> 0B/3, does NOT degrade (3 < 5)
      expect(res.updatedLayers[2].ballistic, 3);
      expect(res.finalDamage.armorPiercing, 0);
      expect(res.finalDamage.damage, 3);
    });

    test('Phalanx Battle Armor example (pp. 186–187): 5E/15S vs Energy BAR 6 => 2 tactical dmg', () {
      final phalanxChest = _armor(
        name: 'Chest',
        type: 'Battle Armor',
        melee: 7,
        ballistic: 6,
        energy: 6,
        explosive: 6,
        integrity: 10,
      );
      // Support particle cannon 5E/14S + 1 MoS = 15 (Splash +1 AP does NOT apply to Battle Armor)
      final ppcShot = Damage(5, 'E', 15, 'S', 50, 4, 'Single', 1);

      final res = CombatCalculator.resolveArmorLayers([phalanxChest], ppcShot);
      expect(res.steps.first.tacticalDamage, 2);
      expect(res.updatedLayers.first.integrity, 8);
    });

    test('Peter vs Phalanx (pp. 186–187): 2 tactical damage, 1 damage to the wearer', () {
      final phalanx = listOfBattleArmor
          .firstWhere((suit) => suit.name == 'Phalanx')
          .copy();
      // 5E/14S with +1 damage for MoS 4.
      final hit = Damage(5, 'E', 15, 'S', 50, 4, 'Single', 1);

      final res = CombatCalculator.resolveArmorLayers([phalanx.armor.first], hit);
      expect(res.steps.first.tacticalDamage, 2);
      expect(res.finalDamage.damage, 1);
    });

    group('Battle Armor damage (pp. 186–187)', () {
      Armor suit({
        int bar = 4,
        int integrity = 10,
        bool exoskeleton = false,
        bool extendedLifeSupport = false,
        bool fireResistant = false,
      }) {
        return Armor(
          name: 'Chest',
          type: 'Battle Armor',
          melee: bar,
          ballistic: bar,
          energy: bar,
          explosive: bar,
          integrity: integrity,
          maxIntegrity: integrity,
          exoskeleton: exoskeleton,
          extendedLifeSupport: extendedLifeSupport,
          fireResistant: fireResistant,
        );
      }

      void expectHit(
        Armor armor,
        Damage damage, {
        required int tactical,
        required int wearer,
      }) {
        final res = CombatCalculator.resolveArmorLayers([armor], damage);
        expect(res.steps.first.tacticalDamage, tactical);
        expect(res.finalDamage.damage, wearer);
      }

      Damage hit(int ap, String type, int bd, {String effect = ' '}) =>
          Damage(ap, type, bd, effect, 1, 0, 'Single', 1);

      test('Subduing damage harms neither the suit nor the wearer', () {
        expectHit(suit(), hit(4, 'M', 12, effect: 'D'), tactical: 0, wearer: 0);
      });

      test('Exoskeletons triple the damage to the wearer', () {
        // 12 / 4 = 3 tactical damage.
        expectHit(suit(), hit(4, 'M', 12), tactical: 3, wearer: 2);
        expectHit(
          suit(exoskeleton: true, extendedLifeSupport: true),
          hit(4, 'M', 12),
          tactical: 3,
          wearer: 6,
        );
      });

      test('Exoskeletons without extended life support lose 2 BAR', () {
        // BAR 4 - 2 = 2: 6 / 2 = 3 tactical damage.
        expectHit(
          suit(exoskeleton: true),
          hit(4, 'M', 6),
          tactical: 3,
          wearer: 6,
        );
      });

      test('Fire-resistant armor has BAR 10 against Incendiary damage only', () {
        final normal = hit(4, 'E', 14);
        final burning = hit(4, 'E', 14)..incendiary = true;
        // 14 / 4 = 3.5, rounded to 4.
        expectHit(suit(fireResistant: true), normal, tactical: 4, wearer: 3);
        expectHit(suit(), burning, tactical: 4, wearer: 3);
        // 14 - (10 - 4) = 8; 8 / 10 = 0.8, rounded to 1.
        expectHit(suit(fireResistant: true), burning, tactical: 1, wearer: 0);
      });

      test('BAR 0 is destroyed by any damage, without dividing by zero', () {
        expectHit(
          suit(bar: 0, integrity: 3),
          hit(0, 'M', 1),
          tactical: 3,
          wearer: 2,
        );
        expectHit(
          suit(bar: 0, integrity: 3),
          hit(0, 'M', 0),
          tactical: 0,
          wearer: 0,
        );
      });

      test('A destroyed location passes on Tactical Damage - 1', () {
        // 35 / 7 = 5 tactical damage on a location with 3 points left.
        expectHit(
          suit(bar: 7, integrity: 3),
          hit(7, 'B', 35),
          tactical: 3,
          wearer: 4,
        );
      });

      test('Damage without a BAR column does not crash or harm the suit', () {
        expectHit(suit(), hit(5, 'S', 5, effect: 'C'), tactical: 0, wearer: 0);
      });
    });

    test('Every battle armor suit matches the BAR table (p. 187)', () {
      const clan = {
        1: '4/4/5/4', 2: '5/5/6/5', 3: '6/5/6/5', 4: '7/6/6/6',
        5: '7/7/6/6', 6: '8/7/6/6', 7: '8/7/7/7', 8: '9/7/7/7',
        9: '9/8/7/7', 10: '9/8/8/8', 11: '9/9/8/8', 12: '10/9/8/8',
        13: '10/9/9/8', 14: '10/9/9/8', 15: '10/9/9/9', 16: '10/10/9/9',
        17: '10/10/9/9', 18: '10/10/9/9',
      };
      const innerSphere = {
        1: '4/4/5/4', 2: '4/5/6/5', 3: '5/5/6/5', 4: '6/6/6/5',
        5: '7/7/6/6', 6: '8/7/6/6', 7: '8/7/6/6', 8: '9/7/7/7',
        9: '9/8/7/7', 10: '9/8/8/7', 11: '9/8/8/8', 12: '9/9/8/8',
        13: '10/9/8/8', 14: '10/9/9/8', 15: '10/9/9/9', 16: '10/10/9/9',
        17: '10/10/9/9', 18: '10/10/9/9',
      };

      for (final suit in listOfBattleArmor) {
        final table = suit.name!.contains('(Clan)') ? clan : innerSphere;
        for (final piece in suit.armor) {
          expect(
            '${piece.melee}/${piece.ballistic}/${piece.energy}/${piece.explosive}',
            table[piece.maxIntegrity],
            reason: '${suit.name} with ${piece.maxIntegrity} armor points',
          );
        }
      }
      final afreet = listOfBattleArmor.firstWhere(
        (suit) => suit.name == 'Afreet (Clan)',
      );
      expect(afreet.armor.first.maxIntegrity, 5);
    });
  });
}
