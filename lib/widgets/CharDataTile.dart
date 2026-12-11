import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/person.dart';
import '../provider/persons_provider.dart';
import '../screens/charSheet.dart';
import '../widgets/combatDataWidget.dart';
import './myCard.dart';
import 'weaponDataTile.dart';

class CharDataTile extends ConsumerWidget {
  final String id;
  const CharDataTile({
    required this.id,
    super.key,
  });

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    int index,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Character'),
        content: Text('Are you sure you want to delete $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(personsNotifierProvider.notifier).deletePerson(index);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final persons = ref.watch(personsNotifierProvider);
    final int index = persons.indexWhere((element) => element.id == id);
    if (index == -1) return const SizedBox.shrink();

    final Person person = persons[index];
    final width = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          CharSheet.routeName,
          arguments: index,
        );
      },
      child: Card(
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CharName(person: person),
              if (width > 570)
                CombatDataBig(context, person, index, ref)
              else
                CombatDataSmall(context, person, index, ref),
              if (width > 1187)
                WeaponDataTile(personIndex: index)
              else if (width > 920)
                WeaponDataTileSmall(personIndex: index),
              const Spacer(),
              IconButton(
                tooltip: 'Delete character',
                icon: const Icon(Icons.delete_outline, color: Colors.black54),
                onPressed: () => _confirmDelete(
                  context,
                  ref,
                  index,
                  person.name ?? 'this character',
                ),
              ),
              const SizedBox(width: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class CharName extends StatelessWidget {
  const CharName({
    super.key,
    required this.person,
  });

  final Person person;

  @override
  Widget build(BuildContext context) {
    return myCard(
      SizedBox(
        width: 90,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(person.name ?? ''),
            Text(person.squad ?? ''),
          ],
        ),
      ),
      'Character',
    );
  }
}