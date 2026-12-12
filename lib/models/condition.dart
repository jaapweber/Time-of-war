import '../utils/json_validation.dart';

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
  int leftHandModifier;
  int rightHandModifier;
  int leftArmModifier;
  int rightArmModifier;
  List<String>? wounds = [];

  Condition({
    required this.hitPoints,
    this.damageReceived = 0,
    this.fatigue = 0,
    this.burnedEdge = 0,
    this.stunned = false,
    this.unconscious = false,
    this.bleeding = false,
    this.encumberance = Encumberance.normal,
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
    List<String>? wounds,
  }) : wounds = wounds ?? <String>[];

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
    };
  }

  factory Condition.fromJson(dynamic input) {
    final json = requireJsonObject(input, 'condition');

    return Condition(
      hitPoints: json['hitPoints'],
      damageReceived: json['damageReceived'],
      fatigue: json['fatigue'],
      burnedEdge: json['burnedEdge'] ?? 0,
      stunned: json['stunned'],
      unconscious: json['unconscious'],
      bleeding: json['bleeding'],
      encumberance: json['encumberance'] == null
          ? Encumberance.normal
          : requireJsonEnum<Encumberance>(
              json,
              'encumberance',
              Encumberance.values,
              (Encumberance value) => value.name,
            ),
      evading: json['evading'],
      running: json['running'],
      walking: json['walking'],
      jumping: json['jumping'],
      gliding: json['gliding'],
      crawling: json['crawling'],
      flying: json['flying'],
      immobile: json['immobile'],
      prone: json['prone'],
      surpised: json['surpised'],
      leftArmModifier: json['leftArmModifier'],
      rightArmModifier: json['rightArmModifier'],
      leftHandModifier: json['leftHandModifier'],
      rightHandModifier: json['rightHandModifier'],
      bleedingCheck: json['bleedingCheck'],
      unconsciousCheck: json['unconsciousCheck'],
      knockDown: json['knockDown'],
      knockDownCheck: json['knockDownCheck'],
      wounds: json['wounds'] != null ? List<String>.from(json['wounds']) : [],
    );
  }
}
