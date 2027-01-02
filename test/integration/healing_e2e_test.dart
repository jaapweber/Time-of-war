import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/widgets/combatDataWidget.dart';
import 'package:timeofwar/widgets/medical_treatment_dialog.dart';

Person _buildPatientCharles() {
  return Person(
    id: 'charles-patient',
    name: 'Charles',
    squad: 'Recon Lance',
    attributes: [
      Stat('STR', 5),
      Stat('BOD', 6), // Damage capacity = 12; 7 damage -> -3 Base Injury Mod
      Stat('DEX', 6),
      Stat('RFL', 6),
      Stat('INT', 5),
      Stat('WIL', 5), // Fatigue capacity = 10
      Stat('CHA', 4),
      Stat('EDG', 4),
    ],
    skills: [],
    armor: [],
    weapons: [],
    movement: Movement(
      walk: 11,
      climb: 6,
      crawl: 3,
      run: 21,
      sprint: 42,
      swim: 6,
      evade: 21,
    ),
    condition: Condition(
      hitPoints: 12,
      damageReceived: 7, // > 50% and <= 75% of 12 -> -3 Base Injury Mod
      fatigue: 5,
      stunned: true,
      bleeding: true,
      poorVision: true, // Temporary sensory condition from Head hit
      wounds: ['Abdomen'],
    ),
    isNPC: false,
  );
}

