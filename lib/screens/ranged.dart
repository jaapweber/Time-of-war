// ignore_for_file: file_names, non_constant_identifier_names


// TODO: Remove Armor on hit location,
// TODO: remove apply hit
// myCard met outgoing damage zoals calulator

import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../provider/environment_provider.dart';

import '../utils/MoSandEffect.dart';
import '../utils/armorLocation.dart';

import '../data/skills.dart';
import '../models/armor.dart';
import '../models/skills.dart';
import '../models/weapon.dart';
import '../models/person.dart';

import '../utils/modifiers.dart';
import '../widgets/addBarrier.dart';
import '../widgets/addWeapon.dart';
import '../widgets/armorsList.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/determineToHitModifier.dart';
import '../widgets/enterDamage.dart';
import '../widgets/weaponDataTile.dart';
import '../widgets/takeFire.dart';
import '../widgets/myCard.dart';
import 'package:time_of_war/utils/TakePersonalDamage.dart';

class RangedCombatFire extends ConsumerStatefulWidget {
  const RangedCombatFire({
    Key? key,
  }) : super(key: key);

  static const routeName = '/RangedCombatFire';
  @override
  ConsumerState<RangedCombatFire> createState() => RangedCombatFireState();
}

class RangedCombatFireState extends ConsumerState<RangedCombatFire> {
  Damage totalDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);
  var _selectedValue;
  var _selectedAttacker;
  int selectedweaponIndex = 0;
  String? _selectedWeapon = 'Select Weapon';
  int defenderIndex = 0;
  int targetNumber = 0;
  //int skillLevel = 0;
  int skillModifiers = 0;
  String defenderCover = 'none';
  String defenderSize = 'Medium';
  var dropDownValue = 'Location';
  bool aimed = false;
  int? defenderDistance = 0;
  bool lineOfFire = false;
  int? attackerIndex;
  int attackerTN = 0;

// attacker state
  bool offhand = false;
  bool vsMelee = false;
  bool target = false;
  bool friendly = false;
  int carefulaim = 0;
  int carefulMax = 3;
  String moveAttacker = 'Walk';
  bool attackerStunned = false;
  bool attackerSurprised = false;
  int attackerSkill = 0;

  final TextEditingController _controller = TextEditingController(text: '0');

  String? get errorText {
    // at any time, we can get the text from _controller.value.text
    final text = _controller.value.text;
    // Note: you can do your own custom validation here
    // Move this logic this outside the widget for more testable code

    if (text.isEmpty) {
      return 'Empty';
    }
    if (int.parse(text) > carefulMax) {
      return 'beyond Max';
    }

    if (int.parse(text) < 0) {
      return 'Use positive numbers';
    }
    // return null if the text is valid
    return null;
  }

