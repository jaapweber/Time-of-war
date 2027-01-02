import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/person.dart';
import '../provider/combat_turn_provider.dart';
import '../services/melee_rules.dart';
import 'myCard.dart';

/// The turn for two characters in a grapple: maintain it, break it or let go.
class GrappleCard extends ConsumerStatefulWidget {
  final Person grappler;
  final Person grappled;

  const GrappleCard({super.key, required this.grappler, required this.grappled});

  @override
  ConsumerState<GrappleCard> createState() => _GrappleCardState();
}

class _GrappleCardState extends ConsumerState<GrappleCard> {
  int? _grapplerRoll;
  int? _grappledRoll;

  @override
  Widget build(BuildContext context) {
    final grappler = widget.grappler;
    final grappled = widget.grappled;
    final holdCheck = MeleeRules.grappleCheck(grappler, isGrappler: true);
    final breakCheck = MeleeRules.grappleCheck(grappled, isGrappler: false);
    final notifier = ref.read(combatTurnProvider.notifier);
    final others = ref
        .watch(combatTurnProvider)
        .grapplersOf(grappled.id)
        .length;

    final outcome = _grapplerRoll == null || _grappledRoll == null
        ? null
        : MeleeRules.resolveGrapple(
            grappler: holdCheck,
            grapplerRoll: _grapplerRoll!,
            grappled: breakCheck,
            grappledRoll: _grappledRoll!,
          );

    void clear() => setState(() {
      _grapplerRoll = null;
      _grappledRoll = null;
    });

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${grappler.name} holds ${grappled.name}. Every turn the grappler '
            'rolls to maintain it, a Simple Action instead of an attack '
            '(p. 176).',
          ),
          if (others > 1)
            Text(
              '${grappled.name} is held by $others grapplers: roll against '
              'each of them. Together that is one Simple Action.',
            ),
          const SizedBox(height: 8),
          _rolls(
            '${grappler.name} (grappler)',
            'Need ${holdCheck.neededRoll}+ | Net +${holdCheck.totalModifier}',
            'grappler_roll',
            _grapplerRoll,
            (roll) => setState(() => _grapplerRoll = roll),
          ),
          const SizedBox(height: 8),
          _rolls(
            '${grappled.name} (grappled)',
            'Net +${breakCheck.totalModifier}',
            'grappled_roll',
            _grappledRoll,
            (roll) => setState(() => _grappledRoll = roll),
          ),
          if (outcome != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                outcome == GrappleOutcome.held
                    ? 'The grapple holds.'
                    : 'The grapple breaks: ${grappled.name} is free and may '
                          'walk away.',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              FilledButton(
                onPressed: outcome == null
                    ? null
                    : () {
                        if (outcome == GrappleOutcome.broken) {
                          notifier.endGrapple(grappler.id, grappled.id);
                        }
                        clear();
                      },
                child: const Text('Apply grapple roll'),
              ),
              OutlinedButton(
                onPressed: () =>
                    notifier.endGrapple(grappler.id, grappled.id),
                child: const Text('Let go'),
              ),
            ],
          ),
        ],
      ),
      'Grapple',
    );
  }

  Widget _rolls(
    String who,
    String need,
    String keyPrefix,
    int? selected,
    ValueChanged<int> onRoll,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(who, style: const TextStyle(fontWeight: FontWeight.w600)),
      Text(need, style: const TextStyle(fontSize: 12)),
      const SizedBox(height: 4),
      Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (int roll = 2; roll <= 12; roll++)
            SizedBox(
              width: 40,
              height: 36,
              child: OutlinedButton(
                key: Key('${keyPrefix}_$roll'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: Colors.black87,
                  backgroundColor: selected == roll ? Colors.amber : null,
                ),
                onPressed: () => onRoll(roll),
                child: Text('$roll'),
              ),
            ),
        ],
      ),
    ],
  );
}
