# Handover: Phase 1 — Action & Skill Check Calculator + Edge Tracking

## Context & Core Design Rule
- **Project:** *Time of War* (`package:timeofwar`), Flutter 3.47+ & Riverpod (`flutter_riverpod/legacy.dart` `StateNotifierProvider`), persisted via `shared_preferences`.
- **CRITICAL UX CONSTRAINT:** Do **NOT** build an automated dice roller. The app is a tabletop companion: it must calculate the Target Number (TN), list every modifier, and clearly tell the player what 2D6 roll they need. The player rolls physical dice and enters their natural roll result manually, after which the app evaluates MoS/MoF, Fumbles, Stunning Successes, and Edge usage.

---

## Step 1: Create `lib/services/action_check_calculator.dart`
Create a pure Dart service (no Flutter UI imports) implementing the *BattleTech: A Time of War* Basic Gameplay rules (pp. 38–43):

### Enums & Models
- `ActionDifficulty`: `veryEasy (+3)`, `easy (+1)`, `average (0)`, `difficult (-1)`, `veryDifficult (-3)`, `extremelyDifficult (-5)`.
- `ActionCondition`: `good (+1)`, `normal (0)`, `poor (-1)`, `bad (-2)`.
- `SpecialtyMatch`: `notSpecialized (0)`, `applies (+1)`, `doesNotApply (-1)`.
- `ActionCheckSetup`: holds `title`, `targetNumber`, `Map<String, int> modifierBreakdown`, `totalModifier`, `isUntrained`, and getter `minimumDiceRollNeeded => max(3, targetNumber - totalModifier)` (minimum 3 because a natural 2 always fumbles).
- `ActionCheckResult`: holds `naturalRoll`, `modifiedRoll`, `targetNumber`, `margin` (`modifiedRoll - targetNumber`), `isSuccess`, `isFumble`, `isStunningSuccess`, `isMiraculousFeat`, `qualityLabel`.

### Rules to Implement in `ActionCheckCalculator`
1. **Link Modifier (`getLinkModifier(int attributeValue)`):**
   - `<= 0` → `-4`
   - `1` → `-2`
   - `2–3` → `-1`
   - `4–6` → `0`
   - `7–9` → `+1`
   - `10` → `+2`
   - `11+` → `min(attributeValue ~/ 3, 5)`
2. **Injury & Fatigue Modifiers:**
   - Injury: `0` if no damage; `-1` if `< ceil(hp/4)`; `-2` if `< ceil(hp/2)`; `-3` if `< ceil(hp*0.75)`; `-4` if `< hp`; `-1000` if `>= hp`.
   - Fatigue: `-max(fatigue - WIL, 0)`.
3. **`buildSkillCheck(...)`:**
   - **Trained Skill (`isTrained && skill.skillLevel != null`):**
     - `TN = skill.targetNumber`
     - Modifiers: `+skill.skillLevel`, Link Modifier for `skill.link1`, Link Modifier for `skill.link2` (if non-empty), `SpecialtyMatch` modifier.
   - **Untrained Skill:**
     - Single Linked Attribute → `TN = 12`, modifier = `+AttributeScore(link1)`.
     - Double Linked Attributes → `TN = 18`, modifier = `+AttributeScore(link1) + AttributeScore(link2)`.
   - **Common Modifiers (applied to all checks):** Injury, Fatigue, Difficulty, Condition, `edgeBurnedBeforeRoll * 2` (Edge burned *before* a roll counts double), and optional `customModifier`.
4. **`buildAttributeCheck(...)`:**
   - Single attribute → `TN = 12` (+ attribute score).
   - Double attribute → `TN = 18` (+ sum of both attribute scores).
   - Applies the same common modifiers.
5. **`evaluateRoll({required ActionCheckSetup setup, required int naturalRoll, int edgeBurnedAfterRoll = 0})`:**
   - `isFumble = (naturalRoll == 2)` → always `isSuccess = false`.
   - `isStunningSuccess = (naturalRoll >= 12)` (player rolls exploding 1D6s physically up to max 30 and enters total natural roll).
   - `isMiraculousFeat = (naturalRoll >= 30)` → always `isSuccess = true`.
   - `modifiedRoll = naturalRoll + setup.totalModifier + edgeBurnedAfterRoll` (Edge burned *after* a roll counts 1-for-1).
   - `margin = modifiedRoll - setup.targetNumber`.
   - `qualityLabel` mapping: Fumble → `'Fumble! (Auto-fail, -1 on next action)'`; `+7+` → `'Spectacular'`; `+5..+6` → `'Extraordinary'`; `+3..+4` → `'Good'`; `+1..+2` → `"It'll do..."`; `0` → `'Barely made it!'`; `-1..-2` → `'Almost...'`; `-3..-4` → `'Bad'`; `-5..-6` → `'Terrible'`; `-7 or worse` → `'Disastrous'`.

---

## Step 2: Add Persistent Edge Tracking
1. **`lib/models/condition.dart`:**
   - Add `int burnedEdge;` (default `0` in constructor).
   - Include `'burnedEdge': burnedEdge` in `toJson()`.
   - In `Condition.fromJson`, parse safely with fallback for existing saved characters: `burnedEdge: json['burnedEdge'] ?? 0`.
2. **`lib/provider/persons_provider.dart`:**
   - Add `burnEdge(int personIndex, int points)`: increments `condition.burnedEdge`, clamped to the character's `EDG` attribute score, updates `state`, and calls `_save()`.
   - Add `recoverEdge(int personIndex, int points)`: decrements `condition.burnedEdge`, clamped to `>= 0`, updates `state`, and calls `_save()`.

---

## Step 3: Add Unit Tests
Create `test/services/action_check_calculator_test.dart` (using `package:timeofwar/...` imports) and test:
- `getLinkModifier` across all tiers (`0, 1, 3, 5, 7, 10, 12, 18`).
- `buildSkillCheck` for a trained skill with link modifier, specialty bonus, difficulty penalty, and Edge burned before roll (`* 2`).
- `buildSkillCheck` for an untrained double-attribute skill (`TN 18`, sum of attribute scores, `minimumDiceRollNeeded`).
- `buildAttributeCheck` for single (`TN 12`) and double (`TN 18`) checks with injury & fatigue modifiers.
- `evaluateRoll` verifying:
  - Natural `2` is always a Fumble (`isSuccess == false`) even when `modifiedRoll >= TN`.
  - Natural `30` is a Miraculous Feat (`isSuccess == true`).
  - Edge burned after roll adds `+1` per point and can flip a failed roll into a success.
- Add a test in `test/provider/persons_notifier_test.dart` verifying `burnEdge` and `recoverEdge` clamp correctly and persist across `PersonsNotifier` reloads.

---

## Verification
After completing Steps 1–3, run:
```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test