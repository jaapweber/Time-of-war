# Optionele regel: knockdown in melee

Labels: enhancement, ready-for-agent

## Context

Een niet-grappling melee hit met Net MoS ≥ 3 kan het doelwit neerhalen.

## Acceptatiecriteria

- [ ] De regel is aan en uit te zetten, standaard uit
- [ ] Bij Net MoS ≥ 3 opent de Knockdown Check voor wie geraakt is
- [ ] Grapples starten geen Knockdown Check
- [ ] Tests voor Net MoS 2 en 3
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §2, p. 180
