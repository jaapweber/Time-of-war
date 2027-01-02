import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/data/equipment.dart';
import 'package:timeofwar/data/vehicles.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/vehicle.dart';
import 'package:timeofwar/services/action_check_calculator.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/encumbrance_rules.dart';
import 'package:timeofwar/services/equipment_rules.dart';
import 'package:timeofwar/services/vehicle_rules.dart';

import '../support/characters.dart';

EquipmentItem _gear(
  String name, {
  double mass = 0,
  String notes = '',
  String? target,
  int? bonus,
  int? uses,
}) => EquipmentItem(
  name: name,
  category: 'Repair',
  subcategory: '',
  ratings: '',
  cost: 0,
  massKg: mass,
  notes: notes,
  targetSkill: target,
  skillBonus: bonus,
  uses: uses,
  remainingUses: uses,
);

Armor _vest({num? mass = 1, String? notes}) => Armor(
  name: 'Vest',
  melee: 1,
  ballistic: 1,
  energy: 1,
  explosive: 1,
  mass: mass,
  notes: notes,
  chest: true,
);

void main() {
  group('encumbrance (#32, p. 170)', () {
    for (final (str, kg, level) in [
      (5, 29.0, Encumberance.normal),
      (5, 29.1, Encumberance.encumbered), // rounded up to 30
      (5, 30.0, Encumberance.encumbered),
      (5, 60.0, Encumberance.veryEncumbered),
      (5, 100.0, Encumberance.overloaded),
      (11, 165.0, Encumberance.encumbered),
      (11, 164.0, Encumberance.normal),
      (0, 0.05, Encumberance.normal),
      (0, 0.1, Encumberance.encumbered),
    ]) {
      test('STR $str with $kg kg is ${level.name}', () {
        expect(EncumbranceRules.levelForWeight(str, kg), level);
      });
    }

    test('encumbering items add one level in all', () {
      final person = character('A')
        ..equipment = [
          _gear('Pack', mass: 1, notes: 'Encumbering; large'),
          _gear('Suit', mass: 1, notes: 'encumbering'),
        ];
      expect(EncumbranceRules.loadOf(person).level, Encumberance.encumbered);
      person.equipment = [_gear('x', notes: 'hides non-encumbering items')];
      expect(EncumbranceRules.loadOf(person).level, Encumberance.normal);
    });

    test('every extra armor layer adds a level', () {
      final person = character('A', armor: [_vest(), _vest(), _vest()]);
      expect(EncumbranceRules.armorLayers(person), 3);
      expect(
        EncumbranceRules.loadOf(person).level,
        Encumberance.veryEncumbered,
      );
    });

    test('items without a mass are reported', () {
      final person = character('A', armor: [_vest(mass: null)]);
      expect(EncumbranceRules.loadOf(person).unknown, ['Vest']);
    });

    test('a manual level goes first, also in old saves', () {
      final person = character('A')..equipment = [_gear('Safe', mass: 70)];
      expect(CombatCalculator.encumbranceModifier(person), -2);
      person.condition
        ..manualEncumbrance = true
        ..encumberance = Encumberance.normal;
      expect(CombatCalculator.encumbranceModifier(person), 0);

      final json = Map<String, dynamic>.from(
        Condition(
          hitPoints: 10,
          encumberance: Encumberance.overloaded,
        ).toJson(),
      )..remove('manualEncumbrance');
      expect(Condition.fromJson(json).manualEncumbrance, isTrue);
    });
  });

  group('gear in Action Checks (#9)', () {
    final person = character('A')
      ..equipment = [
        _gear('Toolkit', target: 'Technician', bonus: 1),
        _gear('Weapon kit', target: 'Technician/Weapons', bonus: 1, uses: 2),
        _gear('Old kit', target: 'Technician', bonus: 2, uses: 0),
        _gear('Compass', target: 'Navigation/Ground', bonus: 1),
      ];
    List<String> names(String skillName, {String? sub}) => [
      for (final item in EquipmentRules.bonusItems(
        person,
        skill(skillName, 2)..subSkill = sub,
      ))
        item.name,
    ];

    test('only items for this skill that are not empty', () {
      expect(names('Technician', sub: 'Weapons'), ['Toolkit', 'Weapon kit']);
      expect(names('Technician', sub: 'Jets'), ['Toolkit']);
      expect(names('Navigation/Ground'), ['Compass']);
      expect(names('Small Arms'), isEmpty);
    });

    test('the bonus has its own line', () {
      final setup = ActionCheckCalculator.createSkillCheck(
        person: character('A'),
        skill: skill('Technician', 2),
        equipment: ('Toolkit', 1),
      );
      expect(setup.modifierBreakdown['Gear: Toolkit'], 1);
      expect(setup.totalModifier, 3);
    });
  });

  group('vehicles (#33, pp. 185-186)', () {
    Vehicle car(int bar, {int front = 2}) =>
        Vehicle(name: 'Car', front: front, side: 1, rear: 0, bar: bar);
    Damage damage(int ap, int bd, [String effect = '']) =>
        Damage(ap, 'B', bd, effect, 0, 0, '', 0);

    test('Casey vs. Ground Car: 4B/5 on BAR 4 costs 1 point', () {
      final hit = VehicleRules.hit(car(4), VehicleSide.front, damage(4, 5));
      expect(hit.tacticalDamage, 1);
      expect(hit.vehicle.left(VehicleSide.front), 1);
      expect(hit.vehicle.bar, 4);
      expect(hit.breached, isFalse);
    });

    test('7E/12 on BAR 8 leaves 11 damage and costs 1 point', () {
      final hit = VehicleRules.hit(car(8), VehicleSide.front, damage(7, 12));
      expect(hit.penetrating, 11);
      expect(hit.tacticalDamage, 1);
    });

    test('Peter vs. Phalanx (p. 187): 14 on BAR 6 costs 2 points', () {
      final hit = VehicleRules.hit(car(6), VehicleSide.front, damage(6, 14));
      expect(hit.tacticalDamage, 2);
      expect(hit.breached, isTrue);
    });

    test('subduing does nothing', () {
      final hit = VehicleRules.hit(car(2), VehicleSide.front, damage(9, 9, 'D'));
      expect(hit.tacticalDamage, 0);
      expect(hit.breached, isFalse);
    });

    test('a side without armor is breached at once and stays at 0', () {
      final hit = VehicleRules.hit(car(2), VehicleSide.rear, damage(4, 9));
      expect(hit.vehicle.left(VehicleSide.rear), 0);
      expect(hit.breached, isTrue);
    });

    test('the catalogue has all 29 vehicles and survives saving', () {
      expect(vehicleCatalogue, hasLength(29));
      final soar = vehicleCatalogue.firstWhere((v) => v.name.contains('Soar'));
      expect(soar.armor[VehicleSide.rotor], 2);
      final loaded = Vehicle.fromJson(
        soar.withRemaining(VehicleSide.side, 1).toJson(),
      );
      expect(loaded.left(VehicleSide.side), 1);
      expect(loaded.left(VehicleSide.front), 5);
    });
  });
}
