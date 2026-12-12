import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/armor.dart';
import '../provider/environment_provider.dart';
import '../provider/persons_provider.dart';

class CoverBarrierDialog extends ConsumerStatefulWidget {
  final int defenderIndex;

  const CoverBarrierDialog({super.key, required this.defenderIndex});

  @override
  ConsumerState<CoverBarrierDialog> createState() => _CoverBarrierDialogState();
}

class _CoverBarrierDialogState extends ConsumerState<CoverBarrierDialog> {
  String _coverLevel = 'moderate';
  String _name = '';
  int _bar = 4;
  int _integrity = 5;
  int _maxIntegrity = 5;

  static const _presets = <Map<String, dynamic>>[
    {'name': 'None', 'level': 'none', 'bar': 0, 'integrity': 0},
    {
      'name': 'Light Foliage / Drywall',
      'level': 'light',
      'bar': 1,
      'integrity': 2,
    },
    {
      'name': 'Safety Glass / Residential Wall',
      'level': 'light',
      'bar': 2,
      'integrity': 4,
    },
    {
      'name': 'Solid Wood Desk / Heavy Door',
      'level': 'moderate',
      'bar': 4,
      'integrity': 5,
    },
    {
      'name': 'Sandbags / Brick Wall',
      'level': 'heavy',
      'bar': 5,
      'integrity': 10,
    },
    {
      'name': 'Armored Window (Military)',
      'level': 'moderate',
      'bar': 6,
      'integrity': 8,
    },
    {
      'name': 'Industrial / Military Wall',
      'level': 'heavy',
      'bar': 7,
      'integrity': 15,
    },
    {
      'name': 'Reinforced Ferrocrete Wall',
      'level': 'full',
      'bar': 8,
      'integrity': 20,
    },
    {
      'name': 'Solid Rock / Vault Wall',
      'level': 'full',
      'bar': 10,
      'integrity': 30,
    },
    {'name': 'Riot Shield', 'level': 'moderate', 'bar': 2, 'integrity': 5},
    {'name': 'Bullet Shield', 'level': 'heavy', 'bar': 4, 'integrity': 8},
    {'name': 'Heavy Shield', 'level': 'full', 'bar': 6, 'integrity': 12},
  ];

  void _selectPreset(Map<String, dynamic> preset) {
    setState(() {
      _name = preset['name'] as String;
      _coverLevel = preset['level'] as String;
      _bar = preset['bar'] as int;
      _integrity = preset['integrity'] as int;
      _maxIntegrity = preset['integrity'] as int;
    });
  }

  Armor _createBarrier() {
    return Armor(
      id: const Uuid().v4(),
      name: _name.isEmpty ? 'Custom Barrier' : _name,
      coverLevel: _coverLevel,
      melee: _bar,
      ballistic: _bar,
      energy: _bar,
      explosive: _bar,
      type: 'Barrier',
      integrity: _integrity,
      maxIntegrity: _maxIntegrity,
    );
  }

  void _hideBehind(Armor barrier) {
    ref
        .read(personsNotifierProvider.notifier)
        .setDefenderCover(
          widget.defenderIndex,
          coverLevel: barrier.coverLevel,
          barrierId: barrier.id,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final barriers = ref.watch(EnvironmentNotifierProvider);

    return AlertDialog(
      title: const Text('Select / Share Cover'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (barriers.isNotEmpty) ...[
                const Text(
                  'Scene Barriers',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                for (final barrier in barriers)
                  Card(
                    child: ListTile(
                      title: Text(barrier.name ?? 'Barrier'),
                      subtitle: Text(
                        'BAR ${barrier.ballistic}  '
                        'Integrity ${barrier.integrity ?? 0}/${barrier.maxIntegrity ?? 0}',
                      ),
                      trailing: FilledButton(
                        onPressed: () => _hideBehind(barrier),
                        child: const Text('Hide Behind This Cover'),
                      ),
                    ),
                  ),
                const Divider(),
              ],
              const Text(
                'Preset Cover',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in _presets)
                    OutlinedButton(
                      onPressed: () => _selectPreset(preset),
                      child: Text(preset['name'] as String),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Custom Barrier Name',
                ),
                onChanged: (value) => setState(() => _name = value),
              ),
              DropdownButtonFormField<String>(
                initialValue: _coverLevel,
                decoration: const InputDecoration(labelText: 'Cover Level'),
                items: const [
                  DropdownMenuItem(value: 'none', child: Text('None')),
                  DropdownMenuItem(value: 'light', child: Text('Light')),
                  DropdownMenuItem(value: 'moderate', child: Text('Moderate')),
                  DropdownMenuItem(value: 'heavy', child: Text('Heavy')),
                  DropdownMenuItem(value: 'full', child: Text('Full')),
                ],
                onChanged: (value) =>
                    setState(() => _coverLevel = value ?? _coverLevel),
              ),
              Row(
                children: [
                  const Text('BAR'),
                  IconButton(
                    onPressed: _bar > 0 ? () => setState(() => _bar--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$_bar'),
                  IconButton(
                    onPressed: _bar < 10 ? () => setState(() => _bar++) : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Integrity'),
                  IconButton(
                    onPressed: _integrity > 0
                        ? () => setState(() {
                            _integrity--;
                            if (_maxIntegrity < _integrity) {
                              _maxIntegrity = _integrity;
                            }
                          })
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$_integrity'),
                  IconButton(
                    onPressed: () => setState(() {
                      _integrity++;
                      _maxIntegrity = _integrity > _maxIntegrity
                          ? _integrity
                          : _maxIntegrity;
                    }),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_coverLevel == 'none') {
              ref
                  .read(personsNotifierProvider.notifier)
                  .clearDefenderCover(widget.defenderIndex);
              Navigator.of(context).pop();
              return;
            }
            final barrier = _createBarrier();
            ref.read(EnvironmentNotifierProvider.notifier).addBarrier(barrier);
            _hideBehind(barrier);
          },
          child: const Text('Use Cover'),
        ),
      ],
    );
  }
}
