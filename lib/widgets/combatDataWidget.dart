// ignore_for_file: file_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/person.dart';
import '../provider/persons_provider.dart';
import '../utils/createChoices.dart';
import '../utils/printWounds.dart';
import '../services/condition_rules.dart';
import 'condition.dart';
import 'condition_checks.dart';
import 'end_phase_dialog.dart';
import 'falling_dialog.dart';
import 'medical_treatment_dialog.dart';
import 'myCard.dart';

Widget _buildSensoryAndWoundsDisplay(Person person) {
  final hasPoorHearing = person.condition.poorHearing;
  final hasPoorVision = person.condition.poorVision;

  return Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      printWounds(person.condition.wounds),
      if (hasPoorHearing)
        Chip(
          avatar: const Icon(
            Icons.hearing_disabled,
            size: 16,
            color: Colors.red,
          ),
          label: const Text('Poor Hearing (Temp)'),
          backgroundColor: Colors.red.shade50,
          visualDensity: VisualDensity.compact,
        ),
      if (hasPoorVision)
        Chip(
          avatar: const Icon(Icons.visibility_off, size: 16, color: Colors.red),
          label: const Text('Poor Vision (Temp)'),
          backgroundColor: Colors.red.shade50,
          visualDensity: VisualDensity.compact,
        ),
    ],
  );
}

Widget combatDataBig(
  BuildContext context,
  Person person,
  int personIndex,
  WidgetRef ref,
) {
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
                children: [Text("Health:"), Text("Fatigue:")],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 4.0,
                horizontal: 8.0,
              ),
              child: SizedBox(
                width: 190,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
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
            ),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text('Walk:'), Text('Run:'), Text('Sprint:')],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 0.0,
                horizontal: 8.0,
              ),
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
        _buildSensoryAndWoundsDisplay(person),
      ],
    ),
    'Combat Data',
  );
}

Widget combatDataSmall(
  BuildContext context,
  Person person,
  int personIndex,
  WidgetRef ref,
) {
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
              padding: const EdgeInsets.only(left: 0.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Health:"),
                  const Text("Fatigue:"),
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
              padding: const EdgeInsets.only(left: 4.0, right: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(person.condition.hitPoints.toString()),
                  Text((person.attributes[5].statValue * 2).toString()),
                ],
              ),
            ),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text('Walk:'), Text('Run:'), Text('Sprint:')],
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
        _buildSensoryAndWoundsDisplay(person),
      ],
    ),
    'Combat Data',
  );
}

class FatigueGensture extends StatelessWidget {
  final Person person;
  final int personIndex;
  final WidgetRef ref;

  const FatigueGensture({
    super.key,
    required this.person,
    required this.personIndex,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () async {
        final int fatigue = person.condition.fatigue;
        final value = await showChoicesDialog(
          context,
          title: 'Fatigue',
          hp: person.attributes[5].statValue * 2,
          damage: fatigue,
        );
        ref
            .read(personsNotifierProvider.notifier)
            .fatiguePerson(value ?? 0, personIndex, applyTraits: false);
      },
      child: Fatigue(personIndex: personIndex),
    );
  }
}

class HealthGesture extends StatelessWidget {
  final Person person;
  final int personIndex;
  final WidgetRef ref;

  const HealthGesture({
    super.key,
    required this.person,
    required this.personIndex,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () async {
        final int damageRec = person.condition.damageReceived;
        final value = await showChoicesDialog(
          context,
          title: 'Damage',
          hp: person.condition.hitPoints,
          damage: damageRec,
        );
        ref
            .read(personsNotifierProvider.notifier)
            .damagePerson(value ?? 0, personIndex, true);
      },
      child: Health(personIndex: personIndex),
    );
  }
}

class CombatDataWidget extends ConsumerStatefulWidget {
  final int personIndex;
  const CombatDataWidget({required this.personIndex, super.key});
  static const routeName = '/CombatDataWidget';

  @override
  ConsumerState<CombatDataWidget> createState() => CombatDataWidgetState();
}