// defender state
  //bool jumpDefender = false;
  bool fromBehind = false;
  //bool prone = false;
  //bool immobile = false;
  //bool surprised = false;
  //bool stunned = false;
  //bool evade = false;
  int movement = 0;
  int defenderTN = 0;

  List<Armor> protection = [];

  String? _selectedMode = 'Select Mode';

  int shots = 0; // Burst fire mode
  int shotsPerMeter = 0;

  @override
  Widget build(BuildContext context) {
    int tempattackerIndex = ModalRoute.of(context)?.settings.arguments as int;
    (attackerIndex != null) ? {} : attackerIndex = tempattackerIndex;
    List<Person> persons = ref.watch(personsNotifierProvider);
    List<Armor> environment = ref.watch(EnvironmentNotifierProvider);
    Person person = persons[attackerIndex!];
    _selectedAttacker = person.name;

    Damage modDam = modifyDamageForMoSandEffect(totalDamage, 0);

    _selectedValue = ref.watch(personsNotifierProvider)[defenderIndex].name;

    /*(ref.watch(personsNotifierProvider)[defenderIndex].condition.prone != null)
        ? prone =
            ref.read(personsNotifierProvider)[defenderIndex].condition.prone
        : prone = false;*/

    /*(ref.watch(personsNotifierProvider)[defenderIndex].condition.stunned !=
            null)
        ? stunned =
            ref.read(personsNotifierProvider)[defenderIndex].condition.stunned
        : stunned = false;*/

    (ref.watch(personsNotifierProvider)[attackerIndex!].condition.stunned !=
            null)
        ? attackerStunned =
            ref.read(personsNotifierProvider)[attackerIndex!].condition.stunned
        : attackerStunned = false;

/*    (ref.watch(personsNotifierProvider)[defenderIndex].condition.evading !=
            null)
        ? evade =
            ref.read(personsNotifierProvider)[defenderIndex].condition.evading
        : evade = false;*/

    int patientIndex = ref
        .read(personsNotifierProvider)[attackerIndex!]
        .traits
        .indexWhere((element) => element.traitName == 'Patient');
    (patientIndex != -1) ? carefulMax = 4 : {};

    int impatientIndex = ref
        .read(personsNotifierProvider)[attackerIndex!]
        .traits
        .indexWhere((element) => element.traitName == 'Impatient');

    (impatientIndex != -1) ? carefulMax = 2 : {};
    (impatientIndex == -1 && patientIndex == -1) ? carefulMax = 3 : {};

    void updateDamage(damage) {
      setState(() {
        totalDamage = damage;
      });
    }

//TO DO aanpassen voor Battle Armor
    bool BA = false;
    if (persons[defenderIndex].battleArmor == null) BA = false;

// Damage after barrier 1 calculation
    List afterlayer1 = [];
    Damage firedamage = totalDamage;

    if (environment.isNotEmpty) {
      (environment[0].type != 'Barrier')
          ? afterlayer1 = damagePersonalArmor(environment[0], modDam)
          : afterlayer1 = damageBarrier(environment[0], modDam);
      firedamage = afterlayer1[1];
    }

    return Scaffold(
        appBar: AppBar(
          title: Text(
              'Ranged Hit: ${person.name} vs ${persons[defenderIndex].name}'),
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.only(
                left: 30.0, right: 8.0, top: 16, bottom: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,

              // Attacker
              children: [
                Text(MediaQuery.of(context).size.width.toString()),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    myCard(SizedBox(width: 210, child: selectAttacker()),
                        'Attacker'),
                    if (MediaQuery.of(context).size.width > 583) ...[
                      CombatDataWidget(personIndex: attackerIndex!)
                    ],
                  ],
                ),
                if (MediaQuery.of(context).size.width <= 583) ...[
                  CombatDataWidget(personIndex: attackerIndex!)
                ],
                if (MediaQuery.of(context).size.width > 440) ...[
                  myCard(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 60,
                                child: TextField(
                                  controller: TextEditingController.fromValue(
                                    TextEditingValue(
                                      text: movement.toString(),
                                      selection: TextSelection.collapsed(
                                          offset: movement.toString().length),
                                    ),
                                  ),
                                  onChanged: (input) {
                                    (input.isEmpty) ? input = '0' : {};
                                    setState(() {
                                      movement = int.parse(input);
                                      defenderDistance = int.parse(input);
                                    });
                                  },
                                  decoration: const InputDecoration(
                                      enabledBorder: UnderlineInputBorder(
                                          borderSide:
                                              BorderSide(color: Colors.white)),
                                      label: Text(
                                        'Movement',
                                        style: TextStyle(fontSize: 15),
                                      )),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              SizedBox(width: 140, child: selectMovement()),
                              SizedBox(width: 130, child: selectSize()),
                            ],
                          ),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Stunned:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: attackerStunned,
                                    activeThumbColor: Colors.red,
                                    inactiveThumbColor: Colors.green,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        ref
                                            .read(personsNotifierProvider
                                                .notifier)
                                            .toggleStun(attackerIndex!);
                                        attackerStunned = ref
                                            .read(personsNotifierProvider)[
                                                attackerIndex!]
                                            .condition
                                            .stunned;
                                      });
                                    }),
                                const Text('Surprised:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: attackerSurprised,
                                    activeThumbColor: Colors.red,
                                    inactiveThumbColor: Colors.green,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        attackerSurprised = value;
                                      });
                                    }),
                                const SizedBox(
                                  width: 40,
                                ),
                                enterOwnTN(
                                    onChanged: (int value) {
                                      setState(() {
                                        attackerTN = value;
                                      });
                                    },
                                    tn: calculateOwnModifier(persons)),
                              ]),
                        ],
                      ),
                      "Own Data"),
                ],
                if (MediaQuery.of(context).size.width <= 440) ...[
                  myCard(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 60,
                                child: TextField(
                                  controller: TextEditingController.fromValue(
                                    TextEditingValue(
                                      text: movement.toString(),
                                      selection: TextSelection.collapsed(
                                          offset: movement.toString().length),
                                    ),
                                  ),
                                  onChanged: (input) {
                                    (input.isEmpty) ? input = '0' : {};
                                    setState(() {
                                      movement = int.parse(input);
                                      defenderDistance = int.parse(input);
                                    });
                                  },
                                  decoration: const InputDecoration(
                                      enabledBorder: UnderlineInputBorder(
                                          borderSide:
                                              BorderSide(color: Colors.white)),
                                      label: Text(
                                        'Movement',
                                        style: TextStyle(fontSize: 15),
                                      )),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              SizedBox(width: 140, child: selectMovement()),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(width: 130, child: selectSize()),
                              enterOwnTN(
                                  onChanged: (int value) {
                                    setState(() {
                                      attackerTN = value;
                                    });
                                  },
                                  tn: attackerTN),
                            ],
                          ),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Stunned:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: attackerStunned,
                                    activeThumbColor: Colors.red,
                                    inactiveThumbColor: Colors.green,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        ref
                                            .read(personsNotifierProvider
                                                .notifier)
                                            .toggleStun(attackerIndex!);
                                        attackerStunned = ref
                                            .read(personsNotifierProvider)[
                                                attackerIndex!]
                                            .condition
                                            .stunned;
                                      });
                                    }),
                                const Text('Surprised:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: attackerSurprised,
                                    activeThumbColor: Colors.red,
                                    inactiveThumbColor: Colors.green,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        attackerSurprised = value;
                                      });
                                    }),
                              ]),
                        ],
                      ),
                      "Own Data"),
                ],
                if (MediaQuery.of(context).size.width > 526) ...[
                  myCard(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 210, child: selectPerson()),
                          enterRange(
                              onRangeChanged: (Damage damage) {
                                updateDamage(damage);
                              },
                              damage: totalDamage),
                          SizedBox(width: 120, child: selectCover()),
                          enterDefenseTN(
                              onChanged: (int value) {
                                setState(() {
                                  defenderTN = value;
                                });
                              },
                              tn: defenderTN),
                        ],
                      ),
                      'Target Data'),
                ],

                if (MediaQuery.of(context).size.width <= 526) ...[
                  myCard(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(width: 210, child: selectPerson()),
                              enterRange(
                                  onRangeChanged: (Damage damage) {
                                    updateDamage(damage);
                                  },
                                  damage: totalDamage),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(width: 180, child: selectCover()),
                              enterDefenseTN(
                                  onChanged: (int value) {
                                    setState(() {
                                      defenderTN = value;
                                    });
                                  },
                                  tn: defenderTN),
                            ],
                          ),
                        ],
                      ),
                      'Target Data'),
                ],
                myOutlineCard(
                  addBarrier(
                    barrier: (wall) {
                      ref
                          .watch(EnvironmentNotifierProvider.notifier)
                          .addBarrier(wall);
                    },
                  ),
                ),

                if (MediaQuery.of(context).size.width > 685) ...[
                  WeaponDataTile(
                    personIndex: attackerIndex!,
                  )
                ],
                if (MediaQuery.of(context).size.width < 685 &&
                    MediaQuery.of(context).size.width > 607) ...[
                  WeaponDataTileMedium(
                    personIndex: attackerIndex!,
                  ),
                ],
                if (MediaQuery.of(context).size.width <= 607 &&
                    MediaQuery.of(context).size.width > 395) ...[
                  WeaponDataTileSmall(
                    personIndex: attackerIndex!,
                  ),
                ],

                if (MediaQuery.of(context).size.width <= 395) ...[
                  WeaponDataTileXSmall(
                    personIndex: attackerIndex!,
                  ),
                ],
                TextButton(
                    onPressed: () {
                      showDialog(
                          context: context,
                          builder: (context) {
                            return addWeapon(onAddWeapon: (weapon) {
                              setState(() {
                                persons[attackerIndex!].weapons.add(weapon);
                              });
                            });
                          });
                    },
                    child: const Row(
                      children: [Icon(Icons.add), Text('Add weapon')],
                    )),
                myCard(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                    width: 200,
                                    child: selectWeapon(attackerIndex!)),
                                const SizedBox(
                                  width: 20,
                                ),
                                if (MediaQuery.of(context).size.width >
                                    495) ...[
                                  enterDamage(
                                    damage: totalDamage,
                                    onDamageChanged: (Damage damage) {
                                      updateDamage(damage);
                                    },
                                  ),
                                ],
                              ],
                            ),
                            if (MediaQuery.of(context).size.width <= 495) ...[
                              enterDamage(
                                damage: totalDamage,
                                onDamageChanged: (Damage damage) {
                                  updateDamage(damage);
                                },
                              ),
                            ],
                          ],
                        ),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          if (totalDamage.damageEffect == 'B') ...[
                            burstFireWidget(
                                totalDamage,
                                persons[attackerIndex!].weapons[ref
                                    .watch(
                                        personsNotifierProvider)[attackerIndex!]
                                    .weapons
                                    .indexWhere((element) =>
                                        element.weaponName == _selectedWeapon)],
                                _selectedMode!),
                          ],
                        ]),
                        if (_selectedWeapon != 'Select Weapon') ...[
                          Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                    'Skill: ${persons[attackerIndex!].weapons[persons[attackerIndex!].weapons.indexWhere((element) => element.weaponName == _selectedWeapon)].weaponSkill}'),
                              ]),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!(_selectedMode == 'Burst' ||
                                _selectedMode == 'Suppression')) ...[
                              const Text('Aimed Shot:'),
                            ],
                            if (!(_selectedMode == 'Burst' ||
                                _selectedMode == 'Suppression')) ...[
                              Switch(
                                  // This bool value toggles the switch.
                                  value: aimed,
                                  activeThumbColor: Colors.green,
                                  inactiveThumbColor: Colors.grey,
                                  onChanged: (bool value) {
                                    // This is called when the user toggles the switch.
                                    setState(() {
                                      aimed = value;
                                    });
                                  }),
                            ],
                            Container(
                              color: Colors.transparent,
                              //padding: const EdgeInsets.only(left: 15),
                              child: Theme(
                                // <- Here
                                data: Theme.of(context).copyWith(
                                  // <- Here
                                  splashColor: Colors.transparent, // <- Here
                                  highlightColor: Colors.transparent, // <- Here
                                  hoverColor: Colors.transparent, // <- Here
                                ),
                                child: DropdownButton<String>(
                                  focusColor: Colors.transparent,
                                  underline:
                                      Container(color: Colors.transparent),
                                  dropdownColor: Colors.amberAccent,
                                  value: dropDownValue,
                                  onChanged: (v) {
                                    (BA == false)
                                        ? (v == 'Head')
                                            ? protection = headIndex(
                                                persons[defenderIndex])
                                            : (v == 'Chest')
                                                ? {
                                                    protection = chestIndex(
                                                        persons[defenderIndex]),
                                                  }
                                                : (v == 'Abdomen')
                                                    ? protection = chestIndex(
                                                        persons[defenderIndex])
                                                    : (v == 'Left arm')
                                                        ? protection =
                                                            armsIndex(persons[
                                                                defenderIndex])
                                                        : (v == 'Right arm')
                                                            ? protection =
                                                                armsIndex(persons[
                                                                    defenderIndex])
                                                            : (v == 'Left leg')
                                                                ? protection =
                                                                    legsIndex(
                                                                        persons[
                                                                            defenderIndex])
                                                                : (v ==
                                                                        'Right leg')
                                                                    ? protection =
                                                                        legsIndex(persons[
                                                                            defenderIndex])
                                                                    : (v ==
                                                                            'Right foot')
                                                                        ? protection =
                                                                            feetIndex(persons[
                                                                                defenderIndex])
                                                                        : (v ==
                                                                                'Left foot')
                                                                            ? protection =
                                                                                feetIndex(persons[defenderIndex])
                                                                            : (v == 'Right hand')
                                                                                ? protection = handsIndex(persons[defenderIndex])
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
                                  items: <String>[
                                    'Location',
                                    'Head',
                                    'Chest',
                                    'Abdomen',
                                    'Left arm',
                                    'Right arm',
                                    'Right hand',
                                    'Left hand',
                                    'Left leg',
                                    'Right leg',
                                    'Left foot',
                                    'Right foot',
                                  ].map((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(
                                        value,
                                        style: const TextStyle(fontSize: 14.0),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.info_outline_rounded),
                              onPressed:
                                  () {}, // TODO add popup with location tabtle.
                            ),
                          ],
                        ),
                      ],
                    ),
                    'Select Weapon'),

                myCard(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            (calculateTotalModifiers(persons) >= 0)
                                ? Text(
                                    'TN: $targetNumber, Roll +${calculateTotalModifiers(persons)}')
                                : Text(
                                    'TN: $targetNumber, Roll ${calculateTotalModifiers(persons)}'),
                          ],
                        ),
                        Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              //const Text('MoS: '),
                              enterMoS(
                                  onChanged: (Damage damage) {
                                    updateDamage(damage);
                                  },
                                  inputDamage: totalDamage),
                            ]),
                      ],
                    ),
                    'To Hit'),
                myCard(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Text('Attacked from behind'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: fromBehind,
                                    activeThumbColor: Colors.green,
                                    inactiveThumbColor: Colors.grey,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        fromBehind = value;
                                      });
                                    }),
                              ]),
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Text('Defending vs Melee:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: vsMelee,
                                    activeThumbColor: Colors.green,
                                    inactiveThumbColor: Colors.grey,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        vsMelee = value;
                                      });
                                    }),
                              ]),
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Text('Against 2nd target:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: target,
                                    activeThumbColor: Colors.green,
                                    inactiveThumbColor: Colors.grey,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        target = value;
                                      });
                                    }),
                              ]),
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Text('Friendly in Melee:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: friendly,
                                    activeThumbColor: Colors.green,
                                    inactiveThumbColor: Colors.grey,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        friendly = value;
                                      });
                                    }),
                              ]),
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                const Text('Friendly in line of fire:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: lineOfFire,
                                    activeThumbColor: Colors.green,
                                    inactiveThumbColor: Colors.grey,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        lineOfFire = value;
                                      });
                                    }),
                              ]),
                              if (MediaQuery.of(context).size.width <= 550) ...[
                                const SizedBox(width: 40),
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  const Text('Dominant Hand'),
                                  Switch(
                                      // This bool value toggles the switch.
                                      value: offhand,
                                      activeThumbColor: Colors.blue,
                                      inactiveThumbColor: Colors.green,
                                      onChanged: (bool value) {
                                        // This is called when the user toggles the switch.
                                        setState(() {
                                          offhand = value;
                                        });
                                      }),
                                  const Text('Off hand'),
                                ]),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10.0),
                                  child: Text(
                                      'Fatigue modifier: ${fatigueMod(persons[attackerIndex!])}'),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6.0),
                                  child: Text(
                                      'Injury modifier (L): ${leftMod(persons[attackerIndex!])}'),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6.0),
                                  child: Text(
                                      'Injury modifier (R): ${rightMod(persons[attackerIndex!])}'),
                                ),
                                ...[
                                  (_selectedMode == 'Burst' ||
                                          _selectedMode == 'Suppression' ||
                                          _selectedMode == 'Controlled')
                                      ? const SizedBox(
                                          width: 40,
                                          height: 20,
                                        )
                                      : SizedBox(
                                          width: 70,
                                          child: TextField(
                                            controller: _controller,
                                            onChanged: (input) {
                                              (input.isEmpty)
                                                  ? input = '0'
                                                  : {};
                                              setState(() {
                                                carefulaim = int.parse(input);
                                              });
                                            },
                                            decoration: InputDecoration(
                                                errorText: errorText,
                                                label: Text(
                                                  'Aim (Max: $carefulMax)',
                                                  style: const TextStyle(
                                                      fontSize: 15),
                                                )),
                                          ),
                                        ),
                                ],
                              ],
                            ]),
                        if (MediaQuery.of(context).size.width > 550) ...[
                          const SizedBox(width: 40),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  const Text('Dominant Hand'),
                                  Switch(
                                      // This bool value toggles the switch.
                                      value: offhand,
                                      activeThumbColor: Colors.blue,
                                      inactiveThumbColor: Colors.green,
                                      onChanged: (bool value) {
                                        // This is called when the user toggles the switch.
                                        setState(() {
                                          offhand = value;
                                        });
                                      }),
                                  const Text('Off hand'),
                                ]),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10.0),
                                  child: Text(
                                      'Fatigue modifier: ${fatigueMod(persons[attackerIndex!])}'),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6.0),
                                  child: Text(
                                      'Injury modifier (L): ${leftMod(persons[attackerIndex!])}'),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6.0),
                                  child: Text(
                                      'Injury modifier (R): ${rightMod(persons[attackerIndex!])}'),
                                ),
                                ...[
                                  (_selectedMode == 'Burst' ||
                                          _selectedMode == 'Suppression' ||
                                          _selectedMode == 'Controlled')
                                      ? const SizedBox(
                                          width: 40,
                                          height: 20,
                                        )
                                      : SizedBox(
                                          width: 70,
                                          child: TextField(
                                            controller: _controller,
                                            onChanged: (input) {
                                              (input.isEmpty)
                                                  ? input = '0'
                                                  : {};
                                              setState(() {
                                                carefulaim = int.parse(input);
                                              });
                                            },
                                            decoration: InputDecoration(
                                                errorText: errorText,
                                                label: Text(
                                                  'Aim (Max: $carefulMax)',
                                                  style: const TextStyle(
                                                      fontSize: 15),
                                                )),
                                          ),
                                        ),
                                ],
                              ]),
                        ],
                      ],
                    ),
                    'Special modifiers'),
                myCard(
                    Text(
                        'AP: ${modDam.armorPiercing}, Type: ${modDam.damageType}, Damage: ${modDam.damage}, Effect: ${modDam.damageEffect}'),
                    'Modified damage'),
                if (environment.isNotEmpty) ...[
                  armorsList(
                      armor: environment,
                      title: 'Barriers',
                      onArmorChanged: (armor) {
                        setState(() {
                          environment = armor;
                        });
                      }),
                  if (protection.isNotEmpty) ...[
                    myCard(
                        Text(
                            'Damage out of weapon: ${modDam.armorPiercing}${modDam.damageType}/${modDam.damage}${modDam.damageEffect}\nDamage after hitting ${afterlayer1[0].name}: ${afterlayer1[1].armorPiercing}${afterlayer1[1].damageType}/${afterlayer1[1].damage}${afterlayer1[1].damageEffect}'),
                        'After 1st barrier')
                  ],
                ],

                // TODO dropDownValue result toevoegen om overgebleven damage na barrier te tonen (zonder to hit mogelijkheid)
                if (dropDownValue != 'Location') ...[
                  Row(
                    children: [
                      // TODO take fire modifier aanpassen dat deze gebruik maakt van fire mode bij burst wapens, niet alleen shots en burst
                      TakeFire(
                        personIndex: defenderIndex,
                        totalDamage: firedamage,
                        function: (value) {
                          setState(() {
                            totalDamage = Damage(0, totalDamage.damageType, 0,
                                totalDamage.damageEffect, 0, 0, ' ', 0);
                            dropDownValue = 'Location';
                            _selectedMode = 'Select Mode';
                          });
                        },
                        dropDownValue: dropDownValue,
                        protection: protection,
                        fireMode:
                            _selectedMode, // ToDo: onderdeel maken van totaldamage
                        shotsFired:
                            shots, // ToDo: onderdeel maken van totaldamage
                      ),
                    ],
                  ),
                ],
              ],
            )));
  }
  //TOOD: Fire at specific barrier
  //TODO: Defender modifier uitrekenen
  //TODO: Attacker modifier uitrekenen

  Widget burstFireWidget(Damage weaponDamage, Weapon weapon, String mode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          //B = Burst (Burst, Single, Controlled Burst - 2/3 shots, -1 Mod, Suppressionfire),

          children: [
            Text('Burst: ${weapon.burst} '),
            Text('Recoil: ${weapon.recoil} '),
            selectFireMode(attackerIndex!),
            if (MediaQuery.of(context).size.width > 465) ...[
              enterBurstDamage(
                burstRating: (weapon.burst == null) ? 0 : weapon.burst!,
                mode: mode,
                onShotsChanged: (int shotsVar, int shotsPerMeterVar) {
                  setState(() {
                    totalDamage.shotsFired = shotsVar;
                    shotsPerMeter = shotsPerMeterVar;
                  });
                },
                shots: totalDamage.shotsFired!,
                shotsPerMeter: shotsPerMeter,
              )
            ],
          ],
        ),
        if (MediaQuery.of(context).size.width <= 465) ...[
          enterBurstDamage(
            burstRating: (weapon.burst == null) ? 0 : weapon.burst!,
            mode: mode,
            onShotsChanged: (int shotsVar, int shotsPerMeterVar) {
              setState(() {
                totalDamage.shotsFired = shotsVar;
                shotsPerMeter = shotsPerMeterVar;
              });
            },
            shots: totalDamage.shotsFired!,
            shotsPerMeter: shotsPerMeter,
          )
        ]
      ],
    );
  }

 int calculateOwnModifier(List<Person> persons) {
// Movement defense modifier
    int moveOwnDefenseModifier = 0;
    switch (moveAttacker) {
      case 'Stand':
      case 'Walk':
      case 'Treading water':
      case 'Swim':
      case 'Run':
        break;
      case 'Jump':
      case 'Glide':
      case 'Fly':
        moveOwnDefenseModifier = -2;
        break;
      case 'Evade':
        moveOwnDefenseModifier = acrobaticsMod(persons[attackerIndex!]);
        break;
      case 'Immobile':
        moveOwnDefenseModifier = 4;
        break;
      case 'Crawl':
      case 'Prone':
        moveOwnDefenseModifier = -1;
        break;
    }
    int sizeMod = getSizeModifier(defenderSize);

    int moveMod = targetMovement(movement);

    int stunSurppriseMod = 0;

    (attackerStunned || attackerSurprised)
        ? stunSurppriseMod = 2
        : stunSurppriseMod = 0;

    return sizeMod + moveMod + moveOwnDefenseModifier + stunSurppriseMod;
  }

  int calculateTotalModifiers(List<Person> persons) {
    int moveAttackModifier = 0;
// Movement Attacker modifier
    switch (moveAttacker) {
      case 'Stand':
        moveAttackModifier = 0;
        break;
      case 'Walk':
      case 'Treading water':
        moveAttackModifier = -1;
        break;
      case 'Run':
      case 'Crawl':
      case 'Swim':
        moveAttackModifier = -2;
        break;
      case 'Jump':
      case 'Glide':
      case 'Fly':
        moveAttackModifier = -3;
        break;
      case 'Evade':
        moveAttackModifier = -1000;
        break;
      case 'Immobile':
      case 'Prone':
        moveAttackModifier = 0;
        break;
    }
    // Weapon skill:

    // Range to target based on weapon
    int rangeMod = 0;
    if (attackerIndex == null) return 0;
    if (selectedweaponIndex >= persons[attackerIndex!].weapons.length) return 0;
    (totalDamage.range != null)
        ? (persons[attackerIndex!].weapons[selectedweaponIndex].weaponSkill ==
                    'Melee Weapons' ||
                persons[attackerIndex!]
                        .weapons[selectedweaponIndex]
                        .weaponSkill ==
                    'Martial Arts')
            ? (totalDamage.range! > 1)
                ? rangeMod = 1000
                : rangeMod = 0
            : rangeMod = rangeModifier(totalDamage.range!,
                persons[attackerIndex!].weapons[selectedweaponIndex])
        : rangeMod = 0;

    // blast to hit
    int blast = 0;
    (persons[attackerIndex!].weapons[selectedweaponIndex].damageEffect == 'A')
        ? blast = 2
        : blast = 0;

    int coverMod = getCoverModifier(defenderCover);
    int lineMod = 0;
    (lineOfFire) ? lineMod = -1 : lineMod = 0;

    int aimedMod = 0;
    (aimed) ? aimedMod = AimedShotModifier(dropDownValue) : aimedMod = 0;

    int offhandMod = 0;
    (offhand &&
            !(describeEnum(persons[attackerIndex!].handedNess!) ==
                'ambidextrous'))
        ? offhandMod = -1
        : offhandMod = 0;
    int vsMeleeMod = 0;
    (vsMelee) ? vsMeleeMod = -1 : vsMeleeMod = 0;
    int targetMod = 0;
    (target) ? targetMod = -1 : targetMod = 0;
    int friendlyMod = 0;
    (friendly) ? friendlyMod = -2 : friendlyMod = 0;

    int fromBehindMod = 0;
    (fromBehind) ? fromBehindMod = 1 : fromBehindMod = 0;

    String? handed = describeEnum(
        persons[attackerIndex!].handedNess!); // get value from enum
    int handArmMod = 0;
    int leftHandMod = 0;
    int leftArmMod = 0;
    int rightHandMod = 0;
    int rightArmMod = 0;

    (persons[attackerIndex!].condition.rightHandModifier != null)
        ? rightHandMod = persons[attackerIndex!].condition.rightHandModifier
        : rightHandMod = 0;
    (persons[attackerIndex!].condition.rightArmModifier != null)
        ? rightArmMod = persons[attackerIndex!].condition.rightArmModifier
        : rightArmMod = 0;
    (persons[attackerIndex!].condition.leftHandModifier != null)
        ? leftHandMod = persons[attackerIndex!].condition.leftHandModifier
        : leftHandMod = 0;
    (persons[attackerIndex!].condition.leftArmModifier != null)
        ? leftArmMod = persons[attackerIndex!].condition.leftArmModifier
        : leftArmMod = 0;

    if (handed == 'left') {
      (offhand)
          ? handArmMod = (rightArmMod + rightHandMod) * -1
          : {
              handArmMod = (leftArmMod + leftHandMod) * -1,
            };
    }
    if (handed == 'right') {
      (!offhand)
          ? {
              handArmMod = (rightArmMod + rightHandMod) * -1,
            }
          : {
              handArmMod = (leftArmMod + leftHandMod) * -1,
            };
    }
    if (handed == 'ambidextrous') {
      int ambiMod = min(rightArmMod + rightHandMod, leftArmMod + leftHandMod);
      handArmMod = ambiMod * -1;
    }
    if (handed.isEmpty) {
      handArmMod = 1000;
    }
    int fatigueModifier = 0;

    var wilIndex = persons[attackerIndex!]
        .attributes
        .indexWhere((element) => element.statName == "WIL");
    int fatigue;
    int wil = persons[attackerIndex!].attributes[wilIndex].statValue;

    (fatigue = persons[attackerIndex!].condition.fatigue);

    (fatigue - wil > 0)
        ? fatigueModifier = (fatigue - wil) * -1
        : fatigueModifier = 0;

    // Burst Weapons
    int burstMod = 0;
    //B = Burst (Burst, Single, Controlled Burst - 2/3 shots, -1 Mod, Suppressionfire),
    //TODO: S = Splash => Damage Weakest point next to impact site (damage transfer diagram),
    //TODO: D = Subduing => Damage is fatigue + ConsciousnessCheck
    //TODO: A = Area of Effect / Blast ==> +2 to Hit

    if (_selectedMode == 'Select Mode') burstMod = 0;
    if (_selectedMode == 'Burst') {
      burstMod =
          (persons[attackerIndex!].weapons[selectedweaponIndex].recoil == null)
              ? -1000
              : persons[attackerIndex!].weapons[selectedweaponIndex].recoil!;
    }
    if (_selectedMode == 'Single') burstMod = 0;
    if (_selectedMode == 'Controlled') {
      burstMod = -1;
    }
    if (_selectedMode == 'Suppression') {
      burstMod =
          (persons[attackerIndex!].weapons[selectedweaponIndex].recoil == null)
              ? -1000
              : -6 +
                  shotsPerMeter +
                  persons[attackerIndex!].weapons[selectedweaponIndex].recoil!;
    }
    int skillLevel =
        GetWeaponMods(persons[attackerIndex!], selectedweaponIndex);

    int total = defenderTN +
        moveAttackModifier +
        skillLevel +
        fatigueModifier +
        skillModifiers +
        carefulaim +
        rangeMod +
        coverMod +
        lineMod +
        aimedMod +
        offhandMod +
        vsMeleeMod +
        targetMod +
        friendlyMod +
        fromBehindMod +
        handArmMod +
        blast +
        burstMod;

    return total;
  }

  Widget selectAttacker() {
    var persons = ref.watch(personsNotifierProvider);
    //String? dropdownValue;

    final Map<String, String> dataset = {};
    int i = 0;
    while (persons.length > i) {
      dataset[persons[i].name!] = persons[i].id;
      i++;
    }

    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
        labelText: 'Attacker',
        labelStyle: Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: _selectedAttacker,
      focusColor: Colors.white,
      items: dataset.keys.map((String value) {
        return DropdownMenuItem(
          value: value,
          child: Text(
            value,
            style: const TextStyle(fontSize: 15),
          ),
        );
      }).toList(),
      onChanged: (v) {
        setState(() {
          _selectedAttacker = v;
          _selectedWeapon = 'Select Weapon';
          _selectedMode = 'Select Mode';

          attackerIndex =
              persons.indexWhere((element) => element.id == dataset[v]);
        });
      },
    );
  }

  Widget selectMovement() {
    const List<String> moveList = <String>[
      'Stand',
      'Walk',
      'Treading water',
      'Run',
      'Crawl',
      'Swim',
      'Jump',
      'Glide',
      'Fly',
      'Evade',
      'Immobile',
      'Prone',
    ];
    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
        labelText: 'Type',
        labelStyle: Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: moveAttacker,
      focusColor: Colors.white,
      items: moveList.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
      onChanged: (v) {
        setState(() {
          moveAttacker = v!;
        });
      },
    );
  }

