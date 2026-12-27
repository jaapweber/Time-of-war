import 'dart:math';

import '../data/skills.dart';
import '../models/armor.dart';
import '../models/condition.dart';
import '../models/damage.dart';
import '../models/person.dart';
import '../models/skills.dart';
import '../models/weapon.dart';
import '../utils/TakePersonalDamage.dart';
import '../utils/armorLocation.dart';

class ArmorLayerStep {
  final Armor before;
  final Armor after;
  final Damage damageBefore;
  final Damage damageAfter;

  const ArmorLayerStep({
    required this.before,
    required this.after,
    required this.damageBefore,
    required this.damageAfter,
  });

  int get tacticalDamage =>
      max((before.integrity ?? 0) - (after.integrity ?? 0), 0);
}

class ArmorResolutionResult {
  final List<ArmorLayerStep> steps;
  final Damage finalDamage;
  final List<Armor> updatedLayers;

  const ArmorResolutionResult({
    required this.steps,
    required this.finalDamage,
    required this.updatedLayers,
  });
}

class SkillRollResult {
  final int rollModifier;
  final int targetNumber;

  const SkillRollResult({
    required this.rollModifier,
    required this.targetNumber,
  });
}

class RangedToHitResult {
  final int totalModifier;
  final int targetNumber;
  final int coverModifierApplied;
  final bool isCoverHit;

  const RangedToHitResult({
    required this.totalModifier,
    required this.targetNumber,
    this.coverModifierApplied = 0,
    this.isCoverHit = false,
  });
}

class MeleeToHitResult {
  final int totalModifier;
  final int targetNumber;
  final bool targetImmobile;

  const MeleeToHitResult({
    required this.totalModifier,
    required this.targetNumber,
    this.targetImmobile = false,
  });
}

enum MeleeExchangeOutcome {
  attackerHits,
  mutualHit,
  attackNegated,
  defenderCounterstrike,
  bothMiss,
}

class MeleeSideEvaluation {
  final int totalModifier;
  final int targetNumber;
  final bool isUntrained;
  final int? naturalRoll;
  final int? mos; // modifiedRoll - targetNumber (null if not rolled)

  const MeleeSideEvaluation({
    required this.totalModifier,
    required this.targetNumber,
    this.isUntrained = false,
    this.naturalRoll,
    this.mos,
  });

  bool get isSuccess => (mos ?? -999) >= 0 && naturalRoll != 2;
  bool get isFumble => naturalRoll == 2;
  int get minimumDiceNeeded => max(3, targetNumber - totalModifier);
}

class MeleeExchangeResult {
  final MeleeExchangeOutcome outcome;
  final String title;
  final String summary;
  final int netMoS;
  final Damage? damageToDefender;
  final Damage? damageToAttacker;

  const MeleeExchangeResult({
    required this.outcome,
    required this.title,
    required this.summary,
    this.netMoS = 0,
    this.damageToDefender,
    this.damageToAttacker,
  });
}

class CombatCalculator {
  const CombatCalculator._();

  static int effectiveArmorPiercing({
    required int armorPiercing,
    required int range,
    required int? weaponRangeLong,
    required String? weaponNotes,
  }) {
    if (weaponRangeLong != null &&
        range > weaponRangeLong &&
        !(weaponNotes ?? '').toLowerCase().contains('gyrojet')) {
      return armorPiercing - 1 < 0 ? 0 : armorPiercing - 1;
    }
    return armorPiercing;
  }

  static RangedToHitResult evaluateRangedRoll({
    required RangedToHitResult result,
    required int naturalRoll,
  }) {
    final modifiedRoll = naturalRoll + result.totalModifier;
    final isCoverHit =
        modifiedRoll < result.targetNumber &&
        modifiedRoll - result.coverModifierApplied >= result.targetNumber;
    return RangedToHitResult(
      totalModifier: result.totalModifier,
      targetNumber: result.targetNumber,
      coverModifierApplied: result.coverModifierApplied,
      isCoverHit: isCoverHit,
    );
  }

  static const Map<String, List<String>> _adjacentLocations = {
    'Head': ['Chest'],
    'Chest': ['Head', 'Abdomen', 'Left arm', 'Right arm'],
    'Abdomen': ['Chest', 'Left leg', 'Right leg'],
    'Left arm': ['Chest', 'Left hand'],
    'Right arm': ['Chest', 'Right hand'],
    'Left hand': ['Left arm'],
    'Right hand': ['Right arm'],
    'Left leg': ['Abdomen', 'Left foot'],
    'Right leg': ['Abdomen', 'Right foot'],
    'Left foot': ['Left leg'],
    'Right foot': ['Right leg'],
  };

  static List<String> adjacentBodyLocations(String location) {
    return _adjacentLocations[location] ?? const [];
  }

  static int armorBarForDamageType(Armor armor, String damageType) {
    switch (damageType) {
      case 'M':
        return armor.melee;
      case 'B':
        return armor.ballistic;
      case 'E':
        return armor.energy;
      case 'X':
        return armor.explosive;
      default:
        return 0;
    }
  }

