import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/provider/environment_provider.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/widgets/cover_barrier_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shared barrier integrity updates for all linked defenders', (
    tester,
  ) async {
    final environment = EnvironmentNotifier();
    final barrier = Armor(
      id: 'shared-wall',
      name: 'Brick Wall',
      coverLevel: 'heavy',
      melee: 5,
      ballistic: 5,
      energy: 5,
      explosive: 5,
      type: 'Barrier',
      integrity: 10,
      maxIntegrity: 10,
    );
    environment.addBarrier(barrier);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          EnvironmentNotifierProvider.overrideWith((ref) => environment),
        ],
        child: MaterialApp(
          home: Scaffold(body: CoverBarrierDialog(defenderIndex: 0)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Brick Wall'), findsOneWidget);
    await tester.tap(
      find.widgetWithText(FilledButton, 'Hide Behind This Cover'),
    );
    await tester.pumpAndSettle();

    environment.damageBarrier('shared-wall', 3);
    expect(environment.state.first.integrity, 7);
  });

  testWidgets('cover dialog uses preset and pre-damaged integrity', (
    tester,
  ) async {
    final environment = EnvironmentNotifier();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          EnvironmentNotifierProvider.overrideWith((ref) => environment),
          personsNotifierProvider.overrideWith((ref) => PersonsNotifier()),
        ],
        child: MaterialApp(
          home: Scaffold(body: CoverBarrierDialog(defenderIndex: 0)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Safety Glass / Residential Wall'));
    await tester.pump();
    expect(find.text('2'), findsWidgets);
  });
}
