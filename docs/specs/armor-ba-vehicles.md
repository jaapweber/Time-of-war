# Specificatie: Personal Armor, Barriers, Battle Armor & Vehicles
**Bron:** *BattleTech RPG: A Time of War* — Armor and Barrier Effects (`pp. 185–189`)

---

## 1. Basisregel: AP vs. BAR (`p. 185`)
* Personal Armor heeft 4 BAR-waarden: **`Melee / Ballistic / Energy / Explosive`** (`M/B/E/X`).
* Tactical Armor (Vehicles) en Barriers hebben 1 algemene BAR-waarde.
* Battle Armor is een hybride: gebruikt **4 BAR-waarden** én **Tactical Armor Points (Integrity)**.
* **Vergelijking:**
  * Als `Attack AP ≥ Armor BAR`: de armor reduceert de schade **niet**.
  * Als `Attack AP < Armor BAR`: verlaag zowel `Attack AP` als `Attack BD` met `(BAR - AP)` (minimaal `0`).

---

## 2. Personal Armor Degradation (`p. 186`)
* Wanneer een **Standard damage**-aanval (niet Fatigue-only) door personal armor heen dringt en **`≥ 5` punten schade** overhoudt:
  * **Alle 4 BAR-waarden** van dat pantserstuk dalen met **`-1`** (minimaal `0`).
  * Zodra alle 4 BAR-waarden `0` zijn, is het pantser vernietigd.

---

## 3. Vehicles / Tactical Armor (`pp. 185–186`)
* Karakters in een voertuig met Tactical Armor kunnen niet direct worden geraakt (tenzij een lichaamsdeel zichtbaar is via bijv. een open raam).
* Tactical Armor verliest **geen BAR**, maar verliest **Tactical Armor Points** per geraakte locatie:
  * `Tactical Damage = round(Penetrating Standard BD ÷ Armor BAR)` (in het *Casey vs. Ground Car* voorbeeld op p. 186: `5 ÷ 4 = 1.25 → 1`; in *Peter vs. Phalanx* p. 187: `14 ÷ 6 = 2.33 → 2`).
  * Subduing/Fatigue-aanvallen beschadigen Tactical Armor niet.

---

## 4. Battle Armor & Exoskeletons (`pp. 185–187`)
* **Penetrerende schade naar de drager (`p. 186`):**
  * Bereken eerst de Tactical Armor Damage op de geraakte locatie (`BD_after_BAR ÷ BAR`, normaal afgerond).
  * Als het pak **`> 1` punt Tactical Armor Damage** oploopt, krijgt de drager voor elk extra punt (**`Tactical Damage - 1`**) **`1` punt Standard Damage** binnen.
  * **Exoskeletons:** vermenigvuldig deze penetrerende schade met **`3`** (`3 × (Tactical Damage - 1)`).
* **Subduing/Fatigue (`p. 186`):** 0 schade aan Tactical Armor, en dus ook 0 aan de drager.
* **Locatie vernietigd (`p. 186`):** de drager krijgt ook dan `Tactical Damage - 1`, gerekend met de volledige Tactical Damage, ook als die hoger is dan de resterende punten. Voorbeeld: 3 punten over en 5 Tactical Damage geeft `4` schade. *Afspraak app:* het boek geeft hiervoor geen aparte formule.
* **BAR 0:** voor battle armor niet beschreven. *Afspraak app:* volg de barrier-regel (`p. 188`): een aanval die schade doet, vernietigt de locatie. Deel nooit door 0.
* **Splash-wapens (`p. 186`):** krijgen **geen** `+1 AP` bonus tegen Battle Armor.
* **Fire-Resistant Armor (`p. 187`):** biedt `BAR 10` tegen Incendiary damage.
* **Exoskeletons zonder Extended Life Support (`p. 187`):** verlaag alle BAR-waarden met `-2` (minimaal `0`).

### Battle Armor BAR Tabel (`p. 187`)
| Tactical Armor | BAR (Clan) | BAR (Inner Sphere) |
| :---: | :---: | :---: |
| 1 | 4/4/5/4 | 4/4/5/4 |
| 2 | 5/5/6/5 | 4/5/6/5 |
| 3 | 6/5/6/5 | 5/5/6/5 |
| 4 | 7/6/6/6 | 6/6/6/5 |
| 5 | 7/7/6/6 | 7/7/6/6 |
| 6 | 8/7/6/6 | 8/7/6/6 |
| 7 | 8/7/7/7 | 8/7/6/6 |
| 8 | 9/7/7/7 | 9/7/7/7 |
| 9 | 9/8/7/7 | 9/8/7/7 |
| 10 | 9/8/8/8 | 9/8/8/7 |
| 11 | 9/9/8/8 | 9/8/8/8 |
| 12 | 10/9/8/8 | 9/9/8/8 |
| 13 | 10/9/9/8 | 10/9/8/8 |
| 14 | 10/9/9/8 | 10/9/9/8 |
| 15 | 10/9/9/9 | 10/9/9/9 |
| 16–18 | 10/10/9/9 | 10/10/9/9 |

---

## 5. Barriers & Stacked Armor (`pp. 187–189`)
* **Barriers:** Gebruiken BAR + Integrity Points (`p. 187`).
  * `BAR 0` barriers worden direct vernietigd bij elke schadetoebrengende treffer (`p. 188`).
  * Integrity-verlies = `BD_after_BAR ÷ BAR` (zie *Nick vs. Cherry Tree* p. 188: `8 ÷ 4 = 2` integrity damage).
* **Stacked Armor (`pp. 188–189`):**
  * Los lagen altijd op **van buiten naar binnen** (eerst Barrier, dan buitenste Personal Armor, dan binnenste laag).
  * Elke laag met `BAR > current AP` verlaagt zowel `AP` als `BD` met `(BAR - AP)` voordat de schade doorgaat naar de volgende laag.
  * Als `BD` op `0` uitkomt, is de aanval gestopt.