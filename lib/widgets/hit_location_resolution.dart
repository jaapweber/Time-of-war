import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';

Future<void> showRoll1D6FatigueDialog(
  BuildContext context,
  WidgetRef ref,
  int personIndex,
) async {
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  int? rolledFatigue;

  await showDialog<void>(
    context: rootContext,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Roll 1D6 Fatigue'),
      content: const Text('Select 1D6 Fatigue damage:'),
      actions: [
        for (int roll = 1; roll <= 6; roll++)
          TextButton(
            onPressed: () {
              rolledFatigue = roll;
              ref
                  .read(personsNotifierProvider.notifier)
                  .fatiguePerson(roll, personIndex);
              Navigator.of(dialogContext).pop();
            },
            child: Text('$roll'),
          ),
      ],
    ),
  );

  if (rolledFatigue != null && rootContext.mounted) {
    final notifier = ref.read(personsNotifierProvider.notifier);
    notifier.toggleUnconsciousCheck(personIndex: personIndex, value: true);
    notifier.checkContiousness(personIndex, rootContext);
  }
}

Future<void> showRoll1D6DamageDialog(
  BuildContext context,
  WidgetRef ref,
  int personIndex, {
  bool forceInternalBleedingCheck = false,
}) async {
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  int? rolledDamage;

  await showDialog<void>(
    context: rootContext,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Torso Internal Damage (1D6)'),
      content: const Text('Select 1D6 additional standard damage:'),
      actions: [
        for (int roll = 1; roll <= 6; roll++)
          TextButton(
            onPressed: () {
              rolledDamage = roll;
              ref
                  .read(personsNotifierProvider.notifier)
                  .damagePerson(roll, personIndex, true);
              Navigator.of(dialogContext).pop();
            },
            child: Text('$roll'),
          ),
      ],
    ),
  );

  if (rolledDamage != null && rootContext.mounted) {
    final notifier = ref.read(personsNotifierProvider.notifier);
    if (forceInternalBleedingCheck) {
      final person = ref.read(personsNotifierProvider)[personIndex];
      final bodIdx = person.attributes.indexWhere((a) => a.statName == 'BOD');
      final int bod = bodIdx != -1 ? person.attributes[bodIdx].statValue : 0;
      final int threshold = (bod / 2).ceil();
      // Ensure the internal bleeding check opens even if 1D6 <= BOD/2
      notifier.checkBleeding(
        personIndex,
        rootContext,
        attackStandardDamage:
            rolledDamage! > threshold ? rolledDamage! : threshold + 1,
      );
    } else {
      notifier.checkBleeding(
        personIndex,
        rootContext,
        attackStandardDamage: rolledDamage!,
      );
    }
  }
}

Future<void> showHeadHitDialog(
  BuildContext context,
  WidgetRef ref,
  int personIndex,
) async {
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  final shouldRollFatigue = await showDialog<bool>(
    context: rootContext,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Head Hit Effect'),
      content: const Text(
        'Roll 1D6:\n1-4: 1D6 Fatigue damage\n5: Level 3 Poor Hearing\n6: Level 3 Poor Vision',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('1-4: Fatigue'),
        ),
        TextButton(
          onPressed: () {
            ref
                .read(personsNotifierProvider.notifier)
                .setTemporaryPoorHearing(personIndex, true);
            Navigator.of(dialogContext).pop(false);
          },
          child: const Text('5: Poor Hearing'),
        ),
        TextButton(
          onPressed: () {
            ref
                .read(personsNotifierProvider.notifier)
                .setTemporaryPoorVision(personIndex, true);
            Navigator.of(dialogContext).pop(false);
          },
          child: const Text('6: Poor Vision'),
        ),
      ],
    ),
  );

  if (shouldRollFatigue == true && rootContext.mounted) {
    await showRoll1D6FatigueDialog(rootContext, ref, personIndex);
  }
}

Future<void> showTorsoHitDialog(
  BuildContext context,
  WidgetRef ref,
  int personIndex,
) async {
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  String result = '';
  final shouldFollowUp = await showDialog<bool>(
    context: rootContext,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Torso Hit Effect (Roll 1D6)'),
      content: const Text(
        '1-3: No extra effect\n4: 1D6 Fatigue damage\n5: Knockdown check\n6: 1D6 standard damage & check for internal bleeding',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('1-3: No effect'),
        ),
        TextButton(
          onPressed: () {
            result = 'fatigue';
            Navigator.of(dialogContext).pop(true);
          },
          child: const Text('4: Fatigue'),
        ),
        TextButton(
          onPressed: () {
            ref
                .read(personsNotifierProvider.notifier)
                .toggleKnockdownCheck(personIndex);
            Navigator.of(dialogContext).pop(false);
          },
          child: const Text('5: Knockdown'),
        ),
        TextButton(
          onPressed: () {
            result = 'damage';
            Navigator.of(dialogContext).pop(true);
          },
          child: const Text('6: Damage & Bleed'),
        ),
      ],
    ),
  );

  if (shouldFollowUp == true && rootContext.mounted) {
    if (result == 'damage') {
      await showRoll1D6DamageDialog(
        rootContext,
        ref,
        personIndex,
        forceInternalBleedingCheck: true,
      );
    } else if (result == 'fatigue') {
      await showRoll1D6FatigueDialog(rootContext, ref, personIndex);
    }
  }
}

