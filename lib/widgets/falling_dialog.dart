import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../provider/persons_provider.dart';
import '../services/falling.dart';
import '../utils/armorLocation.dart';
import 'condition_checks.dart';
import 'hit_location_dropdown.dart';
import 'hit_location_resolution.dart';
import 'stepper_box.dart';

/// A fall: damage by distance, one hit location per 5 points (pp. 181-182).
class FallingDialog extends ConsumerStatefulWidget {
  final int personIndex;

  const FallingDialog({super.key, required this.personIndex});

  @override
  ConsumerState<FallingDialog> createState() => _FallingDialogState();
}

class _FallingDialogState extends ConsumerState<FallingDialog> {
  int _meters = 5;
  bool _soft = false;
  bool _uncontrolled = true;
  bool _battleArmor = false;
  final Map<int, String> _locations = {};

  @override
  Widget build(BuildContext context) {
    final person = ref.watch(personsNotifierProvider)[widget.personIndex];
    final fall = Falling.damageFor(_meters, softLanding: _soft);
    final parts = Falling.split(fall);
    final ready = [
      for (int i = 0; i < parts.length; i++) _locations[i],
    ].every((location) => location != null);

    return AlertDialog(
      title: Text('Fall: ${person.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StepperBox(
              label: 'Meters',
              value: _meters,
              min: 1,
              max: 200,
              onChanged: (value) => setState(() => _meters = value),
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final meters in [5, 10, 20, 50])
                  ActionChip(
                    label: Text('$meters m'),
                    onPressed: () => setState(() => _meters = meters),
                  ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _soft,
              onChanged: (value) => setState(() => _soft = value ?? false),
              title: const Text('Soft landing (halves the damage)'),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _uncontrolled,
              onChanged: (value) =>
                  setState(() => _uncontrolled = value ?? false),
              title: const Text('Unintentional (causes Stun)'),
            ),
            if (person.battleArmor != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _battleArmor,
                onChanged: (value) =>
                    setState(() => _battleArmor = value ?? false),
                title: const Text('Wearing battle armor'),
              ),
            Text(
              parts.isEmpty
                  ? 'No damage at 5 meters or less.'
                  : 'Damage ${fall.armorPiercing}M/${fall.damage}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            for (final (index, part) in parts.indexed) ...[
              const SizedBox(height: 6),
              Text('${part.damage} points on:'),
              HitLocationDropdown(
                key: ValueKey('fall_location_$index'),
                value: _locations[index] ?? 'Location',
                onChanged: (location) => setState(() {
                  if (location == 'Location') {
                    _locations.remove(index);
                  } else {
                    _locations[index] = location;
                  }
                }),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: ready ? () => _apply(context) : null,
          child: const Text('Apply Fall'),
        ),
      ],
    );
  }

  Future<void> _apply(BuildContext context) async {
    final checks = ConditionChecks.of(context, widget.personIndex);
    final parts = Falling.split(
      Falling.damageFor(_meters, softLanding: _soft),
    );
    final locations = [
      for (int i = 0; i < parts.length; i++) _locations[i]!,
    ];
    final battleArmor = _battleArmor;
    if (_uncontrolled) checks.notifier.stunPerson(widget.personIndex);
    Navigator.of(context).pop();

    for (final (index, part) in parts.indexed) {
      final result = applyArmorLayers(
        notifier: checks.notifier,
        personIndex: checks.personIndex,
        layers: protectionForLocation(
          checks.person,
          locations[index],
          battleArmor: battleArmor,
        ).where((layer) => layer.type != 'Barrier').toList(),
        damage: part,
      );
      if (!checks.context.mounted) return;
      await applyLocationDamageAndEffects(
        context: checks.context,
        personIndex: checks.personIndex,
        totalDamage: result.finalDamage,
        location: locations[index],
        // One fall costs 1 Fatigue and asks for its checks once.
        firstOfSeries: index == 0,
        lastOfSeries: index == parts.length - 1,
      );
    }
  }
}
