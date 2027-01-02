import 'dart:math';

import '../models/damage.dart';
import '../models/vehicle.dart';

class VehicleHit {
  final Vehicle vehicle;
  final int penetrating;
  final int tacticalDamage;

  /// The side had no armor left, or lost its last point: the GM decides what
  /// happens behind it.
  final bool breached;

  const VehicleHit({
    required this.vehicle,
    required this.penetrating,
    required this.tacticalDamage,
    required this.breached,
  });
}

class VehicleRules {
  /// Tactical Damage is the BD left after the BAR, divided by the BAR and
  /// rounded normally. Subduing attacks do nothing (pp. 185-186).
  static VehicleHit hit(Vehicle vehicle, VehicleSide side, Damage damage) {
    final penalty = max(vehicle.bar - damage.armorPiercing, 0);
    final penetrating = damage.isSubduing
        ? 0
        : max(damage.damage - penalty, 0);
    final before = vehicle.left(side);
    final tactical = vehicle.bar > 0
        ? (penetrating / vehicle.bar).round()
        : (penetrating > 0 ? max(before, 1) : 0);
    final after = max(before - tactical, 0);
    return VehicleHit(
      vehicle: vehicle.withRemaining(side, after),
      penetrating: penetrating,
      tacticalDamage: tactical,
      breached: penetrating > 0 && after == 0,
    );
  }
}