Person _buildMedicDoctor() {
  return Person(
    id: 'doc-vance',
    name: 'Dr. Vance',
    squad: 'Medical Corps',
    attributes: [
      Stat('STR', 4),
      Stat('BOD', 5),
      Stat('DEX', 7), // +1 Link for Surgery (INT + DEX)
      Stat('RFL', 5),
      Stat('INT', 7), // +1 Link for MedTech (INT) and Surgery (INT + DEX)
      Stat('WIL', 6),
      Stat('CHA', 5),
      Stat('EDG', 4),
    ],
    skills: [
      Skill(
        skillName: 'MedTech',
        skillLevel: 5,
        link1: 'INT',
        targetNumber: 7,
        complexity: 'SB',
      ),
      Skill(
        skillName: 'Surgery',
        skillLevel: 6,
        link1: 'INT',
        link2: 'DEX',
        targetNumber: 9,
        complexity: 'SA',
      ),
    ],
    armor: [],
    weapons: [],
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

Future<void> _selectDropdownItem<T>(
  WidgetTester tester,
  Finder dropdownFinder,
  Finder itemTextFinder,
) async {
  await tester.ensureVisible(dropdownFinder);
  await tester.pumpAndSettle();
  await tester.tap(dropdownFinder);
  await tester.pumpAndSettle();
  await tester.tap(itemTextFinder.last);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'End-to-End Healing: Bleeding Tick, Stimpatch, Stabilization, Surgery & Full Heal',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final personsNotifier = PersonsNotifier();
      await personsNotifier.resetAllToDefaults();

      final charles = _buildPatientCharles();
      final doc = _buildMedicDoctor();
      personsNotifier.addPerson(charles);
      personsNotifier.addPerson(doc);

      final charlesIdx =
          personsNotifier.state.indexWhere((p) => p.id == charles.id);
      final docIdx = personsNotifier.state.indexWhere((p) => p.id == doc.id);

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
                child: CombatDataWidget(personIndex: charlesIdx),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify initial wounded, stunned, bleeding, and temporary Poor Vision state
      expect(personsNotifier.state[charlesIdx].condition.stunned, isTrue);
      expect(personsNotifier.state[charlesIdx].condition.bleeding, isTrue);
      expect(personsNotifier.state[charlesIdx].condition.poorVision, isTrue);
      expect(personsNotifier.state[charlesIdx].condition.fatigue, 5);
      expect(personsNotifier.state[charlesIdx].condition.damageReceived, 7);
      expect(find.text('Poor Vision (Temp)'), findsOneWidget);

      // -----------------------------------------------------------------------
      // STEP 1: End-Phase Bleeding Damage (+1 Standard Damage)
      // -----------------------------------------------------------------------
      await tester.tap(find.text('End Phase'));
      await tester.pumpAndSettle();
      expect(
        find.text('• Bleeding: 1 Standard damage, 1 Fatigue'),
        findsOneWidget,
      );
      await tester.tap(find.text('Apply End Phase'));
      await tester.pumpAndSettle();
      expect(personsNotifier.state[charlesIdx].condition.damageReceived, 8);
      // Every turn of bleeding also costs 1 Fatigue (p. 181).
      expect(personsNotifier.state[charlesIdx].condition.fatigue, 6);

      // The damage calls for a Consciousness Check (p. 184).
      await tester.tap(find.byKey(const Key('check_roll_11')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Effect'));
      await tester.pumpAndSettle();
      expect(personsNotifier.state[charlesIdx].condition.unconscious, isFalse);

      // -----------------------------------------------------------------------
      // STEP 2: Administer Clan Stimpatch (-3 Fatigue, Negate Stun) via Dialog
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Stabilize'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Stims/Medipack'));
      await tester.pumpAndSettle();

      await _selectDropdownItem<FieldStimType>(
        tester,
        find.byType(DropdownButtonFormField<FieldStimType>).first,
        find.textContaining('Clan Stimpatch (-3 Fatigue'),
      );

      await tester.tap(find.text('Administer Dose'));
      await tester.pumpAndSettle();

      expect(personsNotifier.state[charlesIdx].condition.fatigue, 3);
      expect(personsNotifier.state[charlesIdx].condition.stunned, isFalse);
      expect(personsNotifier.state[charlesIdx].condition.bleeding, isTrue);

      // -----------------------------------------------------------------------
      // STEP 3: Stabilize Character Out of Combat with Field Surgical Kit + Monitor
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Stabilize'));
      await tester.pumpAndSettle();

      await _selectDropdownItem<int>(
        tester,
        find.byType(DropdownButtonFormField<int>).first,
        find.text('Dr. Vance'),
      );

      await _selectDropdownItem<MedicalEquipmentType>(
        tester,
        find.byType(DropdownButtonFormField<MedicalEquipmentType>).first,
        find.textContaining('Field Surgical Kit — 2 uses'),
      );

      await tester.tap(find.text('Portable Medical Monitor (+1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Out of Combat (+2)'));
      await tester.pumpAndSettle();

      // Modifier math:
      // Dr. Vance MedTech (5) + INT Link (+1) = +6
      // Charles Base Injury Mod (8 / 12 = 66.7% -> 3rd quartile) = -3
      // Field Surgical Kit (+2) + Portable Monitor (+1) = +3
      // Out of Combat (+2) + Specific Wounds (-2) = 0
      // Net Mod = +6 vs TN 7 -> Need 3+ on 2D6 (clamped min 3+)
      expect(find.text('Need 3+ on 2D6'), findsOneWidget);

      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      expect(
        find.text('SUCCESS (MoS +7): Bleeding stopped & patient stabilized!'),
        findsOneWidget,
      );

      await tester.tap(find.text('Apply Result'));
      await tester.pumpAndSettle();

      expect(personsNotifier.state[charlesIdx].condition.bleeding, isFalse);

      // -----------------------------------------------------------------------
      // STEP 4: Surgery Complication (MoF 6+ / Fumble) on Abdomen Wound
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Surgery'));
      await tester.pumpAndSettle();

      // Select 'Abdomen' as the specific wound being treated
      await _selectDropdownItem<String>(
        tester,
        find.byType(DropdownButtonFormField<String>).first,
        find.text('Abdomen'),
      );

      await _selectDropdownItem<int>(
        tester,
        find.byType(DropdownButtonFormField<int>).first,
        find.text('Dr. Vance'),
      );

      // Surgery Duration:
      // 12 - (Surgery 6 - Patient Injury 3 - Specific Wound 2) = 11h * 2 (field facility) = 22h
      expect(find.text('Estimated Surgery Duration: 22 hours'), findsOneWidget);

      // Surgery Roll Modifiers:
      // Dr. Vance Surgery (6) + INT (+1) + DEX (+1) = +8
      // Patient Injury (-3) + Specific Wound (-2) + Field Facility (-2) + Field Surgical Kit (+1) = -6
      // Net Mod = +2 vs catalog TN 9 -> Need 7+ on 2D6
      expect(find.text('Need 7+ on 2D6'), findsOneWidget);

      // Tap physical 2D6 roll of 2 (Fumble -> MoF 6 -> +1D6 bleeding damage)
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();
      expect(find.textContaining('SURGICAL COMPLICATION'), findsOneWidget);

      await tester.tap(find.text('Apply Result'));
      await tester.pumpAndSettle();

      // Surgical Complication dialog prompts for 1D6 additional bleeding damage
      expect(find.text('Surgical Complication (MoF 6+)'), findsOneWidget);
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      // Charles took +2 damage (8 -> 10, > 75% of 12 -> -4 Injury Mod) and is bleeding again
      expect(personsNotifier.state[charlesIdx].condition.damageReceived, 10);
      expect(personsNotifier.state[charlesIdx].condition.bleeding, isTrue);

      // -----------------------------------------------------------------------
      // STEP 5: Hospital Surgery on Temporary 'Poor Vision' -> Permanent -1 TP Trait
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Surgery'));
      await tester.pumpAndSettle();

      // Defaults to 'Poor Vision' (first active sensory impairment)
      await _selectDropdownItem<int>(
        tester,
        find.byType(DropdownButtonFormField<int>).first,
        find.text('Dr. Vance'),
      );

      // Select Hospital / Surgical Bay (clears inadequate facility penalty & 2x duration)
      await _selectDropdownItem<MedicalEquipmentType>(
        tester,
        find.byType(DropdownButtonFormField<MedicalEquipmentType>).first,
        find.textContaining('Hospital / Surgical Bay'),
      );

      // Duration in Hospital: 12 - (6 - 4 - 2) = 12h * 1 = 12 hours
      expect(find.text('Estimated Surgery Duration: 12 hours'), findsOneWidget);

      // Modifiers in Hospital: +8 (Surgeon) - 4 (Injury) - 2 (Specific Wound) = +2 -> Need 7+
      expect(find.text('Need 7+ on 2D6'), findsOneWidget);

      // Roll 8 -> 8 + 2 = 10 vs TN 9 (MoS +1 -> Partial Recovery -> permanent -1 TP Poor Vision)
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      expect(find.textContaining('PARTIAL RECOVERY (MoS +1)'), findsOneWidget);

      await tester.tap(find.text('Apply Result'));
      await tester.pumpAndSettle();

      // Temporary condition cleared and converted into permanent -1 TP Poor Vision trait
      expect(personsNotifier.state[charlesIdx].condition.poorVision, isFalse);
      expect(find.text('Poor Vision (Temp)'), findsNothing);
      final permanentPoorVision = personsNotifier.state[charlesIdx].traits
          .firstWhere((t) => t.traitName == 'Poor Vision');
        expect(permanentPoorVision.traitName, 'Poor Vision');

      // -----------------------------------------------------------------------
      // STEP 6: Heal All (Full Recovery) clears damage, wounds, and bleeding,
      // while preserving permanent surgical traits
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Heal All'));
      await tester.pumpAndSettle();

      // Tap confirmation button inside AlertDialog
      await tester.tap(find.widgetWithText(FilledButton, 'Heal All'));
      await tester.pumpAndSettle();

      final healedCharles = personsNotifier.state[charlesIdx];
      expect(healedCharles.condition.damageReceived, 0);
      expect(healedCharles.condition.fatigue, 0);
      expect(healedCharles.condition.bleeding, isFalse);
      expect(healedCharles.condition.wounds, isEmpty);
      expect(
        healedCharles.traits.any(
          (t) => t.traitName == 'Poor Vision',
        ),
        isTrue,
      );
      expect(docIdx, isNonNegative);
    },
  );
}