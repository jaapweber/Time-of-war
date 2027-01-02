import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

import '../models/vehicle.dart';
import '../repositories/repository_exception.dart';
import '../repositories/vehicle_repository.dart';

class VehiclesNotifier extends StateNotifier<List<Vehicle>> {
  final VehicleRepository _repository;
  bool _readable = true;

  VehiclesNotifier(this._repository) : super([]) {
    _load();
  }

  Future<void> _load() async {
    try {
      final saved = await _repository.loadAll();
      if (mounted) state = [...saved, ...state];
    } on RepositoryException {
      _readable = false;
    }
  }

  void _set(List<Vehicle> vehicles) {
    state = vehicles;
    if (_readable) _repository.saveAll(vehicles);
  }

  void add(Vehicle vehicle) =>
      _set([...state, vehicle.withId(const Uuid().v4())]);

  void update(Vehicle vehicle) => _set([
    for (final known in state) known.id == vehicle.id ? vehicle : known,
  ]);

  void remove(String id) => _set([
    for (final known in state)
      if (known.id != id) known,
  ]);
}

final vehiclesProvider =
    StateNotifierProvider<VehiclesNotifier, List<Vehicle>>(
      (ref) => VehiclesNotifier(ref.watch(vehicleRepositoryProvider)),
    );
