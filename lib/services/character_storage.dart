import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/person.dart';
import '../data/archetypes.dart';

class CharacterStorageService {
  static const _storageKey = 'time_of_war_characters_v1';

  Future<List<Person>> loadCharacters() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_storageKey);

    if (rawJson == null || rawJson.isEmpty) {
      final defaults = [...archetypes];
      await saveCharacters(defaults);
      return defaults;
    }

    try {
      final List<dynamic> decodedList = jsonDecode(rawJson);
      return decodedList.map((item) => Person.fromJson(item)).toList();
    } catch (_) {
      final defaults = [...archetypes];
      await saveCharacters(defaults);
      return defaults;
    }
  }

  Future<void> saveCharacters(List<Person> characters) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(characters.map((p) => p.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<List<Person>> resetToDefaults() async {
    final defaults = [...archetypes];
    await saveCharacters(defaults);
    return defaults;
  }
}