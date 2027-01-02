enum VehicleSide {
  front('Front'),
  side('Side'),
  rear('Rear'),
  rotor('Rotor');

  final String label;
  const VehicleSide(this.label);
}

/// A vehicle with Tactical Armor: points per side and one BAR that never drops
/// (pp. 185-186, 325).
class Vehicle {
  final String id;
  final String name;
  final int bar;

  /// Full armor per side; the rotor only when the vehicle has one.
  final Map<VehicleSide, int> armor;

  /// What is left of it.
  final Map<VehicleSide, int> remaining;

  Vehicle._(this.id, this.name, this.bar, this.armor, this.remaining);

  Vehicle({
    String id = '',
    required String name,
    required int front,
    required int side,
    required int rear,
    int? rotor,
    required int bar,
  }) : this._(id, name, bar, _sides(front, side, rear, rotor), const {});

  static Map<VehicleSide, int> _sides(int f, int s, int r, int? rotor) => {
    VehicleSide.front: f,
    VehicleSide.side: s,
    VehicleSide.rear: r,
    VehicleSide.rotor: ?rotor,
  };

  int left(VehicleSide side) => remaining[side] ?? armor[side] ?? 0;

  Vehicle withId(String id) => Vehicle._(id, name, bar, armor, remaining);

  Vehicle withRemaining(VehicleSide side, int points) =>
      Vehicle._(id, name, bar, armor, {...remaining, side: points});

  Vehicle repaired() => Vehicle._(id, name, bar, armor, const {});

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'bar': bar,
    'armor': {for (final e in armor.entries) e.key.name: e.value},
    'remaining': {for (final e in remaining.entries) e.key.name: e.value},
  };

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    Map<VehicleSide, int> sides(Object? value) => {
      for (final entry in Map<String, dynamic>.from(value as Map? ?? {}).entries)
        VehicleSide.values.byName(entry.key): entry.value as int,
    };
    return Vehicle._(
      json['id'] as String? ?? '',
      json['name'] as String? ?? 'Vehicle',
      json['bar'] as int? ?? 0,
      sides(json['armor']),
      sides(json['remaining']),
    );
  }
}
