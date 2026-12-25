# Bug: Splash-wapens krijgen verkeerde modifiers

Labels: bug, ready-for-agent

## Context

- `modifyDamageForMoSandEffect` geeft Splash `-1 AP`; de spec zegt `+1 AP` (maximaal 10) zonder hit locations.
- `calculateRangedToHitModifiers` geeft alleen `+2` als het effect exact `'A'` is. Wapens met `S`, `BS`, `CS`, `BCS` en `AS` missen de bonus.
- Met hit locations zoekt Splash de zwakste aangrenzende locatie en geldt de AP-bonus niet.

## Acceptatiecriteria

- [ ] `S` en `A` geven +2 op de aanval, ook in combinaties. `[CHECK PDF: p. 178]` of `AS` één of twee keer telt; tot dan één keer
- [ ] Splash verlaagt AP nooit
- [ ] +1 AP geldt alleen zonder hit locations en nooit tegen Battle Armor
- [ ] Tests per effectcode
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §1, pp. 175, 178–179; `docs/specs/armor-ba-vehicles.md` §4, p. 186