class CombatDataWidgetState extends ConsumerState<CombatDataWidget> {
  @override
  Widget build(BuildContext context) {
    final int personIndex = widget.personIndex;
    final Person person = ref.watch(personsNotifierProvider)[personIndex];
    final bool stunned = person.condition.stunned;
    final bool unconscious = person.condition.unconscious;
    final bool bleeding = person.condition.bleeding;
    final bool poorHearing = person.condition.poorHearing;
    final bool poorVision = person.condition.poorVision;
    final wounds = person.condition.wounds ?? const <String>[];

    final bool hasMedicalActions =
        person.condition.damageReceived > 0 ||
        person.condition.fatigue > 0 ||
        wounds.isNotEmpty ||
        bleeding ||
        stunned ||
        unconscious ||
        poorHearing ||
        poorVision;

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
                children: [Text("Health:"), Text("Fatigue:")],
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
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Stun:'),
                  Switch(
                    value: stunned,
                    activeThumbColor: Colors.red,
                    inactiveThumbColor: Colors.green,
                    onChanged: (bool value) {
                      setState(() {
                        ref
                            .read(personsNotifierProvider.notifier)
                            .toggleStun(personIndex);
                      });
                    },
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unconscious:'),
                  Switch(
                    value: unconscious,
                    activeThumbColor: Colors.red,
                    inactiveThumbColor: Colors.green,
                    onChanged: (bool value) {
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
                  const Text('Bleeding:'),
                  Switch(
                    value: bleeding,
                    activeThumbColor: Colors.red,
                    inactiveThumbColor: Colors.green,
                    onChanged: (bool value) {
                      if (value) {
                        ref
                            .read(personsNotifierProvider.notifier)
                            .failedBleedingCheck(personIndex);
                      } else {
                        ref
                            .read(personsNotifierProvider.notifier)
                            .passedBleedingCheck(personIndex);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          _StatusAndEndPhase(person: person, personIndex: personIndex),
          if (hasMedicalActions) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (bleeding) ...[
                  OutlinedButton.icon(
                    icon: const Icon(
                      Icons.healing,
                      size: 16,
                      color: Colors.red,
                    ),
                    label: const Text('Stop Bleeding'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => MedicalTreatmentDialog(
                        patientIndex: personIndex,
                        initialProcedure: MedicalProcedure.stopBleeding,
                      ),
                    ),
                  ),
                ],
                if (person.condition.damageReceived > 0 || bleeding)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.medical_services, size: 16),
                    label: const Text('Stabilize'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => MedicalTreatmentDialog(
                        patientIndex: personIndex,
                        initialProcedure: MedicalProcedure.stabilize,
                      ),
                    ),
                  ),
                if (wounds.isNotEmpty ||
                    person.condition.damageReceived > 0 ||
                    poorHearing ||
                    poorVision)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.local_hospital, size: 16),
                    label: const Text('Surgery'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => MedicalTreatmentDialog(
                        patientIndex: personIndex,
                        initialProcedure: MedicalProcedure.surgery,
                      ),
                    ),
                  ),
                OutlinedButton.icon(
                  icon: const Icon(
                    Icons.favorite,
                    size: 16,
                    color: Colors.green,
                  ),
                  label: const Text('Heal All'),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: Text('Full Recovery: ${person.name}'),
                        content: const Text(
                          'Clear all Standard damage, Fatigue, specific wounds, temporary sensory impairments, bleeding, and status conditions?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            child: const Text('Heal All'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      ref
                          .read(personsNotifierProvider.notifier)
                          .fullHealPerson(personIndex);
                    }
                  },
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 30,
            children: [
              _MovementRates({
                'Walk': person.movement.walk,
                'Run/Evade': person.movement.run,
                'Sprint': person.movement.sprint,
              }),
              _MovementRates({
                'Climb': person.movement.climb,
                'Crawl': person.movement.crawl,
                'Swim': person.movement.swim,
              }),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: _buildSensoryAndWoundsDisplay(person),
          ),
        ],
      ),
      'Combat Data',
    );
  }
}

/// Dead or lingering effects, checks that still wait for a roll, and the End
/// Phase.
class _StatusAndEndPhase extends StatelessWidget {
  final Person person;
  final int personIndex;

  const _StatusAndEndPhase({required this.person, required this.personIndex});

  @override
  Widget build(BuildContext context) {
    final condition = person.condition;
    final dead = ConditionRules.isDead(person);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (dead)
          Chip(
            label: const Text(
              'DEAD',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.red.shade900,
            visualDensity: VisualDensity.compact,
          ),
        if (condition.prone)
          const Chip(
            label: Text('Prone'),
            visualDensity: VisualDensity.compact,
          ),
        for (final effect in condition.continuousEffects)
          Chip(
            avatar: const Icon(
              Icons.local_fire_department,
              size: 16,
              color: Colors.deepOrange,
            ),
            label: Text('${effect.source} ${effect.summary}'),
            visualDensity: VisualDensity.compact,
          ),
        if (!dead) ...[
          for (final (pending, label) in [
            (condition.bleedingCheck, 'Bleeding Check'),
            (condition.knockDownCheck, 'Knockdown Check'),
            (condition.unconsciousCheck, 'Consciousness Check'),
          ])
            if (pending)
              FilledButton.icon(
                icon: const Icon(Icons.casino_outlined, size: 16),
                label: Text(label),
                onPressed: () =>
                    ConditionChecks.of(context, personIndex).runPending(),
              ),
          OutlinedButton.icon(
            icon: const Icon(Icons.hourglass_bottom, size: 16),
            label: const Text('End Phase'),
            onPressed: () => showEndPhaseDialog(context, personIndex),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.south, size: 16),
            label: const Text('Fall'),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => FallingDialog(personIndex: personIndex),
            ),
          ),
        ],
      ],
    );
  }
}

class _MovementRates extends StatelessWidget {
  final Map<String, int> rates;

  const _MovementRates(this.rates);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final name in rates.keys) Text('$name:')],
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final rate in rates.values) Text('$rate')],
        ),
      ],
    );
  }
}
