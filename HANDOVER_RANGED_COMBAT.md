# Handover: Ranged Combat Redesign (Attacker Left vs. Defender Right, Shared Persistent Cover, & Rulebook Compliance)

## Context & Core UX Rules
- **Project:** *Time of War* (`package:timeofwar`), Flutter + Riverpod (`StateNotifierProvider`), `shared_preferences`.
- **UI Import:** Always use `package:flutter/material.dart` (never `package:material_ui`).
- **NO AUTO DICE ROLLER:** Never generate random dice rolls in code. Always display the calculated Target Number (TN), full modifier breakdown, and minimum 2D6 roll needed (`Need X+ on 2D6`), and let the player enter their physical 2D6 roll via iPad-friendly tap buttons (`2`–`12`) or signed steppers (`-` / `+`).
- **iPad-Friendly Controls:** Replace small text inputs with quick-tap buttons, signed `-` / `+` steppers (supporting negative numbers where applicable, e.g., GM/custom modifiers or negative MoS), and preset dialogs.

---

## Step 1: Shared Scene Barriers & Per-Defender Cover Persistence
Implement persistent, shareable cover so each defender remembers their cover and its remaining Integrity when swapping roles, multiple characters can take cover behind the same barrier, and a character can easily leave cover.

1. **`lib/models/armor.dart`:**
   - Add an optional `String id;` (defaulting to a generated UUID or empty string, serialized in `toJson()` / `fromJson()`) and `String coverLevel;` (e.g. `'light'`, `'moderate'`, `'heavy'`, `'full'`, default `'moderate'`) to `Armor` so scene barriers can be uniquely referenced and shared.
2. **`lib/models/person.dart`:**
   - Add optional `String? activeBarrierId;` and `String coverLevel;` (default `'none'`) to `Person` (with `toJson()` / `fromJson()` fallback `'none'` for existing saved characters).
3. **`lib/provider/environment_provider.dart` (`EnvironmentNotifier`):**
   - Add helper methods:
     - `void damageBarrier(String barrierId, int integrityLoss)` — reduces `integrity` (clamped at `0`) and notifies listeners.
     - `void setBarrierIntegrity(String barrierId, int newIntegrity)` — allows manual adjustment of pre-damaged cover.
     - `void removeBarrierById(String barrierId)` — removes destroyed/cleared cover from the scene.
4. **`lib/provider/persons_provider.dart` (`PersonsNotifier`):**
   - Add `void setDefenderCover(int personIndex, {required String coverLevel, String? barrierId})` and `void clearDefenderCover(int personIndex)` (resets `coverLevel = 'none'` and `activeBarrierId = null`, saving state).
   - Add `void consumeWeaponAmmo(int personIndex, int weaponIndex, int shotsUsed)` — decrements `weapon.shots` (clamped at `0`) and saves state.

---

## Step 2: Standard Cover Presets & Barrier Dialog (`lib/widgets/cover_barrier_dialog.dart`)
Create an iPad-friendly dialog (`CoverBarrierDialog`) matching *A Time of War* p. 172 & p. 187 (*Barrier Armor Table* & *Barrier Integrity Table*):

1. **Preset Cover Catalogue:**
   - **None** (`coverLevel: 'none'`, no barrier)
   - **Light Foliage / Drywall** (`coverLevel: 'light'`, BAR `1`, Integrity `2`)
   - **Safety Glass / Residential Wall** (`coverLevel: 'light'`, BAR `2`, Integrity `4`)
   - **Solid Wood Desk / Heavy Door** (`coverLevel: 'moderate'`, BAR `4`, Integrity `5`)
   - **Sandbags / Brick Wall** (`coverLevel: 'heavy'`, BAR `5`, Integrity `10`)
   - **Armored Window (Military)** (`coverLevel: 'moderate'`, BAR `6`, Integrity `8`)
   - **Industrial / Military Wall** (`coverLevel: 'heavy'`, BAR `7`, Integrity `15`)
   - **Reinforced Ferrocrete Wall** (`coverLevel: 'full'`, BAR `8`, Integrity `20`)
   - **Solid Rock / Vault Wall** (`coverLevel: 'full'`, BAR `10`, Integrity `30`)
   - **Riot Shield** (`coverLevel: 'moderate'`, BAR `2`, Integrity `5`)
   - **Bullet Shield** (`coverLevel: 'heavy'`, BAR `4`, Integrity `8`)
   - **Heavy Shield** (`coverLevel: 'full'`, BAR `6`, Integrity `12`)
   - **Custom Barrier** (editable name, cover level, BAR `0–10`, and Integrity).
