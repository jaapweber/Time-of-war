# Specificatie: Character Creation, Life Modules & Progression
**Bron:** *BattleTech RPG: A Time of War* — Character Creation (`[CHECK PDF: Character Creation Chapter]`)  
**Status:** Basisstructuur en app-datamodel vastgelegd. Exacte XP-kosten en Life Module-tabellen zijn gemarkeerd met `[CHECK PDF]` ter verificatie tegen het volledige regelboek.

---

## 1. Karakter-datamodel (`lib/models/person.dart`)
Een karakter (`Person`) bestaat minimaal uit:
* **Identiteit:** `id`, `name`, `squad` (optioneel), `handedNess` (`left`, `right`, `ambidextrous`).
* **8 Core Attributes (`Stat`):** `STR`, `BOD`, `RFL`, `DEX`, `INT`, `WIL`, `CHA`, `EDG`.
* **Skills (`List<Skill>`):** `skillName`, `skillLevel`, `specialisation` (optioneel), gekoppelde `link1`/`link2` en `complexity` (`SB`, `CB`, `SA`, `CA`).
* **Traits (`List<Trait>`):** positieve en negatieve traits (o.a. `Glass Jaw`, `Toughness`, `Pain Resistance`, `Fit`, `Handicap`, `Patient`, `Impatient`, `G-Tolerance`).
* **Uitrusting:** `weapons`, `armor` (personal armor + eventuele tijdelijke barriers), `battleArmor` (optioneel), en `equipment` (inventory/consumables).
* **Condition (`Condition`):** `standardDamage`, `fatigue`, `stunned`, `unconscious`, `bleeding`, `prone`, en locatie-specifieke wond-modifiers.

---

## 2. Character Creation Flow `[CHECK PDF: Character Creation]`
*A Time of War* gebruikt primair een **XP-gebaseerd Life Modules-systeem** (met een Point-Buy alternatief):
1. **Startbudget:** Standaard **5.000 XP** (voor een beginnend karakter) `[CHECK PDF]`.
2. **Life Modules (Stadia 0 t/m 4):**
   * *Stage 0: Affiliation* (bijv. Federated Suns, Draconis Combine, Clan, Periphery, Mercenary).
   * *Stage 1: Early Childhood*
   * *Stage 2: Late Childhood*
   * *Stage 3: Higher Education / Basic Training*
   * *Stage 4: Real Life / Tour of Duty* (kan meerdere keren worden gekozen).
3. **XP-toewijzing & Minimum/Maximum grenzen:**
   * Attributes, Skills en Traits krijgen XP uit gekozen Life Modules; overgebleven XP wordt vrij besteed.
   * **Attribute-limieten:** Standaard menselijk minimum `1`, maximum `8` tijdens creatie (hoger via bepaalde Traits/Clan phenotypes) `[CHECK PDF]`.
   * **XP-kosten per punt:**
     * Attributes: `100 XP` per punt `[CHECK PDF]`.
     * Traits: `100 XP` per Trait Point (negatieve traits geven XP terug) `[CHECK PDF]`.
     * Skills: progressieve tabel op basis van Skill Level (`0` t/m `10`) `[CHECK PDF]`.

---

## 3. Afgeleide Waarden bij Creatie & Bewerken (`updatePerson`)
Wanneer een karakter wordt aangemaakt of aangepast (`CharSheetEdit` / `PersonsNotifier.updatePerson`), moeten de volgende afgeleide waarden altijd automatisch worden herberekend:
* **Max Standard Damage (HP):** `BOD × 2` (`p. 179`, `p. 184`).
* **Max Fatigue:** `WIL × 2` (`p. 179`).
* **Movement Rates (`p. 168`, `p. 183`):**
  * Walking MP: `STR + RFL` (minimaal 0 na Injury Modifiers) `[CHECK PDF: p. 168]`.
  * Running MP: `10 + STR + RFL` (aangepast door Injury Modifiers) `[CHECK PDF: p. 168, p. 183]`.
  * Sprinting MP: `2 × Running MP` (`p. 183`).
  * Crawling MP: `ceil(Walking MP ÷ 4)` (`p. 183`).
* **Thrown Weapon Ranges (`lib/data/weapons.dart`):**
  * Standaard: `(STR + DEX) × 1 / 2 / 3 / 4` (Short / Medium / Long / Extreme).
  * Uitzonderingen via weapon notes (bijv. *Dart*: half range; *Spear*: double range; *Shuriken*: Extreme = `6×` Short).

---

## 4. App-requirements voor Karakterbeheer
* **Archetypes:** De app levert standaard archetypes (zoals *Tanker*, *MechWarrior*, etc.) die als uitgangspunt dienen bij eerste opstart en bij `resetAllToDefaults`.
* **Validatie:** Bij het bewerken van een karakter via `CharSheetEdit` mogen `BOD` en `WIL` nooit zorgen voor inconsistente HP/Fatigue-limieten; huidige schade/fatigue moet netjes binnen de nieuwe grenzen blijven of direct de juiste status (`unconscious`/`dead`) triggeren.