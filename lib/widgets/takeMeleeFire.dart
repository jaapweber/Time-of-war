// ignore_for_file: file_names, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import 'armorsList.dart';
import 'hit_location_resolution.dart';

class TakeMeleeFire extends ConsumerStatefulWidget {
  final int personIndex;
  final Damage totalDamage;
  final Function(List<Armor>) function;
  final String dropDownValue;
  final String? fireMode;
  final int? shotsFired;
  final List<Armor> protection;

  const TakeMeleeFire({
    required this.personIndex,
    required this.totalDamage,
    required this.function,
    required this.dropDownValue,
    required this.protection,
    this.fireMode,
    this.shotsFired,
    super.key,
  });

  @override
  ConsumerState<TakeMeleeFire> createState() => _TakeMeleeFireState();
}

class _TakeMeleeFireState extends ConsumerState<TakeMeleeFire> {
  int tacDamage = 0;
  late List<Armor> protection;

  @override
  void initState() {
    super.initState();
    protection = widget.protection;
  }

  @override
  void didUpdateWidget(covariant TakeMeleeFire oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.protection != widget.protection) {
      protection = widget.protection;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String dropDownValue = widget.dropDownValue;
    final activeProtection =
        CombatCalculator.isSplashDamage(widget.totalDamage)
        ? CombatCalculator.splashProtectionForLocation(
            ref.watch(personsNotifierProvider)[widget.personIndex],
            dropDownValue,
            widget.totalDamage.damageType,
            battleArmor: protection.any((a) => a.type == 'Battle Armor'),
            currentProtection: protection,
          )
        : protection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            armorsList(
              armor: activeProtection,
              title: 'Armor on Hitlocation',
              onArmorChanged: (armor) {
                setState(() {
                  protection = armor;
                });
              },
            ),
          ],
        ),
        Row(
          children: [
            Text(
              'Incoming damage: Type: ${widget.totalDamage.damageType}, AP: ${widget.totalDamage.armorPiercing}, Damage: ${widget.totalDamage.damage}, Effect: ${widget.totalDamage.damageEffect} on $dropDownValue',
            ),
            const SizedBox(width: 40),
            ElevatedButton(
              onPressed: () {
                if (activeProtection.isNotEmpty) {
                  final workingProtection = List<Armor>.from(activeProtection);
                  final result = absorbTopArmorLayer(
                    ref: ref,
                    personIndex: widget.personIndex,
                    totalDamage: widget.totalDamage,
                    protection: workingProtection,
                    location: widget.dropDownValue,
                    fireMode: widget.fireMode,
                    shotsFired: widget.shotsFired,
                    removeZeroIntegrityBarrierImmediately: true,
                    onBattleArmorNoArmorOrDone: () {
                      if (widget.totalDamage.damage > 0) {
                        applyLocationDamageAndEffects(
                          context: context,
                          ref: ref,
                          personIndex: widget.personIndex,
                          totalDamage: widget.totalDamage,
                          location: widget.dropDownValue,
                        );
                      }
                    },
                  );
                  workingProtection.removeAt(0);
                  setState(() {
                    tacDamage = result.tacDamage;
                    protection = workingProtection;
                    widget.function(protection);
                  });
                } else {
                  applyLocationDamageAndEffects(
                    context: context,
                    ref: ref,
                    personIndex: widget.personIndex,
                    totalDamage: widget.totalDamage,
                    location: widget.dropDownValue,
                  );
                  widget.function(protection);
                }
              },
              child: const Text('Apply hit'),
            ),
          ],
        ),
      ],
    );
  }
}
