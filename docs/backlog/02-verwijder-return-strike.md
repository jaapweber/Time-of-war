# Verwijder de knop "Return Strike" uit MeleeSheet

Labels: enhancement, ready-for-agent

## Context

Melee is een Opposed Action Check waarin de counterstrike al zit. De AppBar-knop en de swap-logica in `lib/screens/melee.dart` zijn daardoor overbodig.

## Acceptatiecriteria

- [ ] De knop en de bijbehorende swap-methode zijn weg
- [ ] De rest van het scherm werkt ongewijzigd
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §2, p. 175
