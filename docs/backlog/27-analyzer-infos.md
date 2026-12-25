# Analyzer-infos opruimen zodat `flutter analyze` volledig groen is

Labels: enhancement, ready-for-agent

## Context

`flutter analyze` geeft 70 infos en daardoor een foutcode: 36 `non_constant_identifier_names`, 12 `strict_top_level_inference`, 10 `camel_case_types`, 7 `prefer_typing_uninitialized_variables`, 4 `avoid_print`, 1 `deprecated_member_use`. CI gebruikt daarom `--no-fatal-infos`.

## Acceptatiecriteria

- [ ] `flutter analyze` zonder vlaggen geeft 0 meldingen
- [ ] JSON-sleutels veranderen niet door hernoemingen
- [ ] De vlag `--no-fatal-infos` is weg uit `ci.yml`, `deploy-pages.yml`, `CLAUDE.md` en `copilot-instructions.md`
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

Verificatiepoort in `docs/HANDOVER_CLAUDE.md` §1
