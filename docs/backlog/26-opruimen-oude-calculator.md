# Oude melee-berekeningen verwijderen en skill-tiers in de UI herstellen

Labels: bug, ready-for-agent

## Context

- `calculateMeleeToHitModifiers`, `meleeWeaponSkillRoll` en `calculateMeleeResultText` worden nergens gebruikt. De laatste rondt af met `round()` in plaats van `ceil()`.
- `lib/widgets/weaponDataTile.dart` roept `findSkillFromData` op vier plekken aan zonder `skillLevel`. Bij Melee Weapons vanaf level 4 toont de tegel daardoor de verkeerde link modifier.

## Acceptatiecriteria

- [ ] De ongebruikte methoden zijn weg
- [ ] De wapentegels tonen dezelfde modifier als het gevechtsscherm, ook op level 4 en hoger
- [ ] Widget-test voor een wapen op level 3 en 4
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/core-stats-and-skills.md` §2; `docs/specs/combat-and-damage.md` §2, p. 180
