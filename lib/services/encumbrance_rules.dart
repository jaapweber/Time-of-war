import '../models/armor.dart';
import '../models/condition.dart';
import '../models/person.dart';
import 'combat_calculator.dart';

/// Carried weight, and how sure we are of it.
class CarriedLoad {
  final double kilograms;

  /// Items without a known mass. They are not counted, so the real load is
  /// higher.
  final List<String> unknown;
  final Encumberance level;

  const CarriedLoad({
    required this.kilograms,
    required this.unknown,
    required this.level,
  });
}

/// Encumbrance from STR and weight (pp. 170, 188).
class EncumbranceRules {
  static const maxArmorLayers = 3;

  // Encumbered, Very Encumbered and Overloaded from this many kilograms.
  static const Map<int, (double, double, double)> _table = {
    0: (0.1, 0.5, 1),
    1: (5, 10, 15),
    2: (10, 20, 25),
    3: (15, 30, 50),
    4: (20, 40, 75),
    5: (30, 60, 100),
    6: (40, 80, 125),
    7: (55, 110, 150),
    8: (70, 140, 200),
    9: (85, 170, 250),
    10: (100, 200, 300),
  };

  static Encumberance levelForWeight(int strength, double kilograms) {
    final (encumbered, very, overloaded) =
        _table[strength] ??
        (strength * 15.0, strength * 30.0, strength * 45.0);
    final load = strength >= 1 ? kilograms.ceilToDouble() : kilograms;
    if (load >= overloaded) return Encumberance.overloaded;
    if (load >= very) return Encumberance.veryEncumbered;
    if (load >= encumbered) return Encumberance.encumbered;
    return Encumberance.normal;
  }

  /// The most personal armor worn on top of each other on any location.
  static int armorLayers(Person person) {
    final worn = person.armor.where((armor) => armor.type == 'Personal');
    return [
      for (final bool Function(Armor) covers in [
        (a) => a.head,
        (a) => a.chest,
        (a) => a.arms || (a.larm ?? false),
        (a) => a.arms || (a.rarm ?? false),
        (a) => a.hands,
        (a) => a.legs || (a.lleg ?? false),
        (a) => a.legs || (a.rleg ?? false),
        (a) => a.feet,
      ])
        worn.where(covers).length,
    ].reduce((a, b) => a > b ? a : b);
  }

  static bool _isEncumbering(String? notes) =>
      RegExp(r'(?<!non-)\bencumbering\b').hasMatch((notes ?? '').toLowerCase());

  static CarriedLoad loadOf(Person person) {
    final items = <(String, num?, String?)>[
      for (final weapon in person.weapons)
        (weapon.weaponName, weapon.mass, weapon.notes),
      for (final armor in person.armor)
        if (armor.type == 'Personal')
          (armor.name ?? 'Armor', armor.mass, armor.notes),
      for (final item in person.equipment)
        (item.name, item.massKg, item.notes),
    ];
    final kilograms = items.fold<double>(
      0,
      (sum, item) => sum + (item.$2 ?? 0),
    );

    var step = levelForWeight(
      CombatCalculator.attributeScore(person, 'STR'),
      kilograms,
    ).index;
    // However many encumbering items there are, they count as one level.
    if (items.any((item) => _isEncumbering(item.$3))) step++;
    final extraLayers = armorLayers(person) - 1;
    if (extraLayers > 0) step += extraLayers;

    return CarriedLoad(
      kilograms: kilograms,
      unknown: [
        for (final item in items)
          if (item.$2 == null) item.$1,
      ],
      level: Encumberance
          .values[step.clamp(0, Encumberance.values.length - 1)],
    );
  }

  /// A level picked by hand goes before the calculated one.
  static Encumberance levelFor(Person person) =>
      person.condition.manualEncumbrance
      ? person.condition.encumberance ?? Encumberance.normal
      : loadOf(person).level;
}
