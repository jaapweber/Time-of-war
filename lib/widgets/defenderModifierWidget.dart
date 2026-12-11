// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/persons_provider.dart';

class DefenderModifierWidget extends ConsumerStatefulWidget {
  final int defenderIndex;
  //final Function(String) distanceFunction;

  const DefenderModifierWidget({
    required this.defenderIndex,
    //required this.distanceFunction,
    super.key,
  });

  static const routeName = '/CombatDataWidget';
  @override
  ConsumerState<DefenderModifierWidget> createState() =>
      DefenderModifierWidgetState();
}

class DefenderModifierWidgetState
    extends ConsumerState<DefenderModifierWidget> {
  int? movement = 0;

  @override
  Widget build(BuildContext context) {
    var personIndex = widget.defenderIndex;

    // = ModalRoute.of(context)?.settings.arguments as int;
    // Person person = ref.watch(personsNotifierProvider)[personIndex];
    bool? prone;
    (ref.watch(personsNotifierProvider)[personIndex].condition.prone != null)
        ? prone = ref.read(personsNotifierProvider)[personIndex].condition.prone
        : prone = false;
    bool? stunned;
    (ref.read(personsNotifierProvider)[personIndex].condition.stunned != null)
        ? stunned = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .stunned
        : stunned = false;
    bool? unconscious;
    (ref.read(personsNotifierProvider)[personIndex].condition.unconscious !=
            null)
        ? unconscious = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .unconscious
        : unconscious = false;
    bool? bleeding;
    (ref.read(personsNotifierProvider)[personIndex].condition.bleeding != null)
        ? bleeding = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .bleeding
        : bleeding = false;

    bool checkbleeding = false;
    (ref.read(personsNotifierProvider)[personIndex].condition.bleedingCheck !=
            null)
        ? checkbleeding = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .bleedingCheck
        : checkbleeding = false;

    bool checkunconscious = false;
    (ref
                .read(personsNotifierProvider)[personIndex]
                .condition
                .unconsciousCheck !=
            null)
        ? checkunconscious = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .unconsciousCheck
        : checkunconscious = false;

    bool checkknockdown = false;
    (ref.read(personsNotifierProvider)[personIndex].condition.knockDownCheck !=
            null)
        ? checkknockdown = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .knockDownCheck
        : checkknockdown = false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Status: '),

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
                      .toggleStun(personIndex);
                });
              },
            ),
            const Text('Bleeding:'),
            Switch(
              // This bool value toggles the switch.
              value: bleeding,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .toggleBleeding(personIndex);

                  // ref
                  //     .read(personsNotifierProvider.notifier)
                  //     .toggleBleeding(personIndex);
                });
              },
            ),
            const Text('Unconscious'),
            Switch(
              // This bool value toggles the switch.
              value: unconscious,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .toggleConsious(personIndex);
                });
              },
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Checks: '),

            const Text('Knockdown:'),
            Switch(
              // This bool value toggles the switch.
              value: checkknockdown,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .checkKnockdown(personIndex, context);
                });
              },
            ),
            const Text('Bleeding:'),
            Switch(
              // This bool value toggles the switch.
              value: checkbleeding,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .checkBleeding(personIndex, context);
                });
              },
            ),

            const Text('Unconscious'),
            Switch(
              // This bool value toggles the switch.
              value: checkunconscious,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .checkContiousness(personIndex, context);
                });
              },
            ),
          ],
        ),
      ],
    );
  }
}

class SmallDefenderModifierWidget extends ConsumerStatefulWidget {
  final int defenderIndex;
  //final Function(String) distanceFunction;

  const SmallDefenderModifierWidget({
    required this.defenderIndex,
    //required this.distanceFunction,
    super.key,
  });

  static const routeName = '/CombatDataWidget';
  @override
  ConsumerState<SmallDefenderModifierWidget> createState() =>
      SmallDefenderModifierWidgetState();
}

class SmallDefenderModifierWidgetState
    extends ConsumerState<SmallDefenderModifierWidget> {
  int? movement = 0;

  @override
  Widget build(BuildContext context) {
    var personIndex = widget.defenderIndex;

    // = ModalRoute.of(context)?.settings.arguments as int;
    // Person person = ref.watch(personsNotifierProvider)[personIndex];
    bool? prone;
    (ref.watch(personsNotifierProvider)[personIndex].condition.prone != null)
        ? prone = ref.read(personsNotifierProvider)[personIndex].condition.prone
        : prone = false;
    bool? stunned;
    (ref.read(personsNotifierProvider)[personIndex].condition.stunned != null)
        ? stunned = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .stunned
        : stunned = false;
    bool? unconscious;
    (ref.read(personsNotifierProvider)[personIndex].condition.unconscious !=
            null)
        ? unconscious = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .unconscious
        : unconscious = false;
    bool? bleeding;
    (ref.read(personsNotifierProvider)[personIndex].condition.bleeding != null)
        ? bleeding = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .bleeding
        : bleeding = false;

    bool checkbleeding = false;
    (ref.read(personsNotifierProvider)[personIndex].condition.bleedingCheck !=
            null)
        ? checkbleeding = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .bleedingCheck
        : checkbleeding = false;

    bool checkunconscious = false;
    (ref
                .read(personsNotifierProvider)[personIndex]
                .condition
                .unconsciousCheck !=
            null)
        ? checkunconscious = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .unconsciousCheck
        : checkunconscious = false;

    bool checkknockdown = false;
    (ref.read(personsNotifierProvider)[personIndex].condition.knockDownCheck !=
            null)
        ? checkknockdown = ref
              .read(personsNotifierProvider)[personIndex]
              .condition
              .knockDownCheck
        : checkknockdown = false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            //const Text('Status: '),

            const Text('Stun:'),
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
                      .toggleStun(personIndex);
                });
              },
            ),
            const Text('Bleed:'),
            Switch(
              // This bool value toggles the switch.
              value: bleeding,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .toggleBleeding(personIndex);

                  // ref
                  //     .read(personsNotifierProvider.notifier)
                  //     .toggleBleeding(personIndex);
                });
              },
            ),
            const Text('Out'),
            Switch(
              // This bool value toggles the switch.
              value: unconscious,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .toggleConsious(personIndex);
                });
              },
            ),
          ],
        ),
        const Text('\nChecks: '),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            //              const Text('Checks: '),

            const Text('Down:'),
            Switch(
              // This bool value toggles the switch.
              value: checkknockdown,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .checkKnockdown(personIndex, context);
                });
              },
            ),
            const Text('Bleed:'),
            Switch(
              // This bool value toggles the switch.
              value: checkbleeding,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .checkBleeding(personIndex, context);
                });
              },
            ),

            const Text('Out'),
            Switch(
              // This bool value toggles the switch.
              value: checkunconscious,
              activeThumbColor: Colors.red,
              inactiveThumbColor: Colors.green,
              onChanged: (bool value) {
                // This is called when the user toggles the switch.
                setState(() {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .checkContiousness(personIndex, context);
                });
              },
            ),
          ],
        ),
      ],
    );
  }
}
