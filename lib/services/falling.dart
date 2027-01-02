import 'dart:math';

import '../models/damage.dart';

/// Falling damage (pp. 181-182).
class Falling {
  /// AP is 0.1 and BD 0.2 per meter; 5 meters or less does nothing. A soft
  /// landing halves both, rounded up.
  static Damage damageFor(int meters, {bool softLanding = false}) {
    var ap = 0;
    var bd = 0;
    if (meters > 5) {
      ap = min((meters * 0.1).round(), 10);
      bd = (meters / 5).ceil();
      if (softLanding) {
        ap = (ap / 2).ceil();
        bd = (bd / 2).ceil();
      }
    }
    return Damage(ap, 'M', bd, ' ', 0, 0, ' ', 0);
  }

  /// With hit locations every 5 points, or part of them, strike one location.
  static List<Damage> split(Damage fall) => [
    for (int left = fall.damage; left > 0; left -= 5)
      fall.copy()..damage = min(left, 5),
  ];
}
