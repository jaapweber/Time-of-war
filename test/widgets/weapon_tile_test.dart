import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timeofwar/widgets/weaponDataTile.dart';

import '../support/characters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // DEX 7 and RFL 5: Basic links DEX only, Advanced links DEX and RFL against
  // the higher target number (pp. 141-142).
  for (final (level, rfl, roll) in [
    (3, 7, '+4 · TN 7'),
    (4, 7, '+6 · TN 8'),
  ]) {
    for (final compact in [false, true]) {
      testWidgets('level $level shows $roll (compact: $compact)', (
        tester,
      ) async {
        await pumpWithCharacters(
          tester,
          [
            character(
              'Alpha',
              scores: {'DEX': 7, 'RFL': rfl},
              skills: [skill('Melee Weapons', level)],
              weapons: [sword()],
            ),
          ],
          Scaffold(
            body: Row(
              children: [WeaponDataTile(personIndex: 0, compact: compact)],
            ),
          ),
        );
        expect(find.text(roll), findsOneWidget);
        expect(find.text('2M/2'), findsOneWidget);
        expect(find.text('Melee'), findsOneWidget);
      });
    }
  }
}
