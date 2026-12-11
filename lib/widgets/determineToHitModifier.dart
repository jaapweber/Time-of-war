// ignore_for_file: constant_identifier_names, file_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:time_of_war/models/condition.dart';

import '../models/damage.dart';
import '../models/person.dart';
import '../provider/persons_provider.dart';

import '../models/weapon.dart';

int hitModifier = 0;
Damage damage = Damage(0, 'B', 0, '', 0, 0, ' ', 0);

int meleeHitModifier(Damage damage) {
  int newHitModifier = 0;
  (damage.damageType == 'M' && (damage.range == null || damage.range! > 1))
      ? newHitModifier = 1000 // No hit
      : {
          // Melee only
        };
  return newHitModifier;
}

int rangeModifier(int range, Weapon weapon) // needs range! and ranges!
{
  int newHitModifier;
  int short = weapon.rangeShort;
  int medium = weapon.rangeMedium!;
  int long = weapon.rangeLong!;
  int exterme = weapon.rangeExtreme!;

  (range == null)
      ? newHitModifier = 1000
      : (medium == null)
          ? newHitModifier = 1000
          : (range <= 1)
              ? newHitModifier = 1
              : //  Point blank   -1
              (range > 1 && range <= short)
                  ? newHitModifier = 0
                  : (range > short && range <= medium)
                      ? newHitModifier = -2
                      : (range > medium && range <= long)
                          ? newHitModifier = -4
                          : (range > long && range <= exterme)
                              ? newHitModifier = -6
                              : newHitModifier = 1000;
  return newHitModifier;
}

// Encumberance

int getEnumberanceModifier(Person person) {
  var value = person.condition.encumberance;
  int newHitModifier;
  (value == Encumberance.normal)
      ? newHitModifier = 0
      : (value == Encumberance.encumbered)
          ? newHitModifier = -1
          : (value == Encumberance.veryEncumbered)
              ? newHitModifier = -2
              : (value == Encumberance.overloaded)
                  ? newHitModifier = -3
                  : {newHitModifier = 0, print('No encumbrance on Char')};
  return newHitModifier;
}

// Attacker modifiers

class AttackerModifierWidget extends ConsumerStatefulWidget {
  final int attackerIndex;
  final Function(List<dynamic>) stateFunction;
  final String selectedMode;

  const AttackerModifierWidget({
    required this.attackerIndex,
    required this.stateFunction,
    required this.selectedMode,
    Key? key,
  }) : super(key: key);

  static const routeName = '/CombatDataWidget';
  @override
  ConsumerState<AttackerModifierWidget> createState() =>
      AttackerModifierWidgetState();
}

class AttackerModifierWidgetState
    extends ConsumerState<AttackerModifierWidget> {
  bool walkAttacker = false;
  bool runAttacker = false;
  bool jumpAttacker = false;
  bool climbAttacker = false;
  bool crawlAttacker = false;
  bool swimAttacker = false;
  bool offhand = false;
  bool vsMelee = false;
  bool target = false;
  bool friendly = false;

  int carefulAim = 0;
  int carefulMax = 3;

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

  @override
  Widget build(BuildContext context) {
    var attackerIndex = widget.attackerIndex;

    List<dynamic> attackerState = [
      walkAttacker,
      runAttacker,
      jumpAttacker,
      climbAttacker,
      crawlAttacker,
      swimAttacker,
      offhand,
      vsMelee,
      target,
      friendly,
      carefulAim,
    ];

    int patientIndex = ref
        .read(personsNotifierProvider)[attackerIndex]
        .traits
        .indexWhere((element) => element.traitName == 'Patient');
    (patientIndex != -1) ? carefulMax = 4 : {};

    int impatientIndex = ref
        .read(personsNotifierProvider)[attackerIndex]
        .traits
        .indexWhere((element) => element.traitName == 'Impatient');

    (impatientIndex != -1) ? carefulMax = 2 : {};

    //widget.stateFunction(attackerState);

    /*
Attacker injured -(injury modifier) // see hit location modifiers
Attacking secondary target -1
Defending vs melee -1
Attacker walking / treading water -1
Attacker running/crawling/swimming -2
Attacker jumping/gliding/flying -3
Attacker using offhand -1
    */

    // = ModalRoute.of(context)?.settings.arguments as int;
    Person person = ref.watch(personsNotifierProvider)[attackerIndex];

    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Row(children: [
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

                          attackerState[6] = value;
                          widget.stateFunction(attackerState);
                        });
                      }),
                  const Text('Off hand'),
                ]),
              ],
            ),
