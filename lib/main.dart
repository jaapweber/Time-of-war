import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/charSheetEdit.dart';
import 'screens/ranged.dart';
import 'screens/charSheet.dart';
import 'screens/home_screen.dart';
import 'screens/melee.dart';
import 'screens/vehicles.dart';
import 'utils/combat_pair.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Time of War',
      theme: ThemeData(primarySwatch: Colors.amber),
      home: const Home(),
      routes: {
        MeleeSheet.routeName: (context) {
          final pair = CombatPair.from(
            ModalRoute.of(context)?.settings.arguments,
          );
          return MeleeSheet(pair.attacker, defenderIndex: pair.defender);
        },
        RangedCombatFire.routeName: (context) => const RangedCombatFire(),
        CharSheet.routeName: (context) => const CharSheet(),
        CharSheetEdit.routeName: (context) => CharSheetEdit(),
        Home.routeName: (context) => const Home(),
        VehiclesScreen.routeName: (context) => const VehiclesScreen(),
      },
    );
  }
}
