class Stat {
  String statName;
  int statValue;

  Stat(this.statName, this.statValue);

  Map<String, dynamic> toJson() => {
    'statName': statName,
    'statValue': statValue,
  };

  factory Stat.fromJson(dynamic json) {
    return Stat(json['statName'], json['statValue']);
  }
}

class Attributes {
  List<Stat> attributes;

  Attributes(this.attributes);

  Map<String, dynamic> toJson() {
    List<dynamic> attributes = this.attributes.map((i) => i.toJson()).toList();

    return {'attributes': attributes};
  }

  factory Attributes.fromJson(dynamic json) {
    var tagObjsJson = json['attributes'] as List;
    List<Stat> attributes = tagObjsJson.map((e) => Stat.fromJson(e)).toList();

    return Attributes(attributes);
  }
}
