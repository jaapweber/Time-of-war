# Melee-beperkingen: subduing-skill en maximaal 4 aanvallers

Labels: enhancement, ready-for-agent

## Context

`melee.dart` staat Subdue met elk wapen toe, ongeacht skill. Er is ook geen signaal bij meer dan 4 aanvallers op één doelwit.

## Acceptatiecriteria

- [ ] Subdue met een dodelijk wapen vereist Melee Weapons ≥ 2, anders is de optie uitgeschakeld met uitleg
- [ ] Unarmed blijft altijd subduing
- [ ] De app waarschuwt bij een vijfde aanvaller op hetzelfde doelwit in één beurt
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §2, pp. 175, 177
