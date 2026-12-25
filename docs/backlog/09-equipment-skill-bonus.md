# Skill-bonussen van equipment in Action Checks

Labels: enhancement, ready-for-agent

## Context

`EquipmentItem.skillBonus` bestaat in de data, maar Action Checks gebruiken het niet.

## Acceptatiecriteria

- [ ] De dialoog toont welke items een bonus geven op de gekozen skill
- [ ] De speler kiest welk item meetelt; de bonus staat apart in de modifier-opbouw
- [ ] `[CHECK PDF]` of bonussen van meerdere items stapelen. Tot dan telt er één
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`lib/data/equipment.dart`
