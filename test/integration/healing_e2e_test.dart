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
        targetNumber: 8,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'End-to-End Healing: Stimpatch Recovery, Out-of-Combat Stabilization, and Surgical Complication',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1400);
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

      // Verify initial wounded, stunned, and bleeding status
      expect(personsNotifier.state[charlesIdx].condition.stunned, isTrue);
      expect(personsNotifier.state[charlesIdx].condition.bleeding, isTrue);
      expect(personsNotifier.state[charlesIdx].condition.fatigue, 5);
      expect(personsNotifier.state[charlesIdx].condition.damageReceived, 7);

      // -----------------------------------------------------------------------
      // STEP 1: Administer Clan Stimpatch (-3 Fatigue, Negate Stun) via Dialog
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Stabilize'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Stims/Medipack'));
      await tester.pumpAndSettle();

      // Switch from default Stimpatch to Clan Stimpatch
      await tester.tap(find.textContaining('Stimpatch (-2 Fatigue'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Clan Stimpatch (-3 Fatigue').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Administer Dose'));
      await tester.pumpAndSettle();

      expect(personsNotifier.state[charlesIdx].condition.fatigue, 2);
      expect(personsNotifier.state[charlesIdx].condition.stunned, isFalse);
      // Still bleeding until MedTech check succeeds
      expect(personsNotifier.state[charlesIdx].condition.bleeding, isTrue);

      // -----------------------------------------------------------------------
      // STEP 2: Stabilize Character Out of Combat with Field Surgical Kit + Monitor
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Stabilize'));
      await tester.pumpAndSettle();

      // Select Dr. Vance as Attending Medic
      await tester.tap(find.byType(DropdownButtonFormField<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('(Self-Treatment)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dr. Vance').last);
      await tester.pumpAndSettle();

      // Upgrade from Medical Kit (+1) to Field Surgical Kit (+2 MedTech)
      await tester.tap(
        find.byType(DropdownButtonFormField<MedicalEquipmentType>).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Medical Kit — 1 use').last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byType(DropdownButtonFormField<MedicalEquipmentType>).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Field Surgical Kit — 2 uses').last);
      await tester.pumpAndSettle();

      // Enable Portable Medical Monitor (+1) and Out of Combat (+2)
      await tester.tap(find.text('Portable Medical Monitor (+1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Out of Combat (+2)'));
      await tester.pumpAndSettle();

      // Modifier math:
      // Dr. Vance MedTech (5) + INT Link (+1) = +6
      // Charles Base Injury Mod (7 / 12 = 58.3% -> 3rd quartile) = -3
      // Field Surgical Kit (+2) + Portable Monitor (+1) = +3
      // Out of Combat (+2) + Specific Wounds (-2) = 0
      // Net Mod = +6 vs TN 7 -> Need 3+ on 2D6 (clamped min 3+)
      expect(find.text('Need 3+ on 2D6'), findsOneWidget);

      // Tap physical 2D6 roll of 8 -> 8 + 6 = 14 vs TN 7 (MoS +7)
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
      // STEP 3: Surgery Duration & Surgical Complication (MoF 6+ / Fumble)
      // -----------------------------------------------------------------------
      await tester.tap(find.text('Surgery'));
      await tester.pumpAndSettle();

      // Select Dr. Vance as Attending Surgeon
      await tester.tap(find.byType(DropdownButtonFormField<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('(Self-Treatment)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dr. Vance').last);
      await tester.pumpAndSettle();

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
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();

      // Verify Charles took +4 damage (7 -> 11) and is bleeding again
      expect(personsNotifier.state[charlesIdx].condition.damageReceived, 11);
      expect(personsNotifier.state[charlesIdx].condition.bleeding, isTrue);
      expect(docIdx, isNonNegative);
    },
  );
}