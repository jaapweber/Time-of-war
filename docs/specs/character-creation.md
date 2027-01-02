# Specificatie: Character Creation, Life Modules & Progression
**Bron:** *BattleTech RPG: A Time of War* — Character Creation (`pp. 48–103`)  
**Status:** Nagekeken in het regelboek. De inhoud van de afzonderlijke Life Modules (`pp. 53–84`) is niet overgenomen.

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

## 2. Character Creation Flow (`pp. 49–53`, `pp. 85–90`)
*A Time of War* gebruikt XP voor alles, via Life Modules of met een Points-Only systeem (`p. 49`):
1. **Startbudget (`p. 49`):** `5.000 XP`, voor een karakter van 21 jaar (Clan-warriors 18). De GM kan `100 XP` per jaar verschil geven of aftrekken.
2. **Life Modules (`pp. 52–53`):**
   * *Stage 0: Affiliation* — verplicht. Hierbij hoort een vast pakket van `850 XP`: `100 XP` in elk Attribute, `20 XP` in een taal van de affiliation, `20 XP` in English en `10 XP` in Perception.
   * *Stage 1: Early Childhood* — verplicht, precies één.
   * *Stage 2: Late Childhood* — maximaal één; nodig voor Stage 3 en 4.
   * *Stage 3: Higher Education* — optioneel; dezelfde module niet twee keer.
   * *Stage 4: Real Life* — optioneel.
3. **XP-kosten, totaal per level of score (`p. 85`):**

| Level / Score | Attribute / Trait | Skill | Skill, Fast Learner | Skill, Slow Learner |
| :---: | :---: | :---: | :---: | :---: |
| 0 | - | 20 | 18 | 22 |
| 1 | 100 | 30 | 27 | 33 |
| 2 | 200 | 50 | 45 | 55 |
| 3 | 300 | 80 | 72 | 88 |
| 4 | 400 | 120 | 108 | 132 |
| 5 | 500 | 170 | 153 | 187 |
| 6 | 600 | 230 | 207 | 253 |
| 7 | 700 | 300 | 270 | 330 |
| 8 | 800 | 380 | 342 | 418 |
| 9 | 900 | 470 | 423 | 517 |
| 10 | 1.000 | 570 | 513 | 627 |
| 11+ | score × 100 | - | - | - |

   * **Specialisatie:** `20 XP` (`p. 85`).
   * **Negatieve Traits:** leveren `100 XP` per Trait Point op. Bijkopen mag tot 10% van het startbudget (`p. 88`).
4. **Grenzen:** Attributes minimaal `1`, Skills `0–10` (`p. 85`). Maximum per phenotype (`pp. 121–122`); de modifier komt bovenop de gekochte score:

| Phenotype | STR | BOD | DEX | RFL | INT | WIL | CHA | EDG |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Normal Human | 8 | 8 | 8 | 8 | 8 | 8 | 9 | 9 |
| Aerospace | -1 (7) | -1 (7) | +2 (9) | +2 (9) | 9 | 8 | 8 | 8 |
| Elemental | +2 (9) | +1 (9) | -1 (7) | 8 | 8 | 9 | 8 | 8 |
| MechWarrior | 8 | 8 | +1 (9) | +1 (9) | 8 | 8 | 9 | 8 |

   * De Trait *Exceptional Attribute* verhoogt een maximum met `1`.

---

## 3. Afgeleide Waarden bij Creatie & Bewerken (`updatePerson`)
Wanneer een karakter wordt aangemaakt of aangepast (`CharSheetEdit` / `PersonsNotifier.updatePerson`), moeten de volgende afgeleide waarden altijd automatisch worden herberekend:
* **Max Standard Damage (HP):** `BOD × 2` (`p. 179`, `p. 184`).
* **Max Fatigue:** `WIL × 2` (`p. 179`).
* **Movement Rates (`p. 168`, `p. 183`):**
  * Walking MP: `STR + RFL` (minimaal 0 na Injury Modifiers, `p. 168`).
  * Running MP: `10 + STR + RFL + level in Running` (`p. 168`), aangepast door Injury Modifiers (`p. 183`).
  * Sprinting MP: `2 × Running MP` (`p. 183`).
  * Crawling MP: `ceil(Walking MP ÷ 4)` (`p. 183`).
  * Climbing MP: `ceil(Walking MP ÷ 2) + level in Climbing`; zonder de skill de helft, naar beneden afgerond (`p. 168`).
  * Swimming MP: `Walking MP + level in Swimming`; zonder de skill de helft van Walking MP, naar beneden afgerond (`p. 168`).
  * Evading MP: gelijk aan Running MP.
* **Thrown Weapon Ranges (`lib/data/weapons.dart`):**
  * Standaard: `(STR + DEX) × 1 / 2 / 3 / 4` (Short / Medium / Long / Extreme).
  * Granaten: `STR × 1 / 2 / 3 / 4`. C8 satchel charge, geworpen: `STR × 0.5 / 1 / 1.5 / 2`. *Afspraak app:* halve meters naar beneden afgerond; het boek geeft hiervoor geen regel.
  * De app berekent deze ranges bij gebruik (`WeaponRules.rangesFor`).
  * Uitzonderingen via weapon notes (bijv. *Dart*: half range; *Spear*: double range; *Shuriken*: Extreme = `6×` Short).

---

## 4. App-requirements voor Karakterbeheer
* **Archetypes:** De app levert standaard archetypes (zoals *Tanker*, *MechWarrior*, etc.) die als uitgangspunt dienen bij eerste opstart en bij `resetAllToDefaults`.
* **Validatie:** Bij het bewerken van een karakter via `CharSheetEdit` mogen `BOD` en `WIL` nooit zorgen voor inconsistente HP/Fatigue-limieten; huidige schade/fatigue moet netjes binnen de nieuwe grenzen blijven of direct de juiste status (`unconscious`/`dead`) triggeren.