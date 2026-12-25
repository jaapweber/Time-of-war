# Fatigue-overloop, bewusteloosheid en dood

Labels: enhancement, ready-for-agent

## Context

`fatiguePerson` kapt Fatigue af op `2 × WIL`; het overschot verdwijnt en het karakter blijft bij bewustzijn. `damagePerson` kapt af op de capaciteit, zodat de app niet kan zien of iemand dood is.

## Acceptatiecriteria

- [ ] Fatigue boven `2 × WIL` maakt bewusteloos; het overschot wordt Standard damage
- [ ] Meer Standard damage dan `2 × BOD` markeert het karakter als dood
- [ ] Precies op de grens is nog niet dood of bewusteloos
- [ ] Oude opgeslagen karakters blijven laden
- [ ] Tests op en net boven beide grenzen
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/core-stats-and-skills.md` §1, pp. 179, 184
