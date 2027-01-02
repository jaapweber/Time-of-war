# Specificatie: Personal Combat & Damage Resolution
**Bron:** *BattleTech RPG: A Time of War* — Combat Chapter (`pp. 171–189`)

---

## 1. Ranged Combat (`pp. 171–175`, `p. 178`)
Elke aanval op een doelwit op `≥ 1 meter` afstand (niet in melee) is een ranged attack.

### Range Modifiers (`p. 171`, `p. 178`)
* **Point-Blank (`≤ 1m`):** `+1`
* **Short:** `+0`
* **Medium:** `-2`
* **Long:** `-4`
* **Extreme:** `-6` (verder dan Extreme = *Out of Range*, aanval niet toegestaan).
* **Extreme Range AP Penalty (`p. 180`):** `-1 AP` op Extreme Range (minimaal 0), **behalve** voor Gyrojet-wapens.

### Regels uit de wapennotities (`pp. 262–277`)
* **Needlers (`p. 268`, derde druk):** `-2 AP`, alleen tegen barriers.
* **Eigen range-modifiers** vervangen de standaardtabel, bijvoorbeeld de Sternsnacht Claymore.
* **Minimum range** (mortars, `p. 274`): binnen die afstand is geen aanval mogelijk.
* **Recharge:** het wapen slaat na een schot het genoemde aantal beurten over. De app waarschuwt, maar blokkeert niet.
* **Fumble:** sommige wapens lopen vast of ontploffen. De app toont het gevolg bij een natuurlijke 2.
* **Geen effect vanaf een BAR** (carbon nails): vanaf die BAR komt er geen schade door.

### Evade (`p. 168`)
* Evade is een Complex Action. Wie ontwijkt, kan die beurt niet aanvallen; zich verdedigen in melee kan wel.

### Cover & Line of Sight (`pp. 171–174`, `p. 178`)
* Light Cover (5–25%): `-1` | Moderate (26–50%): `-2` | Heavy (51–75%): `-3` | Full (76–100%): `-4`
* **Other Characters in LoF:** `-1` (maximaal één keer, ongeacht aantal karakters).
* **Blind Fire (`p. 173`, `p. 178`):** `-4` (vervangt Full Cover, telt *niet* dubbel op). Geen Aimed Shot en geen Careful Aim toegestaan.
* **Indirect Fire (`p. 174`, `p. 178`):** `-4` zonder spotter, `-2` met spotter (`+2` bonus). Telt als Blind Fire: cover komt er niet bovenop. Gemiste schoten scatteren `MoF` meters in een willekeurige richting (`1D6`).

### Attacker & Target Conditions (`p. 178`, `p. 184`)
* **Friendly Character in Melee with Target:** `-2` bij ranged (in melee `+2`).
* **Target Stunned / Surprised:** `+2`.
* **Grootte (`p. 178`):** battle armor is Large (`+1`), behalve PA(L): dat blijft Medium. De app neemt de grootte over van het gedragen pak.
* **Attacker Stunned:** mag niet aanvallen tot de Stun is afgeschud met een Simple Action (`p. 184`). De `-6` voor Stunned / Surprised geldt alleen in melee.

### Special Ranged Effects (`pp. 172–175`, `pp. 179–180`)
* **Careful Aim (`p. 172`, `p. 178`):** `+1` per Careful Aim-actie (max `+3`; `+4` met *Patient*, `+2` met *Impatient*).
* **Burst Fire (`B`, `p. 173`, `p. 179`):** Past weapon `Recoil` toe. Schade = `Weapon BD + MoS` (maximaal aantal afgevuurde schoten, begrensd door `Burst` rating). Geen Aimed Shot.
* **Controlled Burst (`p. 173`):** burst van 2–3 schoten. `Recoil` telt gewoon mee. Een Aimed Shot is toegestaan en kost dan `-1` extra; zonder Aimed Shot geldt die `-1` niet.
* **Suppression Fire (`p. 174–175`):** Verbruikt `2 × Burst rating` schoten. Modifier = `-6 + shotsPerMeter (1–5) + Recoil`. Schade gebruikt standaard MoS-regel (`floor(MoS × 0.25)`).
* **Area-Effect / Blast (`A`, `p. 172`, `p. 179`):** `+2` attack modifier. Splash en Area-Effect zijn samen één modifier (`p. 178`): `AS` geeft één keer `+2`. Effectieve MoS voor schade is altijd `0`. AP en BD dalen met `-1` per meter afstand vanaf impactpunt.
* **Splash (`S`, `p. 175`, `p. 179`):** `+2` attack modifier. Zonder Hit Locations: `+1 AP` (max 10). Met Hit Locations: `-1 AP` (min 0, `p. 190`) en zoekt zwakste aangrenzende locatie. *Geen `+1 AP` tegen Battle Armor (`p. 186`).*
* **Standard Ranged MoS Damage (`p. 179`, `p. 182`):** `Weapon BD + floor(MoS × 0.25)` (naar **beneden** afronden).