  static String battleArmorLocationName(String location) {
    switch (location) {
      case 'Head':
        return 'Head';
      case 'Chest':
      case 'Abdomen':
        return 'Chest';
      case 'Left arm':
      case 'Left hand':
        return 'Left arm';
      case 'Right arm':
      case 'Right hand':
        return 'Right arm';
      case 'Left leg':
      case 'Left foot':
        return 'Left leg';
      case 'Right leg':
      case 'Right foot':
        return 'Right leg';
      default:
        return 'Chest';
    }
  }

  static Armor? battleArmorPieceForLocation(
    BattleArmor battleArmor,
    String location,
  ) {
    final targetName = battleArmorLocationName(location);
    final idx = battleArmor.armor.indexWhere((a) => a.name == targetName);
    if (idx == -1) return null;
    return battleArmor.armor[idx];
  }

  static int effectiveLocationBar(
    Person person,
    String location,
    String damageType, {
    bool battleArmor = false,
  }) {
    if (battleArmor && person.battleArmor != null) {
      final piece = battleArmorPieceForLocation(person.battleArmor!, location);
      if (piece == null || (piece.integrity ?? 0) <= 0) {
        return 0;
      }
      return armorBarForDamageType(piece, damageType);
    }

    final layers = protectionForLocation(
      person,
      location,
      battleArmor: false,
    ).where((armor) => armor.type != 'Barrier');
    var totalBar = 0;
    for (final armor in layers) {
      totalBar += armorBarForDamageType(armor, damageType);
    }
    return totalBar;
  }

  static String weakestSplashLocation(
    Person person,
    String struckLocation,
    String damageType, {
    bool battleArmor = false,
  }) {
    if (struckLocation == 'Location' || struckLocation.isEmpty) {
      return struckLocation;
    }

    var weakestLocation = struckLocation;
    var lowestBar = effectiveLocationBar(
      person,
      struckLocation,
      damageType,
      battleArmor: battleArmor,
    );

    for (final adjacent in adjacentBodyLocations(struckLocation)) {
      final bar = effectiveLocationBar(
        person,
        adjacent,
        damageType,
        battleArmor: battleArmor,
      );
      if (bar < lowestBar) {
        lowestBar = bar;
        weakestLocation = adjacent;
      }
    }

    return weakestLocation;
  }

  static List<Armor> splashProtectionForLocation(
    Person person,
    String struckLocation,
    String damageType, {
    bool battleArmor = false,
    List<Armor>? currentProtection,
  }) {
    final useBattleArmor = battleArmor && person.battleArmor != null;
    final barriers =
        (currentProtection ??
                protectionForLocation(
                  person,
                  struckLocation,
                  battleArmor: useBattleArmor,
                ))
            .where((armor) => armor.type == 'Barrier')
            .toList();

    final targetLocation = weakestSplashLocation(
      person,
      struckLocation,
      damageType,
      battleArmor: useBattleArmor,
    );

    final bodyArmor = protectionForLocation(
      person,
      targetLocation,
      battleArmor: useBattleArmor,
    ).where((armor) => armor.type != 'Barrier');

    return [...barriers, ...bodyArmor];
  }

  static Damage cloneDamage(Damage input) {
    return Damage(
      input.armorPiercing,
      input.damageType,
      input.damage,
      input.damageEffect,
      input.range,
      input.MoS,
      input.fireMode,
      input.shotsFired,
      incendiary: input.incendiary,
    );
  }

  static ArmorResolutionResult resolveArmorLayers(
    List<Armor> layers,
    Damage inputDamage,
  ) {
    var currentDamage = cloneDamage(inputDamage);
    final steps = <ArmorLayerStep>[];
    final updatedLayers = <Armor>[];

    for (final layer in layers) {
      final damageBefore = cloneDamage(currentDamage);
      final List result;
      if (layer.type == 'Barrier') {
        result = damageBarrier(layer, currentDamage);
      } else if (layer.type == 'Battle Armor') {
        result = damageBattleArmor(layer, currentDamage);
      } else {
        result = damagePersonalArmor(layer, currentDamage);
      }

      final afterArmor = result[0] as Armor;
      final afterDamage = result[1] as Damage;
      steps.add(
        ArmorLayerStep(
          before: layer,
          after: afterArmor,
          damageBefore: damageBefore,
          damageAfter: afterDamage,
        ),
      );
      updatedLayers.add(afterArmor);
      currentDamage = afterDamage;
    }

    return ArmorResolutionResult(
      steps: steps,
      finalDamage: currentDamage,
      updatedLayers: updatedLayers,
    );
  }

  /// Damage multiplier from the Location Effects Table (p. 191).
  static double locationMultiplier(String location) {
    switch (location) {
      case 'Head':
        return 2;
      case 'Chest':
      case 'Abdomen':
        return 1;
      case 'Left leg':
      case 'Right leg':
        return 0.75;
      case 'Left arm':
      case 'Right arm':
        return 0.5;
      case 'Left foot':
      case 'Right foot':
      case 'Left hand':
      case 'Right hand':
        return 0.25;
      default:
        return 0;
    }
  }

  /// Standard damage after the location multiplier and Traits, rounded up once
  /// at the end (p. 184, p. 190).
  static int computeLocationDamage({
    required int damageOnLocation,
    required String location,
    required Person person,
  }) {
    return _scaleForLocation(
      damageOnLocation,
      location,
      person,
      glassJaw: 1.5,
      toughness: 0.75,
    );
  }

