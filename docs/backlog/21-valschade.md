# Valschade berekenen

Labels: enhancement, ready-for-agent

## Context

Vallen is niet geïmplementeerd.

## Acceptatiecriteria

- [ ] ≤ 5 m geeft geen schade, wel Stun bij een ongecontroleerde val
- [ ] > 5 m: `AP = round(0.1 × m)` (maximaal 10M) en `BD = ceil(0.2 × m)`
- [ ] Zachte ondergrond halveert AP en BD, naar boven afgerond
- [ ] Met hit locations: één locatie per 5 punten schade
- [ ] Tests voor 5, 6 en 100 m
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §3, pp. 181–182; `docs/specs/hit-locations.md` §6, p. 182
