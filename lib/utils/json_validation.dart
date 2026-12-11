Map<String, dynamic> requireJsonObject(dynamic value, String fieldName) {
  if (value is! Map) {
    throw FormatException('$fieldName must be a JSON object.');
  }

  try {
    return Map<String, dynamic>.from(value);
  } on TypeError {
    throw FormatException('$fieldName must use string keys.');
  }
}

List<dynamic> requireJsonList(Map<String, dynamic> json, String fieldName) {
  final value = json[fieldName];

  if (value is! List) {
    throw FormatException('$fieldName must be a JSON array.');
  }

  return value;
}

String requireJsonString(Map<String, dynamic> json, String fieldName) {
  final value = json[fieldName];

  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$fieldName must be a non-empty string.');
  }

  return value;
}

T requireJsonEnum<T>(
  Map<String, dynamic> json,
  String fieldName,
  List<T> values,
  String Function(T value) enumName,
) {
  final value = json[fieldName];

  if (value is! String) {
    throw FormatException('$fieldName must be a string.');
  }

  for (final enumValue in values) {
    if (enumName(enumValue) == value) {
      return enumValue;
    }
  }

  throw FormatException('$fieldName has an invalid value: $value.');
}
