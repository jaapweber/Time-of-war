import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Optional rules the group has switched on. All are off by default.
class HouseRules {
  /// A melee hit with a Net MoS of 3 or more may knock down (pp. 180, 192).
  final bool meleeKnockdown;

  const HouseRules({this.meleeKnockdown = false});
}

class HouseRulesNotifier extends StateNotifier<HouseRules> {
  static const _knockdownKey = 'time_of_war_rule_melee_knockdown';

  HouseRulesNotifier() : super(const HouseRules()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    state = HouseRules(meleeKnockdown: prefs.getBool(_knockdownKey) ?? false);
  }

  Future<void> setMeleeKnockdown(bool value) async {
    state = HouseRules(meleeKnockdown: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_knockdownKey, value);
  }
}

final houseRulesProvider =
    StateNotifierProvider<HouseRulesNotifier, HouseRules>(
      (ref) => HouseRulesNotifier(),
    );
