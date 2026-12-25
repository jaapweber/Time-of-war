# Encumbrance automatisch berekenen en toepassen

Labels: enhancement, needs-info

## Context

`Condition.encumberance` bestaat, maar `CombatCalculator` past de modifier niet toe; alleen het handmatige `customModifier`-veld kan dat opvangen. Er is ook geen berekening op basis van gewicht.

## Acceptatiecriteria

- [ ] `[CHECK PDF: p. 188]` drempels voor Encumbered, Very Encumbered en Overloaded staan in de spec
- [ ] Totale massa van equipment, wapens en armor bepaalt het niveau
- [ ] Elke extra laag personal armor verhoogt het niveau met 1, met maximaal 3 lagen
- [ ] Ranged en melee passen -1 / -2 / -3 toe en tonen dit in de opbouw
- [ ] De speler kan het niveau handmatig overschrijven
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/core-stats-and-skills.md` §3, pp. 178, 188