/* TODO:
Indirect Attack (with Spotter) –2  
Indirect Attack (without Spotter)–4†
*/
  Widget selectPerson() {
    var persons = ref.watch(personsNotifierProvider);
    List<String> listitems = [];
    int i = 0;
    while (persons.length > i) {
      listitems.add(persons[i].name!);
      i++;
    }
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(
          label: Text('Target'),
          enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white))),
      initialValue: _selectedValue,

      onChanged: (newValue) {
        setState(() {
          _selectedValue = newValue;
          defenderIndex =
              persons.indexWhere((element) => element.name == _selectedValue);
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
      //underline: Container(), //remove underline
      isExpanded: false, //make true to make width 100%
    );
  }

  Widget selectWeapon(int attackerIndex) {
    var weaponList = ref.watch(personsNotifierProvider)[attackerIndex].weapons;
    List<Person> persons = ref.watch(personsNotifierProvider);

    List<String> weaponNames = ['Select Weapon'];
    int i = 0;
    while (weaponList.length > i) {
      weaponNames.add(weaponList[i].weaponName);
      i++;
    }

    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
        labelText: 'Weapon',
        labelStyle: Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),

      initialValue: _selectedWeapon,
      onChanged: (newValue) {
        setState(() {
          _selectedWeapon = newValue;
          var weaponIndex = weaponList
              .indexWhere((element) => element.weaponName == _selectedWeapon);
          totalDamage.damage = weaponList[weaponIndex].damage;
          totalDamage.armorPiercing = weaponList[weaponIndex].armorPiercing;
          (weaponList[weaponIndex].damageEffect == null)
              ? totalDamage.damageEffect = ' '
              : totalDamage.damageEffect = weaponList[weaponIndex].damageEffect;
          totalDamage.damageType = weaponList[weaponIndex].damageType;
          totalDamage.MoS = 0;
          selectedweaponIndex = weaponIndex;
          GetWeaponMods(persons[attackerIndex], weaponIndex);
          _selectedMode = 'Select Mode';
          shots = 0;
          shotsPerMeter = 0;
        });
      },
      items: weaponNames.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: const TextStyle(fontSize: 14.0),
          ),
        );
      }).toList(),
      //dropdown background color
      //underline: Container(), //remove underline
      isExpanded: false, //make true to make width 100%
    );
  }

  Widget selectFireMode(int attackerIndex) {
    List<String> modes = [
      'Select Mode',
      'Burst',
      'Single',
      'Controlled',
      'Suppression',
    ];

    return DropdownButton<String>(
      //   focusColor: Colors.amber,
      //   style: TextStyle(backgroundColor: Colors.amber,  color: Colors.black ),
      value: _selectedMode,
      onChanged: (newValue) {
        setState(() {
          _selectedMode = newValue;
          totalDamage.fireMode = newValue;
        });
      },
      items: modes.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: const TextStyle(fontSize: 14.0),
          ),
        );
      }).toList(),
      dropdownColor:
          const Color.fromARGB(150, 255, 214, 64), //dropdown background color
      underline: Container(), //remove underline
      isExpanded: false, //make true to make width 100%
    );
  }

  int UntrainedSkillMods(Skill skill, Person person) {
    String complexity = skill.complexity;
    int score = 0;

    switch (complexity) {
// Untrained single simple (SB): TN 12 -4 (untrained) + attribute score
      case 'SB':
        score = ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) -
            4;
        setState(() {
          targetNumber = 12;
        });
        break;
// Untrained single complex (CB): TN 12 -4 (untrained) + attribute score -1 (complexity)
      case 'CB':
        score = ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) -
            5; // -4 (untrained) + attribute score -1 (complexity)
        setState(() {
          targetNumber = 12;
        });
        break;
