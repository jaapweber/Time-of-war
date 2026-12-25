# Trait Pain Resistance toepassen

Labels: enhancement, ready-for-agent

## Context

De trait staat in `lib/data/traits.dart`, maar geen enkele berekening gebruikt hem.

## Acceptatiecriteria

- [ ] +1 op Injury-modifiers, nooit hoger dan 0
- [ ] Stun wordt genegeerd zolang damage < BOD. `[CHECK PDF: p. 184]`: het commentaar in `traits.dart` zegt fatigue + damage ≤ BOD
- [ ] Tests op de grenswaarde
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §3 Traits, p. 184
