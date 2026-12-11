class Trait {
  String traitName;
  int? traitValue;
  String? traitDesc;

  Trait({required this.traitName, this.traitValue, this.traitDesc});

  Map toJson() => {
        'traitName': traitName,
        'traitValue': traitValue,
        'traitDesc': traitDesc,
      };

  factory Trait.fromJson(dynamic json) {
    return Trait(
      traitName: json['traitName'],
      traitValue: json['traitValue'],
      traitDesc: json['traitDesc'],
    );
  }
}
