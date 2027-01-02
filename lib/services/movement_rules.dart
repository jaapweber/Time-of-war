import 'dart:math';

import '../models/movement.dart';
import '../models/person.dart';
import 'combat_calculator.dart';

/// Movement rates from STR, RFL and skills (p. 168), less the meters lost to
/// leg and foot wounds (p. 191).
class MovementRules {
  /// Negative when the wounds cost more than the character could walk.
  static int walkingBeforeFloor(Person person, int penalty) =>
      CombatCalculator.attributeScore(person, 'STR') +
      CombatCalculator.attributeScore(person, 'RFL') -
      penalty;

  static Movement ratesFor(Person person, {int? penalty}) {
    final lost = penalty ?? person.movement.movementPenalty ?? 0;
    final walk = max(walkingBeforeFloor(person, lost), 0);
    if (walk == 0) {
      // A character who cannot walk cannot move at all (p. 183).
      return Movement(
        walk: 0,
        run: 0,
        sprint: 0,
        climb: 0,
        crawl: 0,
        swim: 0,
        evade: 0,
        movementPenalty: lost,
      );
    }

    final run =
        10 +
        CombatCalculator.attributeScore(person, 'STR') +
        CombatCalculator.attributeScore(person, 'RFL') +
        (_level(person, 'Running') ?? 0) -
        lost;
    final climbing = _level(person, 'Climbing');
    final swimming = _level(person, 'Swimming');
    final baseClimb = (walk / 2).ceil();
    return Movement(
      walk: walk,
      run: run,
      sprint: run * 2,
      // Half, rounded down, without the skill.
      climb: climbing == null ? baseClimb ~/ 2 : baseClimb + climbing,
      crawl: (walk / 4).ceil(),
      swim: swimming == null ? walk ~/ 2 : walk + swimming,
      evade: run,
      movementPenalty: lost,
    );
  }

  static int? _level(Person person, String skillName) {
    final index = person.skills.indexWhere((s) => s.skillName == skillName);
    return index == -1 ? null : person.skills[index].skillLevel;
  }
}
