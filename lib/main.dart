import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/charSheetEdit.dart';
import 'screens/ranged.dart';
import 'screens/calculator.dart';
import 'screens/damage.dart';
import 'screens/charSheet.dart';
import 'screens/home_screen.dart';
import 'screens/melee.dart';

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
      theme: ThemeData(
        primarySwatch: Colors.amber,
      ),
      home: const Home(),
      routes: {
        MeleeSheet.routeName: (context) =>
            MeleeSheet(ModalRoute.of(context)!.settings.arguments as int),
        RangedCombatFire.routeName: (context) => const RangedCombatFire(),
        TakeDamage.routeName: (context) =>
            TakeDamage(ModalRoute.of(context)!.settings.arguments as int),
        CharSheet.routeName: (context) => const CharSheet(),
        CharSheetEdit.routeName: (context) => CharSheetEdit(),
        Home.routeName: (context) => const Home(),
        RangedDamageCalculator.routeName: (context) =>
            const RangedDamageCalculator(),
      },
    );
  }
}