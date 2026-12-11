// ignore_for_file: file_names, non_constant_identifier_names

import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';

import '../models/damage.dart';
import '../provider/persons_provider.dart';

import 'armorsList.dart';
import 'takeFire.dart';

class TakeMeleeFire extends ConsumerStatefulWidget {
  final int personIndex;
  Damage totalDamage;
  final Function(List<Armor>) function;
  final String dropDownValue;
  String? fireMode;
  int? shotsFired;

  List<Armor> protection;

  TakeMeleeFire({
    required this.personIndex,
    required this.totalDamage,
    required this.function,
    required this.dropDownValue,
    required this.protection,
    this.fireMode,
    this.shotsFired,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<TakeMeleeFire> createState() => _TakeMeleeFireState();
  int tacDamage = 0;
}

class _TakeMeleeFireState extends ConsumerState<TakeMeleeFire> {
  @override
  Widget build(BuildContext context) {
    String dropDownValue = widget.dropDownValue;
    //'Location';
    List<Armor> protection = widget.protection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          armorsList(
              armor: protection,
              //personIndex: widget.personIndex,
              title: 'Armor on Hitlocation',
              onArmorChanged: (armor) {
                setState(() {
                  protection = armor;
                });
              }),
        ]),
        Row(
          children: [
            Text(
                'Incoming damage: Type: ${widget.totalDamage.damageType}, AP: ${widget.totalDamage.armorPiercing}, Damage: ${widget.totalDamage.damage}, Effect: ${widget.totalDamage.damageEffect} on $dropDownValue'),
            const SizedBox(
              width: 40,
            ),
            ElevatedButton(
              onPressed: () {
                //modifyDamageForLocation(widget.personIndex, widget.totalDamage);
                (protection.isNotEmpty)
                    ? {
                        absorbDamagePersonal(
                            widget.personIndex, widget.totalDamage),
                        protection.removeAt(0),
                        setState(() {
                          protection;
                          widget.function(protection);
                        }),
                      }
                    : {
                        modifyDamageForLocation(
                            widget.personIndex, widget.totalDamage.damage),
                        ref.read(personsNotifierProvider.notifier).damagePerson(
                            widget.totalDamage.damage,
                            widget.personIndex,
                            false),
                        widget.function(protection),
                      };
              },
              child: const Text('Apply hit'),
            ),
          ],
        ),
      ],
    );
  }

  void modifyDamageForLocation(
    int personIndex,
    int damageOnLocation,
  ) {
    if (damageOnLocation == 0) {
      return;
    }
    int newDamage = 0;
    var v = widget.dropDownValue;

    int? newPenalty;
    String result = '';
    bool shatteredLA;
    bool shatteredRA;
    bool shatteredRH;
    bool shatteredLH;
    (v == 'Head')
        ? {
            newDamage = damageOnLocation * 2,
            (newDamage > 0)
                ? ref
                    .read(personsNotifierProvider.notifier)
                    .addWound(personIndex, v)
                : {},
            // Pop-up Roll: 1D6
            // 1-4 = 1D6 Fatigue damage,
            // 5 = Level 3 Poor hearing,
            // 6 = Level 3 Poor Vision

            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Head hit'),
                content: const Text(
                    'Roll 1D6\n1-4: 1D6 Fatigue damage\n5: Level 3 Poor hearing\n6: Level 3 Poor Vision'),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(true);
                      },
                      child: const Text('roll 1-4')),
                  TextButton(
                    onPressed: () {
                      ref
                          .read(personsNotifierProvider.notifier)
                          .setPoorHearing(personIndex);
                      Navigator.of(context).pop(false);
                    },
                    child: const Text('Poor Hearing'),
                  ),
                  TextButton(
                    onPressed: () {
                      ref
                          .read(personsNotifierProvider.notifier)
                          .setPoorVision(personIndex);
                      Navigator.of(context).pop(false);
                    },
                    child: const Text('Poor Vision'),
                  ),
                ],
              ),
            ).then((value) => {
                  if (value == true)
                    {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Roll'),
                          content: const Text('1D6 Fatigue damage'),
                          actions: [
                            TextButton(
                                onPressed: () {
                                  ref
                                      .read(personsNotifierProvider.notifier)
                                      .fatiguePerson(1, personIndex);
                                  Navigator.of(context).pop(false);
                                },
                                child: const Text('1')),
                            TextButton(
                                onPressed: () {
                                  ref
                                      .read(personsNotifierProvider.notifier)
                                      .fatiguePerson(2, personIndex);
                                  Navigator.of(context).pop(false);
                                },
                                child: const Text('2')),
                            TextButton(
                                onPressed: () {
                                  ref
                                      .read(personsNotifierProvider.notifier)
                                      .fatiguePerson(3, personIndex);
                                  Navigator.of(context).pop(false);
                                },
                                child: const Text('3')),
                            TextButton(
                                onPressed: () {
                                  ref
                                      .read(personsNotifierProvider.notifier)
                                      .fatiguePerson(4, personIndex);
                                  Navigator.pop(context);
                                },
                                child: const Text('4')),
                            TextButton(
                                onPressed: () {
                                  ref
                                      .read(personsNotifierProvider.notifier)
                                      .fatiguePerson(5, personIndex);
                                  Navigator.of(context).pop(false);
                                },
                                child: const Text('5')),
                            TextButton(
                                onPressed: () {
                                  ref
                                      .read(personsNotifierProvider.notifier)
                                      .fatiguePerson(6, personIndex);
                                  Navigator.of(context).pop(false);
                                },
                                child: const Text('6')),
                          ],
                        ),
                      )
                    },
                })
          }
        : (v == 'Chest' || v == 'Abdomen')
            ? {
                newDamage = damageOnLocation,
                (newDamage > 0)
                    ? ref
                        .read(personsNotifierProvider.notifier)
                        .addWound(personIndex, v)
                    : {},
                // Pop-up Roll: 1D6
                // 1-3 = No effect
                // 4 = 1D6 Fatigue damage,
                //ref.read(personsNotifierProvider.notifier).fatiguePerson(1d6, personIndex),
                // 5 = Knockdown, RFL attribute check (with injury modifiers)
                // ref.read(personsNotifierProvider.notifier).checkKnockdown(personIndex),
                // 6 = 1D6 standard damage check for Internal beelding
                // ref.read(personsNotifierProvider.notifier).damagePerson(1d6, personIndex),
                // ref.read(personsNotifierProvider.notifier).checkBleeding(personIndex, false),

                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Roll 1D6'),
                    content: const Text(
                        '1-3:No effect\n4: 1D6 Fatigue damage\n5: Knockdown check\n6: 1D6 standard damage & check for Internal beelding'),
                    actions: [
                      TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(false);
                          },
                          child: const Text('No effect')),
                      TextButton(
                          onPressed: () {
                            result = 'fatigue';

                            Navigator.of(context).pop(true);
                          },
                          child: const Text('Fatigue')),
                      TextButton(
                          onPressed: () {
                            ref
                                .read(personsNotifierProvider.notifier)
                                .toggleKnockdownCheck(personIndex);

                            Navigator.of(context).pop(false);
                          },
                          child: const Text('Knockdown')),
                      TextButton(
                          onPressed: () {
                            result = 'damage';
                            Navigator.of(context).pop(true);
                          },
                          child: const Text('Damage')),
                    ],
                  ),
                ).then((value) => {
                      if (value == true)
                        {
                          if (result == 'damage')
                            {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Damage'),
                                  content: const Text('1D6 damage'),
                                  actions: [
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .damagePerson(
                                                  1, personIndex, true);
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .toggleBleedingCheck(personIndex);

                                          Navigator.of(context).pop(true);
                                        },
                                        child: const Text('1')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .damagePerson(
                                                  2, personIndex, true);
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .toggleBleedingCheck(personIndex);
                                          Navigator.of(context).pop(true);
                                        },
                                        child: const Text('2')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .damagePerson(
                                                  3, personIndex, true);
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .toggleBleedingCheck(personIndex);
                                          Navigator.of(context).pop(true);
                                        },
                                        child: const Text('3')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .damagePerson(
                                                  4, personIndex, true);
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .toggleBleedingCheck(personIndex);
                                          Navigator.of(context).pop(true);
                                        },
                                        child: const Text('4')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .damagePerson(
                                                  5, personIndex, true);
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .toggleBleedingCheck(personIndex);
                                          Navigator.of(context).pop(true);
                                        },
                                        child: const Text('5')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .damagePerson(
                                                6,
                                                personIndex,
                                                true,
                                              );
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .toggleBleedingCheck(personIndex);
                                          Navigator.of(context).pop(true);
                                        },
                                        child: const Text('6')),
                                  ],
                                ),
                              )
                            },
                          if (result == 'fatigue')
                            {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Roll'),
                                  content: const Text('1D6 Fatigue damage'),
                                  actions: [
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .fatiguePerson(1, personIndex);
                                          Navigator.of(context).pop(false);
                                        },
                                        child: const Text('1')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .fatiguePerson(2, personIndex);
                                          Navigator.of(context).pop(false);
                                        },
                                        child: const Text('2')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .fatiguePerson(3, personIndex);
                                          Navigator.of(context).pop(false);
                                        },
                                        child: const Text('3')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .fatiguePerson(4, personIndex);
                                          Navigator.pop(context);
                                        },
                                        child: const Text('4')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .fatiguePerson(5, personIndex);
                                          Navigator.of(context).pop(false);
                                        },
                                        child: const Text('5')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(personsNotifierProvider
                                                  .notifier)
                                              .fatiguePerson(6, personIndex);
                                          Navigator.of(context).pop(false);
                                        },
                                        child: const Text('6')),
                                  ],
                                ),
                              )
                            },
                        },
                    })
              }
            : (v == 'Left arm')
                ? {
                    newDamage = (damageOnLocation * 0.5).ceil(),
                    shatteredLA = ref
                        .read(personsNotifierProvider.notifier)
                        .addLeftArmModifier(personIndex),
                    (shatteredLA)
                        ? ref
                            .read(personsNotifierProvider.notifier)
                            .toggleBleedingCheck(personIndex)
                        : {},
                  }
                : (v == 'Right arm')
                    ? {
                        newDamage = (damageOnLocation * 0.5).ceil(),
                        shatteredRA = ref
                            .read(personsNotifierProvider.notifier)
                            .addRightArmModifier(personIndex),
                        (shatteredRA)
                            ? ref
                                .read(personsNotifierProvider.notifier)
                                .toggleBleedingCheck(personIndex)
                            : {},
                      }
                    : (v == 'Left leg' || v == 'Right leg')
                        ? {
                            newDamage = (damageOnLocation * 0.75).ceil(),
                            (newDamage > 0)
                                ? ref
                                    .read(personsNotifierProvider.notifier)
                                    .addWound(personIndex, v)
                                : {},
                            ref
                                .read(personsNotifierProvider.notifier)
                                .applyMovementPenalty(
                                    personIndex: personIndex, penalty: 2),

                            ref
                                .read(personsNotifierProvider.notifier)
                                .toggleKnockdownCheck(personIndex),
                            // Knockdown, RFL attribute check (with injury modifiers) --> .knockdownCheck
                            // Reduce all movement by 2 meters/turn (to a min. of 0 meters/turn)
                            // if reduction of the character’s Walking MP to less than 0) render the limb Shattered (see below).
                            (ref
                                        .read(personsNotifierProvider)[
                                            widget.personIndex]
                                        .movement
                                        .walk ==
                                    0)
                                ? {
                                    ref
                                        .read(personsNotifierProvider.notifier)
                                        .toggleBleedingCheck(personIndex),
                                    // (shatterd) ? {POP-UP + ref.read(personsNotifierProvider.notifier).checkBleeding(personIndex),}
                                  }
                                : {},
                          }
                        : (v == 'Left foot' || v == 'Right foot')
                            ? {
                                newDamage = (damageOnLocation * 0.25).ceil(),
                                (newDamage > 0)
                                    ? ref
                                        .read(personsNotifierProvider.notifier)
                                        .addWound(personIndex, v)
                                    : {},
                                ref
                                    .read(personsNotifierProvider.notifier)
                                    .applyMovementPenalty(
                                        personIndex: personIndex, penalty: 1),
                                ref
                                    .read(personsNotifierProvider.notifier)
                                    .toggleKnockdownCheck(personIndex),
                                // Knockdown, RFL attribute check (with injury modifiers)
                                (ref
                                            .read(personsNotifierProvider)[
                                                widget.personIndex]
                                            .movement
                                            .walk ==
                                        0)
                                    ? {
                                        ref
                                            .read(personsNotifierProvider
                                                .notifier)
                                            .checkBleeding(
                                                personIndex, context),
                                      }
                                    : {},
                              }
                            : (v == 'Right hand')
                                ? {
                                    newDamage =
                                        (damageOnLocation * 0.25).ceil(),
                                    shatteredRH = ref
                                        .read(personsNotifierProvider.notifier)
                                        .addRightHandModifier(personIndex),
                                    (shatteredRH)
                                        ? ref
                                            .read(personsNotifierProvider
                                                .notifier)
                                            .toggleBleedingCheck(personIndex)
                                        : {}, // *If the affected hand is holding an object or grappling, the wounded character must make an immediate DEX Attribute Check (applying all Injury and Wound Eff ect modifiers) to avoid releasing the held object.
                                  }
                                : (v == 'Left hand')
                                    ? {
                                        newDamage =
                                            (damageOnLocation * 0.25).ceil(),
                                        shatteredLH = ref
                                            .read(personsNotifierProvider
                                                .notifier)
                                            .addLeftHandModifier(personIndex),
                                        (shatteredLH)
                                            ? ref
                                                .read(personsNotifierProvider
                                                    .notifier)
                                                .toggleBleedingCheck(
                                                    personIndex)
                                            : {}, // *If the affected hand is holding an object or grappling, the wounded character must make an immediate DEX Attribute Check (applying all Injury and Wound Eff ect modifiers) to avoid releasing the held object.
                                      }
                                    : print('no selection');

