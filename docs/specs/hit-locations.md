# Specificatie: Hit Locations & Specific Wound Effects
**Bron:** *BattleTech RPG: A Time of War* — Optional Rules: Hit Locations (`pp. 190–192`) & Combat Modifiers (`p. 178`, `p. 183`)  
**Status:** Gedeeltelijk geverifieerd via Combat-PDF (`pp. 178, 183`) en huidige app-implementatie (`CombatCalculator`). Details van `pp. 190–192` zijn gemarkeerd met `[CHECK PDF]` ter eindcontrole.

---

## 1. Hit Location Tabel (2D6) & Aimed Shot Modifiers
Wanneer de optionele Hit Location-regels actief zijn, wordt bij een treffer (zonder Aimed Shot) op `2D6` gerold om de geraakte locatie te bepalen (`[CHECK PDF: p. 190]`):

| 2D6 Roll | Locatie | Aimed Shot Mod (`p. 178`) | Schade-multiplier (App / `[CHECK PDF: p. 190]`) |
| :---: | :--- | :---: | :---: |
| `2` | Head | `-5` | `× 2.0` |
| `3–4` | Left Arm | `-3` | `× 0.5` (ceil) |
| `5` | Left Hand | `-5` | `× 0.25` (ceil) |
| `6–8` | Chest | `-2` | `× 1.0` |
| `9` | Abdomen | `-3` | `× 1.0` |
| `10` | Right Arm | `-3` | `× 0.5` (ceil) |
| `11` | Right Hand | `-5` | `× 0.25` (ceil) |
| `12` | Legs / Feet (Left/Right Leg, Left/Right Foot) | Leg `-3` / Foot `-5` | Leg `× 0.75` (ceil) / Foot `× 0.25` (ceil) |

* **Aimed Shot beperkingen (`pp. 173, 176, 178`):**
  * Niet toegestaan bij **Blind Fire**, **Indirect Fire**, **Burst Fire** (wel bij *Controlled Burst* met `-1` extra) en **Suppression Fire**.
  * In Melee: Aimed Shot geldt voor de aanvaller; de verdediger gebruikt alleen Aimed Shot als hij een eventuele counterstrike op een specifieke locatie wil richten (`p. 176`).

---

## 2. Traits & Schade op Locatie (`p. 184`, `CombatCalculator.computeLocationDamage`)
Na het toepassen van de locatie-multiplier op de penetrerende schade worden relevante Traits toegepast:
* **Glass Jaw:** `ceil(scaledDamage × 1.5)`
* **Toughness:** `ceil(scaledDamage × 0.75)`

---

## 3. Specific Wound Effects vs. Base Injury Modifiers (`p. 178`, `p. 183`)
* **Belangrijke regel (`p. 178` voetnoot, `p. 183`):** Als de optionele Hit Location-regels in gebruik zijn, pas je de algemene **Base Injury Modifier** *niet* toe op reguliere acties en movement.
* In plaats daarvan gelden de **Specific Wound Effects** per geraakte locatie (`[CHECK PDF: p. 190–191]`):
  * **Arm / Hand verwondingen:** geven directe modifiers (`leftArmModifier`, `leftHandModifier`, `rightArmModifier`, `rightHandModifier`) op acties met die hand/arm (rekening houdend met `HandedNess`: left, right, ambidextrous).
  * **Leg / Foot verwondingen:** verlagen movement rates en kunnen Knockdown/Mobility penalties geven `[CHECK PDF: p. 191]`.
  * **Head / Chest / Abdomen verwondingen:** extra risico op Consciousness, Bleeding of directe incapacitated-effecten `[CHECK PDF: p. 191]`.
* **Uitzondering (`p. 183`):** De algemene **Base Injury Modifier** blijft *wel* altijd van toepassing op **Consciousness Checks**, **Knockdown Checks** en **MedTech / Surgery (healing) Checks**.
* **Fatigue Modifiers (`p. 183`):** Gelden altijd onveranderd, ongeacht of Hit Locations aan staan.

---

## 4. Aangrenzende Locaties & Splash Damage (`CombatCalculator.weakestSplashLocation`, `[CHECK PDF: p. 191]`)
Bij wapens met **Splash (`S`)** onder Hit Location-regels zoekt het wapen het zwakste pantserpunt (laagste BAR voor het schadetype) tussen de geraakte locatie en de direct aangrenzende locaties:
* `Head` ↔ `Chest`
* `Chest` ↔ `Head`, `Abdomen`, `Left arm`, `Right arm`
* `Abdomen` ↔ `Chest`, `Left leg`, `Right leg`
* `Left arm` ↔ `Chest`, `Left hand` | `Right arm` ↔ `Chest`, `Right hand`
* `Left leg` ↔ `Abdomen`, `Left foot` | `Right leg` ↔ `Abdomen`, `Right foot`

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