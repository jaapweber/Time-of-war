import 'package:flutter_riverpod/legacy.dart';

/// Who holds whom (p. 176), by character id.
typedef Grapple = ({String grappler, String grappled});

/// What has to be remembered during a combat, but not saved with a character.
class CombatTurn {
  final int number;

  /// Attackers per target in this turn: at most four (p. 175).
  final Map<String, Set<String>> attackers;

  /// Melee weapons that already drew power this turn (p. 264).
  final Set<String> poweredWeapons;
  final List<Grapple> grapples;

  /// Turn in which a weapon that has to recharge may fire again.
  final Map<String, int> readyInTurn;

  const CombatTurn({
    this.number = 1,
    this.attackers = const {},
    this.poweredWeapons = const {},
    this.grapples = const [],
    this.readyInTurn = const {},
  });

  CombatTurn copyWith({
    Map<String, Set<String>>? attackers,
    Set<String>? poweredWeapons,
    List<Grapple>? grapples,
    Map<String, int>? readyInTurn,
  }) => CombatTurn(
    number: number,
    attackers: attackers ?? this.attackers,
    poweredWeapons: poweredWeapons ?? this.poweredWeapons,
    grapples: grapples ?? this.grapples,
    readyInTurn: readyInTurn ?? this.readyInTurn,
  );

  /// Turns until the weapon may fire, 0 when it is ready.
  int rechargeLeft(String weaponKey) {
    final ready = readyInTurn[weaponKey] ?? 0;
    return ready > number ? ready - number : 0;
  }

  bool isHolding(String grappler, String grappled) =>
      grapples.contains((grappler: grappler, grappled: grappled));

  Grapple? between(String a, String b) => grapples
      .where(
        (g) =>
            (g.grappler == a && g.grappled == b) ||
            (g.grappler == b && g.grappled == a),
      )
      .firstOrNull;

  Iterable<String> grapplersOf(String id) =>
      grapples.where((g) => g.grappled == id).map((g) => g.grappler);

  /// True when [attacker] would be the fifth on [target] this turn.
  bool isOverLimit(String attacker, String target) {
    final others = attackers[target] ?? const <String>{};
    return !others.contains(attacker) && others.length >= 4;
  }
}

class CombatTurnNotifier extends StateNotifier<CombatTurn> {
  CombatTurnNotifier() : super(const CombatTurn());

  void nextTurn() => state = CombatTurn(
    number: state.number + 1,
    grapples: state.grapples,
    readyInTurn: state.readyInTurn,
  );

  /// After a shot the weapon skips [turns] turns.
  void recharge(String weaponKey, int turns) => state = state.copyWith(
    readyInTurn: {...state.readyInTurn, weaponKey: state.number + turns + 1},
  );

  void registerAttack(String attacker, String target) {
    final known = state.attackers[target] ?? const <String>{};
    if (known.contains(attacker)) return;
    state = state.copyWith(
      attackers: {
        ...state.attackers,
        target: {...known, attacker},
      },
    );
  }

  void usePower(String weaponKey) => state = state.copyWith(
    poweredWeapons: {...state.poweredWeapons, weaponKey},
  );

  /// A new hold replaces any earlier one between the same two.
  void startGrapple(String grappler, String grappled) {
    endGrapple(grappler, grappled);
    state = state.copyWith(
      grapples: [
        ...state.grapples,
        (grappler: grappler, grappled: grappled),
      ],
    );
  }

  void endGrapple(String a, String b) {
    final current = state.between(a, b);
    if (current == null) return;
    state = state.copyWith(
      grapples: [
        for (final grapple in state.grapples)
          if (grapple != current) grapple,
      ],
    );
  }
}

final combatTurnProvider =
    StateNotifierProvider<CombatTurnNotifier, CombatTurn>(
      (ref) => CombatTurnNotifier(),
    );
