# Snelle wissel tussen Ranged en Melee

Labels: enhancement, ready-for-agent

## Context

Wisselen tussen `RangedCombatFire` en `MeleeSheet` kan nu alleen via het character sheet, en dan gaat de gekozen tegenstander verloren.

## Acceptatiecriteria

- [ ] Beide schermen hebben een knop naar het andere scherm
- [ ] Attacker en defender blijven behouden, in beide richtingen
- [ ] Herhaald wisselen stapelt geen schermen op de navigatiestack
- [ ] Bestaande routes met één index als argument blijven werken
- [ ] Widget-test voor heen en terug
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

Geen spelregel; UX