  /// Fatigue from a subduing hit, scaled the same way (p. 184, p. 190).
  static int computeLocationFatigue({
    required int damageOnLocation,
    required String location,
    required Person person,
  }) {
    return _scaleForLocation(
      damageOnLocation,
      location,
      person,
      glassJaw: 2,
      toughness: 0.5,
    );
  }

  static int _scaleForLocation(
    int damage,
    String location,
    Person person, {
    required double glassJaw,
    required double toughness,
  }) {
    if (damage <= 0) return 0;

    bool hasTrait(String name) =>
        person.traits.any((trait) => trait.traitName == name);
    final traitFactor = hasTrait('Glass Jaw')
        ? glassJaw
        : hasTrait('Toughness')
        ? toughness
        : 1.0;
    return (damage * locationMultiplier(location) * traitFactor).ceil();
  }

  static bool isSubduingDamage(Damage damage) {
    return (damage.damageEffect ?? '').contains('D');
  }

  static bool isSplashDamage(Damage damage) {
    return (damage.damageEffect ?? '').contains('S');
  }

  static int attributeScore(Person person, String attribute) {
    final index = person.attributes.indexWhere(
      (element) => element.statName == attribute,
    );
    return index != -1 ? person.attributes[index].statValue : 0;
  }

  static int attributeModifier(Person person, String attribute) {
    final value = attributeScore(person, attribute);
    if (value == 0) return -4;
    if (value == 1) return -2;
    if (value < 4) return -1;
    if (value < 7) return 0;
    if (value < 10) return 1;
    return 2;
  }

  static int fatigueModifier(Person person) {
    final wil = attributeScore(person, 'WIL');
    final fatigue = person.condition.fatigue;
    return fatigue - wil > 0 ? (fatigue - wil) * -1 : 0;
  }

  /// Attack roll modifier for the character's encumbrance level (p. 178).
  static int encumbranceModifier(Person person) {
    switch (person.condition.encumberance) {
      case Encumberance.encumbered:
        return -1;
      case Encumberance.veryEncumbered:
        return -2;
      case Encumberance.overloaded:
        return -3;
      case Encumberance.normal:
      case null:
        return 0;
    }
  }

  static int acrobaticsModifier(Person person) {
    final index = person.skills.indexWhere(
      (element) => element.skillName == 'Acrobatics',
    );
    if (index == -1) return 0;
    return min(person.skills[index].skillLevel ?? 0, 4) * -1;
  }

  static int handArmInjuryModifier(Person person, {required bool offhand}) {
    final condition = person.condition;
    final leftTotal = condition.leftArmModifier + condition.leftHandModifier;
    final rightTotal = condition.rightArmModifier + condition.rightHandModifier;

    switch (person.handedNess) {
      case HandedNess.left:
        return (offhand ? rightTotal : leftTotal) * -1;
      case HandedNess.right:
        return (!offhand ? rightTotal : leftTotal) * -1;
      case HandedNess.ambidextrous:
        return min(rightTotal, leftTotal) * -1;
      case null:
        return 1000;
    }
  }

  static SkillRollResult untrainedSkillRoll(Skill skill, Person person) {
    switch (skill.complexity) {
      case 'SB':
        return SkillRollResult(
          rollModifier: attributeScore(person, skill.link1) - 4,
          targetNumber: 12,
        );
      case 'CB':
        return SkillRollResult(
          rollModifier: attributeScore(person, skill.link1) - 5,
          targetNumber: 12,
        );
      case 'SA':
        return SkillRollResult(
          rollModifier:
              attributeScore(person, skill.link1) +
              attributeScore(person, skill.link2!) -
              4,
          targetNumber: 18,
        );
      case 'CA':
        return SkillRollResult(
          rollModifier:
              attributeScore(person, skill.link1) +
              attributeScore(person, skill.link2!) -
              5,
          targetNumber: 18,
        );
      default:
        return const SkillRollResult(rollModifier: 0, targetNumber: 12);
    }
  }

  static SkillRollResult weaponSkillRoll(Person person, int weaponIndex) {
    if (weaponIndex < 0 || weaponIndex >= person.weapons.length) {
      return const SkillRollResult(rollModifier: 0, targetNumber: 0);
    }

    final weapon = person.weapons[weaponIndex];
    final skillIndex = person.skills.indexWhere(
      (element) => element.skillName == weapon.weaponSkill,
    );

    if (skillIndex == -1 || person.skills[skillIndex].skillLevel == null) {
      return untrainedSkillRoll(findSkillFromData(weapon.weaponSkill), person);
    }

    var skillLevel = person.skills[skillIndex].skillLevel!;
    final skillData = findSkillFromData(
      weapon.weaponSkill,
      skillLevel: skillLevel,
    );
    final link1Mod = attributeModifier(person, skillData.link1);
    final link2Mod = skillData.link2 != null
        ? attributeModifier(person, skillData.link2!)
        : 0;

    final spec = person.skills[skillIndex].specialisation;
    if (spec != null && spec.isNotEmpty) {
      if (spec == weapon.weaponSpecialisation) {
        skillLevel += 1;
      } else {
        skillLevel -= 1;
      }
    }

    return SkillRollResult(
      rollModifier: skillLevel + link1Mod + link2Mod,
      targetNumber: skillData.targetNumber,
    );
  }

