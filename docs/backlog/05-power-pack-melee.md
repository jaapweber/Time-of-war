# Power pack (PPS) en ammo verbruiken in melee

Labels: enhancement, needs-info

## Context

Powered melee weapons en ranged weapons in melee verbruiken lading. PPS-waarden staan nu alleen als tekst in `notes` (bijv. `5 PPS`).

## Acceptatiecriteria

- [ ] `[CHECK PDF]` bepaald: verbruik per aanval, per beurt of per treffer, en of een counterstrike ook verbruikt
- [ ] PPS wordt uit de wapendata gelezen met een geteste functie
- [ ] Een aanval verlaagt de lading; een leeg wapen geeft een duidelijke melding
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/core-stats-and-skills.md` §3, p. 171
