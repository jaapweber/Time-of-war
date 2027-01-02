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
* **Zijden (`p. 325`):** armor staat per voertuig als `Front/Side/Rear`, bij VTOL's als `Front/Side/Rear/Rotor`, met één BAR voor het hele voertuig.
* *Afspraak app:* de speler kiest de geraakte zijde. De Hit Location-tabel en critical hits staan in *Total Warfare* (`p. 211`) en vallen buiten de app.
* *Afspraak app:* staat een zijde op `0`, dan meldt de app dat de armor is doorbroken en beslist de GM verder. Internal structure (`p. 186`: zelfde BAR als de armor) houdt de app niet bij; het regelboek geeft geen punten per voertuig.

### Voertuigen (`pp. 324–325`)
| Voertuig | Armor F/S/R(/Rotor) | BAR |
| :--- | :---: | :---: |
| Routemaster Hoverbus | 1/1/1 | 3 |
| Crimson Streak Hover Racer | 3/2/1 | 8 |
| Bayamo Hoverbike | 1/1/1 | 2 |
| Slipper LX Hovercar | 1/1/1 | 4 |
| Air Car Hovercraft | 2/2/1 | 3 |
| Feicui Aircar Hovercraft | 2/2/1 | 2 |
| Hurricane Hover Car | 2/1/2 | 2 |
| Turbofan Car | 1/1/1 | 2 |
| Coanda Personal WiGE | 1/1/1 | 6 |
| Saturnus V Racer | 2/1/2 | 6 |
| Blue Nova Sports Car | 1/1/1 | 2 |
| Aston-Martin Fiver Roadster | 0/0/0 | 2 |
| A-M Fiver Traveler Minivan | 2/2/2 | 4 |
| Flashbang ZZ10000 Motorcycle | 0/0/0 | 2 |
| Skoda "Growler" Utility Truck | 1/1/1 | 2 |
| Bulldog Medium Truck | 1/1/1 | 2 |
| Avanti Luxury Sedan | 3/2/2 | 3 |
| Jeep | 2/2/2 | 5 |
| Jitney (Minibus) | 4/3/2 | 3 |
| Macadam Ground Car | 2/1/1 | 2 |
| Speeder | 3/1/1 | 5 |
| Transport, Heavy | 6/5/5 | 5 |
| Typhoon Ground Car | 3/1/1 | 2 |
| Jet Sled Tracked Snowmobile | 0/0/0 | 2 |
| Jetta Coruna 4X Jet | 15/9/6 | 2 |
| Zanadu Air Bus Jet | 13/13/13 | 6 |
| Soar Helicopter | 5/3/2/2 | 4 |
| Whitestreak Jetski | 0/0/0 | 2 |
| Atlantia Luxury Yacht | 25/16/11 | 3 |

---

## 4. Battle Armor & Exoskeletons (`pp. 185–187`)
* **Penetrerende schade naar de drager (`p. 186`):**
  * Bereken eerst de Tactical Armor Damage op de geraakte locatie (`BD_after_BAR ÷ BAR`, normaal afgerond).
  * Als het pak **`> 1` punt Tactical Armor Damage** oploopt, krijgt de drager voor elk extra punt (**`Tactical Damage - 1`**) **`1` punt Standard Damage** binnen.
  * **Exoskeletons:** vermenigvuldig deze penetrerende schade met **`3`** (`3 × (Tactical Damage - 1)`).
* **Subduing/Fatigue (`p. 186`):** 0 schade aan Tactical Armor, en dus ook 0 aan de drager.
* **Locatie vernietigd (`p. 186`):** de drager krijgt ook dan `Tactical Damage - 1`, gerekend met de volledige Tactical Damage, ook als die hoger is dan de resterende punten. Voorbeeld: 3 punten over en 5 Tactical Damage geeft `4` schade. *Afspraak app:* het boek geeft hiervoor geen aparte formule.
* **BAR 0:** voor battle armor niet beschreven. *Afspraak app:* volg de barrier-regel (`p. 188`): een aanval die schade doet, vernietigt de locatie. De Tactical Damage is dan het aantal resterende punten. Deel nooit door 0.
* **Splash-wapens (`p. 186`):** krijgen **geen** `+1 AP` bonus tegen Battle Armor.
* **Fire-Resistant Armor (`p. 187`):** biedt `BAR 10` tegen Incendiary damage.
* **Exoskeletons zonder Extended Life Support (`p. 187`):** verlaag alle BAR-waarden met `-2` (minimaal `0`).

### Type `S` tegen battle armor (`pp. 186, 238, 269, 282-284, 318, 320`)
| Soort | Regel |
| :--- | :--- |
| Sonic | BAR `5`; werkt niet in een atmosfeer dunner dan Thin (`p. 269`). *Afspraak app:* wat overblijft is Fatigue voor de drager, het pak krijgt geen schade |
| Flash | BAR `10`, dus nooit effect (`pp. 282-284`) |
| Gas | Geen effect op een gesloten pak (`pp. 238, 318`) |
| Stun ordnance | *Afspraak app:* geen effect, tenzij de GM anders beslist |
| Radium | *Afspraak app:* Ballistic-BAR en de gewone regels voor battle armor. Komt er schade door, dan krijgt de drager ook een dosis radiumgif (`p. 320`) |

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
  * Integrity-verlies = `BD_after_BAR ÷ BAR` (zie *Nick vs. Cherry Tree* p. 188: `8 ÷ 4 = 2` integrity damage). Normaal afronden, geen minimum van 1 (`pp. 186–187`).
* **Stacked Armor (`pp. 188–189`):**
  * Los lagen altijd op **van buiten naar binnen** (eerst Barrier, dan buitenste Personal Armor, dan binnenste laag).
  * Elke laag met `BAR > current AP` verlaagt zowel `AP` als `BD` met `(BAR - AP)` voordat de schade doorgaat naar de volgende laag.
  * Als `BD` op `0` uitkomt, is de aanval gestopt.
---

## Vergelijking met Lostech

*Lostech: The MechWarrior Equipment Guide* (FASA, 2000) hoort bij *MechWarrior, Third Edition*, de voorganger van dit spel. Bij verschil gaat *A Time of War* voor. Let op bij overnemen: Lostech rekent met TN-modifiers, dus daar is `+1` slechter. De battle armor-regels (DEX/RFL-aftrek, één Melee AP per pak, HarJel) gelden hier niet.

Personal armor mag niet samen met een exoskeleton of power armor gedragen worden (errata v4.0 bij `p. 289`); de app waarschuwt.
