import 'dart:math';

import 'damage.dart';

enum ContinuousKind {
  weapon('Weapon'),
  inferno('Inferno'),
  fire('Fire'),
  poison('Poison'),
  suffocation('Drowning / suffocation'),
  vacuum('Vacuum'),
  toxicAir('Toxic atmosphere');

  final String label;
  const ContinuousKind(this.label);
}

/// Damage that returns every End Phase (pp. 180-181). [damage] is what the
/// next End Phase deals.
class ContinuousEffect {
  final ContinuousKind kind;
  final String source;
  final int armorPiercing;
  final String damageType;
  final int damage;
  final bool subduing;

  /// End Phases left, or `null` until someone stops it.
  final int? turns;

  /// The location that was struck, for the armor that still protects.
  final String location;
  final bool battleArmor;

  const ContinuousEffect({
    required this.kind,
    required this.source,
    required this.damage,
    this.armorPiercing = 0,
    this.damageType = 'S',
    this.subduing = false,
    this.turns,
    this.location = 'Chest',
    this.battleArmor = false,
  });

  /// The lingering part of a hit with a `C` weapon: half its rated BD at the
  /// same AP. Incendiary gel never drops below 5E/4C.
  factory ContinuousEffect.fromHit(
    Damage hit, {
    required String source,
    required String location,
    required bool battleArmor,
  }) {
    final half = (hit.ratedDamage / 2).ceil();
    return ContinuousEffect(
      kind: hit.incendiary ? ContinuousKind.inferno : ContinuousKind.weapon,
      source: source,
      armorPiercing: hit.incendiary
          ? max(hit.ratedArmorPiercing, 5)
          : hit.ratedArmorPiercing,
      damageType: hit.incendiary ? 'E' : hit.damageType,
      damage: hit.incendiary ? max(half, 4) : half,
      subduing: hit.isSubduing,
      location: location,
      battleArmor: battleArmor,
    );
  }

  const ContinuousEffect.fire({String location = 'Chest'})
    : this(
        kind: ContinuousKind.fire,
        source: 'Fire',
        armorPiercing: 3,
        damageType: 'E',
        damage: 2,
        location: location,
      );

  const ContinuousEffect.inferno({String location = 'Chest'})
    : this(
        kind: ContinuousKind.inferno,
        source: 'Inferno',
        armorPiercing: 5,
        damageType: 'E',
        damage: 4,
        location: location,
      );

  const ContinuousEffect.suffocation()
    : this(
        kind: ContinuousKind.suffocation,
        source: 'Drowning / suffocation',
        damage: 2,
        subduing: true,
      );

  const ContinuousEffect.vacuum()
    : this(kind: ContinuousKind.vacuum, source: 'Vacuum', damage: 5);

  /// Half the poison's Strength for its Duration in turns.
  ContinuousEffect.poison({required int strength, required int duration})
    : this(
        kind: ContinuousKind.poison,
        source: 'Poison',
        damage: (strength / 2).ceil(),
        turns: duration,
      );

  /// Only these still meet armor, and wear it down.
  bool get isStoppedByArmor => switch (kind) {
    ContinuousKind.weapon ||
    ContinuousKind.inferno ||
    ContinuousKind.fire => damageType != 'S',
    _ => false,
  };

  Damage toDamage() => Damage(
    armorPiercing,
    damageType,
    damage,
    subduing ? 'CD' : 'C',
    0,
    0,
    ' ',
    0,
    incendiary: kind == ContinuousKind.inferno || kind == ContinuousKind.fire,
  );

  /// The effect after this End Phase, or `null` when it has run out.
  ContinuousEffect? next() {
    final left = turns == null ? null : turns! - 1;
    if (left != null && left <= 0) return null;
    if (kind == ContinuousKind.weapon && damage <= 1) return null;
    final nextDamage = switch (kind) {
      ContinuousKind.weapon => (damage / 2).ceil(),
      _ => damage,
    };
    return ContinuousEffect(
      kind: kind,
      source: source,
      armorPiercing: armorPiercing,
      damageType: damageType,
      damage: nextDamage,
      subduing: subduing,
      turns: left,
      location: location,
      battleArmor: battleArmor,
    );
  }

  String get summary =>
      '$armorPiercing$damageType/$damage${subduing ? 'CD' : 'C'}'
      '${turns == null ? '' : ', $turns turns left'}';

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'source': source,
    'armorPiercing': armorPiercing,
    'damageType': damageType,
    'damage': damage,
    'subduing': subduing,
    'turns': turns,
    'location': location,
    'battleArmor': battleArmor,
  };

  factory ContinuousEffect.fromJson(Map<String, dynamic> json) =>
      ContinuousEffect(
        kind: ContinuousKind.values.firstWhere(
          (kind) => kind.name == json['kind'],
          orElse: () => ContinuousKind.weapon,
        ),
        source: json['source'] as String? ?? 'Unknown',
        armorPiercing: json['armorPiercing'] as int? ?? 0,
        damageType: json['damageType'] as String? ?? 'S',
        damage: json['damage'] as int? ?? 0,
        subduing: json['subduing'] as bool? ?? false,
        turns: json['turns'] as int?,
        location: json['location'] as String? ?? 'Chest',
        battleArmor: json['battleArmor'] as bool? ?? false,
      );
}
