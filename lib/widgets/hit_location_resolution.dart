import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../utils/TakePersonalDamage.dart';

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
    notifier.fatiguePerson(totalDamage.damage, personIndex);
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

int applyFireModeMosBonus({
  required Damage damage,
  required String? fireMode,
  required int? shotsFired,
}) {
  final int mos = damage.MoS ?? 0;
  final int shots = shotsFired ?? 0;
  int mosDamage = 0;

  if (fireMode == 'Select Mode' || fireMode == 'Single') {
    mosDamage = (mos / 4).floor();
  } else if (fireMode == 'Burst' || fireMode == 'Controlled') {
    mosDamage = (mos <= shots) ? mos : shots;
  }

  damage.damage += mosDamage;
  return mosDamage;
}

class ArmorLayerAbsorptionResult {
  final int tacDamage;
  final List<Armor> updatedProtection;
  final bool handledBattleArmorInternally;

  const ArmorLayerAbsorptionResult({
    required this.tacDamage,
    required this.updatedProtection,
    this.handledBattleArmorInternally = false,
  });
}

List<Armor> lowerArmorIndices(List<Armor> list) {
  for (final armor in list) {
    if (armor.armorIndex != null) {
      armor.armorIndex = armor.armorIndex! - 1;
    }
  }
  return list;
}

ArmorLayerAbsorptionResult absorbTopArmorLayer({
  required WidgetRef ref,
  required int personIndex,
  required Damage totalDamage,
  required List<Armor> protection,
  required String location,
  String? fireMode,
  int? shotsFired,
  bool removeZeroIntegrityBarrierImmediately = false,
  VoidCallback? onBattleArmorNoArmorOrDone,
}) {
  applyFireModeMosBonus(
    damage: totalDamage,
    fireMode: fireMode,
    shotsFired: shotsFired,
  );

  final Armor topArmor = protection[0];
  final int bar = CombatCalculator.armorBarForDamageType(
    topArmor,
    totalDamage.damageType,
  );
  final String type = topArmor.type;
  final notifier = ref.read(personsNotifierProvider.notifier);

  if (type == 'Personal') {
    final int index = topArmor.armorIndex!;
    if (totalDamage.armorPiercing < bar) {
      final int newDamage = max(
        (totalDamage.damage + totalDamage.armorPiercing) - bar,
        0,
      );
      final int newAP = max(
        totalDamage.armorPiercing + totalDamage.armorPiercing - bar,
        0,
      );
      if (newDamage >= 5) {
        notifier.degradeArmor(personIndex, index);
      }
      totalDamage.armorPiercing = newAP;
      totalDamage.damage = newDamage;
    } else {
      if (totalDamage.damage >= 5) {
        notifier.degradeArmor(personIndex, index);
      }
    }
    return ArmorLayerAbsorptionResult(
      tacDamage: 0,
      updatedProtection: protection,
    );
  }

  if (type == 'Barrier') {
    final int index = topArmor.armorIndex!;
    final int currentIntegrity =
        ref.read(personsNotifierProvider)[personIndex].armor[index].integrity ??
        0;

    if (currentIntegrity == 0) {
      if (removeZeroIntegrityBarrierImmediately) {
        notifier.removeBarrier(personIndex, index);
        return ArmorLayerAbsorptionResult(
          tacDamage: 0,
          updatedProtection: lowerArmorIndices(protection),
        );
      }
      return ArmorLayerAbsorptionResult(
        tacDamage: 0,
        updatedProtection: protection,
      );
    }

    if (totalDamage.armorPiercing < bar) {
      final int newDamage = max(
        (totalDamage.damage + totalDamage.armorPiercing) - bar,
        0,
      );
      final int newAP = max(
        totalDamage.armorPiercing + totalDamage.armorPiercing - bar,
        0,
      );
      final int newIntegrity = max(currentIntegrity - newDamage, 0);
      if (removeZeroIntegrityBarrierImmediately && newIntegrity == 0) {
        notifier.removeBarrier(personIndex, index);
        protection = lowerArmorIndices(protection);
      } else {
        notifier.updateBarrier(personIndex, index, newIntegrity);
      }
      totalDamage.armorPiercing = newAP;
      totalDamage.damage = newDamage;
    } else {
      final int newIntegrity = max(currentIntegrity - totalDamage.damage, 0);
      if (removeZeroIntegrityBarrierImmediately && newIntegrity == 0) {
        notifier.removeBarrier(personIndex, index);
        protection = lowerArmorIndices(protection);
      } else {
        notifier.updateBarrier(personIndex, index, newIntegrity);
      }
    }

    return ArmorLayerAbsorptionResult(
      tacDamage: 0,
      updatedProtection: protection,
    );
  }

  if (type == 'Battle Armor') {
    final int integrity = topArmor.integrity ?? 0;
    if (integrity == 0) {
      onBattleArmorNoArmorOrDone?.call();
      return ArmorLayerAbsorptionResult(
        tacDamage: 0,
        updatedProtection: protection,
      );
    }

    final result = damageBattleArmor(topArmor, totalDamage);
    final updatedBa = result[0] as Armor;
    final updatedDamage = result[1] as Damage;
    final int tacDamage = max(integrity - (updatedBa.integrity ?? 0), 0);

    if ((updatedBa.integrity ?? 0) > 0) {
      notifier.damageArmor(personIndex, location, tacDamage);
      totalDamage.damage = updatedDamage.damage;
    } else {
      totalDamage.damage = updatedDamage.damage;
      notifier.damageArmor(personIndex, location, integrity);
    }
    totalDamage.armorPiercing = updatedDamage.armorPiercing;
    onBattleArmorNoArmorOrDone?.call();

    return ArmorLayerAbsorptionResult(
      tacDamage: tacDamage,
      updatedProtection: protection,
      handledBattleArmorInternally: true,
    );
  }

  return ArmorLayerAbsorptionResult(
    tacDamage: 0,
    updatedProtection: protection,
  );
}
