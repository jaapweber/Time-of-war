# Consumables verbruiken bij gebruik

Labels: enhancement, ready-for-agent

## Context

`EquipmentItem` heeft al `uses`/`remainingUses` en `PersonsNotifier.consumeEquipmentUse` bestaat, maar niets in `lib/` roept die methode aan.

## Acceptatiecriteria

- [ ] Behandeling met een item in `medical_treatment_dialog.dart` verlaagt `remainingUses` van dat item met 1, minimaal 0
- [ ] Een item met 0 uses is niet meer te kiezen en is als leeg herkenbaar
- [ ] In de inventory kan een use handmatig worden verbruikt
- [ ] Het aantal blijft bewaard na herstart
- [ ] Tests voor 1 → 0 en voor gebruik bij 0
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/core-stats-and-skills.md` §3
