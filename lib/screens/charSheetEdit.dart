// ignore_for_file: file_names

import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/person.dart';
import '../provider/persons_provider.dart';
import '../services/encumbrance_rules.dart';
import '../utils/download_file.dart';
import '../widgets/addArmor.dart';
import '../widgets/addBattleArmor.dart';
import '../widgets/addSkill.dart';
import '../widgets/addTrait.dart';
import '../widgets/addWeapon.dart';
import '../widgets/armorsList.dart';
import '../widgets/attributeBlock.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/myCard.dart';
import '../widgets/skillsList.dart';
import '../widgets/traitList.dart';
import '../widgets/weaponDataTile.dart';

class CharSheetEdit extends ConsumerStatefulWidget {
  const CharSheetEdit({super.key});

  static const routeName = '/CharSheetEdit';

  @override
  ConsumerState<CharSheetEdit> createState() => CharSheetEditState();
}

class CharSheetEditState extends ConsumerState<CharSheetEdit> {
  late TextEditingController _nameController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final personIndex = ModalRoute.of(context)!.settings.arguments as int;
      final person = ref.read(personsNotifierProvider)[personIndex];
      _nameController = TextEditingController(text: person.name ?? '');
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _savePerson(int personIndex, Person person) {
    ref
        .read(personsNotifierProvider.notifier)
        .updatePerson(personIndex, person);
  }

  @override
  Widget build(BuildContext context) {
    final personIndex = ModalRoute.of(context)!.settings.arguments as int;
    final Person person = ref.watch(personsNotifierProvider)[personIndex];

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          style: const TextStyle(fontSize: 15),
          controller: _nameController,
          onChanged: (input) {
            person.name = input.isEmpty ? '-' : input;
            _savePerson(personIndex, person);
          },
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          ),
        ),
        actions: <Widget>[
          if (kIsWeb)
            TextButton(
              child: const Text(
                'Export JSON',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () {
                final data = jsonEncode(person.toJson());
                downloadTextFile(data, '${person.name ?? "character"}.json');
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
                AttributeBlockEdit(
                  person: person,
                  onAttributeChanged: () => _savePerson(personIndex, person),
                ),
                Column(
                  children: [
                    TraitsListEdit(
                      traits: person.traits,
                      personIndex: personIndex,
                      onTraitChanged: (traits) {
                        person.traits = traits;
                        _savePerson(personIndex, person);
                      },
                    ),
                    TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AddTrait(
                              onAddTrait: (value) {
                                person.traits = [...person.traits, value];
                                _savePerson(personIndex, person);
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
                  child: armorsList(
                    armor: person.armor,
                    title: 'Armor',
                    onArmorChanged: (armor) {
                      person.armor = armor;
                      _savePerson(personIndex, person);
                    },
                  ),
                ),
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AddArmor(
                          onAddArmor: (armor) {
                            final worn = [...person.armor];
                            person.armor = [...worn, armor];
                            if (EncumbranceRules.armorLayers(person) >
                                EncumbranceRules.maxArmorLayers) {
                              person.armor = worn;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'A fourth layer of armor on one location '
                                    'is not allowed (p. 188).',
                                  ),
                                ),
                              );
                              return;
                            }
                            _savePerson(personIndex, person);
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
                      person.weapons = weapons;
                      _savePerson(personIndex, person);
                    },
                  ),
                ),
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AddWeapon(
                          onAddWeapon: (weapon) {
                            person.weapons = [...person.weapons, weapon];
                            _savePerson(personIndex, person);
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
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.58,
              child: SkillsListEdit(
                person: person,
                personIndex: personIndex,
                onSkillChanged: (value) {
                  person.skills = value;
                  _savePerson(personIndex, person);
                },
              ),
            ),
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AddSkill(
                      onaddSkill: (value) {
                        person.skills = [...person.skills, value];
                        _savePerson(personIndex, person);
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
                      ? '${person.battleArmor!.name!} - BAR: ${person.battleArmor!.armor[0].melee}/${person.battleArmor!.armor[0].ballistic}/${person.battleArmor!.armor[0].energy}/${person.battleArmor!.armor[0].explosive} - Integrity: ${person.battleArmor!.armor[0].integrity}'
                      : 'Select Battle Armor',
                ),
                'Battle Armor',
              ),
            ),
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AddBattleArmor(
                      onAddArmor: (armor) {
                        person.battleArmor = armor;
                        _savePerson(personIndex, person);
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
              child: myCard(_buildXpSummary(person), 'XP'),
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
  if (slow) multiplier = 1.1;
  if (fast) multiplier = 0.9;

  const baseXp = [20, 30, 50, 80, 120, 170, 230, 300, 380, 470, 570];
  if (level < 0 || level >= baseXp.length) return 0;
  return (baseXp[level] * multiplier).round();
}

Widget _buildXpSummary(Person p) {
  int attxp = p.attributes.fold(0, (sum, stat) => sum + (stat.statValue * 100));
  int traitxp = p.traits.fold(
    0,
    (sum, trait) => sum + ((trait.traitValue ?? 0) * 100),
  );
  int skillxp = p.skills.fold(
    0,
    (sum, skill) =>
        sum + (skill.skillLevel != null ? getSkillXp(skill.skillLevel!, p) : 0),
  );

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Attributes: $attxp'),
      Text('Trait: $traitxp'),
      Text('Skill: $skillxp'),
      Text('Total XP: ${skillxp + traitxp + attxp}'),
    ],
  );
}
