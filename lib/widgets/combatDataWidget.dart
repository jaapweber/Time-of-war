// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:standard_dialogs/standard_dialogs.dart';
import 'package:time_of_war/models/person.dart';
import 'package:time_of_war/utils/printWounds.dart';

import '../provider/persons_provider.dart';
import '../utils/createChoices.dart';
import 'condition.dart';
import './myCard.dart';

Widget CombatDataBig(
    BuildContext context, Person person, int personIndex, WidgetRef ref) {
  return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 0.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Health:"),
                    Text("Fatigue:"),
                  ],
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                child: SizedBox(
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      //   Text(""),
                      HealthGesture(
                        person: person,
                        personIndex: personIndex,
                        ref: ref,
                      ),
                      FatigueGensture(
                        person: person,
                        personIndex: personIndex,
                        ref: ref,
                      ),
                      Text(() {
                        switch (person.handedNess) {
                          case HandedNess.left:
                            return 'Left handed';
                          case HandedNess.right:
                            return 'Right handed';
                          case HandedNess.ambidextrous:
                            return 'Ambidextrous';
                          default:
                            return 'No hands!';
                        }
                      }()),
                    ],
                  ),
                ),
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Walk:'),
                  Text('Run:'),
                  Text('Sprint:'),
                ],
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 0.0, horizontal: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.movement.walk.toString()),
                    Text(person.movement.run.toString()),
                    Text(person.movement.sprint.toString()),
                  ],
                ),
              ),
            ],
          ),
          printWounds(person.condition.wounds),
        ],
      ),
      'Combat Data');
}

Widget CombatDataSmall(
    BuildContext context, Person person, int personIndex, WidgetRef ref) {
  return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 0.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Health:"),
                    Text("Fatigue:"),
                    Text(() {
                      switch (person.handedNess) {
                        case HandedNess.left:
                          return 'Left';
                        case HandedNess.right:
                          return 'Right';
                        case HandedNess.ambidextrous:
                          return 'Ambi';
                        default:
                          return 'No hands!';
                      }
                    }()),
                  ],
                ),
              ),
              Padding(
                  padding: const EdgeInsets.only(
                      left: 4.0, right: 10.0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(person.condition.hitPoints.toString()),
                        Text((person.attributes[5].statValue * 2).toString()),
                      ])),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Walk:'),
                  Text('Run:'),
                  Text('Sprint:'),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.movement.walk.toString()),
                    Text(person.movement.run.toString()),
                    Text(person.movement.sprint.toString()),
                  ],
                ),
              ),
            ],
          ),
          printWounds(person.condition.wounds),
        ],
      ),
      'Combat Data');
}

class FatigueGensture extends StatelessWidget {
  Person person;
  int personIndex;
  var ref;

  FatigueGensture({
    Key? key,
    required this.person,
    required this.personIndex,
    required this.ref,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () async {
        int fatigue;
        (person.condition.fatigue == null)
            ? fatigue = 0
            : fatigue = person.condition.fatigue;
        List<DialogChoice<String>> x =
            createChoices(person.attributes[5].statValue * 2, fatigue);
        var result = await showChoicesButtonDialog<String>(context,
            title: const Text('Fatigue'),
            barrierColor: Colors.black54,
            barrierDismissible: true,
            choices: x);
        int value = 0;
        (result != null) ? value = int.parse(result) : {}; // * -1;
        ref
            .read(personsNotifierProvider.notifier)
            .fatiguePerson(value, personIndex);
      },
      child: Fatigue(
        personIndex: personIndex,
      ),
    );
  }
}

class HealthGesture extends StatelessWidget {
  Person person;
  int personIndex;
  var ref;

  HealthGesture(
      {Key? key,
      required this.person,
      required this.personIndex,
      required this.ref})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () async {
        int damageRec;
        (person.condition.damageReceived == null)
            ? damageRec = 0
            : damageRec = person.condition.damageReceived;
        List<DialogChoice<String>> x =
            createChoices(person.condition.hitPoints, damageRec);
        var result = await showChoicesButtonDialog<String>(context,
            title: const Text('Damage'),
            barrierColor: Colors.black54,
            barrierDismissible: true,
            choices: x);
        int value = 0;
        (result != null) ? value = int.parse(result) : {}; // * -1;
        ref
            .read(personsNotifierProvider.notifier)
            .damagePerson(value, personIndex, true);
      },
      child: Health(
        personIndex: personIndex,
      ),
    );
  }
}

class CombatDataWidget extends ConsumerStatefulWidget {
  final int personIndex;
  const CombatDataWidget({
    required this.personIndex,
    Key? key,
  }) : super(key: key);
  static const routeName = '/CombatDataWidget';

