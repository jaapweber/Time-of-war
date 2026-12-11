// toevoegen Armor

// ignore_for_file: file_names

import 'dart:io';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_html/html.dart' as webFile;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

import '../widgets/addTrait.dart';
import '../widgets/addBattleArmor.dart';
import '../widgets/myCard.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/addArmor.dart';
import '../widgets/addSkill.dart';
import '../widgets/addWeapon.dart';
import '../widgets/attributeBlock.dart';
import '../widgets/skillsList.dart';
import '../widgets/traitList.dart';
import '../widgets/weaponDataTile.dart';
import '../widgets/armorsList.dart';

import '../models/person.dart';

import '../provider/persons_provider.dart';

class CharSheetEdit extends ConsumerStatefulWidget {
  CharSheetEdit({super.key});

  final CounterStorage storage = CounterStorage();
  static const routeName = '/CharSheetEdit';
  @override
  ConsumerState<CharSheetEdit> createState() => CharSheetEditState();
}

class CharSheetEditState extends ConsumerState<CharSheetEdit> {
  @override
  Widget build(BuildContext context) {
    final personIndex = ModalRoute.of(context)?.settings.arguments as int;
    Person person = ref.watch(personsNotifierProvider)[personIndex];

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          style: const TextStyle(fontSize: 15),
          controller: TextEditingController.fromValue(
            TextEditingValue(
              text: person.name.toString(),
              selection: TextSelection.collapsed(
                offset: person.name.toString().length,
              ),
            ),
          ),
          onChanged: (input) {
            (input.isEmpty) ? input = '-' : {};
            person.name = (input);
          },
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          ),
        ),
        actions: <Widget>[
          (kIsWeb)
              ? TextButton(
                  child: const Text(
                    "Download",
                    style: TextStyle(color: Colors.black),
                  ),
                  onPressed: () {
                    var player = person.toJson();
                    var data = jsonEncode(player);
                    var blob = webFile.Blob([data], 'text/plain', 'native');

                    webFile.AnchorElement(
                        href: webFile.Url.createObjectUrlFromBlob(blob)
                            .toString(),
                      )
                      ..setAttribute("download", "${person.name}.txt")
                      ..click();
                  },
                )
              : IconButton(
                  icon: const Icon(Icons.save),
                  onPressed: () => {
                    print('pressed'),
                    widget.storage.writeCounter(person, context),
                  },
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 10.0,
          right: 8.0,
          top: 16,
          bottom: 5.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AttributeBlockEdit(person: person),
                Column(
                  children: [
                    TraitsListEdit(
                      traits: person.traits,
                      personIndex: personIndex,
                      onTraitChanged: (traits) {
                        setState(() {
                          person.traits = traits;
                        });
                      },
                    ),
                    TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return addTrait(
                              onAddTrait: (value) {
                                setState(() {
                                  person.traits.add(value);
                                });
                              },
                            );
                          },
                        );
                      },
                      child: const Row(
                        children: [Icon(Icons.add), Text('Add trait')],
                      ),
                    ),
                  ],
                ),
                CombatDataWidget(personIndex: personIndex),
                TextButton(
                  onPressed: () {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .applyMovementPenalty(
                          personIndex: personIndex,
                          penalty: 0,
                        );
                  },
                  child: const Text('Calculate Move'),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.60,
                  child: Row(
                    children: [
                      armorsList(
                        //personIndex: personIndex,
                        armor: person.armor,
                        title: 'Armor',
                        onArmorChanged: (armor) {
                          setState(() {
                            person.armor = armor;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AddArmor(
                          onAddArmor: (armor) {
                            setState(() {
                              person.armor.add(armor);
                            });
                          },
                        );
                      },
                    );
                  },
                  child: const Row(
                    children: [Icon(Icons.add), Text('Add armor')],
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.50,
                  child: WeaponDataTileEdit(
                    person: person,
                    personIndex: personIndex,
                    onWeaponChanged: (weapons) {
                      setState(() {
                        person.weapons = weapons;
                      });
                    },
                  ),
                ),
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return addWeapon(
                          onAddWeapon: (weapon) {
                            setState(() {
                              person.weapons.add(weapon);
                            });
                          },
                        );
                      },
                    );
                  },
                  child: const Row(
                    children: [Icon(Icons.add), Text('Add weapon')],
                  ),
                ),
              ],
            ),
            // Apply Clan Mechwarrior Field type
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Gunnery / \'Mech (Ballistic)',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Gunnery / \'Mech (Missile)',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Leadership',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Navigation',
                          tn: 6,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Piloting',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Sensor Operations',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Tactics',
                          tn: 8,
                          personIndex: personIndex,
                        );

                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          tn: 7,
                          skillName: 'Gunnery / \'Mech (Laser)',
                          personIndex: personIndex,
                        );
                  },
                  child: const Text('Apply Clan Mechwarrior field'),
                ),
                TextButton(
                  onPressed: () {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Gunnery / \'Mech (Ballistic)',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Gunnery / \'Mech (Missile)',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Leadership',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Navigation',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Piloting',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Sensor Operations',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Tactics',
                          tn: 9,
                          personIndex: personIndex,
                        );

                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          tn: 8,
                          skillName: 'Gunnery / \'Mech (Laser)',
                          personIndex: personIndex,
                        );
                  },
                  child: const Text('Reset Clan Mechwarrior field'),
                ),
              ],
            ),
            // Apply Clan Elemental Field type
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    // Climbing Gunnery/Battlesuit Melee Weapons Piloting/Battlesuit Sensor Operations Small Arms Tactics/Infantry
                    // Simple-Basic Skills receive a TN of 6, Simple-Advanced Skills get a TN of 7, Complex-Basic Skills have a TN of 7 and Complex-Advanced have TN 8.
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Gunnery / BA',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Climbing',
                          tn: 6,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Meleen Weapons',
                          tn: 6,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Small Arms',
                          tn: 6,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Piloting',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Sensor Operations',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Tactics',
                          tn: 8,
                          personIndex: personIndex,
                        );
                  },
                  child: const Text('Apply Clan Elemental field'),
                ),
                TextButton(
                  onPressed: () {
                    // Climbing Gunnery/Battlesuit Melee Weapons Piloting/Battlesuit Sensor Operations Small Arms Tactics/Infantry
                    // Simple-Basic Skills receive a TN of 6, Simple-Advanced Skills get a TN of 7, Complex-Basic Skills have a TN of 7 and Complex-Advanced have TN 8.
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Gunnery / BA',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Climbing',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Meleen Weapons',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Small Arms',
                          tn: 7,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Piloting',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Sensor Operations',
                          tn: 8,
                          personIndex: personIndex,
                        );
                    ref
                        .read(personsNotifierProvider.notifier)
                        .changeTNSkill(
                          skillName: 'Tactics',
                          tn: 9,
                          personIndex: personIndex,
                        );
                  },
                  child: const Text('Reset Clan Elemental field'),
                ),
              ],
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.58,
              child: SkillsListEdit(
                person: person,
                personIndex: personIndex,
                onSkillChanged: (value) {
                  setState(() {
                    person.skills = value;
                  });
                },
              ),
            ),
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return addSkill(
                      onaddSkill: (value) {
                        setState(() {
                          person.skills.add(value);
                        });
                      },
                    );
                  },
                );
              },
              child: const Row(children: [Icon(Icons.add), Text('Add skill')]),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.60,
              child: myCard(
                Text(
                  (person.battleArmor != null &&
                          person.battleArmor?.name != null)
                      ? "${person.battleArmor!.name!} - BAR: ${person.battleArmor!.armor[0].melee}/${person.battleArmor!.armor[0].ballistic}/${person.battleArmor!.armor[0].energy}/${person.battleArmor!.armor[0].explosive} - Integrity: ${person.battleArmor!.armor[0].integrity}"
                      : "Select Battle Ammor",
                ),
                'Battle Armor',
              ),
            ),
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return addBattleArmor(
                      onAddArmor: (armor) {
                        setState(() {
                          person.battleArmor = armor;
                        });
                      },
                    );
                  },
                );
              },
              child: const Row(
                children: [Icon(Icons.add), Text('Change Battle Armor')],
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.60,
              child: myCard(mainbody(person), 'XP'),
            ),
          ],
        ),
      ),
    );
  }
}