// Untrained double simple (SA): TN 18 -4 (untrained) + both attribute score
      case 'SA':
        score = ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) +
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link2!, person) -
            4;

        setState(() {
          targetNumber = 18;
        });
        break;
// Untrained double complex (CA): TN 18 -4 (untrained) + both attribute score -1 (complexity)
      case 'CA':
        score = ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) +
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link2!, person) -
            5;

        setState(() {
          targetNumber = 18;
        });
        break;
    }
    return score;
  }

// TODO toevoegen skill level aan +roll inclusief specialisation etc...
  dynamic GetWeaponMods(Person person, int weaponIndex) {
    // Person person = ref.read(personsNotifierProvider)[attackerIndex];

// Get skill details
    Skill mySkill = findSkillFromData(person.weapons[weaponIndex].weaponSkill);

    int skillIndex = person.skills.indexWhere((element) =>
        element.skillName == person.weapons[weaponIndex].weaponSkill);

// trained skill level => 0-10
    int skillLevel;

// check for untrained
    if (skillIndex == -1) {
      return UntrainedSkillMods(mySkill, person);
    }

    if (person.skills[skillIndex].skillLevel == null) {
      return UntrainedSkillMods(mySkill, person);
    }

// Skill is trained:

    // base skill level
    skillLevel = person.skills[skillIndex].skillLevel!;

    // attribute modifier
    int linkModifier1 = ref
        .read(personsNotifierProvider.notifier)
        .getAttributeModifier(mySkill.link1, person);
    int linkModifier2 = 0;
    (mySkill.link2 != null)
        ? linkModifier2 = ref
            .read(personsNotifierProvider.notifier)
            .getAttributeModifier(mySkill.link2!, person)
        : linkModifier2 = 0;
    int link = linkModifier1 + linkModifier2;

    bool hasSpecSkill = !(person.skills[skillIndex].specialisation == null ||
        person.skills[skillIndex].specialisation == ''); // Skill is specialised
    bool usesSpecSkill = (person.skills[skillIndex].specialisation ==
        person.weapons[weaponIndex]
            .weaponSpecialisation); // Specialised skill is used by weapon -> true +1, false -1
    (hasSpecSkill)
        ? (usesSpecSkill)
            ? skillLevel = skillLevel + 1
            : skillLevel = skillLevel - 1
        : {};

// TN,
    setState(() {
      targetNumber = mySkill.targetNumber;
    });
    // +roll (inclusief specialisation)
    return skillLevel + link;
  }

  Widget selectCover() {
    //  var persons = ref.watch(personsNotifierProvider);
    List<String> listitems = cover;

    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
        labelText: 'Cover',
        labelStyle: Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),

      initialValue: defenderCover,
      onChanged: (newValue) {
        setState(() {
          (newValue == null)
              ? defenderCover = 'none'
              : defenderCover = newValue;
        });
      },
      items: listitems.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: const TextStyle(fontSize: 15.0),
          ),
        );
      }).toList(),
      dropdownColor:
          const Color.fromARGB(250, 255, 214, 64), //dropdown background color
      //isExpanded: false, //make true to make width 100%
    );
  }

  Widget selectSize() {
    //  var persons = ref.watch(personsNotifierProvider);
    List<String> listitems = size;

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white)),
          labelText: 'Size',
          labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0))),
      initialValue: defenderSize,
      onChanged: (newValue) {
        setState(() {
          (newValue == null) ? defenderSize = 'none' : defenderSize = newValue;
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
      //underline: Container(), //remove underline
      isExpanded: false, //make true to make width 100%
    );
  }
}
