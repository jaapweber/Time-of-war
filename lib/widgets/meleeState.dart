// ignore_for_file: constant_identifier_names, file_names

import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/selectGrap.dart';

import '../models/person.dart';
import '../provider/persons_provider.dart';

class MeleeStatusWidget extends ConsumerStatefulWidget {
  final int attackerIndex;
  final Function(int) attackerStateFunction;

  const MeleeStatusWidget({
    required this.attackerIndex,
    required this.attackerStateFunction,
    super.key,
  });

  @override
  ConsumerState<MeleeStatusWidget> createState() => MeleeStatusWidgetState();
}

class MeleeStatusWidgetState extends ConsumerState<MeleeStatusWidget> {
  bool offhand = false; //Attacker using offhand -1
  bool isDefending = false; //Defending vs melee -1
  bool friendly = false; //Friendly Character in Melee with Target+2
  bool ranged = false; //Using Ranged Weapon in Melee Combat–2
  bool blindFire = false; // full cover -4
  bool fromBehind = false; // +1
  int grapMod = 0;
  // TODO: encumberance

  @override
  Widget build(BuildContext context) {
    var attackerIndex = widget.attackerIndex;
    Person person = ref.read(personsNotifierProvider)[attackerIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Row(
                      children: [
                        const Text('Dominant Hand'),
                        Switch(
                          value: offhand,
                          activeThumbColor: Colors.blue,
                          inactiveThumbColor: Colors.green,
                          onChanged: (bool value) {
                            setState(() {
                              offhand = value;
                            });
                            widget.attackerStateFunction(
                              meleeStateModifier(person),
                            );
                          },
                        ),
                        const Text('Off hand'),
                      ],
                    ),
                    const SizedBox(width: 13),
                    Row(
                      children: [
                        const Text('Attacking'),
                        Switch(
                          value: isDefending,
                          activeThumbColor: Colors.blue,
                          inactiveThumbColor: Colors.green,
                          onChanged: (bool value) {
                            setState(() {
                              isDefending = value;
                            });
                            widget.attackerStateFunction(
                              meleeStateModifier(person),
                            );
                          },
                        ),
                        const Text('Defending'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Row(
              children: [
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

                    widget.attackerStateFunction(meleeStateModifier(person));
                  },
                ),
                Row(
                  children: [
                    const Text('Ranged Weapon'),
                    Switch(
                      // This bool value toggles the switch.
                      value: ranged,
                      activeThumbColor: Colors.green,
                      inactiveThumbColor: Colors.grey,
                      onChanged: (bool value) {
                        // This is called when the user toggles the switch.
                        setState(() {
                          ranged = value;
                        });

                        widget.attackerStateFunction(
                          meleeStateModifier(person),
                        );
                      },
                    ),
                    SizedBox(
                      width: 100,
                      child: SelectGrap(
                        onChanged: (v) {
                          setState(() {
                            grapMod = grappleModifier(v);
                          });
                          widget.attackerStateFunction(
                            meleeStateModifier(person),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Row(
              children: [
                const Text('Blind fire'),
                Switch(
                  value: blindFire,
                  activeThumbColor: Colors.blue,
                  inactiveThumbColor: Colors.green,
                  onChanged: (bool value) {
                    setState(() {
                      blindFire = value;
                    });

                    widget.attackerStateFunction(meleeStateModifier(person));
                  },
                ),
              ],
            ),
            Row(
              children: [
                const Text('Attacking from behind'),
                Switch(
                  value: fromBehind,
                  activeThumbColor: Colors.green,
                  inactiveThumbColor: Colors.grey,
                  onChanged: (bool value) {
                    setState(() {
                      fromBehind = value;
                    });
                    widget.attackerStateFunction(meleeStateModifier(person));
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  int meleeStateModifier(Person person) {
    int blindMod = 0;
    (blindFire) ? blindMod = -4 : blindMod = 0;

    int rangedMod = 0;
    (ranged) ? rangedMod = -2 : rangedMod = 0;

    int vsMeleeMod = 0;
    (isDefending) ? vsMeleeMod = -1 : vsMeleeMod = 0;

    int offhandMod = handModifier(person);

    int friendlyMod = 0;
    (friendly) ? friendlyMod = 2 : friendlyMod = 0;

    int fromBehindMod = 0;
    (fromBehind) ? fromBehindMod = 1 : fromBehindMod = 0;

    int meleeStateModifier =
        0 +
        grapMod +
        blindMod +
        rangedMod +
        vsMeleeMod +
        offhandMod +
        friendlyMod +
        fromBehindMod;

    return meleeStateModifier;
  }

  int grappleModifier(String grap) {
    int modifier = 0;
    switch (grap) {
      case '':
      case ' ':
        break;
      case 'Attempt':
        modifier = -1;
        break;
      case 'Grappling':
        modifier = 2;
        break;
      case 'Grappled':
        modifier = 1;
        break;
    }
    return modifier;
  }

  int handModifier(Person attacker) {
    String? handed;
    (attacker.handedNess != null)
        ? handed = describeEnum(attacker.handedNess!)
        : handed =
              'right'; // get value from enum if no value handedness is right

    int handArmMod = 0;
    int rightHandMod = attacker.condition.rightHandModifier;
    int rightArmMod = attacker.condition.rightArmModifier;
    int leftHandMod = attacker.condition.leftHandModifier;
    int leftArmMod = attacker.condition.leftArmModifier;

    if (handed == 'left') {
      (offhand)
          ? handArmMod = (rightArmMod + rightHandMod + 1) * -1
          : {handArmMod = (leftArmMod + leftHandMod) * -1};
    }
    if (handed == 'right') {
      (!offhand)
          ? {handArmMod = (rightArmMod + rightHandMod) * -1}
          : {handArmMod = (leftArmMod + leftHandMod + 1) * -1};
    }
    if (handed == 'ambidextrous') {
      int ambiMod = min(rightArmMod + rightHandMod, leftArmMod + leftHandMod);
      handArmMod = ambiMod * -1;
    }
    return handArmMod;
  }
}

// special equipment modifiers

// Misc condition modifiers

// Enivronmental condition - p230-238