/*            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
             Row(children: [
                const Text('Walking or treading water:'),
                Switch(
                    // This bool value toggles the switch.
                    value: walkAttacker,
                    activeColor: Colors.green,
                    inactiveThumbColor: Colors.grey,
                    onChanged: (bool value) {
                      // This is called when the user toggles the switch.
                      setState(() {
                        walkAttacker = value;
                        (walkAttacker)
                            ? {
                                runAttacker = false,
                                attackerState[1] = false,
                                jumpAttacker = false,
                                attackerState[2] = false
                              }
                            : {};
                        attackerState[0] = value;
                        widget.stateFunction(attackerState);
                      });
                    }),
              ]),
              Row(children: [
                const Text('Running, crawling or swimming:'),
                Switch(
                    // This bool value toggles the switch.
                    value: runAttacker,
                    activeColor: Colors.green,
                    inactiveThumbColor: Colors.grey,
                    onChanged: (bool value) {
                      // This is called when the user toggles the switch.
                      setState(() {
                        runAttacker = value;
                        (runAttacker)
                            ? {
                                walkAttacker = false,
                                attackerState[0] = false,
                                attackerState[2] = false,
                                jumpAttacker = false
                              }
                            : {};
                        attackerState[1] = value;
                        widget.stateFunction(attackerState);
                      });
                    }),
              ]),
              Row(children: [
                const Text('Jumping, gliding or flying:'),
                Switch(
                    // This bool value toggles the switch.
                    value: jumpAttacker,
                    activeColor: Colors.green,
                    inactiveThumbColor: Colors.grey,
                    onChanged: (bool value) {
                      // This is called when the user toggles the switch.
                      setState(() {
                        jumpAttacker = value;
                        (jumpAttacker)
                            ? {
                                runAttacker = false,
                                attackerState[1] = false,
                                attackerState[0] = false,
                                walkAttacker = false
                              }
                            : {};
                        attackerState[2] = value;
                        widget.stateFunction(attackerState);
                      });
                    }),
              ]),
            ])*/
          ],
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...[
              (widget.selectedMode == 'Burst' ||
                      widget.selectedMode == 'Suppression' ||
                      widget.selectedMode == 'Controlled')
                  ? const SizedBox(
                      width: 40,
                      height: 20,
                    )
                  : SizedBox(
                      width: 70,
                      child: TextField(
                        controller: _controller,
                        onChanged: (input) {
                          (input.isEmpty) ? input = '0' : {};
                          setState(() {
                            carefulAim = int.parse(input);
                            attackerState[10] = carefulAim;
                            widget.stateFunction(attackerState);
                          });
                        },
                        decoration: InputDecoration(
                            errorText: errorText,
                            label: Text(
                              'Aim (Max: $carefulMax)',
                              style: const TextStyle(fontSize: 15),
                            )),
                      ),
                    ),
            ],
            Row(children: [
              const Text('Defending vs Melee:'),
              Switch(
                  // This bool value toggles the switch.
                  value: vsMelee,
                  activeThumbColor: Colors.green,
                  inactiveThumbColor: Colors.grey,
                  onChanged: (bool value) {
                    // This is called when the user toggles the switch.
                    setState(() {
                      attackerState[7] = value;
                      widget.stateFunction(attackerState);

                      vsMelee = value;
                    });
                  }),
            ]),
            Row(children: [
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

                      attackerState[8] = value;
                      widget.stateFunction(attackerState);
                    });
                  }),
            ]),
            Row(children: [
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
                      attackerState[9] = value;
                      widget.stateFunction(attackerState);
                    });
                  }),
            ]),
          ],
        )
      ],
    );
  }
}

// Target distance covered
int targetMovement(int moved) {
  int newHitModifier;
  (moved < 10)
      ? newHitModifier = 0
      : (moved >= 10 && moved < 46)
          ? newHitModifier = -1
          : (moved >= 46 && moved < 76)
              ? newHitModifier = -2
              : (moved >= 76 && moved < 106)
                  ? newHitModifier = -3
                  : (moved >= 106 && moved < 150)
                      ? newHitModifier = -4
                      : newHitModifier = -5;
  return newHitModifier;
}

// Target movement type
List<String> cover = [
  'none',
  'light',
  'moderate',
  'heavy',
  'full',
  'blind fire',
  'indirect with spotter',
  'indirect w/o spotter',
];

