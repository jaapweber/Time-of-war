// Archetypes toevoegen

// ignore_for_file: avoid_types_as_parameter_names

import 'dart:math';

//import 'package:time_of_war/archetypes/Riker.dart';

import '../archetypes/Shugs.dart';
import '../archetypes/chris.dart';
import '../archetypes/farid.dart';
import '../archetypes/grim.dart';
import '../archetypes/julie.dart';
import '../archetypes/mechwarriorData.dart';
import '../archetypes/mono.dart';
import '../archetypes/tankerData.dart';
import '../archetypes/nico.dart';
import '../archetypes/Sako.dart';
import '../archetypes/Reinhardt.dart';
import '../archetypes/baseGuard.dart';
import '../archetypes/elemental.dart';
import '../archetypes/operator.dart';

import '../models/traits.dart';
import '../models/person.dart';
import '../models/condition.dart';
import '../models/movement.dart';
import '../models/attributes.dart';
import '../models/skills.dart';

Skill addSkillLevel(Skill skill, int level) {
  skill.skillLevel = level;
  return skill;
}

List<Stat> setAttributes(
  int str,
  int bod,
  int dex,
  int rfl,
  int int,
  int wil,
  int cha,
  int edg,
) {
  List<Stat> list = [
    Stat('STR', str),
    Stat('BOD', bod),
    Stat('DEX', dex),
    Stat('RFL', rfl),
    Stat('INT', int),
    Stat('WIL', wil),
    Stat('CHA', cha),
    Stat('EDG', edg),
  ];
  return list;
}

Movement setMovement({
  required int str,
  required int rfl,
  int? running,
  int? swim,
  int? climb,
  int? movementPenalty,
}) {
  int runskill;
  int swimskill;
  int climbskill;
  int penalty = 0;

  (movementPenalty == null) ? penalty = 0 : penalty = movementPenalty;
  (running == null) ? runskill = 0 : runskill = running;

  int walk = max(str + rfl - penalty, 0);
  int run = 10 + walk + runskill;
  int sprint = run * 2; // Gives fatigue each turn
  (climb != null)
      ? climbskill = (walk / 2).ceil() + climb
      : climbskill = (((walk / 2).ceil()) / 2).floor();
  int crawl = (walk / 4).ceil();
  int evade = run;
  (swim != null)
      ? swimskill = max((walk / 2).ceil() + swim - penalty, 0)
      : swimskill = max((((walk / 2).ceil()) / 2).floor() - penalty, 0);

  Movement move = Movement(
    walk: walk,
    run: run,
    sprint: sprint,
    climb: climbskill,
    crawl: crawl,
    evade: evade,
    swim: swimskill,
  );
  return move;
}

Condition setCondition({required int bdy}) {
  Condition c = Condition(hitPoints: bdy * 2);
  return c;
}

Trait setTrait(String name, int? value, String? desc) {
  Trait t = Trait(traitName: name, traitValue: value, traitDesc: desc);
  return t;
}

List<Person> archetypes = [
  mechwarrior,
  tanker,
  //mechwarrior2,
  shugs,
  rein,
  momo,
  grim,
  julie,
  chris,
  farid,
  nico,
  sako,
  elemental1,
  guard1,
  operator1,
];