  static int meleeWeaponSkillRoll(Person person, int weaponIndex) {
    if (weaponIndex < 0 || weaponIndex >= person.weapons.length) {
      return 0;
    }

    final weapon = person.weapons[weaponIndex];
    final skillData = findSkillFromData(weapon.weaponSkill);
    final skillIndex = person.skills.indexWhere(
      (element) => element.skillName == weapon.weaponSkill,
    );

    final int skillLevel;
    if (skillIndex == -1) {
      skillLevel = -1;
    } else {
      skillLevel = person.skills[skillIndex].skillLevel ?? 0;
    }

    final link1Mod = attributeModifier(person, skillData.link1);
    final link2Mod = skillData.link2 != null
        ? attributeModifier(person, skillData.link2!)
        : 0;
    final link = link1Mod + link2Mod;

    var weaponRoll = skillLevel == -1 ? -4 + link : skillLevel + link;

    if (skillLevel != -1 && skillIndex != -1) {
      final spec = person.skills[skillIndex].specialisation;
      if (spec != null && spec.isNotEmpty) {
        if (spec == weapon.weaponSpecialisation) {
          weaponRoll += 1;
        } else {
          weaponRoll -= 1;
        }
      }
    }

    return weaponRoll;
  }

  /// Parses explicit to-hit bonuses/penalties from a weapon's notes string,
  /// e.g. '+1 TO ATTACK ROLL', '-2 TO ATTACK', '+1 TO-HIT'.
  static int weaponAttackNoteModifier(String? notes) {
    if (notes == null || notes.trim().isEmpty) return 0;

    final upper = notes.toUpperCase();
    final match = RegExp(
      r'([+-]\s*\d+)\s*TO[\s-]*(?:ATTACK|HIT)(?:\s+ROLL)?',
    ).firstMatch(upper);

    if (match == null) return 0;
    final raw = match.group(1)!.replaceAll(' ', '');
    return int.tryParse(raw) ?? 0;
  }

  /// Parses explicit penalties applied to an opponent's defense roll
  /// from the attacker's weapon notes, e.g. 'OPPONENT -2 TO DEFENSE ROLL'.
  static int opponentDefenseNoteModifier(String? notes) {
    if (notes == null || notes.trim().isEmpty) return 0;

    final upper = notes.toUpperCase();
    final match = RegExp(
      r'OPPONENT\s*([+-]\s*\d+)\s*TO\s*DEFENSE(?:\s+ROLL)?',
    ).firstMatch(upper);

    if (match == null) return 0;
    final raw = match.group(1)!.replaceAll(' ', '');
    return int.tryParse(raw) ?? 0;
  }

  static int movementAttackModifier(String moveMode) {
    switch (moveMode) {
      case 'Stand':
        return 0;
      case 'Walk':
      case 'Treading water':
        return -1;
      case 'Run':
      case 'Crawl':
      case 'Swim':
        return -2;
      case 'Jump':
      case 'Glide':
      case 'Fly':
        return -3;
      case 'Evade':
        return -1000;
      case 'Immobile':
      case 'Prone':
        return 0;
      default:
        return 0;
    }
  }

  static int movementDefenseModifier(
    Person person,
    String moveMode, {
    required bool isMelee,
  }) {
    switch (moveMode) {
      case 'Jump':
      case 'Glide':
      case 'Fly':
        return -2;
      case 'Evade':
        return acrobaticsModifier(person);
      case 'Immobile':
        return 4;
      case 'Crawl':
      case 'Prone':
        return isMelee ? 2 : -1;
      default:
        return 0;
    }
  }

  static int targetMovementModifier(int moved) {
    if (moved < 10) return 0;
    if (moved < 46) return -1;
    if (moved < 76) return -2;
    if (moved < 106) return -3;
    if (moved < 150) return -4;
    return -5;
  }

  static int rangeModifier(int range, Weapon weapon) {
    final short = weapon.rangeShort;
    final medium = weapon.rangeMedium;
    final long = weapon.rangeLong;
    final extreme = weapon.rangeExtreme;

    if (medium == null || long == null || extreme == null) {
      return 1000;
    }
    if (range <= 1) return 1;
    if (range <= short) return 0;
    if (range <= medium) return -2;
    if (range <= long) return -4;
    if (range <= extreme) return -6;
    return 1000;
  }

  static int coverModifier(String value) {
    switch (value) {
      case 'none':
        return 0;
      case 'light':
        return -1;
      case 'moderate':
      case 'indirect with spotter':
        return -2;
      case 'heavy':
        return -3;
      case 'full':
      case 'blind fire':
      case 'indirect w/o spotter':
        return -4;
      default:
        return 0;
    }
  }

  static int sizeModifier(String value) {
    switch (value) {
      case 'Monstrous':
        return 5;
      case 'VeryLarge':
        return 3;
      case 'Large':
        return 1;
      case 'Medium':
        return 0;
      case 'Small':
        return -1;
      case 'VerySmall':
        return -2;
      case 'ExtremelySmall':
        return -3;
      case 'Tiny':
        return -4;
      default:
        return 0;
    }
  }

  static int aimedShotModifier(String? location) {
    switch (location) {
      case 'Head':
      case 'Left hand':
      case 'Right hand':
      case 'Left foot':
      case 'Right foot':
        return -5;
      case 'Chest':
        return -2;
      case 'Abdomen':
      case 'Left arm':
      case 'Right arm':
      case 'Left leg':
      case 'Right leg':
        return -3;
      default:
        return 0;
    }
  }

