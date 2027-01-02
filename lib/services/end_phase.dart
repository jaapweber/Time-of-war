import '../models/armor.dart';
import '../models/continuous_effect.dart';
import '../models/person.dart';
import '../utils/armorLocation.dart';
import 'combat_calculator.dart';
import 'condition_rules.dart';

/// One armor layer that Continuous damage wore down.
typedef ArmorWear = ({
  int armorIndex,
  String? battleArmorLocation,
  int tacticalDamage,
});

class EndPhaseOutcome {
  final int standardDamage;
  final int fatigue;
  final List<ContinuousEffect> remainingEffects;
  final List<ArmorWear> armorWear;
  final List<String> lines;

  const EndPhaseOutcome({
    required this.standardDamage,
    required this.fatigue,
    required this.remainingEffects,
    required this.armorWear,
    required this.lines,
  });
}

/// Bleeding and Continuous damage at the end of a turn (pp. 180-181, 184).
class EndPhase {
  static EndPhaseOutcome resolve(Person person) {
    var standard = 0;
    var fatigue = 0;
    final lines = <String>[];
    final wear = <ArmorWear>[];
    final remaining = <ContinuousEffect>[];

    void addStandard(String source, int points) {
      standard += points;
      // 1 Fatigue for every source of Standard damage.
      final tired = ConditionRules.continuousFatigue(person, 1);
      fatigue += tired;
      lines.add('$source: $points Standard damage, $tired Fatigue');
    }

    if (person.condition.bleeding) {
      addStandard('Bleeding', CombatCalculator.scaleByTraits(1, person));
    }

    for (final effect in person.condition.continuousEffects) {
      var damage = effect.toDamage();
      if (effect.isStoppedByArmor) {
        final layers = protectionForLocation(
          person,
          effect.location,
          battleArmor: effect.battleArmor,
        ).where((layer) => layer.type != 'Barrier').toList();
        final result = CombatCalculator.resolveArmorLayers(layers, damage);
        damage = result.finalDamage;
        for (final step in result.steps) {
          final item = _wearOf(step);
          if (item != null) wear.add(item);
        }
      }

      if (damage.damage <= 0) {
        lines.add('${effect.source}: stopped by armor');
      } else if (effect.subduing) {
        final points = ConditionRules.continuousFatigue(person, damage.damage);
        fatigue += points;
        lines.add('${effect.source}: $points Fatigue');
      } else {
        final points = effect.isStoppedByArmor
            ? CombatCalculator.computeLocationDamage(
                damageOnLocation: damage.damage,
                location: effect.location,
                person: person,
              )
            : CombatCalculator.scaleByTraits(damage.damage, person);
        addStandard(effect.source, points);
      }

      final next = effect.next();
      if (next != null) remaining.add(next);
    }

    return EndPhaseOutcome(
      standardDamage: standard,
      fatigue: fatigue,
      remainingEffects: remaining,
      armorWear: wear,
      lines: lines,
    );
  }

  static ArmorWear? _wearOf(ArmorLayerStep step) {
    final Armor before = step.before;
    if (before.type == 'Battle Armor') {
      return step.tacticalDamage == 0
          ? null
          : (
              armorIndex: -1,
              battleArmorLocation: before.name,
              tacticalDamage: step.tacticalDamage,
            );
    }
    final after = step.after;
    final degraded =
        after.melee < before.melee ||
        after.ballistic < before.ballistic ||
        after.energy < before.energy ||
        after.explosive < before.explosive;
    return degraded && before.armorIndex != null
        ? (
            armorIndex: before.armorIndex!,
            battleArmorLocation: null,
            tacticalDamage: 0,
          )
        : null;
  }
}
