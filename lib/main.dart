import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:time_of_war/screens/charSheetEdit.dart';
import 'package:time_of_war/screens/ranged.dart';
import 'package:time_of_war/screens/calculator.dart';
import 'screens/damage.dart';
import '../screens/charSheet.dart';
import '../screens/home_screen.dart';
import '../screens/melee.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Time of War',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: 'Character selection'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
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
        MeleeSheet.routeName: (context) => MeleeSheet(ModalRoute.of(context)!.settings.arguments as int),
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