  static int calculateRangedOwnDefenseModifier({
    required Person person,
    required String moveMode,
    required String size,
    required int distanceMoved,
    required bool stunned,
    required bool surprised,
  }) {
    final moveDef = movementDefenseModifier(person, moveMode, isMelee: false);
    final sizeMod = sizeModifier(size);
    final moveMod = targetMovementModifier(distanceMoved);
    final stunSurpriseMod = (stunned || surprised) ? 2 : 0;
    return sizeMod + moveMod + moveDef + stunSurpriseMod;
  }

  static RangedToHitResult calculateRangedToHitModifiers({
    required Person attacker,
    required int selectedWeaponIndex,
    required int? range,
    required String moveAttacker,
    required String defenderCover,
    required bool lineOfFire,
    required bool aimed,
    required String hitLocation,
    required bool offhand,
    required bool vsMelee,
    required bool secondTarget,
    required bool friendlyInMelee,
    required bool fromBehind,
    required String fireMode,
    required int shotsPerMeter,
    required int defenderTN,
    required int skillModifiers,
    required int carefulAim,
    String losMode = 'direct',
    int customModifier = 0,
  }) {
    if (selectedWeaponIndex < 0 ||
        selectedWeaponIndex >= attacker.weapons.length) {
      return const RangedToHitResult(totalModifier: 0, targetNumber: 0);
    }

    final weapon = attacker.weapons[selectedWeaponIndex];
    final moveAttackModifier = movementAttackModifier(moveAttacker);

    var rangeMod = 0;
    if (range != null) {
      if (weapon.weaponSkill == 'Melee Weapons' ||
          weapon.weaponSkill == 'Martial Arts') {
        rangeMod = range > 1 ? 1000 : 0;
      } else {
        rangeMod = rangeModifier(range, weapon);
      }
    }

    final blast = weapon.damageEffect == 'A' ? 2 : 0;
    var coverMod = coverModifier(defenderCover);
    var losMod = 0;
    var aimedAllowed = true;
    switch (losMode) {
      case 'blind':
        coverMod = 0;
        losMod = -4;
        aimedAllowed = false;
        break;
      case 'indirect_spotter':
        losMod = -2;
        aimedAllowed = false;
        break;
      case 'indirect_no_spotter':
        losMod = -4;
        aimedAllowed = false;
        break;
      case 'direct':
      default:
        losMod = 0;
    }
    final fireModeNormalized = fireMode == 'Select Mode' ? 'Single' : fireMode;
    if (fireModeNormalized == 'Burst' || fireModeNormalized == 'Suppression') {
      aimedAllowed = false;
    }
    final lineMod = losMode == 'direct' && lineOfFire ? -1 : 0;
    final aimedMod = aimed && aimedAllowed ? aimedShotModifier(hitLocation) : 0;

    final offhandMod =
        (offhand && attacker.handedNess != HandedNess.ambidextrous) ? -1 : 0;
    final vsMeleeMod = vsMelee ? -1 : 0;
    final targetMod = secondTarget ? -1 : 0;
    final friendlyMod = friendlyInMelee ? -2 : 0;
    final fromBehindMod = fromBehind ? 1 : 0;

    final handArmMod = handArmInjuryModifier(attacker, offhand: offhand);
    final fatigueMod = fatigueModifier(attacker);

    var burstMod = 0;
    if (fireModeNormalized == 'Burst') {
      burstMod = weapon.recoil ?? 0;
    } else if (fireModeNormalized == 'Controlled') {
      burstMod = -1;
    } else if (fireModeNormalized == 'Suppression') {
      burstMod = -6 + shotsPerMeter + (weapon.recoil ?? 0);
    }

    final skillResult = weaponSkillRoll(attacker, selectedWeaponIndex);

    final total =
        defenderTN +
        moveAttackModifier +
        skillResult.rollModifier +
        fatigueMod +
        encumbranceModifier(attacker) +
        skillModifiers +
        carefulAim +
        rangeMod +
        coverMod +
        lineMod +
        aimedMod +
        offhandMod +
        vsMeleeMod +
        targetMod +
        friendlyMod +
        fromBehindMod +
        handArmMod +
        blast +
        burstMod +
        losMod +
        customModifier;

    return RangedToHitResult(
      totalModifier: total,
      targetNumber: skillResult.targetNumber,
      coverModifierApplied: coverMod,
    );
  }

  static int calculateMeleeDefenseModifier({
    required Person person,
    required String moveMode,
    required String size,
    required int distanceMoved,
    required bool stunned,
    required bool surprised,
  }) {
    final moveDef = movementDefenseModifier(person, moveMode, isMelee: true);
    final sizeMod = sizeModifier(size);
    final moveMod = targetMovementModifier(distanceMoved);
    final stunSurpriseMod = (stunned || surprised) ? 2 : 0;
    return sizeMod + moveMod + moveDef + stunSurpriseMod;
  }

