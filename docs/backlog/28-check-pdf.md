# Openstaande [CHECK PDF]-punten nakijken in het regelboek

Labels: documentation, ready-for-human

## Context

Deze punten zijn alleen met het regelboek te beslissen:

- Link modifier bij attribute 11+: `CombatCalculator` geeft +2, `ActionCheckCalculator` geeft `score ÷ 3` (maximaal 5)
- Drempel en TN's van tiered skills, voor alle tiered skills
- Ranged: geldt -6 ook voor een stunned of surprised schutter? De schakelaars staan in `ranged.dart`, maar tellen niet mee in de aanval
- Ranged: -2 bij 'friendly in melee' staat in de code, niet in de spec
- Controlled Burst: geldt -1 altijd of alleen bij een Aimed Shot, en telt Recoil mee?
- Handwonden bij ambidextrous karakters: de code neemt de lichtste kant
- Splash: is de zwakste locatie bij gestapelde armor de som van de BAR-waarden?
- Continuous damage: wordt genoemd in de spec, maar niet uitgewerkt
- Hit Location-tabel en wond-effecten (pp. 190–192)
- XP-kosten en Life Modules (Character Creation)

## Acceptatiecriteria

- [ ] Elk punt heeft een antwoord met paginanummer
- [ ] De specs zijn bijgewerkt en de markering `[CHECK PDF]` is daar weg
- [ ] Afwijkende code heeft een eigen ticket
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

Alle bestanden in `docs/specs/`
