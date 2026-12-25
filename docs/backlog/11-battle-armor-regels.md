# Battle Armor en vehicles gelijktrekken met de spec

Labels: enhancement, needs-info

## Context

Gevonden afwijkingen in `damageBattleArmor` (`lib/utils/TakePersonalDamage.dart`):

- Subduing damage beschadigt nu Tactical Armor Points. Een aanval 4M/12D op BAR 4 kost 3 punten; dat moet 0 zijn.
- Exoskeletons ontbreken: penetrerende schade × 3, en BAR -2 zonder Extended Life Support.
- Fire-Resistant Armor (BAR 10 tegen incendiary) ontbreekt.
- Als een locatie wordt vernietigd, gebruikt de code een formule die niet in de spec staat: `(integrity - 1) + (rest × BAR)`.
- BAR 0 leidt tot delen door nul.
- Vehicles met Tactical Armor zijn niet geïmplementeerd.

## Acceptatiecriteria

- [ ] Elke afwijking is opgelost of heeft een eigen ticket
- [ ] `[CHECK PDF: pp. 185–187]` schade bij vernietiging van een locatie staat in de spec
- [ ] De BA BAR-tabel van p. 187 is vergeleken met de data in de app
- [ ] Golden tests voor subduing, exoskeleton en BAR 0
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/armor-ba-vehicles.md` §3–4, pp. 185–187