  static MeleeToHitResult calculateMeleeToHitModifiers({
    required Person attacker,
    required int selectedWeaponIndex,
    required String attackerMove,
    required bool attackerSurprised,
    required bool aimed,
    required String hitLocation,
    required int targetDefenseModifier,
    required int attackerDefenseModifier,
    int currentTargetNumber = 0,
  }) {
    if (attackerMove == 'Immobile') {
      return MeleeToHitResult(
        totalModifier: -1000,
        targetNumber: currentTargetNumber,
        targetImmobile: true,
      );
    }

    if (selectedWeaponIndex < 0 ||
        selectedWeaponIndex >= attacker.weapons.length) {
      return MeleeToHitResult(
        totalModifier: 0,
        targetNumber: currentTargetNumber,
      );
    }

    final moveAttackModifier = movementAttackModifier(attackerMove);
    final blast = attacker.weapons[selectedWeaponIndex].damageEffect == 'A'
        ? 2
        : 0;
    final aimedMod = aimed ? aimedShotModifier(hitLocation) : 0;
    final skillRoll = meleeWeaponSkillRoll(attacker, selectedWeaponIndex);
    final surprisedMod = attackerSurprised ? -6 : 0;
    final fatigueMod = fatigueModifier(attacker);

    final total =
        targetDefenseModifier +
        surprisedMod +
        moveAttackModifier +
        skillRoll +
        fatigueMod +
        aimedMod +
        blast +
        attackerDefenseModifier;

    return MeleeToHitResult(
      totalModifier: total,
      targetNumber: currentTargetNumber,
    );
  }

  static String calculateMeleeResultText({
    required int attackerMoS,
    required int defenderMoS,
    required int attackStr,
    required int targetStr,
  }) {
    final attackerNettoMoS = attackerMoS - defenderMoS;
    final attackStrDam = (attackStr / 4).round();
    final targetStrDam = (targetStr / 4).round();
    final mosDam = (attackerNettoMoS / 4).round();

    if (attackerMoS >= 0 && attackerNettoMoS >= 0) {
      return 'You damage your target with your weapon damage and an additional ${attackStrDam + mosDam} damage.';
    }
    if (attackerMoS >= 0 && attackerNettoMoS < 0) {
      return 'Your target may choose to either block the attack completely, or allow both sides to deliver damage.\nYou damage your target with your weapon damage and an additional ${attackStrDam + mosDam} damage.\nYour target damages you with weapon damage and an additional ${targetStrDam + (mosDam * -1)} damage.';
    }
    if (attackerMoS < 0 && defenderMoS >= 0) {
      return 'You suffer damage from your target\'s counterstrike.\nYour target damages you with weapon damage and an additional ${targetStrDam + (mosDam * -1)} damage.';
    }
    return 'All attacks fail, nobody takes damage';
  }

  static SkillRollResult meleeSkillRollForSelection({
    required Person person,
    required String? selectedWeaponName,
  }) {
    // Unarmed / Martial Arts
    if (selectedWeaponName == null ||
        selectedWeaponName == 'Select Weapon' ||
        selectedWeaponName == 'Unarmed' ||
        selectedWeaponName == 'Martial Arts') {
      final maIndex = person.skills.indexWhere(
        (s) => s.skillName == 'Martial Arts',
      );
      if (maIndex == -1 || person.skills[maIndex].skillLevel == null) {
        return untrainedSkillRoll(findSkillFromData('Martial Arts'), person);
      }
      final level = person.skills[maIndex].skillLevel!;
      final skillData = findSkillFromData('Martial Arts', skillLevel: level);
      final link1 = attributeModifier(person, skillData.link1);
      final link2 = skillData.link2 != null
          ? attributeModifier(person, skillData.link2!)
          : 0;
      return SkillRollResult(
        rollModifier: level + link1 + link2,
        targetNumber: skillData.targetNumber,
      );
    }

    // Owned weapon
    final weaponIndex = person.weapons.indexWhere(
      (w) => w.weaponName == selectedWeaponName,
    );
    if (weaponIndex == -1) {
      return const SkillRollResult(rollModifier: 0, targetNumber: 7);
    }
    return weaponSkillRoll(person, weaponIndex);
  }

