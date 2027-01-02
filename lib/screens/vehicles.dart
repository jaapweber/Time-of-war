import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/vehicles.dart';
import '../models/damage.dart';
import '../models/vehicle.dart';
import '../provider/vehicles_provider.dart';
import '../services/vehicle_rules.dart';
import '../widgets/myCard.dart';
import '../widgets/stepper_box.dart';

/// The vehicles in play: armor per side, and hits on them (pp. 185-186).
class VehiclesScreen extends ConsumerWidget {
  static const routeName = '/vehicles';

  const VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehiclesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Vehicles')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add vehicle'),
        onPressed: () async {
          final vehicle = await showDialog<Vehicle>(
            context: context,
            builder: (_) => const _AddVehicleDialog(),
          );
          if (vehicle != null) ref.read(vehiclesProvider.notifier).add(vehicle);
        },
      ),
      body: vehicles.isEmpty
          ? const Center(child: Text('No vehicles yet.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              children: [
                for (final vehicle in vehicles)
                  _VehicleCard(key: ValueKey(vehicle.id), vehicle: vehicle),
              ],
            ),
    );
  }
}

class _VehicleCard extends ConsumerStatefulWidget {
  final Vehicle vehicle;

  const _VehicleCard({super.key, required this.vehicle});

  @override
  ConsumerState<_VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends ConsumerState<_VehicleCard> {
  VehicleSide? _side;
  int _ap = 4;
  int _bd = 5;
  bool _subduing = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;
    final notifier = ref.read(vehiclesProvider.notifier);
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'BAR ${vehicle.bar}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'Repair all armor',
                icon: const Icon(Icons.build_outlined),
                onPressed: () {
                  notifier.update(vehicle.repaired());
                  setState(() => _message = null);
                },
              ),
              IconButton(
                tooltip: 'Remove ${vehicle.name}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => notifier.remove(vehicle.id),
              ),
            ],
          ),
          const Text('Which side is hit?'),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final MapEntry(key: side, value: full)
                  in vehicle.armor.entries)
                ChoiceChip(
                  label: Text('${side.label} ${vehicle.left(side)}/$full'),
                  selected: _side == side,
                  selectedColor: Colors.amber,
                  onSelected: (_) => setState(() {
                    _side = side;
                    _message = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StepperBox(
                label: 'AP',
                value: _ap,
                min: 0,
                max: 10,
                onChanged: (value) => setState(() => _ap = value),
              ),
              StepperBox(
                label: 'Damage (with MoS)',
                value: _bd,
                min: 0,
                max: 99,
                onChanged: (value) => setState(() => _bd = value),
              ),
              FilterChip(
                label: const Text('Subduing'),
                selected: _subduing,
                onSelected: (value) => setState(() => _subduing = value),
              ),
              FilledButton(
                onPressed: _side == null ? null : () => _apply(vehicle, _side!),
                child: const Text('Apply hit'),
              ),
            ],
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _message!,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      vehicle.name,
    );
  }

  void _apply(Vehicle vehicle, VehicleSide side) {
    final hit = VehicleRules.hit(
      vehicle,
      side,
      Damage(_ap, 'B', _bd, _subduing ? 'D' : '', 0, 0, '', 0),
    );
    ref.read(vehiclesProvider.notifier).update(hit.vehicle);
    setState(() {
      _message = _subduing
          ? 'Subduing attacks do not harm a vehicle.'
          : '${hit.penetrating} damage gets past BAR ${vehicle.bar}: '
                '${hit.tacticalDamage} armor lost.'
                '${hit.breached ? ' The ${side.label.toLowerCase()} armor is breached: the GM decides what is hit behind it.' : ''}'
                ' The occupants are not harmed through the armor.';
    });
  }
}

class _AddVehicleDialog extends StatefulWidget {
  const _AddVehicleDialog();

  @override
  State<_AddVehicleDialog> createState() => _AddVehicleDialogState();
}

class _AddVehicleDialogState extends State<_AddVehicleDialog> {
  bool _custom = false;
  final _name = TextEditingController();
  int _front = 1;
  int _sides = 1;
  int _rear = 1;
  int _bar = 4;
  bool _hasRotor = false;
  int _rotor = 1;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add vehicle'),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('From the book')),
                ButtonSegment(value: true, label: Text('My own')),
              ],
              selected: {_custom},
              onSelectionChanged: (value) =>
                  setState(() => _custom = value.first),
            ),
            const SizedBox(height: 8),
            Expanded(child: _custom ? _buildCustom() : _buildCatalogue()),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (_custom)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(
              Vehicle(
                name: _name.text.trim().isEmpty ? 'Vehicle' : _name.text.trim(),
                front: _front,
                side: _sides,
                rear: _rear,
                rotor: _hasRotor ? _rotor : null,
                bar: _bar,
              ),
            ),
            child: const Text('Add'),
          ),
      ],
    );
  }

  Widget _buildCatalogue() => ListView(
    children: [
      for (final vehicle in vehicleCatalogue)
        ListTile(
          dense: true,
          title: Text(vehicle.name),
          subtitle: Text(
            '${vehicle.armor.values.join('/')} armor, BAR ${vehicle.bar}',
          ),
          onTap: () => Navigator.of(context).pop(vehicle),
        ),
    ],
  );

  Widget _buildCustom() {
    Widget points(String label, int value, ValueChanged<int> onChanged) =>
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: StepperBox(
            label: label,
            value: value,
            min: 0,
            max: 99,
            onChanged: (next) => setState(() => onChanged(next)),
          ),
        );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          points('BAR', _bar, (value) => _bar = value.clamp(0, 10)),
          points('Front', _front, (value) => _front = value),
          points('Side', _sides, (value) => _sides = value),
          points('Rear', _rear, (value) => _rear = value),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _hasRotor,
            onChanged: (value) => setState(() => _hasRotor = value ?? false),
            title: const Text('Has a rotor'),
          ),
          if (_hasRotor) points('Rotor', _rotor, (value) => _rotor = value),
        ],
      ),
    );
  }
}
