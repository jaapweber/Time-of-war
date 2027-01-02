import '../utils/json_validation.dart';
import 'continuous_effect.dart';

enum Encumberance {
  normal,
  encumbered,
  veryEncumbered,
  overloaded;

  String toJson() => name;
  static Encumberance fromJson(String json) => values.byName(json);
}

class Condition {
  int hitPoints;
  int damageReceived;
  int fatigue;
  int burnedEdge;
  bool stunned;
  bool unconscious;
  bool unconsciousCheck;
  bool bleedingCheck;
  bool knockDown;
  bool knockDownCheck;
  bool bleeding;
  bool evading;
  bool walking;
  bool running;
  bool jumping;
  bool gliding;
  bool crawling;
  bool flying;
  bool immobile;
  bool prone;
  bool surpised;
  Encumberance? encumberance = Encumberance.normal;

  /// The player picked [encumberance]; otherwise it follows from the weight.
  bool manualEncumbrance;
  int leftHandModifier;
  int rightHandModifier;
  int leftArmModifier;
  int rightArmModifier;
  bool poorHearing;
  bool poorVision;
  List<String>? wounds = [];

  /// Lingering damage for the End Phase (pp. 180-181); bleeding is separate.
  List<ContinuousEffect> continuousEffects;

  Condition({
    required this.hitPoints,
    this.damageReceived = 0,
    this.fatigue = 0,
    this.burnedEdge = 0,
    this.stunned = false,
    this.unconscious = false,
    this.bleeding = false,
    this.encumberance = Encumberance.normal,
    bool? manualEncumbrance,
    this.evading = false,
    this.walking = false,
    this.running = false,
    this.jumping = false,
    this.gliding = false,
    this.crawling = false,
    this.flying = false,
    this.immobile = false,
    this.prone = false,
    this.surpised = false,
    this.leftArmModifier = 0,
    this.rightArmModifier = 0,
    this.leftHandModifier = 0,
    this.rightHandModifier = 0,
    this.bleedingCheck = false,
    this.unconsciousCheck = false,
    this.knockDown = false,
    this.knockDownCheck = false,
    this.poorHearing = false,
    this.poorVision = false,
    List<String>? wounds,
    List<ContinuousEffect>? continuousEffects,
  }) : manualEncumbrance =
           manualEncumbrance ??
           (encumberance ?? Encumberance.normal) != Encumberance.normal,
       wounds = wounds ?? <String>[],
       continuousEffects = continuousEffects ?? <ContinuousEffect>[];

  Map<String, dynamic> toJson() {
    return {
      'hitPoints': hitPoints,
      'damageReceived': damageReceived,
      'fatigue': fatigue,
      'burnedEdge': burnedEdge,
      'stunned': stunned,
      'unconscious': unconscious,
      'bleeding': bleeding,
      'encumberance': encumberance?.name,
      'manualEncumbrance': manualEncumbrance,
      'evading': evading,
      'walking': walking,
      'running': running,
      'jumping': jumping,
      'gliding': gliding,
      'crawling': crawling,
      'flying': flying,
      'immobile': immobile,
      'prone': prone,
      'surpised': surpised,
      'leftArmModifier': leftArmModifier,
      'rightArmModifier': rightArmModifier,
      'leftHandModifier': leftHandModifier,
      'rightHandModifier': rightHandModifier,
      'bleedingCheck': bleedingCheck,
      'unconsciousCheck': unconsciousCheck,
      'knockDown': knockDown,
      'knockDownCheck': knockDownCheck,
      'wounds': wounds,
      'poorHearing': poorHearing,
      'poorVision': poorVision,
      'continuousEffects': [
        for (final effect in continuousEffects) effect.toJson(),
      ],
    };
  }

  factory Condition.fromJson(dynamic input) {
    final json = requireJsonObject(input, 'condition');

    return Condition(
      hitPoints: json['hitPoints'],
      damageReceived: json['damageReceived'],
      fatigue: json['fatigue'],
      burnedEdge: json['burnedEdge'] ?? 0,
      stunned: (json['stunned'] as bool?) ?? false,
      unconscious: (json['unconscious'] as bool?) ?? false,
      bleeding: (json['bleeding'] as bool?) ?? false,
      encumberance: json['encumberance'] == null
          ? Encumberance.normal
          : requireJsonEnum<Encumberance>(
              json,
              'encumberance',
              Encumberance.values,
              (Encumberance value) => value.name,
            ),
      manualEncumbrance: json['manualEncumbrance'] as bool?,
      evading: (json['evading'] as bool?) ?? false,
      running: (json['running'] as bool?) ?? false,
      walking: (json['walking'] as bool?) ?? false,
      jumping: (json['jumping'] as bool?) ?? false,
      gliding: (json['gliding'] as bool?) ?? false,
      crawling: (json['crawling'] as bool?) ?? false,
      flying: (json['flying'] as bool?) ?? false,
      immobile: (json['immobile'] as bool?) ?? false,
      prone: (json['prone'] as bool?) ?? false,
      surpised: (json['surpised'] as bool?) ?? false,
      leftArmModifier: json['leftArmModifier'],
      rightArmModifier: json['rightArmModifier'],
      leftHandModifier: json['leftHandModifier'],
      rightHandModifier: json['rightHandModifier'],
      bleedingCheck: (json['bleedingCheck'] as bool?) ?? false,
      unconsciousCheck: (json['unconsciousCheck'] as bool?) ?? false,
      knockDown: (json['knockDown'] as bool?) ?? false,
      knockDownCheck: (json['knockDownCheck'] as bool?) ?? false,
      wounds: json['wounds'] != null ? List<String>.from(json['wounds']) : [],
      poorHearing: (json['poorHearing'] as bool?) ?? false,
      poorVision: (json['poorVision'] as bool?) ?? false,
      continuousEffects: [
        for (final effect in (json['continuousEffects'] as List?) ?? const [])
          ContinuousEffect.fromJson(Map<String, dynamic>.from(effect as Map)),
      ],
    );
  }
}
