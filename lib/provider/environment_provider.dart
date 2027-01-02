import 'package:flutter_riverpod/legacy.dart';

import '../models/armor.dart';
import '../repositories/environment_repository.dart';
import '../repositories/repository_exception.dart';

/// Shared barriers that any character can take cover behind.
class EnvironmentNotifier extends StateNotifier<List<Armor>> {
  final EnvironmentRepository _repository;

  EnvironmentNotifier([EnvironmentRepository? repository])
    : _repository = repository ?? LocalEnvironmentRepository(),
      super([]) {
    _load();
  }

  Future<void> _load() async {
    final List<Armor> saved;
    try {
      saved = await _repository.loadBarriers();
    } on RepositoryException {
      return;
    }
    if (!mounted) return;
    final added = {for (final barrier in state) barrier.id};
    state = [
      ...state,
      for (final barrier in saved)
        if (!added.contains(barrier.id)) barrier,
    ];
  }

  void addBarrier(Armor armor) {
    state = [armor, ...state];
    _save(armor);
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
    _save(state[index]);
  }

  void removeBarrierById(String barrierId) {
    state = state.where((barrier) => barrier.id != barrierId).toList();
    _ignoreUnreadable(_repository.deleteBarrier(barrierId));
  }

  void _save(Armor barrier) =>
      _ignoreUnreadable(_repository.saveBarrier(barrier));

  /// Unreadable data stays as it is; the barriers then live in memory only.
  Future<void> _ignoreUnreadable(Future<void> action) async {
    try {
      await action;
    } on RepositoryException {
      return;
    }
  }
}

final environmentNotifierProvider =
    StateNotifierProvider<EnvironmentNotifier, List<Armor>>(
      (ref) => EnvironmentNotifier(ref.watch(environmentRepositoryProvider)),
    );
