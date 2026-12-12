// ignore_for_file: file_names

import 'package:material_ui/material_ui.dart';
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
    final condition = ref.watch(personsNotifierProvider)[personIndex].condition;
    final bool stunned = condition.stunned;
    final bool unconscious = condition.unconscious;
    final bool bleeding = condition.bleeding;
    final bool checkbleeding = condition.bleedingCheck;
    final bool checkunconscious = condition.unconsciousCheck;
    final bool checkknockdown = condition.knockDownCheck;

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
    final condition = ref.watch(personsNotifierProvider)[personIndex].condition;
    final bool stunned = condition.stunned;
    final bool unconscious = condition.unconscious;
    final bool bleeding = condition.bleeding;
    final bool checkbleeding = condition.bleedingCheck;
    final bool checkunconscious = condition.unconsciousCheck;
    final bool checkknockdown = condition.knockDownCheck;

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
