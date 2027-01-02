/// Who fights whom, passed between the Ranged and Melee screens. A plain index
/// as route argument still means only the attacker.
class CombatPair {
  final int attacker;
  final int? defender;

  const CombatPair(this.attacker, [this.defender]);

  factory CombatPair.from(Object? argument) => switch (argument) {
    CombatPair() => argument,
    int() => CombatPair(argument),
    _ => const CombatPair(0),
  };
}
