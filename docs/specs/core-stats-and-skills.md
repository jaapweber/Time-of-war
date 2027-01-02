# Specificatie: Core Attributes, Skills, Equipment & Consumables
**Bron:** *BattleTech RPG: A Time of War* (Core Rulebook)  
**Status:** Levend document, nagekeken in het regelboek. Keuzes die het boek niet beschrijft, zijn gemarkeerd als *Afspraak app*.

---

## 1. Attributes & Link Modifiers (`p. 41`)
Karakters hebben 8 kern-attributes: `STR`, `BOD`, `RFL`, `DEX`, `INT`, `WIL`, `CHA`, `EDG`.

### Attribute Link Modifier Tabel
Gebruikt bij getrainde Skill Checks. Untrained checks gebruiken de attribute-score zelf, met `-4` (`p. 38`, `p. 41`).

**Leidende bron:** de gecorrigeerde derde druk (2022) plus errata v4.0 (17 november 2024). De pdf uit januari 2010 is een vroege versie en wijkt op punten af (#64).
| Attribute Score | Link Modifier |
| :--- | :---: |
| 0 | `-4` |
| 1 | `-2` |
| 2–3 | `-1` |
| 4–6 | `0` |
| 7–9 | `+1` |
| 10 | `+2` |
| 11+ | `floor(score ÷ 3)`, maximaal `+5` |

### Afgeleide Waarden (p. 179, p. 183–184)
* **Standard Damage Capacity:** `2 × BOD` (meer dan `2 × BOD` Standard damage = dood, p. 184).
* **Fatigue Capacity:** `2 × WIL` (meer dan `2 × WIL` Fatigue = bewusteloos, overtollige Fatigue vloeit over naar Standard damage, p. 179).
* **Unarmed / Melee STR Bonus:** `ceil(STR ÷ 4)` (p. 180).

---

## 2. Skills & Action Checks (`pp. 38–41`, `pp. 140–142`)
Elke Action Check gebruikt `2D6 + Modifiers ≥ Target Number (TN)`. Een natuurlijke `2` op `2D6` is altijd een **Fumble** en faalt automatisch (`p. 41`).

### Skill Complexiteit & Target Numbers
| Code | Type | Getrainde TN | Untrained TN | Untrained Formule |
| :--- | :--- | :---: | :---: | :--- |
| `SB` | Simple Basic | `7` | `12` | `Attr(link1) - 4` |
| `CB` | Complex Basic | `8` | `12` | `Attr(link1) - 4` |
| `SA` | Simple Advanced | `8` | `18` | `Attr(link1) + Attr(link2) - 4` |
| `CA` | Complex Advanced | `9` | `18` | `Attr(link1) + Attr(link2) - 4` |

### Natuurlijke 12 (`pp. 41–42`)
* Rol `1D6` extra en tel die op. Is dat een 6, rol dan nog eens, tot maximaal drie extra dobbelstenen.
* Een natuurlijke 30 (`12 + 6 + 6 + 6`) is een *miraculous feat*: die slaagt altijd.
* Geldt voor elke Action Check, ook voor aanvallen.

### Edge (`pp. 42–43`)
* **Vóór de worp:** `+2` per punt Edge. **Na de worp:** `+1` per punt.
* Een ander personage (het doelwit) kan Edge verbranden tegen de worp: `-2` of `-1` per punt.
* **Opnieuw rollen** kost 1 punt. Eerdere Edge-modifiers op die worp vervallen.
* Per worp verbrandt elk personage maar één keer Edge.

### Verwondingen en skills (`p. 183`, `p. 191`)
* De algemene Injury Modifier telt alleen waar het boek hem noemt: Consciousness, Knockdown, opstaan, grapple en behandeling. Gewone Action Checks hebben hem niet.
* Wonden aan armen of handen tellen wel bij elke worp die op armen of handen leunt. De app gaat daarvan uit bij een link met `STR` of `DEX`; de speler kan dat per check aanpassen.

### Tiered Skills (`pp. 141–142`)
* Zes skills hebben twee tiers (`lib/data/skills.dart`):
  * **Basic** (level `0`–`3`): Basic TN en één link-attribute (`Martial Arts`: `SB`, TN `7`, `RFL`).
  * **Advanced** (level `4+`): Advanced TN en twee link-attributes (`Martial Arts`: `SA`, TN `8`, `RFL + DEX`).

| Skill | Basic (level 0–3) | Advanced (level 4+) |
| :--- | :--- | :--- |
| Art | DEX, 8 / CB | DEX + INT, 9 / CA |
| Computers | INT, 8 / CB | DEX + INT, 9 / CA |
| Interest | INT, 8 / CB | INT + WIL, 9 / CA |
| Martial Arts | RFL, 7 / SB | RFL + DEX, 8 / SA |
| Melee Weapons | DEX, 7 / SB | RFL + DEX, 8 / SA |
| Prestidigitation | DEX, 7 / SB | RFL + DEX, 8 / SA |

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
* **Power Packs (PPS) & Ammo (p. 171, p. 264, p. 306):**
  * Ranged aanvallen verbruiken munitie of `PPS` (Power Points per Shot), ook als de aanval mist (p. 171).
  * Bij melee-wapens telt één beurt als één shot (p. 264): het verbruik is `PPS` per beurt waarin het wapen wordt gebruikt.
  * *Afspraak app:* een counterstrike in dezelfde beurt kost niets extra. Het boek noemt dit geval niet apart.
  * Aantal beurten of shots per pack = `floor(PP ÷ PPS)`. Capaciteit (p. 306): Power Pack `20 PP`, Micro `15 PP`, Satchel Battery `100 PP`, Military `200 PP`. Clan, high-capacity en quick-charge wijken af.
  * **PPS van melee-wapens (p. 264):**

| PPS | Wapens |
| :---: | :--- |
| 1 | Medusa Whip, Mini Stunstick, Neural Lash, Stunstick, Stun-Staff (Single-End), Monowire, Vibroblade/Vibrodagger, Vibrosword |
| 2 | Neural Whip, Stun-Staff (Double-End), Vibroaxe, Vibrokatana, Vibrosword (Clan) |
| 3 | Vibromace |

  * *Medusa Whip:* `+1D` BD per `0,25` extra PPS, tot maximaal `9D` bij `3 PPS`.

### Encumbrance (p. 170, p. 178, p. 188)
| STR | Encumbered | Very Encumbered | Overloaded |
| :---: | :---: | :---: | :---: |
| 0 | 0,1 kg | 0,5 kg | 1 kg |
| 1 | 5 kg | 10 kg | 15 kg |
| 2 | 10 kg | 20 kg | 25 kg |
| 3 | 15 kg | 30 kg | 50 kg |
| 4 | 20 kg | 40 kg | 75 kg |
| 5 | 30 kg | 60 kg | 100 kg |
| 6 | 40 kg | 80 kg | 125 kg |
| 7 | 55 kg | 110 kg | 150 kg |
| 8 | 70 kg | 140 kg | 200 kg |
| 9 | 85 kg | 170 kg | 250 kg |
| 10 | 100 kg | 200 kg | 300 kg |
| 11+ | STR × 15 kg | STR × 30 kg | STR × 45 kg |

* Een drempel geldt vanaf het genoemde gewicht (`≥`). Rond het totaal bij STR 1+ naar boven af op hele kg.
* **Encumbering items (p. 170):** alleen zo'n item dragen maakt je Encumbered. Ben je dat al door gewicht, dan stijgt het niveau met 1.
* *Afspraak app:* meerdere encumbering items samen tellen als 1 niveau. Het boek noemt dit geval niet.
* **Stacked Personal Armor (p. 188):** elke laag boven de eerste verhoogt het niveau met 1; maximaal 3 lagen.
* Het niveau komt nooit boven Overloaded.

| Niveau | Attack modifier (ranged en melee, p. 178) | Movement (p. 170) | Extra Fatigue, einde beurt (p. 170) |
| :--- | :---: | :--- | :--- |
| Encumbered | `-1` | MP-kosten × 2 | 1 bij sprint of melee |
| Very Encumbered | `-2` | MP-kosten × 3 | 1 bij melee of alles behalve walk/crawl |
| Overloaded | `-3` | Geen; met toestemming van de GM 1 MP per beurt, als crawl | Niet genoemd |

* In melee geldt de modifier voor beide partijen, elk met het eigen niveau (p. 175).
* Bestuurders van battle armor en vehicles hebben geen movement-nadeel (p. 170). De errata v4.0 geeft battle armor een STR-bonus voor encumbrance.
