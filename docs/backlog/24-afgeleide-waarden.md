# Afgeleide waarden herberekenen in updatePerson

Labels: enhancement, ready-for-agent

## Context

`updatePerson` werkt alleen `hitPoints` bij. Movement volgt niet als STR of RFL verandert, en bestaande damage en fatigue worden niet tegen de nieuwe grenzen gehouden.

## Acceptatiecriteria

- [ ] Walk, Run, Sprint en Crawl volgen de formules uit de spec
- [ ] Movement-penalty's door beenwonden blijven behouden
- [ ] Damage en Fatigue vallen binnen de nieuwe grenzen of zetten de juiste status
- [ ] `[CHECK PDF: p. 168]` basisformules bevestigd
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/character-creation.md` §3–4, pp. 168, 179, 183
