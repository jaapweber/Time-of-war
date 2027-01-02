import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/armor.dart';
import 'repository_exception.dart';

/// Where the shared barriers are kept. See `docs/architecture.md`.
abstract interface class EnvironmentRepository {
  Future<List<Armor>> loadBarriers();
  Future<void> saveBarrier(Armor barrier);
  Future<void> deleteBarrier(String barrierId);
  Stream<List<Armor>> watchRemote();
}

class LocalEnvironmentRepository implements EnvironmentRepository {
  static const storageKey = 'time_of_war_barriers_v1';

  List<Map<String, dynamic>>? _cache;

  @override
  Future<List<Armor>> loadBarriers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final items = [
        for (final item in jsonDecode(raw) as List)
          Map<String, dynamic>.from(item as Map),
      ];
      final barriers = [for (final item in items) Armor.fromJson(item)];
      _cache = items;
      return barriers;
    } catch (error) {
      throw RepositoryException('The saved barriers cannot be read.', error);
    }
  }

  Future<void> _update(
    void Function(List<Map<String, dynamic>> items) change,
  ) async {
    if (_cache == null) await loadBarriers();
    final items = _cache ??= [];
    change(items);
    final encoded = jsonEncode(items);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, encoded);
  }

  @override
  Future<void> saveBarrier(Armor barrier) {
    final json = Map<String, dynamic>.from(
      jsonDecode(jsonEncode(barrier.toJson())) as Map,
    );
    return _update((items) {
      final index = items.indexWhere((item) => item['id'] == barrier.id);
      index == -1 ? items.insert(0, json) : items[index] = json;
    });
  }

  @override
  Future<void> deleteBarrier(String barrierId) => _update(
    (items) => items.removeWhere((item) => item['id'] == barrierId),
  );

  @override
  Stream<List<Armor>> watchRemote() => const Stream.empty();
}

final environmentRepositoryProvider = Provider<EnvironmentRepository>(
  (ref) => LocalEnvironmentRepository(),
);
