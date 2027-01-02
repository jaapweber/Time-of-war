import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/widgets/equipment_inventory_widget.dart';

Person _buildTechCharacter() {
  return Person(
    id: 'tech-alex',
    name: 'Alex',
    squad: 'Support Lance',
    attributes: [
      Stat('STR', 5),
      Stat('BOD', 5),
      Stat('DEX', 6),
      Stat('RFL', 5),
      Stat('INT', 6),
      Stat('WIL', 5),
      Stat('CHA', 4),
      Stat('EDG', 4),
    ],
    skills: [],
    armor: [],
    weapons: [],
    equipment: [],
    movement: Movement(
      walk: 10,
      climb: 5,
      crawl: 3,
      run: 20,
      sprint: 40,
      swim: 5,
      evade: 20,
    ),
    condition: Condition(hitPoints: 10),
    isNPC: false,
  );
}

Future<void> _selectCategory(WidgetTester tester, String category) async {
  await tester.tap(find.byType(DropdownButton<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(category).last);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'End-to-End Equipment Inventory: Search, Filter, Add, Consume Uses, Persist & Remove',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final personsNotifier = PersonsNotifier();
      await personsNotifier.resetAllToDefaults();

      final alex = _buildTechCharacter();
      personsNotifier.addPerson(alex);
      final alexIdx = personsNotifier.state.indexWhere((p) => p.id == alex.id);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            personsNotifierProvider.overrideWith((ref) => personsNotifier),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: EquipmentInventoryWidget(personIndex: alexIdx),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // -----------------------------------------------------------------------
      // STEP 1: Verify initial empty inventory state
      // -----------------------------------------------------------------------
      expect(find.text('Carried Gear (0.00 kg)'), findsOneWidget);
      expect(find.text('No equipment carried.'), findsOneWidget);

      // -----------------------------------------------------------------------
      // STEP 2: Open picker, filter by Medical + search, and add Advanced Medical Kit
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Add Gear'));
      await tester.pumpAndSettle();

      await _selectCategory(tester, 'Medical');
      await tester.enterText(find.byType(TextField), 'Advanced');
      await tester.pumpAndSettle();

      expect(find.text('ADVANCED MEDICAL KIT'), findsOneWidget);
      expect(find.text('DELUXE TOOLKIT'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Add').first);
      await tester.pumpAndSettle();

      expect(find.text('Carried Gear (2.00 kg)'), findsOneWidget);
      expect(find.text('ADVANCED MEDICAL KIT'), findsOneWidget);
      expect(find.textContaining('4/4 uses'), findsOneWidget);

      // -----------------------------------------------------------------------
      // STEP 3: Add a non-consumable item (Deluxe Toolkit, 50.0 kg)
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Add Gear'));
      await tester.pumpAndSettle();

      await _selectCategory(tester, 'Repair');
      await tester.tap(find.widgetWithText(FilledButton, 'Add').first);
      await tester.pumpAndSettle();

      expect(find.text('Carried Gear (52.00 kg)'), findsOneWidget);
      expect(find.text('DELUXE TOOLKIT'), findsOneWidget);

      // -----------------------------------------------------------------------
      // STEP 4: Consume uses on Advanced Medical Kit until empty; the item stays and can be restocked
      // -----------------------------------------------------------------------
      personsNotifier.consumeEquipmentUse(
        alexIdx,
        personsNotifier.state[alexIdx].equipment.indexWhere(
          (item) => item.name == 'ADVANCED MEDICAL KIT',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('3/4 uses'), findsOneWidget);

      personsNotifier.consumeEquipmentUse(
        alexIdx,
        personsNotifier.state[alexIdx].equipment.indexWhere(
          (item) => item.name == 'ADVANCED MEDICAL KIT',
        ),
      );
      personsNotifier.consumeEquipmentUse(
        alexIdx,
        personsNotifier.state[alexIdx].equipment.indexWhere(
          (item) => item.name == 'ADVANCED MEDICAL KIT',
        ),
      );
      personsNotifier.consumeEquipmentUse(
        alexIdx,
        personsNotifier.state[alexIdx].equipment.indexWhere(
          (item) => item.name == 'ADVANCED MEDICAL KIT',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ADVANCED MEDICAL KIT (empty)'), findsOneWidget);
      await tester.tap(find.byTooltip('Restock'));
      await tester.pumpAndSettle();
      expect(find.textContaining('4/4 uses'), findsOneWidget);
      await tester.tap(find.byTooltip('Use once'));
      await tester.pumpAndSettle();
      expect(find.textContaining('3/4 uses'), findsOneWidget);
      personsNotifier.removeEquipment(
        alexIdx,
        personsNotifier.state[alexIdx].equipment.indexWhere(
          (item) => item.name == 'ADVANCED MEDICAL KIT',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Carried Gear (50.00 kg)'), findsOneWidget);

      // -----------------------------------------------------------------------
      // STEP 5: Verify persistence across a fresh PersonsNotifier instance
      // -----------------------------------------------------------------------
      final reloadedNotifier = PersonsNotifier();
      await tester.pumpAndSettle();
      final reloadedAlex =
          reloadedNotifier.state.firstWhere((p) => p.id == alex.id);
      expect(reloadedAlex.equipment.length, 1);
      expect(reloadedAlex.equipment.first.name, 'DELUXE TOOLKIT');

      // -----------------------------------------------------------------------
      // STEP 6: Remove remaining item via delete button
      // -----------------------------------------------------------------------
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('Carried Gear (0.00 kg)'), findsOneWidget);
      expect(find.text('No equipment carried.'), findsOneWidget);
      expect(personsNotifier.state[alexIdx].equipment, isEmpty);
    },
  );
}