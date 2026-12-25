# Bug: fumble van de defender geeft extreem hoge melee-schade

Labels: bug, ready-for-agent

## Context

`evaluateMeleeSide` geeft bij een natuurlijke 2 een MoS van `-99`. `resolveMeleeExchange` telt die mee: `netMoS = attackerMoS + 99`. Een unarmed aanval met MoS 2 en STR 5 geeft daardoor Net MoS 101 en **28** schade. Voor een fumble van de attacker bestaat al een uitzondering; voor de defender niet.

## Acceptatiecriteria

- [ ] De sentinel `-99` komt nooit in Net MoS terecht
- [ ] Attacker- en defender-fumbles worden gelijk behandeld
- [ ] `[CHECK PDF]` welke MoF een fumble geeft. Tot dan telt de fumble als MoF 0, zoals nu bij de attacker
- [ ] Regressietest voor beide kanten
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §2 Net MoS, p. 180
