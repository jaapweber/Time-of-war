# Specificatie: Core Attributes, Skills, Equipment & Consumables
**Bron:** *BattleTech RPG: A Time of War* (Core Rulebook)  
**Status:** Levend document — regels buiten de geüploade Combat-PDF (`pp. 171–189`) zijn gemarkeerd met `[CHECK PDF]` ter verificatie.

---

## 1. Attributes & Link Modifiers `[CHECK PDF: Character Creation / Basic Gameplay]`
Karakters hebben 8 kern-attributes: `STR`, `BOD`, `RFL`, `DEX`, `INT`, `WIL`, `CHA`, `EDG`.

### Attribute Link Modifier Tabel
Gebruikt bij getrainde Skill Checks (geïmplementeerd in `CombatCalculator.attributeModifier`):
| Attribute Score | Link Modifier |
| :--- | :---: |
| 0 | `-4` |
| 1 | `-2` |
| 2–3 | `-1` |
| 4–6 | `0` |
| 7–9 | `+1` |
| 10+ | `+2` |

### Afgeleide Waarden (p. 179, p. 183–184)
* **Standard Damage Capacity:** `2 × BOD` (meer dan `2 × BOD` Standard damage = dood, p. 184).
* **Fatigue Capacity:** `2 × WIL` (meer dan `2 × WIL` Fatigue = bewusteloos, overtollige Fatigue vloeit over naar Standard damage, p. 179).
* **Unarmed / Melee STR Bonus:** `ceil(STR ÷ 4)` (p. 180).

---

## 2. Skills & Action Checks `[CHECK PDF: Basic Gameplay / Skills]`
Elke Action Check gebruikt `2D6 + Modifiers ≥ Target Number (TN)`. Een natuurlijke `2` op `2D6` is altijd een **Fumble**.

### Skill Complexiteit & Target Numbers
| Code | Type | Getrainde TN | Untrained TN | Untrained Formule |
| :--- | :--- | :---: | :---: | :--- |
| `SB` | Simple Basic | `7` | `12` | `Attr(link1) - 4` |
| `CB` | Complex Basic | `8` | `12` | `Attr(link1) - 5` |
| `SA` | Simple Advanced | `8` | `18` | `Attr(link1) + Attr(link2) - 4` |
| `CA` | Complex Advanced | `9` | `18` | `Attr(link1) + Attr(link2) - 5` |

### Tiered Skills `[CHECK PDF: Skills]`
* Sommige skills (o.a. `Martial Arts`, `Melee Weapons`, `Computers`, `Art`) hebben twee tiers (`lib/data/skills.dart`):
  * **Basic** (level `0`–`3`): Basic TN en één link-attribute (`Martial Arts`: `SB`, TN `7`, `RFL`).
  * **Advanced** (level `4+`): Advanced TN en twee link-attributes (`Martial Arts`: `SA`, TN `8`, `RFL + DEX`).
* Het voorbeeld *Ivan vs. Satosh* (p. 177) bevestigt TN `8` voor `Martial Arts` op level `6`.

### Specialisations
* Indien een karakter een specialisatie heeft op een skill (bijv. `Small Arms / Pistols`):
  * Matcht het wapen met de specialisatie: **`+1`** op de roll (zie voorbeeld *Portia*, p. 172).
  * Matcht het wapen niet met de specialisatie: **`-1`** op de roll.

---

## 3. Equipment, Consumables & Encumbrance
* **Consumables (Openstaand Requirement):**
  * Items met beperkte ladingen/toepassingen (zoals *Medkits*, *Stimpatches*, *Trauma Kits*, *Gas Cartridges*, *Power Packs*) moeten een `uses`/`charges` teller hebben.
  * Bij gebruik in de healing/treatment-dialoog of inventory wordt het aantal uses automatisch met `1` verlaagd (minimaal `0`).
* **Power Packs (PPS) & Ammo:**
  * Ranged en powered melee weapons verbruiken munitie of `PPS` (Power Pack Shots) per aanval (p. 171).
* **Encumbrance Modifiers (p. 178, p. 188):**
  * Encumbered: **`-1`**
  * Very Encumbered: **`-2`**
  * Overloaded: **`-3`**
  * *Stacked Personal Armor (p. 188):* Elke extra laag personal armor bovenop de eerste verhoogt Encumbrance met 1 niveau (maximaal 3 lagen personal armor).