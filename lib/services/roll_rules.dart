/// The extra dice of a natural 12: 1D6, and another one after every 6, until
/// the unmodified total reaches 30 (pp. 41-42).
class BonusDice {
  static const maxDice = 3;

  static bool canAdd(List<int> dice) =>
      dice.isEmpty || (dice.last == 6 && dice.length < maxDice);

  static int sum(List<int> dice) => dice.fold(0, (total, die) => total + die);

  /// An unmodified 30: the action succeeds whatever the TN is.
  static bool isMiracle(int? roll, List<int> dice) =>
      roll == 12 && sum(dice) >= 18;
}

/// Edge burned on one roll, by the character who rolls and by the one the roll
/// is aimed at. Each of them may burn Edge once per roll (p. 43).
class EdgeOnRoll {
  final int own;
  final int against;
  final bool ownDone;
  final bool againstDone;

  const EdgeOnRoll({
    this.own = 0,
    this.against = 0,
    this.ownDone = false,
    this.againstDone = false,
  });

  int get modifier => own - against;
  bool get isUsed => ownDone || againstDone;
  bool isDone({required bool roller}) => roller ? ownDone : againstDone;

  /// A point is worth 2 before the roll and 1 after it.
  static int worth(int points, {required bool beforeRoll}) =>
      beforeRoll ? points * 2 : points;

  EdgeOnRoll burn(
    int points, {
    required bool roller,
    required bool beforeRoll,
  }) {
    final value = worth(points, beforeRoll: beforeRoll);
    return EdgeOnRoll(
      own: roller ? value : own,
      against: roller ? against : value,
      ownDone: ownDone || roller,
      againstDone: againstDone || !roller,
    );
  }

  /// A reroll drops every Edge modifier placed on the roll so far.
  EdgeOnRoll reroll({required bool roller}) => EdgeOnRoll(
    ownDone: ownDone || roller,
    againstDone: againstDone || !roller,
  );
}