  static MeleeSideEvaluation evaluateMeleeSide({
    required Person actor,
    required Person opponent,
    required String? selectedWeaponName,
    String? opponentWeaponName,
    required String actorMove,
    required String opponentMove,
    required String opponentSize,
    required int opponentDistanceMoved,
    required bool isDefending,
    required bool actorStunned,
    required bool actorSurprised,
    required bool opponentStunned,
    required bool opponentSurprised,
    required bool offhand,
    required bool fromBehind,
    required bool friendlyInMelee,
    required bool aimed,
    required String hitLocation,
    required bool isGrappleAttempt,
    required bool isGrappler,
    required bool isGrappled,
    required int customModifier,
    int? naturalRoll,
  }) {
    final skillResult = meleeSkillRollForSelection(
      person: actor,
      selectedWeaponName: selectedWeaponName,
    );

    String? selectedWeaponNotes;
    bool isUsingRangedWeapon = false;
    if (selectedWeaponName != null &&
        selectedWeaponName != 'Select Weapon' &&
        selectedWeaponName != 'Unarmed' &&
        selectedWeaponName != 'Martial Arts') {
      final idx = actor.weapons.indexWhere(
        (w) => w.weaponName == selectedWeaponName,
      );
      if (idx != -1) {
        final w = actor.weapons[idx];
        selectedWeaponNotes = w.notes;
        isUsingRangedWeapon =
            w.weaponSkill != 'Melee Weapons' && w.weaponSkill != 'Martial Arts';
      }
    }

    final weaponNoteMod = weaponAttackNoteModifier(selectedWeaponNotes);

    int opponentWeaponDefMod = 0;
    if (isDefending &&
        opponentWeaponName != null &&
        opponentWeaponName != 'Select Weapon' &&
        opponentWeaponName != 'Unarmed' &&
        opponentWeaponName != 'Martial Arts') {
      final oppIdx = opponent.weapons.indexWhere(
        (w) => w.weaponName == opponentWeaponName,
      );
      if (oppIdx != -1) {
        opponentWeaponDefMod = opponentDefenseNoteModifier(
          opponent.weapons[oppIdx].notes,
        );
      }
    }

    final moveAtk = movementAttackModifier(actorMove);
    final moveDefOpp = movementDefenseModifier(
      opponent,
      opponentMove,
      isMelee: true,
    );
    final oppDistMod = targetMovementModifier(opponentDistanceMoved);
    final sizeMod = sizeModifier(opponentSize);
    final fatigueMod = fatigueModifier(actor);
    final encumbranceMod = encumbranceModifier(actor);
    final handArmMod = handArmInjuryModifier(actor, offhand: offhand);

    final defendingMod = isDefending ? -1 : 0;
    final offhandMod =
        (offhand && actor.handedNess != HandedNess.ambidextrous) ? -1 : 0;
    final fromBehindMod = fromBehind ? 1 : 0;
    final friendlyMod = friendlyInMelee ? 2 : 0;
    final actorStunMod = (actorStunned || actorSurprised) ? -6 : 0;
    final oppStunMod = (opponentStunned || opponentSurprised) ? 2 : 0;
    final rangedInMeleeMod =
        isUsingRangedWeapon ? -2 + 1 : 0; // -2 melee penalty, +1 Point-Blank
    final aimedMod = aimed ? aimedShotModifier(hitLocation) : 0;
    final grappleMod = isGrappleAttempt
        ? -1
        : isGrappler
            ? 2
            : isGrappled
                ? 1
                : 0;

    final total =
        skillResult.rollModifier +
        moveAtk +
        moveDefOpp +
        oppDistMod +
        sizeMod +
        fatigueMod +
        encumbranceMod +
        handArmMod +
        defendingMod +
        offhandMod +
        fromBehindMod +
        friendlyMod +
        actorStunMod +
        oppStunMod +
        rangedInMeleeMod +
        weaponNoteMod +
        opponentWeaponDefMod +
        aimedMod +
        grappleMod +
        customModifier;

    final mos = naturalRoll == null
        ? null
        : (naturalRoll + total) - skillResult.targetNumber;

    return MeleeSideEvaluation(
      totalModifier: total,
      targetNumber: skillResult.targetNumber,
      isUntrained: skillResult.targetNumber >= 12,
      naturalRoll: naturalRoll,
      mos: mos,
    );
  }

  /// With [useHitLocations], melee and splash weapons lose 1 AP (p. 190).
  static Damage buildMeleeDamage({
    required Person actor,
    required String? selectedWeaponName,
    required int netMoS,
    required bool forceSubdue,
    bool useHitLocations = false,
  }) {
    final str = attributeScore(actor, 'STR');
    final strBonus = (str / 4).ceil();
    final mosBonus = netMoS > 0 ? (netMoS * 0.25).ceil() : 0;

    if (selectedWeaponName == null ||
        selectedWeaponName == 'Select Weapon' ||
        selectedWeaponName == 'Unarmed' ||
        selectedWeaponName == 'Martial Arts') {
      return Damage(
        0,
        'M',
        strBonus + mosBonus,
        'D',
        1,
        netMoS,
        'Melee',
        0,
      );
    }

    final idx = actor.weapons.indexWhere(
      (w) => w.weaponName == selectedWeaponName,
    );
    if (idx == -1) {
      return Damage(0, 'M', strBonus + mosBonus, 'D', 1, netMoS, 'Melee', 0);
    }

    final weapon = actor.weapons[idx];
    final noStr =
        (weapon.notes ?? '').toUpperCase().contains('DO NOT ADD STR');
    final totalBd = weapon.damage + (noStr ? 0 : strBonus) + mosBonus;
    var effect = weapon.damageEffect ?? '';
    if (forceSubdue && !effect.contains('D')) {
      effect = '${effect}D';
    }

    final losesAp =
        useHitLocations &&
        (weapon.weaponSkill == 'Melee Weapons' ||
            weapon.weaponSkill == 'Martial Arts' ||
            effect.contains('S'));

    return Damage(
      losesAp ? max(weapon.armorPiercing - 1, 0) : weapon.armorPiercing,
      weapon.damageType,
      totalBd,
      effect.isEmpty ? ' ' : effect,
      1,
      netMoS,
      'Melee',
      0,
    );
  }

