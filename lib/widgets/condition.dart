import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../services/condition_rules.dart';

/// Fatigue against 2 x WIL, with a mark at WIL: beyond it, Fatigue modifiers
/// start (p. 183).
class Fatigue extends ConsumerWidget {
  final int personIndex;
  const Fatigue({required this.personIndex, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personsNotifierProvider)[personIndex];
    return _ConditionTrack(
      total: ConditionRules.fatigueCapacity(person),
      filled: person.condition.fatigue,
      marks: {CombatCalculator.attributeScore(person, 'WIL')},
    );
  }
}

/// Standard damage against 2 x BOD, with marks where the Injury modifier
/// grows (p. 182).
class Health extends ConsumerWidget {
  final int personIndex;
  const Health({required this.personIndex, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personsNotifierProvider)[personIndex];
    final capacity = ConditionRules.damageCapacity(person);
    return _ConditionTrack(
      total: capacity,
      filled: person.condition.damageReceived,
      marks: {for (final quarter in [1, 2, 3]) capacity * quarter ~/ 4},
    );
  }
}

class _ConditionTrack extends StatelessWidget {
  final int total;
  final int filled;

  /// A divider follows after this many points.
  final Set<int> marks;

  const _ConditionTrack({
    required this.total,
    required this.filled,
    required this.marks,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int point = 1; point <= total; point++) ...[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: point <= filled ? Colors.red : Colors.grey,
              border: Border.all(),
              shape: BoxShape.circle,
            ),
          ),
          if (marks.contains(point) && point < total)
            Container(
              width: 5,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white),
              ),
            ),
        ],
      ],
    );
  }
}