// Cover
int getCoverModifier(String value) {
  int newHitModifier;
  (value == 'none')
      ? newHitModifier = 0
      : (value == 'light')
          ? newHitModifier = -1
          : (value == 'moderate')
              ? newHitModifier = -2
              : (value == 'heavy')
                  ? newHitModifier = -3
                  : (value == 'full')
                      ? newHitModifier = -4
                      : (value == 'blind fire')
                      ? newHitModifier = -4
                      : (value == 'indirect with spotter')
                      ? newHitModifier = -2
                      : (value == 'indirect w/o spotter')
                          ? newHitModifier = -4
                          : {newHitModifier = 0, print('No cover on Char')};
  return newHitModifier;
}

List<String> size = [
  'Monstrous',
  'VeryLarge',
  'Large',
  'Medium',
  'Small',
  'VerySmall',
  'ExtremelySmall',
  'Tiny',
];

int getSizeModifier(String value) {
  int newHitModifier;
  (value == 'Monstrous')
      ? newHitModifier = 5
      : (value == 'VeryLarge')
          ? newHitModifier = 3
          : (value == 'Large')
              ? newHitModifier = 1
              : (value == 'Medium')
                  ? newHitModifier = 0
                  : (value == 'Small')
                      ? newHitModifier = -1
                      : (value == 'VerySmall')
                          ? newHitModifier = -2
                          : (value == 'ExtremelySmall')
                              ? newHitModifier = -3
                              : (value == 'Tiny')
                                  ? newHitModifier = -4
                                  : {
                                      newHitModifier = 0,
                                      print('No size on target provided')
                                    };
  return newHitModifier;
}

int AimedShotModifier(dropdownvalue)
// Aimed shot
{
  int newHitModifier = 0;
  (dropdownvalue == 'Head')
      ? newHitModifier = -5
      : (dropdownvalue == 'Chest')
          ? newHitModifier = -2
          : (dropdownvalue == 'Abdomen')
              ? newHitModifier = -3
              : (dropdownvalue == 'Left arm' || dropdownvalue == 'Right arm')
                  ? newHitModifier = -3
                  : (dropdownvalue == 'Left hand' ||
                          dropdownvalue == 'Right hand')
                      ? newHitModifier = -5
                      : (dropdownvalue == 'Left leg' ||
                              dropdownvalue == 'Right leg')
                          ? newHitModifier = -3
                          : (dropdownvalue == 'Right foot' ||
                                  dropdownvalue == 'Left foot')
                              ? newHitModifier = -5
                              : newHitModifier = 0;

  return newHitModifier;
}

// special equipment modifiers
/*
*/
// Misc condition modifiers

// Enivronmental condition - p230-238

/*
Creful Aim +(1 per Careful Aim Action, max +3) --> Trait patient / impatient
Friendly Character in Melee with Target–2
Burst-Fire Attack –Recoil Modifier
Splash or Area-Effect (Blast) Attack+2
Suppression Fire Attack –1
Indirect Attack (with Spotter) –2  
Indirect Attack (without Spotter)–4†
*/

/*
(Melee Combat Only)
Attacker Stunned/Surprised –6
Friendly Character in Melee with Target+2
Crawling/Prone Target in Melee Range +2
Using Ranged Weapon in Melee Combat–2
Attempting Grapple (Attacker Only)–1
Grappling Attacker vs. Grappled Target+2
Grappled Target vs. Grappling Attacker+1
*/

// Attacker modifiers

class DefenderStatusWidget extends ConsumerStatefulWidget {
  final int defenderIndex;
  final Function(List<bool>) defenderStateFunction;

  const DefenderStatusWidget({
    required this.defenderIndex,
    required this.defenderStateFunction,
    Key? key,
  }) : super(key: key);

  static const routeName = '/CombatDataWidget';
  @override
  ConsumerState<DefenderStatusWidget> createState() =>
      DefenderStatusWidgetState();
}

class DefenderStatusWidgetState extends ConsumerState<DefenderStatusWidget> {
  bool jumpDefender = false;
  bool fromBehind = false;
  bool prone = false;
  bool immobile = false;
  bool surprised = false;
  bool stunned = false;
  bool evade = false;

