//import 'package:flutter/material.dart';

class Stat {
  String statName;
  int statValue;

  Stat(this.statName, this.statValue);

  Map toJson() => {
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

  Map toJson() {
    List<Map> attributes = this.attributes.map((i) => i.toJson()).toList();

    return {'attibutes': attributes};
  }

  factory Attributes.fromJson(dynamic json) {
    var tagObjsJson = json['attributes'] as List;
    List<Stat> attributes = tagObjsJson.map((e) => Stat.fromJson(e)).toList();

    return Attributes(attributes);
  }
}

/*
var Attributes = [
  Stat('STR', 5), 
  Stat('BOD', 5), 
  Stat('DEX', 5), 
  Stat('RLF', 5), 
  Stat('INT', 5),
  Stat('WIL', 5), 
  Stat('CHA', 5), 
  Stat('EDG', 5), 
  ];
*/