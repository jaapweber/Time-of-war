// ignore_for_file: file_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/equipment.dart';
import '../provider/persons_provider.dart';
import '../services/equipment_rules.dart';
import 'myCard.dart';

class EquipmentInventoryWidget extends ConsumerWidget {
  final int personIndex;

  const EquipmentInventoryWidget({required this.personIndex, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personsNotifierProvider)[personIndex];
    final items = person.equipment;
    final totalMassKg =
        items.fold<double>(0.0, (sum, item) => sum + item.massKg);

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Carried Gear (${totalMassKg.toStringAsFixed(2)} kg)',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Gear'),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      EquipmentPickerDialog(personIndex: personIndex),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Text(
              'No equipment carried.',
              style: TextStyle(color: Colors.black54),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                final empty = EquipmentRules.isEmpty(item);
                final usesText = item.remainingUses != null
                    ? ' • ${item.remainingUses}/${item.uses ?? item.remainingUses} uses'
                    : '';
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    empty ? '${item.name} (empty)' : item.name,
                    style: empty
                        ? const TextStyle(color: Colors.black45)
                        : null,
                  ),
                  subtitle: Text(
                    '${item.category} • ${item.massKg} kg$usesText\n${item.notes}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.remainingUses != null)
                        IconButton(
                          icon: Icon(
                            empty ? Icons.refresh : Icons.exposure_minus_1,
                            size: 18,
                          ),
                          tooltip: empty ? 'Restock' : 'Use once',
                          onPressed: () {
                            final notifier = ref.read(
                              personsNotifierProvider.notifier,
                            );
                            empty
                                ? notifier.restockEquipment(personIndex, index)
                                : notifier.consumeEquipmentUse(
                                    personIndex,
                                    index,
                                  );
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        tooltip: 'Remove item',
                        onPressed: () => ref
                            .read(personsNotifierProvider.notifier)
                            .removeEquipment(personIndex, index),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      'Equipment',
    );
  }
}

class EquipmentPickerDialog extends ConsumerStatefulWidget {
  final int personIndex;

  const EquipmentPickerDialog({required this.personIndex, super.key});

  @override
  ConsumerState<EquipmentPickerDialog> createState() =>
      _EquipmentPickerDialogState();
}

class _EquipmentPickerDialogState extends ConsumerState<EquipmentPickerDialog> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      'All',
      ...listOfEquipment.map((e) => e.category),
    }.toList();

    final filtered = listOfEquipment.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.notes.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return AlertDialog(
      title: const Text('Add Equipment'),
      content: SizedBox(
        width: 560,
        height: 480,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(Icons.search, size: 18),
                      hintText: 'Search gear...',
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _selectedCategory,
                  items: [
                    for (final cat in categories)
                      DropdownMenuItem(value: cat, child: Text(cat)),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedCategory = val);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return ListTile(
                    dense: true,
                    title: Text(item.name),
                    subtitle: Text(
                      '${item.cost} C-bills • ${item.massKg} kg • ${item.ratings}\n${item.notes}',
                    ),
                    isThreeLine: true,
                    trailing: FilledButton.tonal(
                      onPressed: () {
                        ref
                            .read(personsNotifierProvider.notifier)
                            .addEquipment(widget.personIndex, item);
                        Navigator.of(context).pop();
                      },
                      child: const Text('Add'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}