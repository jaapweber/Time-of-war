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
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Roll'),
      content: const Text('1D6 Fatigue damage'),
      actions: [
        for (int roll = 1; roll <= 6; roll++)
          TextButton(
            onPressed: () {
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
}

Future<void> showRoll1D6DamageDialog(
  BuildContext context,
  WidgetRef ref,
  int personIndex,
) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Damage'),
      content: const Text('1D6 damage'),
      actions: [
        for (int roll = 1; roll <= 6; roll++)
          TextButton(
            onPressed: () {
              ref
                  .read(personsNotifierProvider.notifier)
                  .damagePerson(roll, personIndex, true);
              ref
                  .read(personsNotifierProvider.notifier)
                  .toggleBleedingCheck(personIndex);
              Navigator.of(dialogContext).pop();
            },
            child: Text('$roll'),
          ),
      ],
    ),
  );
}

Future<void> showHeadHitDialog(
  BuildContext context,
  WidgetRef ref,
  int personIndex,
) async {
  final shouldRollFatigue = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Head hit'),
      content: const Text(
        'Roll 1D6\n1-4: 1D6 Fatigue damage\n5: Level 3 Poor hearing\n6: Level 3 Poor Vision',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('roll 1-4'),
        ),
        TextButton(
          onPressed: () {
            ref
                .read(personsNotifierProvider.notifier)
                .setPoorHearing(personIndex);
            Navigator.of(dialogContext).pop(false);
          },
          child: const Text('Poor Hearing'),
        ),
        TextButton(
          onPressed: () {
            ref
                .read(personsNotifierProvider.notifier)
                .setPoorVision(personIndex);
            Navigator.of(dialogContext).pop(false);
          },
          child: const Text('Poor Vision'),
        ),
      ],
    ),
  );

  if (shouldRollFatigue == true && context.mounted) {
    await showRoll1D6FatigueDialog(context, ref, personIndex);
  }
}

Future<void> showTorsoHitDialog(
  BuildContext context,
  WidgetRef ref,
  int personIndex,
) async {
  String result = '';
  final shouldFollowUp = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Roll 1D6'),
      content: const Text(
        '1-3:No effect\n4: 1D6 Fatigue damage\n5: Knockdown check\n6: 1D6 standard damage & check for Internal beelding',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('No effect'),
        ),
        TextButton(
          onPressed: () {
            result = 'fatigue';
            Navigator.of(dialogContext).pop(true);
          },
          child: const Text('Fatigue'),
        ),
        TextButton(
          onPressed: () {
            ref
                .read(personsNotifierProvider.notifier)
                .toggleKnockdownCheck(personIndex);
            Navigator.of(dialogContext).pop(false);
          },
          child: const Text('Knockdown'),
        ),
        TextButton(
          onPressed: () {
            result = 'damage';
            Navigator.of(dialogContext).pop(true);
          },
          child: const Text('Damage'),
        ),
      ],
    ),
  );

  if (shouldFollowUp == true && context.mounted) {
    if (result == 'damage') {
      await showRoll1D6DamageDialog(context, ref, personIndex);
    } else if (result == 'fatigue') {
      await showRoll1D6FatigueDialog(context, ref, personIndex);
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