void applyLocationDamageAndEffects({
  required BuildContext context,
  required WidgetRef ref,
  required int personIndex,
  required Damage totalDamage,
  required String location,
}) {
  if (totalDamage.damage <= 0) {
    return;
  }

  final notifier = ref.read(personsNotifierProvider.notifier);

  if (CombatCalculator.isSubduingDamage(totalDamage)) {
    final fatigue = CombatCalculator.computeLocationFatigue(
      damageOnLocation: totalDamage.damage,
      location: location,
      person: ref.read(personsNotifierProvider)[personIndex],
    );
    notifier.fatiguePerson(fatigue, personIndex, applyTraits: false);
    notifier.stunPerson(personIndex);
    notifier.toggleUnconsciousCheck(personIndex: personIndex, value: true);
    if (context.mounted) {
      notifier.checkContiousness(personIndex, context);
    }
    return;
  }

  final person = ref.read(personsNotifierProvider)[personIndex];
  final int newDamage = CombatCalculator.computeLocationDamage(
    damageOnLocation: totalDamage.damage,
    location: location,
    person: person,
  );

  switch (location) {
    case 'Head':
      if (newDamage > 0) {
        notifier.addWound(personIndex, location);
      }
      showHeadHitDialog(context, ref, personIndex);
    case 'Chest':
    case 'Abdomen':
      if (newDamage > 0) {
        notifier.addWound(personIndex, location);
      }
      showTorsoHitDialog(context, ref, personIndex);
    case 'Left arm':
      final shattered = notifier.addLeftArmModifier(personIndex);
      if (shattered) {
        notifier.toggleBleedingCheck(personIndex);
      }
    case 'Right arm':
      final shattered = notifier.addRightArmModifier(personIndex);
      if (shattered) {
        notifier.toggleBleedingCheck(personIndex);
      }
    case 'Left leg':
    case 'Right leg':
      if (newDamage > 0) {
        notifier.addWound(personIndex, location);
      }
      notifier.applyMovementPenalty(personIndex: personIndex, penalty: 2);
      notifier.toggleKnockdownCheck(personIndex);
      if (ref.read(personsNotifierProvider)[personIndex].movement.walk == 0) {
        notifier.toggleBleedingCheck(personIndex);
      }
    case 'Left foot':
    case 'Right foot':
      if (newDamage > 0) {
        notifier.addWound(personIndex, location);
      }
      notifier.applyMovementPenalty(personIndex: personIndex, penalty: 1);
      notifier.toggleKnockdownCheck(personIndex);
      if (ref.read(personsNotifierProvider)[personIndex].movement.walk == 0) {
        notifier.checkBleeding(personIndex, context);
      }
    case 'Right hand':
      final shattered = notifier.addRightHandModifier(personIndex);
      if (shattered) {
        notifier.toggleBleedingCheck(personIndex);
      }
    case 'Left hand':
      final shattered = notifier.addLeftHandModifier(personIndex);
      if (shattered) {
        notifier.toggleBleedingCheck(personIndex);
      }
  }

  totalDamage.damage = newDamage;
  notifier.damagePerson(totalDamage.damage, personIndex, false);

  if (context.mounted) {
    notifier.checkBleeding(
      personIndex,
      context,
      attackStandardDamage: newDamage,
    );
  }
}

/// Resolves [damage] through [layers] and stores the resulting wear on the
/// character. The returned final damage is what reaches the body.
///
/// [damage] must already include the MoS bonus.
ArmorResolutionResult applyArmorLayers({
  required PersonsNotifier notifier,
  required int personIndex,
  required List<Armor> layers,
  required Damage damage,
}) {
  final result = CombatCalculator.resolveArmorLayers(layers, damage);
  final destroyedBarriers = <int>[];

  for (final step in result.steps) {
    final before = step.before;
    final after = step.after;
    switch (before.type) {
      case 'Personal':
        final degraded =
            after.melee < before.melee ||
            after.ballistic < before.ballistic ||
            after.energy < before.energy ||
            after.explosive < before.explosive;
        if (degraded) notifier.degradeArmor(personIndex, before.armorIndex!);
      case 'Barrier':
        final integrity = after.integrity ?? 0;
        notifier.updateBarrier(personIndex, before.armorIndex!, integrity);
        if (integrity == 0) destroyedBarriers.add(before.armorIndex!);
      case 'Battle Armor':
        // Splash can strike another location than the one that was rolled.
        notifier.damageArmor(personIndex, before.name!, step.tacticalDamage);
    }
  }

  // Highest index first, so the remaining indices stay valid.
  destroyedBarriers.sort((a, b) => b.compareTo(a));
  for (final index in destroyedBarriers) {
    notifier.removeBarrier(personIndex, index);
  }

  return result;
}