  @override
  Widget build(BuildContext context) {
    var defenderIndex = widget.defenderIndex;

    // = ModalRoute.of(context)?.settings.arguments as int;
    Person person = ref.watch(personsNotifierProvider)[defenderIndex];
    (ref.watch(personsNotifierProvider)[defenderIndex].condition.prone != null)
        ? prone =
            ref.read(personsNotifierProvider)[defenderIndex].condition.prone: prone = false;

    (ref.watch(personsNotifierProvider)[defenderIndex].condition.stunned !=
            null)
        ? stunned =
            ref.read(personsNotifierProvider)[defenderIndex].condition.stunned: stunned = false;

    (ref.watch(personsNotifierProvider)[defenderIndex].condition.evading !=
            null)
        ? evade =
            ref.read(personsNotifierProvider)[defenderIndex].condition.evading: evade = false;

    List<bool> defenderStatus = [
      jumpDefender,
      fromBehind,
      prone,
      immobile,
      surprised,
      stunned,
      evade,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Row(children: [
            const Text('Prone / Crawling:'),
            Switch(
                // This bool value toggles the switch.
                value: prone,
                activeThumbColor: Colors.green,
                inactiveThumbColor: Colors.grey,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .toggleKnockdown(defenderIndex);
                    prone = ref
                        .read(personsNotifierProvider)[defenderIndex]
                        .condition
                        .prone;

                    (prone)
                        ? {
                            immobile = false,
                            defenderStatus[3] = false,
                            jumpDefender = false,
                            defenderStatus[0] = false
                          }
                        : {};
                    defenderStatus[2] = value;

                    widget.defenderStateFunction(defenderStatus);
                  });
                }),
          ]),
          Row(children: [
            const Text('Evading:'),
            Switch(
                // This bool value toggles the switch.
                value: evade,
                activeThumbColor: Colors.green,
                inactiveThumbColor: Colors.grey,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .setEvading(defenderIndex, value);
                    evade = ref
                        .read(personsNotifierProvider)[defenderIndex]
                        .condition
                        .evading;

                    (evade)
                        ? {
                            immobile = false,
                            prone = false,
                            defenderStatus[2] = false,
                            defenderStatus[3] = false,
                            jumpDefender = false,
                            defenderStatus[0] = false
                          }
                        : {};
                    defenderStatus[6] = value;
                    widget.defenderStateFunction(defenderStatus);
                  });
                }),
          ]),
          Row(children: [
            const Text('Stunned:'),
            Switch(
                // This bool value toggles the switch.
                value: stunned,
                activeThumbColor: Colors.red,
                inactiveThumbColor: Colors.green,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .toggleStun(defenderIndex);
                    stunned = ref
                        .read(personsNotifierProvider)[defenderIndex]
                        .condition
                        .stunned;

                    defenderStatus[5] = value;
                    widget.defenderStateFunction(defenderStatus);
                  });
                }),
          ]),
          Row(children: [
            const Text('Immobile'),
            Switch(
                // This bool value toggles the switch.
                value: immobile,
                activeThumbColor: Colors.green,
                inactiveThumbColor: Colors.grey,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    immobile = value;
                    (immobile)
                        ? {
                            prone = false,
                            evade = false,
                            jumpDefender = false,
                            defenderStatus[0] = false,
                            defenderStatus[2] = false,
                            defenderStatus[6] = false,
                          }
                        : {};
                    defenderStatus[3] = value;
                    widget.defenderStateFunction(defenderStatus);
                  });
                }),
          ]),
        ]),
        Row(children: [
          Row(children: [
            const Text('Jumping, gliding or flying:'),
            Switch(
                // This bool value toggles the switch.
                value: jumpDefender,
                activeThumbColor: Colors.green,
                inactiveThumbColor: Colors.grey,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    jumpDefender = value;
                    (jumpDefender)
                        ? {
                            prone = false,
                            defenderStatus[2] = false,
                            immobile = false,
                            defenderStatus[3] = false,
                          }
                        : {};
                    defenderStatus[0] = value;
                    widget.defenderStateFunction(defenderStatus);
                  });
                }),
          ]),
          Row(children: [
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
                    defenderStatus[1] = value;
                    widget.defenderStateFunction(defenderStatus);
                  });
                }),
          ]),
          Row(children: [
            const Text('Surprised'),
            Switch(
                // This bool value toggles the switch.
                value: surprised,
                activeThumbColor: Colors.green,
                inactiveThumbColor: Colors.grey,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    surprised = value;
                    defenderStatus[4] = value;
                    widget.defenderStateFunction(defenderStatus);
                  });
                }),
          ]),
        ]),
      ],
    );
  }
}
