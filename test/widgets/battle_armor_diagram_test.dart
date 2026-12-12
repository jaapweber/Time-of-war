import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/widgets/battleArmorDiagram.dart';

void main() {
  testWidgets('battle armor diagram loads its image asset', (tester) async {
    final battleArmor = BattleArmor(
      name: 'Test Battle Armor',
      armor: createBattleArmorLocations(
        integrity: 8,
        melee: 7,
        bal: 7,
        energy: 6,
        explosive: 6,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: BattleArmorDiagram(battleArmor, 0)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
