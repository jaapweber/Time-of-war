import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/archetypes.dart';
import '../models/person.dart';
import 'vehicles.dart';
import '../provider/persons_provider.dart';
import '../widgets/CharDataTile.dart';
import 'charSheetEdit.dart';

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  static const routeName = '/home';

  @override
  ConsumerState<Home> createState() => HomeState();
}

class HomeState extends ConsumerState<Home> {
  bool npc = false;

  Future<void> _importPerson() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'txt'],
      );

      if (files.isEmpty) return;

      final bytes = await files.first.readAsBytes();
      final decoded = jsonDecode(utf8.decode(bytes));
      final person = Person.fromJson(decoded);

      // Voorkom dubbele ID's als hetzelfde bestand twee keer wordt geïmporteerd
      final exists = ref
          .read(personsNotifierProvider)
          .any((p) => p.id == person.id);
      if (exists) {
        person.id = const Uuid().v4();
      }

      ref.read(personsNotifierProvider.notifier).addPerson(person);
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid character file: ${error.message}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to import this character file.')),
      );
    }
  }

  Future<void> _showCreateFromArchetypeDialog() async {
    if (archetypes.isEmpty) return;

    Person selectedTemplate = archetypes.first;
    final nameController = TextEditingController();
    final squadController = TextEditingController();
    bool isNpcCharacter = npc;
    bool openEditorAfterCreate = true;

    final createdPerson = await showDialog<Person>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('New Character from Archetype'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<Person>(
                      initialValue: selectedTemplate,
                      decoration: const InputDecoration(
                        labelText: 'Base Archetype',
                      ),
                      items: archetypes.map((archetype) {
                        return DropdownMenuItem<Person>(
                          value: archetype,
                          child: Text(archetype.name ?? 'Unnamed Archetype'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedTemplate = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Character Name',
                        hintText: 'e.g. Star Commander Kai',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: squadController,
                      decoration: const InputDecoration(
                        labelText: 'Squad / Unit (optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Is NPC'),
                      value: isNpcCharacter,
                      onChanged: (value) {
                        setDialogState(() {
                          isNpcCharacter = value;
                        });
                      },
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Open editor immediately'),
                      value: openEditorAfterCreate,
                      onChanged: (value) {
                        setDialogState(() {
                          openEditorAfterCreate = value ?? true;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final clonedJson = jsonDecode(
                      jsonEncode(selectedTemplate.toJson()),
                    );
                    final newPerson = Person.fromJson(clonedJson)
                      ..id = const Uuid().v4()
                      ..name = nameController.text.trim().isEmpty
                          ? '${selectedTemplate.name ?? "New"} (Copy)'
                          : nameController.text.trim()
                      ..squad = squadController.text.trim().isEmpty
                          ? selectedTemplate.squad
                          : squadController.text.trim()
                      ..isNPC = isNpcCharacter;

                    Navigator.of(context).pop(newPerson);
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    squadController.dispose();

    if (createdPerson != null) {
      ref.read(personsNotifierProvider.notifier).addPerson(createdPerson);
      setState(() {
        npc = createdPerson.isNPC;
      });

      if (openEditorAfterCreate && mounted) {
        final newIndex = ref
            .read(personsNotifierProvider)
            .indexWhere((p) => p.id == createdPerson.id);
        if (newIndex != -1) {
          Navigator.of(context)
              .pushNamed(CharSheetEdit.routeName, arguments: newIndex);
        }
      }
    }
  }

  Future<void> _confirmResetDefaults() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Characters'),
        content: const Text(
          'This will overwrite all edits and custom characters with the default archetypes. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(personsNotifierProvider.notifier).resetAllToDefaults();
      if (mounted) ref.read(storageProblemProvider.notifier).state = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final personsList = ref.watch(personsNotifierProvider);
    final List<Person> persons = personsList
        .where((p) => npc ? p.isNPC : !p.isNPC)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(npc ? 'NPC Selection' : 'PC Selection'),
        actions: <Widget>[
          Row(
            children: [
              const Text('PC', style: TextStyle(fontSize: 12)),
              Switch(
                value: npc,
                activeThumbColor: Colors.green,
                inactiveThumbColor: Colors.blueGrey,
                onChanged: (bool value) {
                  setState(() {
                    npc = value;
                  });
                },
              ),
              const Text('NPC', style: TextStyle(fontSize: 12)),
            ],
          ),
          IconButton(
            tooltip: 'Vehicles',
            icon: const Icon(Icons.directions_car),
            onPressed: () =>
                Navigator.of(context).pushNamed(VehiclesScreen.routeName),
          ),
          IconButton(
            tooltip: 'New character from archetype',
            icon: const Icon(Icons.person_add),
            onPressed: _showCreateFromArchetypeDialog,
          ),
          IconButton(
            tooltip: 'Import JSON',
            icon: const Icon(Icons.file_upload),
            onPressed: _importPerson,
          ),
          IconButton(
            tooltip: 'Reset to default archetypes',
            icon: const Icon(Icons.restore),
            onPressed: _confirmResetDefaults,
          ),
        ],
      ),
      body: Column(
        children: [
          if (ref.watch(storageProblemProvider) case final problem?)
            MaterialBanner(
              content: Text(
                '$problem Your data is untouched, and changes are not saved. '
                'A reset keeps a backup of the unreadable data.',
              ),
              actions: [
                TextButton(
                  onPressed: _confirmResetDefaults,
                  child: const Text('Reset characters'),
                ),
              ],
            ),
          Expanded(
            child: persons.isEmpty
          ? Center(
              child: Text(
                npc
                    ? 'No NPCs found. Tap + to create one.'
                    : 'No PCs found. Tap + to create one.',
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: persons.length,
              onReorderItem: (oldIndex, newIndex) {
                final oldId = persons[oldIndex].id;
                final newId = persons[newIndex].id;
                ref
                    .read(personsNotifierProvider.notifier)
                    .reorderByIds(oldId, newId);
              },
              itemBuilder: (BuildContext ctx, int i) {
                return CharDataTile(
                  key: ValueKey(persons[i].id),
                  id: persons[i].id,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
