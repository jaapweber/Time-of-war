import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/vehicle.dart';
import 'repository_exception.dart';

abstract interface class VehicleRepository {
  Future<List<Vehicle>> loadAll();
  Future<void> saveAll(List<Vehicle> vehicles);
}

class LocalVehicleRepository implements VehicleRepository {
  static const storageKey = 'time_of_war_vehicles_v1';

  @override
  Future<List<Vehicle>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          Vehicle.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } catch (error) {
      throw RepositoryException('The saved vehicles cannot be read.', error);
    }
  }

  @override
  Future<void> saveAll(List<Vehicle> vehicles) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode([for (final vehicle in vehicles) vehicle.toJson()]),
    );
  }
}

final vehicleRepositoryProvider = Provider<VehicleRepository>(
  (ref) => LocalVehicleRepository(),
);
