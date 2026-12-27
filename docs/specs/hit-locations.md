# Specificatie: Hit Locations & Specific Wound Effects
**Bron:** *BattleTech RPG: A Time of War* — Optional Rules: Hit Locations (`pp. 190–192`) & Combat Modifiers (`p. 178`, `p. 183`)  
**Status:** Nagekeken in het regelboek (`pp. 178, 183, 190–191`). Keuzes die het boek niet beschrijft, zijn gemarkeerd als *Afspraak app*.

---

## 1. Hit Location Tabel (2D6) & Aimed Shot Modifiers
Wanneer de optionele Hit Location-regels actief zijn, wordt bij een treffer (zonder Aimed Shot) op `2D6` gerold om de geraakte locatie te bepalen (`p. 190`):

| 2D6 Roll | Locatie |
| :---: | :--- |
| `≤ 2` | Head |
| `3` | Left Foot |
| `4` | Left Hand |
| `5` | Left Arm |
| `6` | Torso |
| `7` | Legs |
| `8` | Torso |
| `9` | Right Arm |
| `10` | Right Hand |
| `11` | Right Foot |
| `≥ 12` | Head |

* **Torso:** rol `1D6`: `1–4` Chest, `5–6` Abdomen.
* **Legs:** rol `1D6` + richtingmodifier: `≤ 3` Left Leg, `≥ 4` Right Leg.
* **Richting van de aanval:** van links `-1`, van rechts `+1`, van voor of achter `0`. Van boven: rol een Legs-resultaat één keer opnieuw. Van onder: rol een Head-resultaat één keer opnieuw. Het tweede resultaat telt altijd.

| Locatie | Aimed Shot Mod (`p. 178`) | Schade-multiplier (`p. 191`) |
| :--- | :---: | :---: |
| Head | `-5` | `× 2` |
| Chest | `-2` | `× 1` |
| Abdomen | `-3` | `× 1` |
| Arm | `-3` | `× 0.5` |
| Leg | `-3` | `× 0.75` |
| Hand | `-5` | `× 0.25` |
| Foot | `-5` | `× 0.25` |

* **AP met Hit Locations (`p. 190`):** melee-wapens en Splash-wapens krijgen `-1 AP` (minimaal 0).

* **Aimed Shot beperkingen (`pp. 173, 176, 178`):**
  * Niet toegestaan bij **Blind Fire**, **Indirect Fire**, **Burst Fire** (wel bij *Controlled Burst* met `-1` extra) en **Suppression Fire**.
  * In Melee: Aimed Shot geldt voor de aanvaller; de verdediger gebruikt alleen Aimed Shot als hij een eventuele counterstrike op een specifieke locatie wil richten (`p. 176`).

---

## 2. Traits & Schade op Locatie (`p. 184`, `CombatCalculator.computeLocationDamage`)
De schade na armor wordt eerst met de locatie-multiplier vermenigvuldigd, daarna met relevante Traits. Rond pas het eindresultaat af, naar boven (`p. 190`):
* **Glass Jaw:** `ceil(schade × multiplier × 1.5)`
* **Toughness:** `ceil(schade × multiplier × 0.75)`
* *Afspraak app:* de multiplier geldt ook voor subduing damage (Fatigue), met de Fatigue-factor van de Trait. Het boek noemt geen uitzondering.

---

## 3. Specific Wound Effects vs. Base Injury Modifiers (`p. 178`, `p. 183`)
* **Belangrijke regel (`p. 178` voetnoot, `p. 183`):** Als de optionele Hit Location-regels in gebruik zijn, pas je de algemene **Base Injury Modifier** *niet* toe op reguliere acties en movement.
* In plaats daarvan gelden de **Specific Wound Effects** per geraakte locatie (`p. 191`):

| Locatie | Effect |
| :--- | :--- |
| Head | `1D6`: `1–4` Dazed, `5` Deafened, `6` Blinded |
| Chest | `1D6`: `1–3` geen, `4` Dazed, `5` Knockdown, `6` Internal Damage |
| Abdomen | `1D6`: `1–2` geen, `3–4` Dazed, `5` Knockdown, `6` Internal Damage |
| Arm | `-1` op acties met die arm (max `-2`) |
| Hand | `-2` op acties met die hand (max `-4`). Houdt de hand iets vast of grapplet hij: DEX-check, met Injury en Wound modifiers, om niet los te laten |
| Leg | Knockdown; alle movement `-2` meter per beurt (min 0) |
| Foot | Knockdown; alle movement `-1` meter per beurt (min 0) |

  * **Dazed:** `1D6` extra Fatigue. **Deafened / Blinded:** Level 3 Poor Hearing / Poor Vision. **Internal Damage:** `1D6` extra Standard damage en een Bleeding-check. **Knockdown:** RFL-check met Injury modifiers.
  * **Shattered Limb:** een treffer die het maximum zou overschrijden (arm `-3`, hand voorbij `-4`, of Walking MP **onder** 0). Het lichaamsdeel is onbruikbaar en er volgt een Bleeding-check.
  * *Afspraak app:* bij een ambidextrous karakter telt de minst gewonde kant (`HandedNess`). Het boek noemt hiervoor geen aparte regel.
* **Uitzondering (`p. 183`):** De algemene **Base Injury Modifier** blijft *wel* altijd van toepassing op **Consciousness Checks**, **Knockdown Checks** en **MedTech / Surgery (healing) Checks**.
* **Fatigue Modifiers (`p. 183`):** Gelden altijd onveranderd, ongeacht of Hit Locations aan staan.

---

## 4. Aangrenzende Locaties & Splash Damage (`CombatCalculator.weakestSplashLocation`, `p. 190`)
Bij wapens met **Splash (`S`)** onder Hit Location-regels zoekt het wapen het zwakste pantserpunt (laagste BAR voor het schadetype) tussen de geraakte locatie en de direct aangrenzende locaties:
* `Head` ↔ `Chest`
* `Chest` ↔ `Head`, `Abdomen`, `Left arm`, `Right arm`
* `Abdomen` ↔ `Chest`, `Left leg`, `Right leg`
* `Left arm` ↔ `Chest`, `Left hand` | `Right arm` ↔ `Chest`, `Right hand`
* `Left leg` ↔ `Abdomen`, `Left foot` | `Right leg` ↔ `Abdomen`, `Right foot`

* *Afspraak app:* het boek geeft geen lijst van aangrenzende locaties; bovenstaande lijst en het meetellen van de geraakte locatie zelf zijn onze keuze.
* *Afspraak app:* bij gestapelde armor telt de som van de BAR-waarden om de zwakste locatie te kiezen. De schade gaat daarna laag voor laag door de armor (`p. 188`).

---

## 5. Battle Armor Hit Locations (`p. 186`, `CombatCalculator.battleArmorLocationName`)
Voor Battle Armor worden handen/voeten en abdomen samengevoegd met de hoofdlocaties van het pak:
* `Head` → `Head`
* `Chest`, `Abdomen` → `Chest`
* `Left arm`, `Left hand` → `Left arm`
* `Right arm`, `Right hand` → `Right arm`
* `Left leg`, `Left foot` → `Left leg`
* `Right leg`, `Right foot` → `Right leg`

---

## 6. Falling Damage met Hit Locations (`p. 182`)
* Bij gebruik van Hit Locations rol je voor elke **5 punten schade** uit een val één hit location en pas je de schade (inclusief locatie-multiplier en armor op die locatie) daarop toe.