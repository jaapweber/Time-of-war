import 'dart:math';

import '../data/skills.dart';
import '../models/armor.dart';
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

  static int computeLocationDamage({
    required int damageOnLocation,
    required String location,
    required Person person,
  }) {
    if (damageOnLocation <= 0) return 0;

    int scaledDamage;
    switch (location) {
      case 'Head':
        scaledDamage = damageOnLocation * 2;
      case 'Chest':
      case 'Abdomen':
        scaledDamage = damageOnLocation;
      case 'Left arm':
      case 'Right arm':
        scaledDamage = (damageOnLocation * 0.5).ceil();
      case 'Left leg':
      case 'Right leg':
        scaledDamage = (damageOnLocation * 0.75).ceil();
      case 'Left foot':
      case 'Right foot':
      case 'Left hand':
      case 'Right hand':
        scaledDamage = (damageOnLocation * 0.25).ceil();
      default:
        scaledDamage = 0;
    }

    final hasGlassJaw = person.traits.any(
      (element) => element.traitName == 'Glass Jaw',
    );
    final hasToughness = person.traits.any(
      (element) => element.traitName == 'Toughness',
    );

    if (hasGlassJaw) {
      scaledDamage = (scaledDamage * 1.5).ceil();
    } else if (hasToughness) {
      scaledDamage = (scaledDamage * 0.75).ceil();
    }

    return scaledDamage;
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
    final skillData = findSkillFromData(weapon.weaponSkill);
    final skillIndex = person.skills.indexWhere(
      (element) => element.skillName == weapon.weaponSkill,
    );

    if (skillIndex == -1 || person.skills[skillIndex].skillLevel == null) {
      return untrainedSkillRoll(skillData, person);
    }

    var skillLevel = person.skills[skillIndex].skillLevel!;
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
}
