import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/person.dart';
import 'repository_exception.dart';

/// Where characters are kept. See `docs/architecture.md`.
abstract interface class PersonRepository {
  /// All characters in display order, or `null` when nothing was ever saved.
  /// Throws a [RepositoryException] when the data cannot be read.
  Future<List<Person>?> loadAll();

  /// Adds or updates one character, by [Person.id].
  Future<void> save(Person person);

  Future<void> delete(String personId);

  Future<void> saveOrder(List<String> personIds);

  /// Replaces everything, for a reset.
  Future<void> replaceAll(List<Person> persons);

  /// Changes from other devices. Locally an empty stream.
  Stream<List<Person>> watchRemote();
}

/// Characters as one JSON list in SharedPreferences.
class LocalPersonRepository implements PersonRepository {
  static const storageKey = 'time_of_war_characters_v1';

  /// Unreadable data is moved here before a reset.
  static const backupKey = 'time_of_war_characters_v1_unreadable';

  List<Map<String, dynamic>>? _cache;

  @override
  Future<List<Person>?> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final items = [
        for (final item in jsonDecode(raw) as List)
          Map<String, dynamic>.from(item as Map),
      ];
      final persons = [for (final item in items) Person.fromJson(item)];
      _cache = items;
      return persons;
    } catch (error) {
      throw RepositoryException('The saved characters cannot be read.', error);
    }
  }

  Future<void> _update(
    void Function(List<Map<String, dynamic>> items) change,
  ) async {
    if (_cache == null) await loadAll();
    final items = _cache ??= [];
    change(items);
    await _write();
  }

  Future<void> _write() async {
    final encoded = jsonEncode(_cache);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, encoded);
  }

  static Map<String, dynamic> _encode(Person person) =>
      Map<String, dynamic>.from(
        jsonDecode(jsonEncode(person.toJson())) as Map,
      );

  @override
  Future<void> save(Person person) {
    final json = _encode(person);
    return _update((items) {
      final index = items.indexWhere((item) => item['id'] == person.id);
      index == -1 ? items.add(json) : items[index] = json;
    });
  }

  @override
  Future<void> delete(String personId) => _update(
    (items) => items.removeWhere((item) => item['id'] == personId),
  );

  @override
  Future<void> saveOrder(List<String> personIds) => _update((items) {
    final order = {for (final (index, id) in personIds.indexed) id: index};
    items.sort(
      (a, b) => (order[a['id']] ?? items.length).compareTo(
        order[b['id']] ?? items.length,
      ),
    );
  });

  @override
  Future<void> replaceAll(List<Person> persons) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (_cache == null && raw != null && raw.isNotEmpty) {
      try {
        await loadAll();
      } on RepositoryException {
        await prefs.setString(backupKey, raw);
      }
    }
    _cache = [for (final person in persons) _encode(person)];
    await _write();
  }

  @override
  Stream<List<Person>> watchRemote() => const Stream.empty();
}

final personRepositoryProvider = Provider<PersonRepository>(
  (ref) => LocalPersonRepository(),
);
