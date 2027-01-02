import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/condition.dart';
import '../provider/persons_provider.dart';
import '../services/encumbrance_rules.dart';

/// Lets the player set a character's encumbrance level (p. 170, p. 178).
class EncumbranceDropdown extends ConsumerWidget {
  final int personIndex;

  const EncumbranceDropdown({required this.personIndex, super.key});

  static const Map<Encumberance, String> _labels = {
    Encumberance.normal: 'Unencumbered',
    Encumberance.encumbered: 'Encumbered (-1)',
    Encumberance.veryEncumbered: 'Very Encumbered (-2)',
    Encumberance.overloaded: 'Overloaded (-3)',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personsNotifierProvider)[personIndex];
    final condition = person.condition;
    final manual = condition.manualEncumbrance
        ? condition.encumberance ?? Encumberance.normal
        : null;
    final load = EncumbranceRules.loadOf(person);

    return SizedBox(
      width: 195,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<Encumberance?>(
            key: ValueKey('encumbrance_${person.id}_${manual?.name ?? 'auto'}'),
            isExpanded: true,
            dropdownColor: const Color.fromARGB(250, 255, 214, 64),
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Encumbrance',
            ),
            initialValue: manual,
            items: [
              DropdownMenuItem(
                child: Text(
                  'By weight: ${_labels[load.level]}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              for (final entry in _labels.entries)
                DropdownMenuItem(
                  value: entry.key,
                  child: Text(
                    entry.value,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
            ],
            onChanged: (value) => ref
                .read(personsNotifierProvider.notifier)
                .setEncumbrance(personIndex, value),
          ),
          Text(
            '${load.kilograms.toStringAsFixed(1)} kg'
            '${load.unknown.isEmpty ? '' : ', without ${load.unknown.length} of unknown weight'}',
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