2. **Share Existing Scene Barrier Section:**
   - If `EnvironmentNotifierProvider` already has barriers in the scene, list them at the top of the dialog (showing Name, BAR, and current `Integrity / MaxIntegrity`) so another defender can tap **"Hide Behind This Cover"** and share the exact same barrier instance!
3. **Pre-Damaged Integrity Stepper:**
   - Include `-` / `+` buttons in the dialog so the GM/player can set starting Integrity lower if the cover is already damaged.

---

## Step 3: Rulebook Fixes in `CombatCalculator` & `TakePersonalDamage`
Verify and align combat math with *A Time of War* pp. 171–188:

1. **`lib/utils/TakePersonalDamage.dart`:**
   - Fix the duplicate `protection.explosive` bug in `damagePersonalArmor` so `protection.melee` is also decremented.
   - Enforce *Personal Armor Degradation* (p. 186): personal armor BAR only degrades by `1` when **5 or more points of Standard damage** penetrate the armor (not on Fatigue/Subduing damage or `< 5` penetrating damage).
   - Enforce *Barrier Integrity Degradation* (p. 187): when a barrier takes damage, reduce its `integrity` by `(incomingDamage / barrierBar).round()` (or full `incomingDamage` if `barrierBar <= 1`, minimum `1` if `AP >= BAR` and `damage > 0`).
2. **`lib/services/combat_calculator.dart`:**
   - **Extreme Range AP Penalty (p. 180):** If `range > weapon.rangeLong` (Extreme Range) and weapon is not Gyrojet (`!(weapon.notes ?? '').toLowerCase().contains('gyrojet')`), reduce effective `armorPiercing` by `1` (minimum `0`).
   - **Indirect Fire & Blind Fire (pp. 173–174, 178):**
     - Add `losMode` parameter (`'direct'`, `'blind'`, `'indirect_spotter'`, `'indirect_no_spotter'`) to `calculateRangedToHitModifiers`:
       - `'direct'`: `0` (applies normal cover modifier)
       - `'blind'`: `-4` (replaces full cover modifier per p. 178 footnote; disables Aimed Shot and Careful Aim)
       - `'indirect_spotter'`: `-2` (with Spotter; disables Aimed Shot and Careful Aim)
       - `'indirect_no_spotter'`: `-4` (without Spotter; disables Aimed Shot and Careful Aim)
   - **Burst / Controlled / Suppression Fire (pp. 173–175, 178):**
     - `Single`: `0` modifier; Aimed Shot allowed.
     - `Controlled` (2–3 shots): `-1` modifier; Aimed Shot **allowed** (p. 173).
     - `Burst`: applies `weapon.recoil ?? 0` modifier; Aimed Shot **not allowed**; bonus damage from `MoS` is `+1` per MoS up to `shotsFired` (p. 179).
     - `Suppression`: applies `-6 + shotsPerMeter + (weapon.recoil ?? 0)` modifier (p. 174); Aimed Shot **not allowed**; uses standard `MoS ~/ 4` damage (p. 175).
   - **Cover Hit Detection (p. 172):**
     - Return `coverModifierApplied` and `isCoverHit` on `RangedToHitResult` / roll evaluation: if the attack misses (`modifiedRoll < TN`), but `modifiedRoll - coverModifierApplied >= TN` (i.e., it missed *only* because of the cover penalty), flag **`isCoverHit = true`** so the user can apply the shot's damage directly to the defender's barrier!

---

## Step 4: Redesign `lib/screens/ranged.dart` (Attacker Left vs. Defender Right + Return Fire)

### Layout & Navigation
1. **AppBar:**
   - Explicit back button (`leading: IconButton(icon: Icon(Icons.arrow_back), ...)` falling back to `Home.routeName`).
   - Prominent **`⇄ Return Fire`** button in the center/actions:
     - Swaps `attackerIndex` and `defenderIndex`.
     - Preserves `range` between the two combatants.
     - Carries the former Attacker's movement mode and size over to the new Defender's movement/size.
     - Resets `naturalRoll`, `MoS`, `aimed`, `carefulAim`, and `hitLocation`.
