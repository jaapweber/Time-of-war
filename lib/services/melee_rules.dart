import '../models/armor.dart';
import '../models/person.dart';
import '../models/weapon.dart';
import 'combat_calculator.dart';
import 'condition_rules.dart';

enum GrappleOutcome { held, broken }

/// Melee rules that are not part of the exchange itself (pp. 176-177).
class MeleeRules {
  static Weapon? weaponNamed(Person person, String name) =>
      person.weapons.where((weapon) => weapon.weaponName == name).firstOrNull;

  static int _level(Person person, String skill) =>
      person.skills
          .where((s) => s.skillName == skill)
          .map((s) => s.skillLevel ?? 0)
          .firstOrNull ??
      0;

  /// Holding back with a lethal melee weapon takes Melee Weapons 2 (p. 177).
  /// Unarmed and `D` weapons always subdue.
  static bool canSubdue(Person person, String weaponName) {
    final weapon = weaponNamed(person, weaponName);
    if (weapon == null) return true;
    if ((weapon.damageEffect ?? '').contains('D')) return true;
    if (weapon.weaponSkill == 'Martial Arts') return true;
    return weapon.weaponSkill == 'Melee Weapons' &&
        person.skills.any((s) => s.skillName == 'Melee Weapons') &&
        _level(person, 'Melee Weapons') >= 2;
  }

  /// AP 0 cannot get through a barrier with a BAR of 1 or more (p. 176).
  static bool stoppedByBarrier(
    Person attacker,
    String weaponName,
    Armor barrier,
  ) =>
      (weaponNamed(attacker, weaponName)?.armorPiercing ?? 0) == 0 &&
      barrier.ballistic >= 1;

  /// The Opposed STR Check to maintain or break a grapple: Martial Arts level,
  /// Injury, Fatigue and +2 for the grappler or +1 for the grappled (p. 176).
  static AttributeCheck grappleCheck(
    Person person, {
    required bool isGrappler,
  }) => AttributeCheck(
    title: 'Grapple',
    modifiers: [
      ('STR', CombatCalculator.attributeScore(person, 'STR')),
      ('Martial Arts', _level(person, 'Martial Arts')),
      ('Injury', ConditionRules.injuryModifier(person)),
      ('Fatigue', CombatCalculator.fatigueModifier(person)),
      (isGrappler ? 'Grappler' : 'Grappled', isGrappler ? 2 : 1),
    ],
  );

  /// The grapple breaks when the grappler fails or the grappled has the higher
  /// MoS.
  static GrappleOutcome resolveGrapple({
    required AttributeCheck grappler,
    required int grapplerRoll,
    required AttributeCheck grappled,
    required int grappledRoll,
  }) {
    if (!grappler.passes(grapplerRoll)) return GrappleOutcome.broken;
    final escapes =
        grappled.passes(grappledRoll) &&
        grappled.total(grappledRoll) > grappler.total(grapplerRoll);
    return escapes ? GrappleOutcome.broken : GrappleOutcome.held;
  }
}
