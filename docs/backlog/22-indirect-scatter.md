# Scatter bij gemist indirect fire

Labels: enhancement, ready-for-agent

## Context

De modifiers voor indirect fire werken, maar een gemist schot toont geen scatter.

## Acceptatiecriteria

- [ ] Bij een gemist indirect schot toont de app de afstand (MoF in meters)
- [ ] De speler voert een fysieke 1D6 in voor de richting
- [ ] Bij area-effect wapens is de afstand tot het doelwit bruikbaar voor de afname van AP en BD per meter
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §1, pp. 172, 174, 178–179