---

## 2. Melee Combat (`pp. 175–180`)
Melee is altijd een **Opposed Action Check** tussen Attacker en Defender. Maximaal 4 aanvallers per doelwit per beurt (`p. 175`).

### Uitkomsten van de Opposed Check (`p. 175`)
1. **Attacker slaagt & `Attacker MoS ≥ Defender MoS`:** Attacker raakt en doet schade.
2. **Attacker slaagt & `Attacker MoS < Defender MoS` (beiden slagen):** de defender kiest (errata v4.0, bij `p. 175`): de aanval volledig afweren (niemand krijgt schade), of een **Mutual Hit** (beide partijen doen schade).
3. **Attacker faalt & Defender slaagt:** Defender voert een **Counterstrike** uit en doet schade aan Attacker.
4. **Beiden falen:** Niemand raakt, geen schade.
* **Immobile / Inanimate Target (`p. 175`):** Faalt defense automatisch met **MoF `-3`**.

### Melee Modifiers (`p. 175–176`, `p. 178`)
Beide partijen passen modifiers toe alsof zij zelf de aanvaller zijn:
* Defending vs. Melee / Secondary Target: `-1`
* Off-hand (niet Ambidextrous): `-1`
* Attacking from Behind: `+1`
* Friendly Character in Melee with Target: `+2`
* Target Prone / Crawling in Melee Range: `+2`
* Attacker Stunned / Surprised: `-6` | Target Stunned / Surprised: `+2`
* Using Ranged Weapon in Melee (`p. 176`, `p. 178`): `-2` melee penalty + `+1` Point-Blank (geen cover modifier).
* Weapon-specifieke notes (bijv. Katana `+1`, Vibroaxe `-1`, Axe `-2`, Nunchaku `OPPONENT -2 TO DEFENSE ROLL`).

### Blind Fighting (`p. 176`)
* Geldt als de aanvaller zijn doelwit niet kan zien: door een deur of gordijn, in volledig donker of geblinddoekt.
* Modifier: `-4` (Full Cover), bovenop de gewone modifiers. Dit is de uitzondering op de regel dat cover in melee niet telt (`p. 175`).
* Geen Aimed Shot.
* Per vechter bepaald: een verdediger die de aanvaller wél ziet, rolt zonder `-4`.
* **Door een barrier:** bij een treffer eerst de barrier afhandelen, daarna de armor van het doelwit (`pp. 185–189`).
* **AP 0** kan niet door een barrier met `BAR ≥ 1`. Unarmed en stunwapens kunnen dat dus nooit.
* **Darkness (`p. 236`):** Dim `-1`, Dark `-2`, Very Dark `-3`, Pitch Black `-4`; binnen bereik `+2`, behalve bij Dim.
* *Afspraak app:* Blind Fighting vervangt de Darkness-modifier. Het boek zegt niet of ze optellen.

### Melee Damage Formule (`p. 180`, `p. 182`)
* **Net MoS:**
  * Beiden geslaagd: `Winner MoS - Loser MoS`
  * Verliezer gefaald: `Winner MoS + abs(Loser MoF)`
  * Verliezer rolde een Fumble: altijd gefaald, met de MoF volgens de normale berekening (`2 + modifiers - TN`). Halen de modifiers alleen al de TN, dan is de MoF `0`.
* **Unarmed:** `AP 0M`, `BD = ceil(STR ÷ 4) + ceil(Net MoS × 0.25)` — altijd **Subduing (`D` = Fatigue)**.
* **Armed:** `Weapon AP`, `BD = Weapon BD + ceil(STR ÷ 4) + ceil(Net MoS × 0.25)` (tenzij weapon note `"DO NOT ADD STR"` bevat).
* **Subduing met dodelijk wapen (`p. 177`):** Toegestaan bij `Melee Weapons Skill ≥ 2` (zet Standard om naar Fatigue).
* **Knockdown (Optioneel, `p. 180`):** Non-grappling melee hit met Net MoS `≥ 3` kan doelwit neerhalen.

### Grapple (`p. 176`, `p. 178`)
* Initiëren: `-1` op aanval, doet **geen schade** en geeft **geen Stun**.
* Attacker slaagt & Defender faalt → Defender is *grappled*.
* Attacker faalt & Defender slaagt → Grapple wordt omgedraaid (Attacker is *grappled*).
* **Maintain (`p. 176`):** elke beurt een Simple Action in plaats van een melee-aanval. Opposed STR Attribute Check, met beider Martial Arts-level, Injury modifier en de grapple-modifiers. De grapple breekt als de grappler faalt of de grappled een hogere MoS heeft.
* *Afspraak app:* de grapple-check gebruikt `TN 12` van een Single Attribute Check. De tabel op `p. 177` noemt de TN van Martial Arts; dat spreekt `p. 176` tegen.
* **Break (`p. 176`):** Simple Action voor de grappled; bij meer grapplers een check tegen elke grappler.
* Tijdens grapple: Grappler krijgt `+2`, Grappled krijgt `+1` op melee-acties tegen elkaar.