2. **Left Column — ATTACKER:**
   - **Attacker Picker & Live Status:** Dropdown (`person.id`) + `CombatDataWidget` (HP, Fatigue, Stun, Arm/Hand injury penalties).
   - **Attacker Data** *(renamed from "Own Data")*:
     - Movement Mode chips/dropdown (`Stand`, `Walk`, `Run`, `Sprint`, `Evade`, `Prone`, `Crawl`, `Jump`, `Fly`, `Immobile`).
     - Condition switches: `Stunned`, `Surprised`, `Off-Hand`, `Defending vs. Melee`, `2nd Target`, `Friendly in Melee`, `Friendly in LoF`.
     - **Line of Sight Selector:** `Direct`, `Blind Fire (-4)`, `Indirect + Spotter (-2)`, `Indirect No Spotter (-4)`.
     - **Careful Aim Stepper:** `-` / `+` buttons (`0` to `carefulMax`, respecting `Patient` = 4 / `Impatient` = 2).
     - **GM / Custom Modifier Stepper:** `-` / `+` buttons supporting negative and positive numbers (`-10` to `+10`).
   - **Weapon & Unified To-Hit Roll Card:**
     - Equipped weapons list + **Select Weapon** dropdown + **Fire Mode** chips (`Single`, `Controlled`, `Burst`, `Suppression`) + Burst Shots / Shots-per-meter steppers.
     - **Unified Roll Prompt:** Large headline **`Need X+ on 2D6`** (`TN Y, Net Mod +Z`), always-visible compact **Modifier Breakdown**, and **2–12 physical dice buttons** (`You rolled:`).
     - Tapping a 2D6 roll (`2`–`12`) automatically calculates `MoS` / `MoF`, flags **Fumble (2)** or **Cover Hit!**, updates **Modified Outgoing Damage**, and provides a **"Deduct Ammo"** button.
3. **Right Column — DEFENDER:**
   - **Defender Picker & Live Status:** Dropdown (`person.id`) + `CombatDataWidget`.
   - **Defender Position & Movement:**
     - **Range Stepper & Weapon Bracket Presets:** `-` / `+` buttons plus quick-tap range band chips (`Point-Blank 1m`, `Short`, `Medium`, `Long`, `Extreme`) labeled with the selected weapon's exact meter limits.
     - **Defender Movement & Distance Moved:** Movement mode selector + quick distance chips (`0m`, `10m`, `46m`, `76m`, `106m`, `151m+`) + `-` / `+` stepper.
     - **Defender Size:** Dropdown (`Tiny` through `Monstrous`).
   - **Defender Cover & Barrier Card:**
     - Displays the defender's current `coverLevel` and linked scene barrier (`Name`, `BAR`, `Integrity / MaxIntegrity` progress bar).
     - **"Select / Share Cover"** button opening `CoverBarrierDialog`.
     - **"Leave Cover"** button (`clearDefenderCover`) when the character moves away.
     - **"Damage Cover"** button (enabled on a hit through cover or a **Cover Hit!** on a narrow miss) that deducts Integrity from the shared barrier in `EnvironmentNotifierProvider`.
   - **Hit Location & Damage Application:**
     - **Personal Armor vs. Battle Armor** toggle (with `BattleArmorDiagram` when active).
     - **Aimed Shot** toggle (disabled automatically for Burst, Suppression, Blind Fire, and Indirect Fire) + **2D6 Hit Location Buttons** showing both the 2D6 roll range and Aimed Shot penalty (e.g., `2: Head (-5)`, `3-4: L. Arm (-3)`, `5: L. Hand (-5)`, `6-8: Chest (-2)`, `9: Abdomen (-3)`, `10: R. Arm (-3)`, `11: R. Hand (-5)`, `12: Legs/Feet (-3)`).
     - **`TakeFire`** widget displaying active armor layers and **`Apply Hit`**.

---

## Verification
1. Write/update unit and widget tests in `test/services/combat_calculator_test.dart` and `test/widgets/ranged_combat_test.dart` covering:
   - Per-defender cover persistence across **Return Fire** swaps and shared barrier Integrity updates between two defenders.
   - Cover Hit detection when missing solely due to cover modifier.
   - Aimed shot penalties (`-2` Chest, `-3` Limbs/Abdomen, `-5` Head/Hands/Feet) and automatic disabling during Burst/Blind/Indirect fire.
   - Personal armor degradation (`>= 5` penetrating Standard damage) and Extreme Range `-1` AP.
2. Run:
   ```bash
   flutter analyze --no-fatal-infos
   flutter test