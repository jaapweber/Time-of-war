# BattleTech: A Time of War (Flutter)

Companion-app voor tabletop: character sheets en combat-ondersteuning. Flutter + Riverpod, package `timeofwar`. Spelers rollen fysieke dobbelstenen; de app berekent TN, modifiers en gevolgen en genereert nooit zelf worpen.

## Specs (verplicht lezen vóór regelwerk)

| Spec | Lees bij |
| --- | --- |
| `docs/specs/core-stats-and-skills.md` | attributes, link modifiers, skills, TN's, encumbrance, consumables |
| `docs/specs/combat-and-damage.md` | ranged, melee, damage, fatigue, bleeding, End Phase |
| `docs/specs/armor-ba-vehicles.md` | AP vs. BAR, degradatie, barriers, Battle Armor, vehicles |
| `docs/specs/hit-locations.md` | hit locations, aimed shots, wond-effecten, splash |
| `docs/specs/character-creation.md` | `Person`-datamodel, afgeleide waarden |

## Rulebook-trouw

- Pas nooit BattleTech-rekenlogica aan zonder de bijbehorende spec **en** het paginanummer te checken.
- Gok niet. Markeer wat onduidelijk is met `[CHECK PDF]` en leg het aan de gebruiker voor.
- Een falende test in `test/services/atow_golden_rules_test.dart` wijst op een fout in `lib/`. Verzwak de assertie niet.

## Verificatiepoort

Een taak is pas klaar als beide commando's slagen:

```
flutter analyze --no-fatal-infos
flutter test
```

`--no-fatal-infos` staat er omdat de codebase nog 70 bestaande stijlmeldingen heeft (vooral naamgeving). Warnings en errors blokkeren wel. Voeg geen nieuwe infos toe. De vlag vervalt zodra `docs/backlog/27-analyzer-infos.md` is afgerond.

## Git

- Werk op een feature branch (`feat/...`, `fix/...`), nooit rechtstreeks op `main`: een push naar `main` deployt naar GitHub Pages.
- Maak kleine commits die los te reverten zijn.

## Project-skills (`.claude/commands/`)

- `/rule-to-code`: een spelregel implementeren en testen
- `/ticket-to-pr`: een GitHub Issue zelfstandig (AFK) uitvoeren, tot en met push en pull request als de verificatiepoort groen is
- `/test-repair`: falende tests repareren zonder domeinregels te breken

## Code-afspraken

- Rekenregels zijn pure functies in `lib/services/` (vooral `combat_calculator.dart`), niet in widgets.
- `PersonsNotifier` beheert en bewaart karakters; `EnvironmentNotifier` beheert gedeelde barriers.
- Nieuwe JSON-velden krijgen een fallback, zodat bestaande opgeslagen karakters blijven laden.
- Attributen staan in de volgorde `STR BOD DEX RFL INT WIL CHA EDG`. Zoek ze op naam op, niet op index.
- Tiered skills wisselen op level 4 van Basic naar Advanced: geef `skillLevel` mee aan `findSkillFromData`.
- Opslag en de geplande cloud-backend: `docs/architecture.md`.

## Agent skills

### Issue tracker

Issues staan in GitHub Issues van `jaapweber/Time-of-war`. Zie `docs/agents/issue-tracker.md`.

### Triage labels

De vijf standaardlabels, ongewijzigd. Zie `docs/agents/triage-labels.md`.

### Domain docs

Single-context. Zie `docs/agents/domain.md`.