int getSkillXp(int level, Person p) {
  bool slow = p.traits.any((element) => element.traitName == 'Slow Learner');
  bool fast = p.traits.any((element) => element.traitName == 'Fast Learner');
  double multiplier = 1.0;
  (slow) ? multiplier = 1.1 : {};
  (fast) ? multiplier = 0.9 : {};

  if (level == 0) {
    return (20 * multiplier).round();
  }
  if (level == 1) {
    return (30 * multiplier).round();
  }
  if (level == 2) {
    return (50 * multiplier).round();
  }
  if (level == 3) {
    return (80 * multiplier).round();
  }
  if (level == 4) {
    return (120 * multiplier).round();
  }
  if (level == 5) {
    return (170 * multiplier).round();
  }
  if (level == 6) {
    return (230 * multiplier).round();
  }
  if (level == 7) {
    return (300 * multiplier).round();
  }
  if (level == 8) {
    return (380 * multiplier).round();
  }
  if (level == 9) {
    return (470 * multiplier).round();
  }
  if (level == 10) {
    return (570 * multiplier).round();
  }
  return 0;
}

Widget mainbody(Person p) {
  int attxp = 0;
  int traitxp = 0;
  int skillxp = 0;
  int t = 0;
  int a = 0;
  int s = 0;
  while (p.traits.length > t) {
    if (p.traits[t].traitValue != null) {
      traitxp = traitxp + (p.traits[t].traitValue! * 100);
    }
    t++;
  }

  while (p.skills.length > s) {
    if (p.skills[s].skillLevel != null) {
      skillxp = skillxp + getSkillXp(p.skills[s].skillLevel!, p);
    }
    s++;
  }

  while (p.attributes.length > a) {
    attxp = attxp + (p.attributes[a].statValue * 100);
    a++;
  }

  return Column(
    children: [
      Text('Attributes: $attxp'),
      Text('Trait: $traitxp'),
      Text('Skill: $skillxp'),
      Text('Total XP: ${skillxp + traitxp + attxp}'),
    ],
  );
}

class CounterStorage {
  List<Person> players = [];
  String fileName = 'defaultchar';

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();

    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;

    return File('$path/$fileName.txt');
  }

  Future<String> readCounter() async {
    try {
      final file = await _localFile;

      // Read the file
      final contents = await file.readAsString();

      return contents;
    } catch (e) {
      // If encountering an error, return 0
      print('error');
      return '0';
    }
  }

  //Future<File>
  Future<void> writeCounter(Person p1, BuildContext context) async {
    (p1.name != null) ? fileName = p1.name! : {};
    String path = await _localPath;
    final file = await _localFile;
    var player = p1.toJson();
    //players.add(p1);
    //print(players[0].name);
    //players //convert list data  to json
    //    .map(
    //     (player) => player.toJson(),
    //    )
    //    .toList();

    file.writeAsStringSync(
      jsonEncode(player),
    ); //write (the whole list) to json file

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(title: const Text('File location'), content: Text(path)),
    );
  }
  // Write the file
  //return file.writeAsString('${p1.name}');
}
