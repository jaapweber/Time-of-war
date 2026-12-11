// Toevoegen overzicht van modifiers
// Toevoegen plus voor archetypes

import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/person.dart';
import '../provider/persons_provider.dart';
import '../widgets/CharDataTile.dart';

class Home extends ConsumerStatefulWidget {
  const Home({
    Key? key,
  }) : super(key: key);

  static const routeName = '/home';
  @override
  ConsumerState<Home> createState() => HomeState();
}

class HomeState extends ConsumerState<Home> {
  String title = 'Character Selection';
  late Person p1;
  late bool npc = false;
  @override
  Widget build(BuildContext context) {
    var personsList = ref.watch(personsNotifierProvider);

    //  var persons = ref.watch(personsNotifierProvider);
    List<Person> personsNPC = personsList.where((i) => i.isNPC).toList();
    List<Person> personsPC = personsList.where((i) => !i.isNPC).toList();
    List<Person> persons;
                      (npc) ? persons = personsNPC : persons = personsPC;

    return Scaffold(
      appBar: AppBar(
        title: Text('$title '),
        actions: <Widget>[
          Switch(
              // This bool value toggles the switch.
              value: npc,
              activeThumbColor: Colors.green,
              inactiveThumbColor: Colors.grey,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  npc = value;
                });
              }),
          (kIsWeb)
              ? IconButton(
                  tooltip: "Json import",
                  icon: const Icon(Icons.add),
                  onPressed: () async {
                    final FilePickerResult? result =
                        await FilePicker.platform.pickFiles(
                      withData: true,
                      type: FileType.custom,
                      allowedExtensions: ['json', 'txt'],
                    );

                    if (result != null) {
                      var fileBytes = result.files.first.bytes;
                      var filebytesDecode = utf8.decode(fileBytes!);
                      final decoded = jsonDecode(filebytesDecode);
                      p1 = Person.fromJson(decoded);
                      ref.read(personsNotifierProvider.notifier).addPerson(p1);
                    } else {
                      // User canceled the picker
                    }
                  })
              : IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: "Json import",
                  onPressed: () async {
                    final FilePickerResult? result =
                        await FilePicker.platform.pickFiles(
                      withData: true,
                      type: FileType.custom,
                      allowedExtensions: ['json', 'txt'],
                    );
                    if (result != null) {
                      File file = File(result.files.single.path!);
                      final response = await file.readAsString();

                      final decoded = jsonDecode(response);
                      p1 = Person.fromJson(decoded);
                      ref.read(personsNotifierProvider.notifier).addPerson(p1);
                    } else {
                      // User canceled the picker
                    }
                  }),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height - 55,
                child: ReorderableListView.builder(
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = persons.removeAt(oldIndex);
                        persons.insert(newIndex, item);
                      });
                    },
                    padding: const EdgeInsets.all(8),
                    itemCount: persons.length,
                    itemBuilder: (BuildContext ctx, int i) {
                      return CharDataTile(key: ValueKey(i), id: persons[i].id);
                    }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