---

## 3. Damage Effects, Continuous Damage & End Phase (`pp. 179–189`)
* **Standard Damage Hit (`p. 180`, `p. 182`, `p. 184`):** Geeft de schade + **`1` Fatigue** + **Stun** + vereist **Consciousness Check**.
* **Subduing (`D`) Hit (`p. 182`, `p. 184`):** Schade gaat volledig naar **Fatigue** (geen extra +1 Fatigue), geeft **Stun** + vereist **Consciousness Check**.
* **Base Injury Modifier (`p. 182–183`):** `-1` per `25%` (of deel daarvan) van Standard damage capacity: `ceil(4 × damage ÷ capacity)`, maximaal `-4`. Verlaagt ook Walking/Running MP. *(Met Hit Locations: niet op gewone acties, wél op Consciousness/Knockdown/Healing.)*
* **Fatigue Modifier (`p. 183`):** `-(Fatigue - WIL)` zodra `Fatigue > WIL`. Geen effect op MP.
* **Consciousness Check (`p. 184`):** Single Attribute Check (`TN 12`) met modifier `WIL + BOD + Injury Mod + Fatigue Mod`.
* **Bleeding (`p. 181`, `p. 184`):** Bij Standard damage `> ceil(BOD ÷ 2)` een ongemodificeerde BOD-check. Bij falen: `1` Standard damage (+1 Fatigue) en een Consciousness Check per End Phase, zonder Stun, tot gestopt met MedTech.
* **Continuous Damage (`pp. 180–181`):** verwerkt in de End Phase met MoS `0`. Elke beurt met Standard damage geeft `1` Fatigue; nooit Stun.

| Bron | Schade per End Phase | Einde | Armor |
| :--- | :--- | :--- | :--- |
| Bleeding | 1 Standard | MedTech | Geen effect |
| Verdrinken / stikken | 2 Fatigue | Ademlucht | Geen effect |
| Vacuüm | 5 Standard | Gesloten druk-pak zonder BAR 0 | Alleen zo'n pak |
| Gewoon vuur | 3E/2C | Gedoofd | Werkt en slijt |
| Inferno (incendiary gel) | Halve BD, zelfde AP, minimaal 5E/4C | Gedoofd | Werkt en slijt |
| Ander wapen met `C` | Halve BD, daarna elke End Phase opnieuw de helft (ceil), zelfde AP | Na de beurt met BD 1 | Werkt en slijt |
| Gif | Halve Strength | Na Duration beurten | Geen effect |
| Atmosferische gifstoffen | AP/BD van de stof (type `S`) | Buiten bereik | Alleen filter met BAR hoger dan AP |

* De treffer zelf doet bij wapens eerst de volle schade.
* **Falling (`p. 181–182`):** `≤ 5m`: geen schade (wel Stun bij ongecontroleerde val). `> 5m`: `AP = round(0.1 × m)` (max `10M`), `BD = ceil(0.2 × m)`. Zachte ondergrond: halveer AP en BD (ceil).
* **Knockdown Check (`p. 192`):** Single Attribute Check op RFL (`TN 12`) met Injury- en Fatigue-modifiers. Mislukt: prone en Stun. Wie al prone is, rolt niet.
* *Afspraak app:* Continuous damage van wapens en vuur raakt elke End Phase dezelfde locatie, met de armor en multiplier van die locatie. Het boek noemt geen locatie.
* **Traits (`p. 184`):**
  * *Glass Jaw:* Physical `× 1.5` (ceil), Fatigue `× 2`.
  * *Toughness:* Physical `× 0.75` (ceil), Fatigue `× 0.5`, waarbij een half punt naar beneden gaat (errata v4.0 bij `p. 189`; `p. 184` zegt nog naar boven, besluit in #76).
  * *Fit / Handicap:* Fatigue door inspanning en Continuous damage `× 0.5` (naar beneden) of `× 2`.
  * *Pain Resistance:* `+1` op Injury-modifiers; negeert Stun zolang damage `< BOD` (`p. 121`, `p. 184`; niet bij gelijk). Standard en Fatigue tellen daarbij samen, zo lezen we `p. 121`; `p. 184` is minder duidelijk.
* **End Phase Fatigue Recovery (`p. 189`):** Complex Action (max Walk) herstelt `BOD` punten Fatigue. Bewusteloze karakters herstellen ook `BOD` Fatigue per End Phase.