  /// When both succeed and the defender has the higher MoS, the defender
  /// chooses between a mutual hit and, with [defenderNegates], no damage at all
  /// (errata v4.0 for p. 175). The choice has no effect on other outcomes.
  static MeleeExchangeResult resolveMeleeExchange({
    required Person attacker,
    required Person defender,
    required String? attackerWeaponName,
    required String? defenderWeaponName,
    required int attackerMoS,
    required int defenderMoS,
    required bool attackerFumbled,
    required bool defenderFumbled,
    required bool isGrapple,
    required bool forceSubdue,
    bool useHitLocations = false,
    bool defenderNegates = false,
  }) {
    final attSuccess = !attackerFumbled && attackerMoS >= 0;
    final defSuccess = !defenderFumbled && defenderMoS >= 0;

    // A fumble has the normal MoF. It also fails when the modifiers alone reach
    // the TN; there is no shortfall then, so it adds 0 to the winner's Net MoS.
    final attackerMoF = max(0, -attackerMoS);
    final defenderMoF = max(0, -defenderMoS);

    // Grapple special rules (p. 176)
    if (isGrapple) {
      if (attSuccess && !defSuccess) {
        return const MeleeExchangeResult(
          outcome: MeleeExchangeOutcome.attackerHits,
          title: 'Grapple Successful',
          summary:
              'Attacker restrains Defender (no damage dealt). Attacker gets +2 and Defender gets +1 on subsequent grapple actions.',
        );
      }
      if (!attSuccess && defSuccess) {
        return const MeleeExchangeResult(
          outcome: MeleeExchangeOutcome.defenderCounterstrike,
          title: 'Grapple Reversed!',
          summary:
              'Defender reverses the grapple and restrains Attacker instead (no damage dealt).',
        );
      }
      return const MeleeExchangeResult(
        outcome: MeleeExchangeOutcome.bothMiss,
        title: 'No Grapple',
        summary: 'Combatants remain engaged, but neither is grappled or damaged.',
      );
    }

    // Standard / Subduing Melee Resolution (p. 175)
    if (attSuccess && (!defSuccess || attackerMoS >= defenderMoS)) {
      final netMoS = defSuccess
          ? (attackerMoS - defenderMoS)
          : (attackerMoS + defenderMoF);
      final dmg = buildMeleeDamage(
        actor: attacker,
        selectedWeaponName: attackerWeaponName,
        netMoS: netMoS,
        forceSubdue: forceSubdue,
        useHitLocations: useHitLocations,
      );
      return MeleeExchangeResult(
        outcome: MeleeExchangeOutcome.attackerHits,
        title: 'Attacker Hits!',
        summary:
            '${attacker.name} hits ${defender.name} (Net MoS $netMoS). Inflicts ${dmg.armorPiercing}${dmg.damageType}/${dmg.damage}${dmg.damageEffect?.trim() ?? ''}.',
        netMoS: netMoS,
        damageToDefender: dmg,
      );
    }

    if (attSuccess && defSuccess && attackerMoS < defenderMoS) {
      final defNetMoS = defenderMoS - attackerMoS;
      if (defenderNegates) {
        return MeleeExchangeResult(
          outcome: MeleeExchangeOutcome.attackNegated,
          title: 'Attack Negated',
          summary:
              '${defender.name} fends off ${attacker.name}. No damage is dealt.',
          netMoS: defNetMoS,
        );
      }
      final dmgToDef = buildMeleeDamage(
        actor: attacker,
        selectedWeaponName: attackerWeaponName,
        netMoS: 0,
        forceSubdue: forceSubdue,
        useHitLocations: useHitLocations,
      );
      final dmgToAtt = buildMeleeDamage(
        actor: defender,
        selectedWeaponName: defenderWeaponName,
        netMoS: defNetMoS,
        forceSubdue: false,
        useHitLocations: useHitLocations,
      );
      return MeleeExchangeResult(
        outcome: MeleeExchangeOutcome.mutualHit,
        title: 'Mutual Hit!',
        summary:
            'Both combatants connect. ${attacker.name} deals ${dmgToDef.armorPiercing}${dmgToDef.damageType}/${dmgToDef.damage}${dmgToDef.damageEffect?.trim() ?? ''}; ${defender.name} counterstrikes for ${dmgToAtt.armorPiercing}${dmgToAtt.damageType}/${dmgToAtt.damage}${dmgToAtt.damageEffect?.trim() ?? ''}.',
        netMoS: defNetMoS,
        damageToDefender: dmgToDef,
        damageToAttacker: dmgToAtt,
      );
    }

    if (!attSuccess && defSuccess) {
      final netMoS = defenderMoS + attackerMoF;
      final dmgToAtt = buildMeleeDamage(
        actor: defender,
        selectedWeaponName: defenderWeaponName,
        netMoS: netMoS,
        forceSubdue: false,
        useHitLocations: useHitLocations,
      );
      return MeleeExchangeResult(
        outcome: MeleeExchangeOutcome.defenderCounterstrike,
        title: 'Defender Counterstrikes!',
        summary:
            '${defender.name} counterstrikes ${attacker.name} (Net MoS $netMoS). Inflicts ${dmgToAtt.armorPiercing}${dmgToAtt.damageType}/${dmgToAtt.damage}${dmgToAtt.damageEffect?.trim() ?? ''}.',
        netMoS: netMoS,
        damageToAttacker: dmgToAtt,
      );
    }

    return const MeleeExchangeResult(
      outcome: MeleeExchangeOutcome.bothMiss,
      title: 'Both Miss',
      summary: 'Neither combatant connects. No damage is dealt.',
    );
  }
}