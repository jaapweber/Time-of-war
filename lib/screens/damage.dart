// ignore_for_file: file_names, non_constant_identifier_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../models/armor.dart';
import '../models/person.dart';

import '../utils/armorLocation.dart';
import '../utils/selectLocation.dart';
import '../widgets/addArmor.dart';
import '../widgets/addBarrier.dart';
import '../widgets/defenderModifierWidget.dart';
import '../widgets/battleArmorDiagram.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/enterDamage.dart';
import '../widgets/armorsList.dart';
import '../widgets/takeFire.dart';
import '../widgets/myCard.dart';

// TODO, check voor tacdamage berekening bij BA
// toevoegen tussenstappen conform take fire / calculatie screen + indicatie wat er met armor/barrier gaat gebeuren (ook toevoegen aan calculator)

class TakeDamage extends ConsumerStatefulWidget {
  final int args;
  const TakeDamage(
    this.args, {
    Key? key,
  }) : super(key: key);

  static const routeName = '/TakeDamage';
  @override
  ConsumerState<TakeDamage> createState() => TakeDamageState();
}

class TakeDamageState extends ConsumerState<TakeDamage> {
  Damage totalDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);
  late String? _selectedValue;
  var dropDownValue = 'Location';
  late int defenderIndex;

  List<Armor> protection = [];

  bool BA = false;

  @override
  void initState() {
    defenderIndex = widget.args;
    //_selectedValue = ref.watch(personsNotifierProvider)[defenderIndex].name;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<Person> persons = ref.watch(personsNotifierProvider);
    _selectedValue = ref.watch(personsNotifierProvider)[defenderIndex].name;

    void updateDamage(damage) {
      setState(() {
        totalDamage = damage;
      });
    }

    return Scaffold(
        appBar: AppBar(
          title: Text('Take damage on ${persons[defenderIndex].name}'),
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.only(
                left: 10.0, right: 8.0, top: 16, bottom: 5.0),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(MediaQuery.of(context).size.width.toString()),
                  if (persons[defenderIndex].battleArmor != null) ...[
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      const Text('Personal Armor'),
                      Switch(
                          value: BA,
                          activeThumbColor: Colors.blue,
                          inactiveThumbColor: Colors.amber,
                          onChanged: (bool value) {
                            setState(() {
                              BA = value;
                            });
                          }),
                      const Text('Battle Armor')
                    ])
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      myCard(
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                selectPerson(),
                                (persons[defenderIndex].squad != null)
                                    ? Text(persons[defenderIndex].squad!)
                                    : const Text("")
                              ],
                            ),
                          ),
                          'Target'),
                      if (MediaQuery.of(context).size.width >= 800) ...[
                        myOutlineCard(DefenderModifierWidget(
                          defenderIndex: defenderIndex,
                          /*distanceFunction: (value) {
                            setState(() {
                              (value == '') ? value = '0' : {};
                              defenderDistance = int.parse(value);
                            });
                          }*/
                        ))
                      ],
                    ],
                  ),
                  if (MediaQuery.of(context).size.width < 800 && MediaQuery.of(context).size.width > 535) ...[
                    myOutlineCard(DefenderModifierWidget(
                      defenderIndex: defenderIndex,
                      /*distanceFunction: (value) {
                            setState(() {
                              (value == '') ? value = '0' : {};
                              defenderDistance = int.parse(value);
                            });
                          }*/
                    ))
                  ],
                  if (MediaQuery.of(context).size.width <= 535) ...[
                    myOutlineCard(SmallDefenderModifierWidget(
                      defenderIndex: defenderIndex,
                      /*distanceFunction: (value) {
                            setState(() {
                              (value == '') ? value = '0' : {};
                              defenderDistance = int.parse(value);
                            });
                          }*/
                    ))
                  ],

                  myLowCard(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          enterDamageSmall(
                              damage: totalDamage,
                              onDamageChanged: (Damage damage) {
                                updateDamage(damage);
                              },
                              //context: context
                              ),
                          selectLocation(
                            onChanged: (v) {
                              (BA == false)
                                  ? (v == 'Head')
                                      ? protection =
                                          headIndex(persons[defenderIndex])
                                      : (v == 'Chest')
                                          ? {
                                              protection = chestIndex(
                                                  persons[defenderIndex]),
                                            }
                                          : (v == 'Abdomen')
                                              ? protection = chestIndex(
                                                  persons[defenderIndex])
                                              : (v == 'Left arm')
                                                  ? protection = armsIndex(
                                                      persons[defenderIndex])
                                                  : (v == 'Right arm')
                                                      ? protection = armsIndex(
                                                          persons[
                                                              defenderIndex])
                                                      : (v == 'Left leg')
                                                          ? protection =
                                                              legsIndex(persons[
                                                                  defenderIndex])
                                                          : (v == 'Right leg')
                                                              ? protection =
                                                                  legsIndex(persons[
                                                                      defenderIndex])
                                                              : (v ==
                                                                      'Right foot')
                                                                  ? protection =
                                                                      feetIndex(
                                                                          persons[
                                                                              defenderIndex])
                                                                  : (v ==
                                                                          'Left foot')
                                                                      ? protection =
                                                                          feetIndex(persons[
                                                                              defenderIndex])
                                                                      : (v ==
                                                                              'Right hand')
                                                                          ? protection =
                                                                              handsIndex(persons[defenderIndex])
                                                                          : (v == 'Left hand')
                                                                              ? protection = handsIndex(persons[defenderIndex])
                                                                              : print('no selection')
                                  : (v == 'Head')
                                      ? protection = BAheadIndex(persons[defenderIndex])
                                      : (v == 'Chest' || v == 'Abdomen')
                                          ? protection = BAchestIndex(persons[defenderIndex])
                                          : (v == 'Left arm' || v == 'Left hand')
                                              ? protection = BAlarmIndex(persons[defenderIndex])
                                              : (v == 'Right arm' || v == 'Right hand')
                                                  ? protection = BArarmIndex(persons[defenderIndex])
                                                  : (v == 'Left leg' || v == 'Left foot')
                                                      ? protection = BAllegIndex(persons[defenderIndex])
                                                      : (v == 'Right leg' || v == 'Right foot')
                                                          ? protection = BArlegIndex(persons[defenderIndex])
                                                          : print('no selection');

                              setState(() {
                                dropDownValue = v!;
                              });
                            },
                          ),
                        ],
                      ),
                      'Damage'),
                  
                  if (MediaQuery.of(context).size.width > 750) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        myLowCard(addBarrier(
                          barrier: (wall) {
                            ref
                                .watch(personsNotifierProvider.notifier)
                                .addBarrier(defenderIndex, wall);
                          },
                        ), 'Barrier'),
                        CombatDataBig(
                            context, persons[defenderIndex], defenderIndex, ref)
                      ],
                    ),
                  ],
                  if (MediaQuery.of(context).size.width <= 750 &&
                      MediaQuery.of(context).size.width >= 545) ...[
                    Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        myLowCard(addBarrier(
                          barrier: (wall) {
                            ref
                                .watch(personsNotifierProvider.notifier)
                                .addBarrier(defenderIndex, wall);
                          },
                        ), 'Barrier'),
                        CombatDataSmall(
                            context, persons[defenderIndex], defenderIndex, ref),
                      ],
                    ),
                  ],
                  if (MediaQuery.of(context).size.width < 545) ...[
                    myLowCard(addBarrier(
                      barrier: (Armor wall) {
                        ref
                            .watch(personsNotifierProvider.notifier)
                            .addBarrier(defenderIndex, wall);
                      },
                    ), 'Barrier'),
                  ],
                  if (MediaQuery.of(context).size.width < 545 && MediaQuery.of(context).size.width >= 404) ...[
                    CombatDataBig(
                        context, persons[defenderIndex], defenderIndex, ref),
                  ],
                  if (MediaQuery.of(context).size.width < 404) ...[
                    CombatDataSmall(
                        context, persons[defenderIndex], defenderIndex, ref),
                  ],
                  (BA)
                      ? BADefender(context, persons)
                      : Defender(context, persons),
                ])

            // Defender
            ));
  }

  Widget Defender(BuildContext context, List<Person> persons) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (dropDownValue == 'Location')
          Card(
              shape: BeveledRectangleBorder(
                //<-- 2. SEE HERE
                side: const BorderSide(
                  color: Colors.black87,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: const Padding(
                  padding: EdgeInsets.only(
                      left: 20.0, top: 20, bottom: 20, right: 20),
                  child: Text(
                    'Select hit location',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.red),
                  ))),
        if (dropDownValue != 'Location') ...[
          TextButton(
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      return addArmor(onAddArmor: (armor) {
                        setState(() {
                          persons[defenderIndex].armor.add(armor);
                        });
                      });
                    });
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [Icon(Icons.add), Text('Add armor')],
              )),
          TakeFire(
            personIndex: defenderIndex,
            totalDamage: totalDamage,
            function: (value) {
              setState(() {
                totalDamage = Damage(0, totalDamage.damageType, 0,
                    totalDamage.damageEffect, 0, 0, ' ', 0);
              });
            },
            dropDownValue: dropDownValue,
            protection: protection,
            //fireMode: _selectedMode,
            //shotsFired: shots,
          ),
        ],
      ],
    );
  }

  Widget BADefender(BuildContext context, List<Person> persons) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        armorsList(
          armor: persons[defenderIndex]
                  .armor
                  .where((element) => (element.type == 'Barrier'))
                  .toList() +
              persons[defenderIndex]
                  .battleArmor!
                  .armor
                  .where((element) => (element.type == 'Battle Armor'))
                  .toList(),
          title: (persons[defenderIndex].battleArmor == null)
              ? 'Defender Armor'
              : (persons[defenderIndex].battleArmor!.name == null)
                  ? 'Defender Armor'
                  : persons[defenderIndex].battleArmor!.name!,
          onArmorChanged: (armor) {
            setState(() {
              persons[defenderIndex].battleArmor?.armor = armor;
            });
          },
        ),
        (persons[defenderIndex].battleArmor != null)
            ? Column(children: [
                BattleArmorDiagram(
                    persons[defenderIndex].battleArmor!, defenderIndex)
              ])
            : Container(),
        if (dropDownValue != 'Location') ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TakeFire(
                personIndex: defenderIndex,
                totalDamage: totalDamage,
                function: (value) {
                  setState(() {
                    totalDamage = Damage(0, totalDamage.damageType, 0,
                        totalDamage.damageEffect, 0, 0, ' ', 0);
                  });
                },
                dropDownValue: dropDownValue,
                protection: protection,
                //fireMode: _selectedMode,
                //shotsFired: shots,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget selectPerson() {
    var persons = ref.watch(personsNotifierProvider);
    List<String> listitems = [];
    int i = 0;
    while (persons.length > i) {
      listitems.add(persons[i].name!);
      i++;
    }

    return DropdownButton<String>(
      isDense: true,
      //   focusColor: Colors.amber,
      //   style: TextStyle(backgroundColor: Colors.amber,  color: Colors.black ),
      value: _selectedValue,
      onChanged: (newValue) {
        setState(() {
          _selectedValue = newValue;
          defenderIndex =
              persons.indexWhere((element) => element.name == _selectedValue);
          //if (persons[defenderIndex].battleArmor == null) {
          BA = false;
          //}
        });
      },
      items: listitems.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: const TextStyle(fontSize: 14.0),
          ),
        );
      }).toList(),
      dropdownColor:
          const Color.fromARGB(250, 255, 214, 64), //dropdown background color
      underline: Container(), //remove underline
      isExpanded: false, //make true to make width 100%
    );
  }
}
