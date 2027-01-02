import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timeofwar/data/equipment.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/vehicles.dart';
import 'package:timeofwar/widgets/action_check_dialog.dart';
import 'package:timeofwar/widgets/encumbrance_dropdown.dart';
import 'package:timeofwar/widgets/medical_treatment_dialog.dart';

import '../support/characters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  EquipmentItem medkit(int left) =>
      listOfEquipment
          .firstWhere((item) => item.name == 'ADVANCED MEDICAL KIT')
          .createInventoryCopy()
        ..remainingUses = left;

  testWidgets('a treatment uses up one from the kit (#4)', (tester) async {
    final container = await pumpWithCharacters(tester, [
      character('Alpha')..condition.bleeding = true,
      character('Medic')..equipment = [medkit(1)],
    ], const Scaffold(body: MedicalTreatmentDialog(patientIndex: 0)));
    int? left() =>
        container.read(personsNotifierProvider)[1].equipment.single.remainingUses;

    expect(find.text('ADVANCED MEDICAL KIT (Medic), 1 left'), findsOneWidget);
    await tapOn(tester, find.text('12'));
    await tester.tap(find.text('Apply Result'));
    await tester.pump();
    expect(left(), 0);

    container.read(personsNotifierProvider.notifier).consumeEquipmentUse(1, 0);
    expect(left(), 0); // never below zero
  });

  testWidgets('an empty kit cannot be chosen (#4)', (tester) async {
    await pumpWithCharacters(tester, [
      character('Alpha'),
      character('Medic')..equipment = [medkit(0)],
    ], const Scaffold(body: MedicalTreatmentDialog(patientIndex: 0)));
    expect(find.text('Nothing'), findsOneWidget);
    await tapOn(tester, find.text('Nothing'));
    final item = tester.widget<DropdownMenuItem<(int, int)?>>(
      find
          .ancestor(
            of: find.text('ADVANCED MEDICAL KIT (Medic), empty').last,
            matching: find.byType(DropdownMenuItem<(int, int)?>),
          )
          .first,
    );
    expect(item.enabled, isFalse);
  });

  testWidgets('one item counts in an Action Check (#9)', (tester) async {
    await pumpWithCharacters(
      tester,
      [
        character('Alpha')..equipment = [medkit(3)],
      ],
      Scaffold(
        body: ActionCheckDialog(personIndex: 0, skill: skill('MedTech', 3)),
      ),
    );
    expect(find.text('Need 4+ on 2D6'), findsOneWidget);
    await tapOn(tester, find.text('ADVANCED MEDICAL KIT (+2)'));
    expect(find.text('Need 3+ on 2D6'), findsOneWidget);
    expect(find.textContaining('Gear: ADVANCED MEDICAL KIT'), findsOneWidget);
  });

  testWidgets('encumbrance follows the weight until picked (#32)', (
    tester,
  ) async {
    final container = await pumpWithCharacters(tester, [
      character('Alpha')
        ..weapons = [sword()] // no mass
        ..equipment = [
          EquipmentItem(
            name: 'Safe',
            category: 'Misc',
            subcategory: '',
            ratings: '',
            cost: 0,
            massKg: 31,
            notes: '',
          ),
        ],
    ], const Scaffold(body: EncumbranceDropdown(personIndex: 0)));
    expect(find.text('By weight: Encumbered (-1)'), findsOneWidget);
    expect(find.text('31.0 kg, without 1 of unknown weight'), findsOneWidget);

    await tapOn(tester, find.text('By weight: Encumbered (-1)'));
    await tapOn(tester, find.text('Overloaded (-3)').last);
    final condition = container.read(personsNotifierProvider).first.condition;
    expect(condition.manualEncumbrance, isTrue);
    expect(find.text('Overloaded (-3)'), findsOneWidget);
  });

  testWidgets('add a vehicle, hit it and keep the damage (#33)', (
    tester,
  ) async {
    await pumpWithCharacters(tester, [
      character('Alpha'),
    ], const VehiclesScreen());
    await tapOn(tester, find.text('Add vehicle'));
    await tapOn(tester, find.text('Crimson Streak Hover Racer'));
    expect(find.text('Front 2/2'), findsOneWidget);
    expect(find.textContaining('Rotor'), findsNothing);

    await tapOn(tester, find.text('Rear 1/1'));
    for (int i = 0; i < 4; i++) {
      await tapOn(tester, find.byTooltip('More AP'));
    }
    await tapOn(tester, find.text('Apply hit')); // 8B/5 on BAR 8: 0.6 is 1
    expect(find.text('Rear 0/1'), findsOneWidget);
    expect(find.textContaining('armor is breached'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Repair all armor'));
    expect(find.text('Rear 1/1'), findsOneWidget);
  });
}