/*
Effect
Dazed Character suff ers 1D6 additional Fatigue damage points
Deafened Character suff ers critical damage to ear equal to Level 3 Poor Hearing (see p. 122)*
Blinded Character suff ers critical damage to eye equal to Level 3 Poor Vision (see p. 122)*
Internal Damage Character suff ers 1D6 additional Standard damage points (check for bleeding)*
Knockdown Character must make a RFL Attribute Check to avoid falling, applying Injury modifiers
Shattered Limb Character cannot use the affected limb (check for bleeding)*

*Surgery Skill required to stabilize/repair this wound type; apply a –2 modifier to all Surgery Checks
*/

    bool hasGlassJaw = ref
        .read(personsNotifierProvider)[widget.personIndex]
        .traits
        .any((element) => element.traitName == 'Glass Jaw');
    bool hasToughness = ref
        .read(personsNotifierProvider)[widget.personIndex]
        .traits
        .any((element) => element.traitName == 'Toughness');
    (hasGlassJaw)
        ? newDamage = (personIndex * 1.5).ceil() //, fatigue *2
        : (hasToughness)
            ? newDamage = (newDamage * 0.75).ceil() // , fatigue *0.5.round()
            : {};

    widget.totalDamage.damage = newDamage;
    return;
  }

// Damage Absorbtion AP vs BAR p185
// Trigger ArmorDegradation
// Supply new AP, Damage to next layer
  void absorbDamagePersonal(
    // Personal Armor
    int personIndex,
    Damage damage,
  ) {
    int bar = 0;
    (damage.damageType == 'B') ? bar = widget.protection[0].ballistic : {};
    (damage.damageType == 'X') ? bar = widget.protection[0].explosive : {};
    (damage.damageType == 'M') ? bar = widget.protection[0].melee : {};
    (damage.damageType == 'E') ? bar = widget.protection[0].energy : {};

    var type = widget.protection[0].type;
    int newDamage;
    int newAP;
    int index;

    int mosDamage = 0;
    var selectedMode = widget.fireMode;
    int? shots = widget.shotsFired;
    if (selectedMode == 'Select Mode') mosDamage = (damage.MoS! / 4).floor();
    if (selectedMode == 'Burst') {
      (damage.MoS! <= shots!) ? mosDamage = damage.MoS! : mosDamage = shots;
    }
    if (selectedMode == 'Single') mosDamage = (damage.MoS! / 4).floor();
    if (selectedMode == 'Controlled') {
      (damage.MoS! <= shots!) ? mosDamage = damage.MoS! : mosDamage = shots;
    }
    damage.damage = damage.damage + mosDamage;
    // Personal Armor
    if (type == 'Personal') {
      index = widget.protection[0].armorIndex!;
      if (damage.armorPiercing < bar) {
        // AP minder dan BAR
        newDamage = max((damage.damage + damage.armorPiercing) - bar, 0);
        newAP = max(damage.armorPiercing + damage.armorPiercing - bar, 0);
        (newDamage >= 5)
            ? {
                ref
                    .read(personsNotifierProvider.notifier)
                    .degradeArmor(personIndex, index),
              }
            : {};
        setState(() {
          widget.totalDamage.armorPiercing = newAP;
          widget.totalDamage.damage = newDamage;
        });
        return;
      }
      if (damage.armorPiercing >= bar) {
        // -> Full damage op volgende laag
        (damage.damage >= 5)
            ? {
                ref
                    .read(personsNotifierProvider.notifier)
                    .degradeArmor(personIndex, index)
              }
            : {};
        return;
      }
    }

    if (type == 'Barrier') {
      index = widget.protection[0].armorIndex!;

      if (ref
              .read(personsNotifierProvider)[widget.personIndex]
              .armor[index]
              .integrity ==
          0) {
        int index = widget.protection[0].armorIndex!;
        ref
            .read(personsNotifierProvider.notifier)
            .removeBarrier(personIndex, index);
        widget.protection = LowerArmorIndex(widget.protection);

        return;
      } //Barrier destroyed

      if (damage.armorPiercing < bar) {
        // Barrier absorbs damage
        newDamage = max((damage.damage + damage.armorPiercing) - bar, 0);
        newAP = max(damage.armorPiercing + damage.armorPiercing - bar, 0);
        int newIntegrity = max(
            ref
                    .read(personsNotifierProvider)[widget.personIndex]
                    .armor[index]
                    .integrity! -
                newDamage,
            0); // degrade barrier integrity
        (newIntegrity == 0)
            ? {
                ref
                    .read(personsNotifierProvider.notifier)
                    .removeBarrier(personIndex, index),
                widget.protection = LowerArmorIndex(widget.protection),
              }
            : ref
                .read(personsNotifierProvider.notifier)
                .updateBarrier(personIndex, index, newIntegrity);
        setState(() {
          widget.totalDamage.armorPiercing = newAP;
          widget.totalDamage.damage = newDamage;
        });

        return;
      }
      if (damage.armorPiercing >= bar) {
        // -> Damage flies through barrier (full damage)
        int newIntegrity = max(
            ref.read(personsNotifierProvider)[widget.personIndex].armor[index].integrity! - damage.damage as int,
            0); // degrade barrier integrity
        (newIntegrity == 0)
            ? {
                ref
                    .read(personsNotifierProvider.notifier)
                    .removeBarrier(personIndex, index),
                widget.protection = LowerArmorIndex(widget.protection),
              }
            : ref.read(personsNotifierProvider.notifier).updateBarrier(
                personIndex, index, newIntegrity); // degrade barrier integrity
        return;
      }
    }
// else
    if (type == 'Battle Armor') {
      if (widget.protection[0].integrity == 0 ||
          widget.protection[0].integrity == null) {
        modifyDamageForLocation(widget.personIndex, damage.damage);
        ref
            .read(personsNotifierProvider.notifier)
            .damagePerson(widget.totalDamage.damage, widget.personIndex, false);
        widget.function(widget.protection);
      } //No Armor on location --> Do normal personal damage

      if (widget.protection[0].integrity! > 0) {
        // Barrier absorbs damage
        (widget.totalDamage.armorPiercing >= bar)
            ? widget.tacDamage = (damage.damage / bar).round()
            : widget.tacDamage = max(
                ((damage.damage + widget.totalDamage.armorPiercing - bar) / bar)
                    .round(),
                0);

        if (widget.protection[0].integrity! - widget.tacDamage > 0) {
          // Location still sound
          ref.read(personsNotifierProvider.notifier).damageArmor(
              widget.personIndex, widget.dropDownValue, widget.tacDamage);
          if (widget.tacDamage > 1) {
            modifyDamageForLocation(widget.personIndex, widget.tacDamage - 1);
            ref.read(personsNotifierProvider.notifier).damagePerson(
                widget.totalDamage.damage, widget.personIndex, false);
          }
          widget.function(widget.protection);
        }
        if (widget.protection[0].integrity! - widget.tacDamage <= 0) {
          // location will be detroyed
          modifyDamageForLocation(
              widget
                  .personIndex, // apply integrity -1 + remaining tacdamage * 6 to person
              (widget.protection[0].integrity! - 1) +
                  ((widget.tacDamage - widget.protection[0].integrity!) * 6));
          ref.read(personsNotifierProvider.notifier).damagePerson(
              widget.totalDamage.damage, widget.personIndex, false);

          ref.read(personsNotifierProvider.notifier).damageArmor(
              // destroy integrity of location
              widget.personIndex,
              widget.dropDownValue,
              widget.protection[0].integrity!); // damage

          widget.function(widget.protection);
        }
      }

      return;
    }
    print('Incorrect Armor Type - Not personal armor');

    return;
  }

  List<Armor> LowerArmorIndex(List<Armor> list) {
    int i = 0;
    while (list.length > i) {
      list[i].armorIndex = list[i].armorIndex! - 1;
      i++;
    }
    return list;
  }
} // End class
/*
// AP&Type / Damage&Effect
class Damage {
  int armorPiercing;
  String damageType;
  int damage;
  String? damageEffect;
  int? range;
  int? MoS;
  String? fireMode;
  int? shotsFired;
  // support field

  Damage(
    this.armorPiercing,
    this.damageType,
    this.damage,
    this.damageEffect,
    this.range,
    this.MoS,
    this.fireMode,
    this.shotsFired,
  );
}*/
