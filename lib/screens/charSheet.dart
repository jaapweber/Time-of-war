// toevoegen Armor

// ignore_for_file: file_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:time_of_war/screens/charSheetEdit.dart';
import 'package:time_of_war/screens/ranged.dart';
import 'package:time_of_war/screens/calculator.dart';
import 'package:time_of_war/screens/damage.dart';

import 'package:time_of_war/widgets/combatDataWidget.dart';
// https://pub.dev/packages/standard_dialogs voor andere manier om een dialog aan te maken met andere keuzes!!

import '../provider/persons_provider.dart';

import '../widgets/attributeBlock.dart';
import '../widgets/myCard.dart';
import '../widgets/skillsList.dart';
import '../widgets/traitList.dart';
import '../widgets/weaponDataTile.dart';
import '../widgets/armorsList.dart';

import '../models/person.dart';

import '../screens/melee.dart';

class CharSheet extends ConsumerStatefulWidget {
  const CharSheet({
    Key? key,
  }) : super(key: key);

  static const routeName = '/charSheet';
  @override
  ConsumerState<CharSheet> createState() => CharSheetState();
}

class CharSheetState extends ConsumerState<CharSheet> {
  @override
  Widget build(BuildContext context) {
    final personIndex = ModalRoute.of(context)?.settings.arguments as int;
    Person person = ref.watch(personsNotifierProvider)[personIndex];

    return Scaffold(
        appBar: AppBar(
          title: (person.name == null
              ? const Text('Details')
              : Text(person.name!)),
          actions: <Widget>[
            TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    MeleeSheet.routeName,
                    arguments: personIndex,
                  );
                },
                child: const Text(
                  'Melee',
                  style: TextStyle(color: Colors.black),
                )),
            /*  TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    RangedCombatSheet.routeName,
                    arguments: personIndex,
                  );
                },
                child: const Text(
                  'Ranged Combat',
                  style: TextStyle(color: Colors.black),
                )),*/
            TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    RangedCombatFire.routeName,
                    arguments: personIndex,
                  );
                },
                child: const Text(
                  'Ranged',
                  style: TextStyle(color: Colors.black),
                )),
            TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    TakeDamage.routeName,
                    arguments: personIndex,
                  );
                },
                child: const Text(
                  'Damage',
                  style: TextStyle(color: Colors.black),
                )),
            /*TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    MeleeCombatSheet.routeName,
                    arguments: personIndex,
                  );
                },
                child: const Text(
                  'Melee',
                  style: TextStyle(color: Colors.black),
                )),*/
            TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    RangedDamageCalculator.routeName,
                    arguments: personIndex,
                  );
                },
                child: const Text(
                  'Calculator',
                  style: TextStyle(color: Colors.black),
                )),
            IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => {
                      Navigator.of(context).pushNamed(CharSheetEdit.routeName,
                          arguments: personIndex)
                    } //person.add(),
                ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(
              left: 10.0, right: 8.0, top: 16, bottom: 5.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AttributeBlock(
                    person: person,
                  ),
                  if (MediaQuery.of(context).size.width > 475) ...[
                    TraitsList(traits: person.traits, personIndex: personIndex),
                  ],
                  if (MediaQuery.of(context).size.width > 775) ...[
                    CombatDataWidget(
                      personIndex: personIndex,
                    ),
                  ],
                ],
              ),
              if (MediaQuery.of(context).size.width < 475) ...[
                TraitsList(traits: person.traits, personIndex: personIndex),
              ],
              if (MediaQuery.of(context).size.width < 775) ...[
                CombatDataWidget(
                  personIndex: personIndex,
                ),
              ],
              //(MediaQuery.of(context).size.width > 475 ) ? CombatDataBig(context, person, personIndex, ref) : CombatDataSmall(context, person, personIndex, ref),
              if (MediaQuery.of(context).size.width > 1180) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    armorsList(
                        armor: person.armor,
                        title: 'Armor',
                        onArmorChanged: (armor) {
                          setState(() {
                            person.armor = armor;
                          });
                        }),
                    WeaponDataTile(
                      personIndex: personIndex,
                    )
                  ],
                ),
              ],
              if (MediaQuery.of(context).size.width <= 1180) ...[
                armorsList(
                    armor: person.armor,
                    title: 'Armor',
                    onArmorChanged: (armor) {
                      setState(() {
                        person.armor = armor;
                      });
                    }),
              ],
              if (MediaQuery.of(context).size.width > 660 &&
                  MediaQuery.of(context).size.width <= 1180) ...[
                WeaponDataTile(
                  personIndex: personIndex,
                )
              ],
              if (MediaQuery.of(context).size.width <= 660) ...[
                WeaponDataTileSmall(
                  personIndex: personIndex,
                ),
              ],
              (MediaQuery.of(context).size.width > 580)
                  ? SkillsList(
                      person: person,
                      personIndex: personIndex,
                    )
                  : SkillsListSmall(
                      person: person,
                      personIndex: personIndex,
                    ),
              if (person.battleArmor != null &&
                  person.battleArmor?.name != null) ...[
                myCard(
                    Text((person.battleArmor != null &&
                            person.battleArmor?.name != null)
                        ? "${person.battleArmor!.name!} - BAR: ${person.battleArmor!.armor[0].melee}/${person.battleArmor!.armor[0].ballistic}/${person.battleArmor!.armor[0].energy}/${person.battleArmor!.armor[0].explosive} - Integrity: ${person.battleArmor!.armor[0].integrity}"
                        : "Select Battle Ammor"),
                    'Battle Armor'),
              ],
            ],
          ),
        ));
  }
}
