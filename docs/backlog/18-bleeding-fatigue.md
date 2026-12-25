# Bug: bleeding in de End Phase geeft geen Fatigue

Labels: bug, ready-for-agent

## Context

`applyBleedingTurnDamage` geeft 1 Standard damage, maar niet de bijbehorende +1 Fatigue.

## Acceptatiecriteria

- [ ] Elke End Phase met bleeding geeft 1 Standard damage en 1 Fatigue
- [ ] `[CHECK PDF: p. 184]` of dit ook Stun en een Consciousness Check geeft
- [ ] Test in `persons_notifier_test.dart`
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §3, pp. 181, 184
