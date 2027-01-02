// ignore_for_file: file_names, non_constant_identifier_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/continuous_effect.dart';
import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../widgets/armorsList.dart';
import '../widgets/hit_location_resolution.dart';
import '../utils/TakePersonalDamage.dart';

class TakeFire extends ConsumerStatefulWidget {
  final int personIndex;
  final Damage totalDamage;
  final Function(String) function;
  final String dropDownValue;
  final List<Armor> protection;

  /// Optional rule: this hit also calls for a Knockdown Check (p. 180).
  final bool knockdown;

  const TakeFire({
    required this.personIndex,
    required this.totalDamage,
    required this.function,
    required this.dropDownValue,
    required this.protection,
    this.knockdown = false,
    super.key,
  });

  @override
  ConsumerState<TakeFire> createState() => _TakeFireState();
}

class _TakeFireState extends ConsumerState<TakeFire> {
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
              'Subduing (D): damage × location multiplier as Fatigue, plus a Consciousness check',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        if (protection.any((layer) => layer.type == 'Battle Armor'))
          if (battleArmorSpecialNote(widget.totalDamage) case final note?)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                note,
                style: const TextStyle(fontWeight: FontWeight.w500),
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
            final result = applyArmorLayers(
              notifier: ref.read(personsNotifierProvider.notifier),
              personIndex: widget.personIndex,
              layers: activeProtection,
              damage: widget.totalDamage,
            );
            applyLocationDamageAndEffects(
              context: context,
              personIndex: widget.personIndex,
              totalDamage: result.finalDamage,
              location: widget.dropDownValue,
              knockdown: widget.knockdown,
            );
            final stoppedBySuit =
                result.finalDamage.damage <= 0 &&
                widget.totalDamage.damageType == 'S';
            if (widget.totalDamage.isContinuous && !stoppedBySuit) {
              ref
                  .read(personsNotifierProvider.notifier)
                  .addContinuousEffect(
                    widget.personIndex,
                    ContinuousEffect.fromHit(
                      widget.totalDamage,
                      source: 'Weapon (${widget.dropDownValue})',
                      location: widget.dropDownValue,
                      battleArmor: protection.any(
                        (layer) => layer.type == 'Battle Armor',
                      ),
                    ),
                  );
            }
            widget.function('1');
          },
          child: const Text('Apply hit'),
        ),
      ],
    );
  }
}
