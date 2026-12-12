# Handover: Phase 1B — Action Check UI Dialog & Character Sheet Integration

## Context & Strict Design Rules
- **Project:** *Time of War* (`package:timeofwar`), Flutter 3.47+ & Riverpod (`flutter_riverpod/legacy.dart` `StateNotifierProvider`).
- **Import Convention:** Check the existing widget files (`lib/widgets/skillsList.dart`, `lib/widgets/attributeBlock.dart`, `lib/screens/charSheet.dart`) and match their exact UI import (`package:material_ui/material_ui.dart` or `package:flutter/material.dart`).
- **CRITICAL UX CONSTRAINT (NO AUTO DICE ROLLER):** Do **NOT** generate random dice rolls in code. The app must act as a tabletop rules assistant:
  1. Calculate and display the exact **Target Number (TN)**, full **modifier breakdown**, and **minimum 2D6 roll needed** (`max(3, TN - totalModifier)`).
  2. Provide a manual input field for the player's physical **natural 2D6 roll** (2–30, supporting physical exploding 1D6 rolls on a natural 12).
  3. Evaluate and display the resulting **MoS / MoF**, **Fumble (2)**, **Stunning Success (12+)**, or **Miraculous Feat (30)**.

---

## Step 0: Clean Up Remaining Analyzer Warnings (4 Unused Imports)
Before building new UI, remove these 4 unused imports so `flutter analyze --no-fatal-infos` passes with 0 warnings:
1. `lib/screens/melee.dart`: remove unused imports for `../models/skills.dart`, `../utils/modifiers.dart`, and `../widgets/determineToHitModifier.dart`.
2. `lib/screens/ranged.dart`: remove unused import `dart:math`.

---

## Step 1: Create `lib/widgets/action_check_dialog.dart`
Create a reusable `ConsumerStatefulWidget` dialog (`ActionCheckDialog`) that uses `ActionCheckCalculator` (`lib/services/action_check_calculator.dart`) and `personsNotifierProvider` (`lib/provider/persons_provider.dart`).

### Supported Modes (Factory Constructors or Parameters)
1. **Skill Check (`skill != null`):**
   - Automatically detects if the character is trained (`skill.skillLevel != null`) or untrained (`skill.skillLevel == null`, using `TN 12` for 1 linked attribute or `TN 18` for 2 linked attributes per *A Time of War* pp. 40–41).
   - If the character has a `specialisation` on the skill (`skill.specialisation != null && skill.specialisation!.isNotEmpty`), default `SpecialtyMatch` to `SpecialtyMatch.applies` (`+1`) and allow toggling between `Specialty Applies (+1)` and `Specialty Does Not Apply (-1)` (for when using a different weapon/tool under the same skill).
2. **Single or Double Attribute Check (`attribute1 != null`, optional `attribute2`):**
   - Uses `ActionCheckCalculator.buildAttributeCheck(...)` (`TN 12` for single, `TN 18` for double).
   - Allow selecting an optional second attribute (`None`, or any of the 8 attributes) in the dialog so players can easily perform Double Attribute Checks (e.g., `STR + RFL`) from the Character Sheet.

### Dialog UI Structure
1. **Setup Section (Before Rolling):**
   - Dropdowns for **Difficulty** (`ActionDifficulty.values`, default `Average`) and **Conditions** (`ActionCondition.values`, default `Normal`).
   - Optional **Custom / GM Modifier** stepper or signed integer field (default `0`).
   - **Edge Before Roll** selector (`0` up to available Edge: `EDG score - condition.burnedEdge`):
     - Display note: *"Burning Edge before roll adds +2 per point (max 1× per check)."*
     - Note: Edge cannot be burned if `EDG` score is `0` or available Edge is `0`.
   - **Clear Roll Prompt Banner:**
     - Prominently display:
       - **Target Number (TN):** e.g., `TN 7` (or `TN 12` / `TN 18` for untrained/attribute checks)
       - **Total Roll Modifier:** e.g., `+5` or `-2`
       - **Required Physical Roll:** *"Roll 2D6 + 5 vs TN 7 (Need 3+ on 2D6)"* (or *"Need 13+ (requires Stunning Success on 12)"* when `minimumDiceRollNeeded > 12`).
     - Expandable or compact **Modifier Breakdown** listing every active term (Skill Level, Link Modifiers, Specialty, Injury, Fatigue, Difficulty, Conditions, Edge).
2. **Manual Roll Entry & Result Section:**
   - Input field / quick-number buttons for **Natural 2D6 Roll** (`2` to `30`).
   - Show helper hint when `naturalRoll == 12`: *"Natural 12! Roll an extra 1D6 (keep rolling on 6s up to max 30) and enter total natural roll."*
   - **Edge After Roll** controls (only visible if `edgeBurnedBeforeRoll == 0` and available Edge > 0, since Edge may only be burned once per roll per p. 43):
     - Stepper (`0` up to available Edge) adding `+1` per point after the roll, plus a reminder button/note that burning `1` Edge allows a physical reroll.
   - **Result Card** (shown once a natural roll `>= 2` is entered):
     - Display **Modified Roll**, **SUCCESS (MoS +X)** in green or **FAILURE (MoF -X)** in red, and the **Quality Label** (`Spectacular`, `Extraordinary`, `Good`, `It'll do...`, `Barely made it!`, `Almost...`, `Bad`, `Terrible`, `Disastrous`, or `Fumble!`).
   - **Confirm / Close Actions:**
     - If `edgeBurnedBeforeRoll + edgeBurnedAfterRoll > 0`, provide a **"Commit Edge & Close"** button that calls `ref.read(personsNotifierProvider.notifier).burnEdge(personIndex, totalEdgeBurned)` before closing, alongside a **"Close"** button that discards uncommitted Edge changes.

---

## Step 2: Wire Dialog into `CharSheet` Widgets
1. **`lib/widgets/skillsList.dart`:**
   - Make each skill row in the read-only `SkillsList` tappable (`InkWell` / `GestureDetector` with a subtle dice/check icon).
   - Tapping a skill opens `ActionCheckDialog` for `(personIndex: personIndex, skill: skill)`.
   - Also add an **"Untrained Skill Check"** button at the bottom of `SkillsList` that lets the player pick any skill from `skillList` (`lib/data/skills.dart`) that the character doesn't own, opening `ActionCheckDialog` in untrained mode (`TN 12` or `TN 18`).
2. **`lib/widgets/attributeBlock.dart`:**
   - Make each attribute row in the read-only `AttributeBlock` tappable to open `ActionCheckDialog` for a Single Attribute Check (`attribute1: stat.statName`), with the option inside the dialog to add a second attribute for a Double Attribute Check.
   - Display available Edge (`EDG - burnedEdge`) clearly on the `EDG` row or in `CombatDataWidget` (`lib/widgets/combatDataWidget.dart`), with a small `+` / `-` or recover button (`recoverEdge`) so burned Edge can be restored during play or downtime.

---

## Step 3: Widget & Logic Tests
1. Add widget tests in `test/widgets/action_check_dialog_test.dart` verifying:
   - Opening `ActionCheckDialog` for a trained skill displays the expected `TN`, modifier breakdown, and required 2D6 roll text.
   - Entering a manual natural roll updates the displayed `MoS` / `MoF` and `qualityLabel` (including `naturalRoll = 2` showing Fumble).
   - Burning Edge before vs. after the roll applies `×2` vs `×1` modifiers and persists `burnedEdge` on `PersonsNotifier` when committed.

---

## Verification Commands
Run and confirm zero errors, zero warnings, and all tests passing:
```bash
flutter analyze --no-fatal-infos
flutter test