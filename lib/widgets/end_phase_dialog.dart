import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/continuous_effect.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../services/end_phase.dart';
import '../services/hit_locations.dart';
import 'condition_checks.dart';

/// Bleeding, Continuous damage and recovery for one character (p. 189).
Future<void> showEndPhaseDialog(BuildContext context, int personIndex) async {
  final checks = ConditionChecks.of(context, personIndex);
  final applied = await showDialog<bool>(
    context: context,
    builder: (_) => EndPhaseDialog(personIndex: personIndex),
  );
  if (applied == true) await checks.runPending();
}

class EndPhaseDialog extends ConsumerStatefulWidget {
  final int personIndex;

  const EndPhaseDialog({super.key, required this.personIndex});

  @override
  ConsumerState<EndPhaseDialog> createState() => _EndPhaseDialogState();
}

class _EndPhaseDialogState extends ConsumerState<EndPhaseDialog> {
  bool _rested = false;

  @override
  Widget build(BuildContext context) {
    final person = ref.watch(personsNotifierProvider)[widget.personIndex];
    final notifier = ref.read(personsNotifierProvider.notifier);
    final outcome = EndPhase.resolve(person);
    final bod = CombatCalculator.attributeScore(person, 'BOD');
    final unconscious = person.condition.unconscious;

    return AlertDialog(
      title: Text('End Phase: ${person.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (outcome.lines.isEmpty) const Text('No lingering damage.'),
            for (final line in outcome.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text('• $line'),
              ),
            if (person.condition.continuousEffects.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Active effects',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              for (final (index, effect)
                  in person.condition.continuousEffects.indexed)
                Row(
                  children: [
                    Expanded(child: Text('${effect.source}: ${effect.summary}')),
                    TextButton(
                      onPressed: () => notifier.removeContinuousEffect(
                        widget.personIndex,
                        index,
                      ),
                      child: const Text('Stop'),
                    ),
                  ],
                ),
            ],
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add effect'),
              onPressed: () async {
                final effect = await showDialog<ContinuousEffect>(
                  context: context,
                  builder: (_) => const _AddEffectDialog(),
                );
                if (effect != null) {
                  notifier.addContinuousEffect(widget.personIndex, effect);
                }
              },
            ),
            const Divider(),
            if (unconscious)
              Text('Unconscious: recovers $bod Fatigue.')
            else
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _rested,
                onChanged: (value) => setState(() => _rested = value ?? false),
                title: Text('Rested this turn: recover $bod Fatigue'),
                subtitle: const Text('Complex Action, at most walking'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            notifier.applyEndPhase(widget.personIndex, rested: _rested);
            Navigator.of(context).pop(true);
          },
          child: const Text('Apply End Phase'),
        ),
      ],
    );
  }
}

class _AddEffectDialog extends StatefulWidget {
  const _AddEffectDialog();

  @override
  State<_AddEffectDialog> createState() => _AddEffectDialogState();
}

class _AddEffectDialogState extends State<_AddEffectDialog> {
  ContinuousKind _kind = ContinuousKind.fire;
  String _location = 'Chest';
  final _first = TextEditingController(text: '4');
  final _second = TextEditingController(text: '3');
  bool _subduing = false;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  int _number(TextEditingController field) =>
      (int.tryParse(field.text) ?? 0).clamp(0, 99);

  ContinuousEffect _effect() => switch (_kind) {
    ContinuousKind.fire => ContinuousEffect.fire(location: _location),
    ContinuousKind.inferno => ContinuousEffect.inferno(location: _location),
    ContinuousKind.suffocation => const ContinuousEffect.suffocation(),
    ContinuousKind.vacuum => const ContinuousEffect.vacuum(),
    ContinuousKind.poison => ContinuousEffect.poison(
      strength: _number(_first),
      duration: _number(_second),
    ),
    ContinuousKind.toxicAir || ContinuousKind.weapon => ContinuousEffect(
      kind: ContinuousKind.toxicAir,
      source: 'Toxic atmosphere',
      armorPiercing: _number(_first),
      damage: _number(_second),
      subduing: _subduing,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final onLocation =
        _kind == ContinuousKind.fire || _kind == ContinuousKind.inferno;
    final labels = switch (_kind) {
      ContinuousKind.poison => ('Strength', 'Duration (turns)'),
      ContinuousKind.toxicAir => ('AP', 'BD'),
      _ => null,
    };
    return AlertDialog(
      title: const Text('Add lingering effect'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButton<ContinuousKind>(
              value: _kind,
              items: [
                for (final kind in ContinuousKind.values)
                  if (kind != ContinuousKind.weapon)
                    DropdownMenuItem(value: kind, child: Text(kind.label)),
              ],
              onChanged: (kind) => setState(() => _kind = kind ?? _kind),
            ),
            if (onLocation)
              DropdownButton<String>(
                value: _location,
                items: [
                  for (final entry in hitLocationTable)
                    DropdownMenuItem(
                      value: entry.location,
                      child: Text(entry.location),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _location = value ?? _location),
              ),
            if (labels != null) ...[
              TextField(
                controller: _first,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: labels.$1),
              ),
              TextField(
                controller: _second,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: labels.$2),
              ),
            ],
            if (_kind == ContinuousKind.toxicAir) ...[
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _subduing,
                onChanged: (value) =>
                    setState(() => _subduing = value ?? false),
                title: const Text('Subduing (Fatigue)'),
              ),
              const Text(
                'No effect when a working filter has a BAR above the AP '
                '(p. 181).',
                style: TextStyle(fontSize: 12),
              ),
            ],
            if (_kind == ContinuousKind.vacuum)
              const Text(
                'Only a sealed pressure suit without a BAR of 0 prevents this '
                '(p. 181).',
                style: TextStyle(fontSize: 12),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_effect()),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
