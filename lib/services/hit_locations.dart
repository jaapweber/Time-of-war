import 'combat_calculator.dart';

/// Horizontal direction an attack comes from (p. 190). The modifier applies to
/// the 2D6 location roll and to the 1D6 leg roll.
enum AttackDirection {
  frontOrBack(0),
  fromLeft(-1),
  fromRight(1);

  final int modifier;

  const AttackDirection(this.modifier);
}

/// One row of the Hit Locations Table (p. 190).
class HitLocationOption {
  final String location;

  /// Modified 2D6 results that lead to this location.
  final List<int> rolls;

  /// 1D6 results for a torso or leg hit, or null if no second roll is needed.
  final List<int>? secondRolls;

  const HitLocationOption(this.location, this.rolls, [this.secondRolls]);

  /// Example: `6 / 8: Chest [1–4] (-2)`, ending with the Aimed Shot modifier.
  String get label {
    final second = secondRolls == null
        ? ''
        : ' [${secondRolls!.first}–${secondRolls!.last}]';
    final modifier = CombatCalculator.aimedShotModifier(location);
    return '${rolls.join(' / ')}: $location$second ($modifier)';
  }
}

/// The Hit Locations Table (p. 190), in the order of the 2D6 roll.
const List<HitLocationOption> hitLocationTable = [
  HitLocationOption('Head', [2, 12]),
  HitLocationOption('Left foot', [3]),
  HitLocationOption('Left hand', [4]),
  HitLocationOption('Left arm', [5]),
  HitLocationOption('Chest', [6, 8], [1, 2, 3, 4]),
  HitLocationOption('Abdomen', [6, 8], [5, 6]),
  HitLocationOption('Left leg', [7], [1, 2, 3]),
  HitLocationOption('Right leg', [7], [4, 5, 6]),
  HitLocationOption('Right arm', [9]),
  HitLocationOption('Right hand', [10]),
  HitLocationOption('Right foot', [11]),
];

/// Looks up the location for dice the player has rolled.
///
/// Returns null when a torso or leg result still needs [secondRoll] (1D6).
String? hitLocationForRoll(
  int roll, {
  int? secondRoll,
  AttackDirection direction = AttackDirection.frontOrBack,
}) {
  final modified = (roll + direction.modifier).clamp(2, 12);
  final rows = hitLocationTable.where((row) => row.rolls.contains(modified));
  if (rows.length == 1) return rows.first.location;
  if (secondRoll == null) return null;

  final second = modified == 7
      ? (secondRoll + direction.modifier).clamp(1, 6)
      : secondRoll;
  return rows.firstWhere((row) => row.secondRolls!.contains(second)).location;
}
