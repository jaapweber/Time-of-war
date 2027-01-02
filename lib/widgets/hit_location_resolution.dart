import 'package:material_ui/material_ui.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../services/condition_rules.dart';
import 'attribute_check_dialog.dart';
import 'condition_checks.dart';

const _headEffects =
    'Roll 1D6:\n1-4: Dazed (1D6 Fatigue)\n5: Deafened\n6: Blinded';
const _chestEffects =
    'Roll 1D6:\n1-3: No extra effect\n4: Dazed (1D6 Fatigue)\n'
    '5: Knockdown Check\n6: Internal Damage (1D6 and a Bleeding Check)';
const _abdomenEffects =
    'Roll 1D6:\n1-2: No extra effect\n3-4: Dazed (1D6 Fatigue)\n'
    '5: Knockdown Check\n6: Internal Damage (1D6 and a Bleeding Check)';

/// Applies what got through the armor to [location]: damage or Fatigue, the
/// wound effect, and then the checks it calls for (pp. 184, 190-192). When one
/// event strikes several locations, only the first costs Fatigue and only the
/// last runs the checks.
Future<void> applyLocationDamageAndEffects({
  required BuildContext context,
  required int personIndex,
  required Damage totalDamage,
  required String location,
  bool knockdown = false,
  bool firstOfSeries = true,
  bool lastOfSeries = true,
}) async {
  final checks = ConditionChecks.of(context, personIndex);
  final notifier = checks.notifier;
  if (knockdown) notifier.setKnockdownCheck(personIndex, true);
  if (totalDamage.damage <= 0) {
    if (lastOfSeries) await checks.runPending();
    return;
  }

  if (totalDamage.isSubduing) {
    final fatigue = CombatCalculator.computeLocationFatigue(
      damageOnLocation: totalDamage.damage,
      location: location,
      person: checks.person,
    );
    notifier.fatiguePerson(fatigue, personIndex, applyTraits: false);
    notifier.stunPerson(personIndex);
    notifier.toggleUnconsciousCheck(personIndex: personIndex, value: true);
    return checks.runPending();
  }

  final damage = CombatCalculator.computeLocationDamage(
    damageOnLocation: totalDamage.damage,
    location: location,
    person: checks.person,
  );
  notifier.damagePerson(damage, personIndex, !firstOfSeries);
  if (ConditionRules.causesBleedingCheck(checks.person, damage)) {
    notifier.setBleedingCheck(personIndex, true);
  }

  switch (location) {
    case 'Head' || 'Chest' || 'Abdomen':
      notifier.addWound(personIndex, location);
      await _rollLocationEffect(checks, location);
    case 'Left arm':
      if (notifier.addLeftArmModifier(personIndex)) {
        notifier.setBleedingCheck(personIndex, true);
      }
    case 'Right arm':
      if (notifier.addRightArmModifier(personIndex)) {
        notifier.setBleedingCheck(personIndex, true);
      }
    case 'Left hand' || 'Right hand':
      final left = location == 'Left hand';
      final shattered = left
          ? notifier.addLeftHandModifier(personIndex)
          : notifier.addRightHandModifier(personIndex);
      if (shattered) notifier.setBleedingCheck(personIndex, true);
      await checks.grip(left: left);
    case 'Left leg' || 'Right leg' || 'Left foot' || 'Right foot':
      notifier.addWound(personIndex, location);
      final shattered = notifier.applyMovementPenalty(
        personIndex: personIndex,
        penalty: location.endsWith('leg') ? 2 : 1,
      );
      notifier.setKnockdownCheck(personIndex, true);
      if (shattered) notifier.setBleedingCheck(personIndex, true);
  }

  if (lastOfSeries) await checks.runPending();
}

Future<void> _rollLocationEffect(
  ConditionChecks checks,
  String location,
) async {
  if (!checks.context.mounted || ConditionRules.isDead(checks.person)) return;
  final roll = await showD6Dialog(
    checks.context,
    title: '$location Hit Effect',
    explanation: switch (location) {
      'Head' => _headEffects,
      'Chest' => _chestEffects,
      _ => _abdomenEffects,
    },
  );
  if (roll == null || !checks.context.mounted) return;

  final notifier = checks.notifier;
  final index = checks.personIndex;
  switch (locationEffectFor(location, roll)) {
    case LocationEffect.none:
      break;
    case LocationEffect.deafened:
      notifier.setTemporaryPoorHearing(index, true);
    case LocationEffect.blinded:
      notifier.setTemporaryPoorVision(index, true);
    case LocationEffect.knockdown:
      notifier.setKnockdownCheck(index, true);
    case LocationEffect.dazed:
      final points = await showD6Dialog(
        checks.context,
        title: 'Dazed',
        explanation: 'Roll 1D6 extra Fatigue:',
      );
      if (points != null) notifier.fatiguePerson(points, index);
    case LocationEffect.internal:
      final points = await showD6Dialog(
        checks.context,
        title: 'Internal Damage',
        explanation: 'Roll 1D6 extra Standard damage:',
      );
      if (points != null) {
        notifier.damagePerson(points, index, true);
        notifier.setBleedingCheck(index, true);
      }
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
