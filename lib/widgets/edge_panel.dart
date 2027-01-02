import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../services/roll_rules.dart';
import 'stepper_box.dart';

/// Burns Edge on one roll, for the roller and for the target of the attack
/// (pp. 42-43). Folded away until somebody wants it.
class EdgePanel extends ConsumerStatefulWidget {
  final int rollerIndex;
  final int? targetIndex;
  final EdgeOnRoll edge;
  final bool hasRoll;
  final ValueChanged<EdgeOnRoll> onBurned;

  /// The roll has to be made again.
  final ValueChanged<EdgeOnRoll> onReroll;

  const EdgePanel({
    super.key,
    required this.rollerIndex,
    this.targetIndex,
    required this.edge,
    required this.hasRoll,
    required this.onBurned,
    required this.onReroll,
  });

  @override
  ConsumerState<EdgePanel> createState() => _EdgePanelState();
}

class _EdgePanelState extends ConsumerState<EdgePanel> {
  bool _open = false;
  int _ownPoints = 1;
  int _againstPoints = 1;

  @override
  Widget build(BuildContext context) {
    final edge = widget.edge;
    final target = widget.targetIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _open = !_open),
          icon: Icon(_open ? Icons.expand_less : Icons.expand_more, size: 18),
          label: Text(
            edge.isUsed
                ? 'Edge: ${edge.modifier >= 0 ? '+' : ''}${edge.modifier}'
                : 'Burn Edge',
          ),
        ),
        if (_open) ...[
          _side(widget.rollerIndex, roller: true),
          if (target != null && target != widget.rollerIndex)
            _side(target, roller: false),
        ],
      ],
    );
  }

  Widget _side(int index, {required bool roller}) {
    final person = ref.watch(personsNotifierProvider)[index];
    final left = max(
      CombatCalculator.attributeScore(person, 'EDG') -
          person.condition.burnedEdge,
      0,
    );
    final done = widget.edge.isDone(roller: roller);
    final points = min(roller ? _ownPoints : _againstPoints, max(left, 1));
    final worth = EdgeOnRoll.worth(points, beforeRoll: !widget.hasRoll);

    void spend(int cost) =>
        ref.read(personsNotifierProvider.notifier).burnEdge(index, cost);

    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${person.name}: $left Edge left'),
          if (done)
            const Text('Edge already burned on this roll.')
          else if (left > 0) ...[
            StepperBox(
              label: 'Points',
              value: points,
              min: 1,
              max: left,
              onChanged: (value) => setState(
                () => roller ? _ownPoints = value : _againstPoints = value,
              ),
            ),
            FilledButton.tonal(
              onPressed: () {
                spend(points);
                widget.onBurned(
                  widget.edge.burn(
                    points,
                    roller: roller,
                    beforeRoll: !widget.hasRoll,
                  ),
                );
              },
              child: Text('Burn $points: ${roller ? '+' : '-'}$worth'),
            ),
            if (widget.hasRoll)
              OutlinedButton(
                onPressed: () {
                  spend(1);
                  widget.onReroll(widget.edge.reroll(roller: roller));
                },
                child: const Text('Burn 1: reroll'),
              ),
          ],
        ],
      ),
    );
  }
}
