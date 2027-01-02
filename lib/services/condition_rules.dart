import 'dart:math';

import '../models/person.dart';
import 'combat_calculator.dart';

/// A 2D6 check against one target number, with every modifier named.
class AttributeCheck {
  final String title;
  final int targetNumber;
  final List<(String, int)> modifiers;

  const AttributeCheck({
    required this.title,
    required this.modifiers,
    this.targetNumber = 12,
  });

  int get totalModifier => modifiers.fold(0, (sum, m) => sum + m.$2);

  /// At least 3, because a natural 2 always fails (p. 41).
  int get neededRoll => max(targetNumber - totalModifier, 3);

  /// [bonus] is the extra 1D6 a natural 12 earns (p. 41).
  int total(int roll, {int bonus = 0}) =>
      roll + totalModifier + (roll == 12 ? bonus : 0);

  bool passes(int roll, {int bonus = 0}) =>
      roll != 2 && total(roll, bonus: bonus) >= targetNumber;
}

/// Injury, unconsciousness, stun and death (pp. 179, 182-184, 191-192).
class ConditionRules {
  static bool hasTrait(Person person, String name) =>
      person.traits.any((trait) => trait.traitName == name);

  static int damageCapacity(Person person) =>
      CombatCalculator.attributeScore(person, 'BOD') * 2;

  static int fatigueCapacity(Person person) =>
      CombatCalculator.attributeScore(person, 'WIL') * 2;

  /// -1 per 25 percent of the damage capacity or part of it (p. 182). Pain
  /// Resistance takes off one point (p. 121).
  static int injuryModifier(Person person) {
    final damage = person.condition.damageReceived;
    final capacity = damageCapacity(person);
    if (damage <= 0) return 0;
    final steps = capacity <= 0 ? 4 : min((damage * 4 / capacity).ceil(), 4);
    return -(hasTrait(person, 'Pain Resistance') ? steps - 1 : steps);
  }

  /// More than 2 x BOD Standard damage kills (p. 184).
  static bool isDead(Person person) =>
      person.condition.damageReceived > damageCapacity(person);

  /// Pain Resistance ignores Stun while Standard damage and Fatigue together
  /// are below BOD (p. 121).
  static bool ignoresStun(Person person) =>
      hasTrait(person, 'Pain Resistance') &&
      person.condition.damageReceived + person.condition.fatigue <
          CombatCalculator.attributeScore(person, 'BOD');

  /// Fatigue beyond 2 x WIL knocks out, and the excess becomes Standard
  /// damage (p. 179).
  static ({int fatigue, int overflow}) addFatigue(Person person, int points) {
    final capacity = fatigueCapacity(person);
    final total = max(person.condition.fatigue + points, 0);
    return (
      fatigue: min(total, capacity),
      overflow: max(total - capacity, 0),
    );
  }

  /// Fatigue from exertion and Continuous damage (pp. 184, 189); half points
  /// are dropped (errata v4.0 for p. 189).
  static int continuousFatigue(Person person, int points) {
    var result = points.toDouble();
    if (hasTrait(person, 'Glass Jaw')) result *= 2;
    if (hasTrait(person, 'Handicap')) result *= 2;
    if (hasTrait(person, 'Toughness')) result = (result * 0.5).floorToDouble();
    if (hasTrait(person, 'Fit')) result = (result * 0.5).floorToDouble();
    return result.toInt();
  }

  static AttributeCheck consciousnessCheck(Person person) => AttributeCheck(
    title: 'Consciousness Check',
    modifiers: [
      ('WIL', CombatCalculator.attributeScore(person, 'WIL')),
      ('BOD', CombatCalculator.attributeScore(person, 'BOD')),
      ('Injury', injuryModifier(person)),
      ('Fatigue', CombatCalculator.fatigueModifier(person)),
    ],
  );

  /// Unmodified: no Injury or Fatigue (p. 184).
  static AttributeCheck bleedingCheck(Person person) => AttributeCheck(
    title: 'Bleeding Check',
    modifiers: [('BOD', CombatCalculator.attributeScore(person, 'BOD'))],
  );

  static AttributeCheck knockdownCheck(Person person) => AttributeCheck(
    title: 'Knockdown Check',
    modifiers: [
      ('RFL', CombatCalculator.attributeScore(person, 'RFL')),
      ('Injury', injuryModifier(person)),
      ('Fatigue', CombatCalculator.fatigueModifier(person)),
    ],
  );

  /// Holding on to an object or a grapple after a hand wound (p. 191).
  static AttributeCheck gripCheck(Person person, {required bool left}) {
    final condition = person.condition;
    return AttributeCheck(
      title: 'Hold On Check',
      modifiers: [
        ('DEX', CombatCalculator.attributeScore(person, 'DEX')),
        ('Injury', injuryModifier(person)),
        (
          'Hand and arm wounds',
          left
              ? -(condition.leftHandModifier + condition.leftArmModifier)
              : -(condition.rightHandModifier + condition.rightArmModifier),
        ),
        ('Fatigue', CombatCalculator.fatigueModifier(person)),
      ],
    );
  }

  /// A Bleeding Check follows more than half of BOD in Standard damage
  /// (p. 184).
  static bool causesBleedingCheck(Person person, int damage) =>
      damage > (CombatCalculator.attributeScore(person, 'BOD') / 2).ceil();
}

enum LocationEffect { none, dazed, deafened, blinded, knockdown, internal }

/// The 1D6 result for a head or torso hit (p. 191).
LocationEffect locationEffectFor(String location, int roll) =>
    switch (location) {
      'Head' => switch (roll) {
        <= 4 => LocationEffect.dazed,
        5 => LocationEffect.deafened,
        _ => LocationEffect.blinded,
      },
      'Chest' => switch (roll) {
        <= 3 => LocationEffect.none,
        4 => LocationEffect.dazed,
        5 => LocationEffect.knockdown,
        _ => LocationEffect.internal,
      },
      'Abdomen' => switch (roll) {
        <= 2 => LocationEffect.none,
        <= 4 => LocationEffect.dazed,
        5 => LocationEffect.knockdown,
        _ => LocationEffect.internal,
      },
      _ => LocationEffect.none,
    };
