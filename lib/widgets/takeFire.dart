// ignore_for_file: file_names, non_constant_identifier_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../widgets/armorsList.dart';
import '../widgets/hit_location_resolution.dart';

class TakeFire extends ConsumerStatefulWidget {
  final int personIndex;
  final Damage totalDamage;
  final Function(String) function;
  final String dropDownValue;
  final String? fireMode;
  final int? shotsFired;
  final List<Armor> protection;

  const TakeFire({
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
  ConsumerState<TakeFire> createState() => _TakeFireState();
}

class _TakeFireState extends ConsumerState<TakeFire> {
  int tacDamage = 0;
  late List<Armor> protection;

  @override
  void initState() {
    super.initState();
    protection = widget.protection;
  }

  @override
  void didUpdateWidget(covariant TakeFire oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.protection != widget.protection) {
      protection = widget.protection;
    }
  }

  List<Armor> _effectiveProtection() {
    if (!CombatCalculator.isSplashDamage(widget.totalDamage)) {
      return protection;
    }
    final person = ref.read(personsNotifierProvider)[widget.personIndex];
    final usesBattleArmor = protection.any((a) => a.type == 'Battle Armor');
    return CombatCalculator.splashProtectionForLocation(
      person,
      widget.dropDownValue,
      widget.totalDamage.damageType,
      battleArmor: usesBattleArmor,
      currentProtection: protection,
    );
  }

  @override
  Widget build(BuildContext context) {
    final persons = ref.watch(personsNotifierProvider);
    widget.totalDamage.shotsFired = widget.shotsFired;
    final activeProtection = _effectiveProtection();
    final isSubduing = CombatCalculator.isSubduingDamage(widget.totalDamage);
    final isSplash = CombatCalculator.isSplashDamage(widget.totalDamage);
    final weakestSplashLoc = isSplash
        ? CombatCalculator.weakestSplashLocation(
            persons[widget.personIndex],
            widget.dropDownValue,
            widget.totalDamage.damageType,
            battleArmor: protection.any((a) => a.type == 'Battle Armor'),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSplash && weakestSplashLoc != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Text(
              'Splash (S): using weakest BAR ($weakestSplashLoc)',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        if (isSubduing)
          const Padding(
            padding: EdgeInsets.only(bottom: 4.0),
            child: Text(
              'Subduing (D): applies damage as Fatigue + Consciousness check',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        armorsList(
          armor: activeProtection,
          title: 'Armor on Hitlocation',
          onArmorChanged: (armor) {
            setState(() {
              protection = armor;
            });
          },
        ),
        ElevatedButton(
          onPressed: () {
            final workingProtection = List<Armor>.from(activeProtection);
            while (workingProtection.isNotEmpty) {
              final result = absorbTopArmorLayer(
                ref: ref,
                personIndex: widget.personIndex,
                totalDamage: widget.totalDamage,
                protection: workingProtection,
                location: widget.dropDownValue,
                fireMode: widget.fireMode,
                shotsFired: widget.shotsFired,
                onBattleArmorNoArmorOrDone: () => widget.function('1'),
              );
              setState(() {
                tacDamage = result.tacDamage;
                if (workingProtection[0].integrity == 0 &&
                    workingProtection[0].type == 'Barrier') {
                  ref
                      .read(personsNotifierProvider.notifier)
                      .removeBarrier(
                        widget.personIndex,
                        workingProtection[0].armorIndex!,
                      );
                }
                workingProtection.removeAt(0);
              });
            }
            setState(() {
              protection = workingProtection;
            });

            if (widget.totalDamage.damage > 0) {
              applyLocationDamageAndEffects(
                context: context,
                ref: ref,
                personIndex: widget.personIndex,
                totalDamage: widget.totalDamage,
                location: widget.dropDownValue,
              );
              widget.function('1');
            }
          },
          child: const Text('Apply hit'),
        ),
      ],
    );
  }
}