  @override
  ConsumerState<CombatDataWidget> createState() => CombatDataWidgetState();
}

class CombatDataWidgetState extends ConsumerState<CombatDataWidget> {
  @override
  Widget build(BuildContext context) {
    var personIndex = widget.personIndex;

    Person person = ref.watch(personsNotifierProvider)[personIndex];
    bool? stunned;
    (ref.read(personsNotifierProvider)[personIndex].condition.stunned != null)
        ? stunned =
            ref.read(personsNotifierProvider)[personIndex].condition.stunned
        : stunned = false;
    bool? unconscious;
    (ref.read(personsNotifierProvider)[personIndex].condition.unconscious !=
            null)
        ? unconscious =
            ref.read(personsNotifierProvider)[personIndex].condition.unconscious
        : unconscious = false;

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Health:"),
                    Text("Fatigue:"),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4.0, left: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HealthGesture(
                        person: person,
                        personIndex: personIndex,
                        ref: ref,
                      ),
                      FatigueGensture(
                        person: person,
                        personIndex: personIndex,
                        ref: ref,
                      ),
                      Text(() {
                        switch (person.handedNess) {
                          case HandedNess.left:
                            return 'Left handed';
                          case HandedNess.right:
                            return 'Right handed';
                          case HandedNess.ambidextrous:
                            return 'Ambidextrous';
                          default:
                            return 'No hands!';
                        }
                      }()),
                    ],
                  ),
                ),
              ]),
          Row(mainAxisSize: MainAxisSize.min, children: [
            const Text('Stun:'),
            Switch(
                // This bool value toggles the switch.
                value: stunned,
                activeColor: Colors.red,
                inactiveThumbColor: Colors.green,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .toggleStun(personIndex);
                  });
                }),
            const Text('Unconscious'),
            Switch(
                // This bool value toggles the switch.
                value: unconscious,
                activeColor: Colors.red,
                inactiveThumbColor: Colors.green,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .toggleConsious(personIndex);
                  });
                }),
          ]),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Walk:'),
                    Text('Run/Evade:'),
                    Text('Sprint:'),
                  ]),
              const SizedBox(
                width: 10,
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(person.movement.walk.toString()),
                Text(person.movement.run.toString()),
                Text(person.movement.sprint.toString()),
              ]),
              const SizedBox(
                width: 30,
              ),
              const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Climb:'),
                    Text('Crawl:'),
                    Text('Swim:'),
                  ]),
              const SizedBox(
                width: 10,
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(person.movement.climb.toString()),
                Text(person.movement.crawl.toString()),
                Text(person.movement.swim.toString()),
              ]),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                printWounds(person.condition.wounds),
              ],
            ),
          ),
        ],
      ),
      'Combat Data',
    );
  }
}
/*
class CombatDataWidgetSmall extends ConsumerStatefulWidget {
  final int personIndex;
  const CombatDataWidgetSmall({
    required this.personIndex,
    Key? key,
  }) : super(key: key);
  @override
  ConsumerState<CombatDataWidgetSmall> createState() =>
      CombatDataWidgetSmallState();
}

class CombatDataWidgetSmallState extends ConsumerState<CombatDataWidgetSmall> {
  @override
  Widget build(BuildContext context) {
    var personIndex = widget.personIndex;

    // = ModalRoute.of(context)?.settings.arguments as int;
    //Person person = ref.watch(personsNotifierProvider)[personIndex];
    bool? stunned;
    (ref.read(personsNotifierProvider)[personIndex].condition.stunned != null)
        ? stunned =
            ref.read(personsNotifierProvider)[personIndex].condition.stunned
        : stunned = false;
    bool? unconscious;
    (ref.read(personsNotifierProvider)[personIndex].condition.unconscious !=
            null)
        ? unconscious =
            ref.read(personsNotifierProvider)[personIndex].condition.unconscious
        : unconscious = false;

    return Column(
      children: [
        Row(
          children: [
            const Text('Stun:'),
            Switch(
                // This bool value toggles the switch.
                value: stunned,
                activeColor: Colors.red,
                inactiveThumbColor: Colors.green,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .toggleStun(personIndex);
                  });
                }),
            const Text('Unconscious'),
            Switch(
                // This bool value toggles the switch.
                value: unconscious,
                activeColor: Colors.red,
                inactiveThumbColor: Colors.green,
                onChanged: (bool value) {
                  // This is called when the user toggles the switch.
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .toggleConsious(personIndex);
                  });
                }),
          ],
        ),
      ],
    );
  }
}*/
