import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/condition.dart';
import '../provider/persons_provider.dart';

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
    final level = person.condition.encumberance ?? Encumberance.normal;

    return SizedBox(
      width: 195,
      child: DropdownButtonFormField<Encumberance>(
        key: ValueKey('encumbrance_${person.id}_${level.name}'),
        isExpanded: true,
        dropdownColor: const Color.fromARGB(250, 255, 214, 64),
        decoration: const InputDecoration(
          isDense: true,
          labelText: 'Encumbrance',
        ),
        initialValue: level,
        items: [
          for (final entry in _labels.entries)
            DropdownMenuItem(
              value: entry.key,
              child: Text(entry.value, style: const TextStyle(fontSize: 13)),
            ),
        ],
        onChanged: (value) {
          if (value == null) return;
          ref
              .read(personsNotifierProvider.notifier)
              .setEncumbrance(personIndex, value);
        },
      ),
    );
  }
}
