# Fatigue-herstel in de End Phase

Labels: enhancement, ready-for-agent

## Context

Er is geen actie om Fatigue te herstellen, behalve volledig herstel en stims.

## Acceptatiecriteria

- [ ] Een karakter dat een Complex Action gebruikt en hooguit loopt (Walk) herstelt `BOD` Fatigue
- [ ] Bewusteloze karakters herstellen ook `BOD` Fatigue per End Phase
- [ ] Fatigue wordt nooit negatief
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §3, p. 189
