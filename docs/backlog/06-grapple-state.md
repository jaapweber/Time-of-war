# Grapple-status bijhouden

Labels: enhancement, ready-for-agent

## Context

`evaluateMeleeSide` ondersteunt `isGrappler` (+2) en `isGrappled` (+1), maar `melee.dart` geeft altijd `false` door.

## Acceptatiecriteria

- [ ] Na een geslaagde grapple onthoudt de app wie grappler en wie grappled is; een omgedraaide grapple wisselt de rollen
- [ ] De modifiers +2 en +1 gelden alleen tussen deze twee karakters
- [ ] Maintain en Break Grapple zijn beschikbaar als STR-check. `[CHECK PDF: p. 176]` voor de exacte check
- [ ] De status eindigt bij breken of loslaten
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §2 Grapple, pp. 176, 178
