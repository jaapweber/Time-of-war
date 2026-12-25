# PersonRepository en EnvironmentRepository invoeren

Labels: enhancement, ready-for-agent

## Context

Voorbereiding op een cloud-backend, zonder zichtbare wijziging. Het ontwerp staat in `docs/architecture.md`.

## Acceptatiecriteria

- [ ] Beide interfaces staan in `lib/repositories/`, met een lokale implementatie
- [ ] Notifiers krijgen hun repository via Riverpod
- [ ] Bestaande data onder `time_of_war_characters_v1` laadt ongewijzigd
- [ ] Onleesbare data wordt niet meer overschreven met archetypes
- [ ] Barriers blijven bewaard na herstart
- [ ] Tests gebruiken een in-memory repository
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/architecture.md`
