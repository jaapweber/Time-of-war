// Movement rates & costs p168 Time of War

class Movement {
  int walk; // = STR+ RFL
  int run; // or evade = 10+STR+RFL+Running skill
  int sprint; // = run * 2
  int climb; // = Walk/2.roundup + climb skill
  int crawl; // = Walk/4.roundup
  int swim;
  int evade; // = walk + swim skill
  int? movementPenalty;

  Movement(
      {required this.walk,
      required this.climb,
      required this.crawl,
      required this.run,
      required this.sprint,
      required this.swim,
      required this.evade,
      this.movementPenalty});

  Map toJson() => {
        'walk': walk,
        'climb': climb,
        'crawl': crawl,
        'run': run,
        'sprint': sprint,
        'swim': swim,
        'evade': evade,
        'movementPenalty': movementPenalty
      };

  factory Movement.fromJson(dynamic json) {
    return Movement(
        walk: json['walk'],
        climb: json['climb'],
        crawl: json['crawl'],
        run: json['run'],
        sprint: json['sprint'],
        swim: json['swim'],
        evade: json['evade'],
        movementPenalty: json['movementPenalty']);
  }
}
