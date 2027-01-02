import 'package:flutter_riverpod/legacy.dart';

import '../models/armor.dart';

/// Shared barriers that any character can take cover behind.
class EnvironmentNotifier extends StateNotifier<List<Armor>> {
  EnvironmentNotifier() : super([]);

  void addBarrier(Armor armor) {
    state = [armor, ...state];
  }

  void damageBarrier(String barrierId, int integrityLoss) {
    final index = state.indexWhere((barrier) => barrier.id == barrierId);
    if (index == -1) return;
    final current = state[index].integrity ?? 0;
    setBarrierIntegrity(barrierId, current - integrityLoss);
  }

  void setBarrierIntegrity(String barrierId, int newIntegrity) {
    final index = state.indexWhere((barrier) => barrier.id == barrierId);
    if (index == -1) return;
    state = [...state]
      ..[index].integrity = newIntegrity.clamp(0, 1 << 30).toInt();
  }

  void removeBarrierById(String barrierId) {
    state = state.where((barrier) => barrier.id != barrierId).toList();
  }
}

final environmentNotifierProvider =
    StateNotifierProvider<EnvironmentNotifier, List<Armor>>((ref) {
      return EnvironmentNotifier();
    });
