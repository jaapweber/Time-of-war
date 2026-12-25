# Bug: personal armor degradeert alleen bij Ballistic damage

Labels: bug, ready-for-agent

## Context

`damagePersonalArmor` ziet alleen `damageType == 'B'` als Standard damage. Volgens de spec geldt degradatie voor elke niet-subduing aanval die ≥ 5 schade overhoudt, dus ook M, E en X. `absorbTopArmorLayer` doet het andersom fout: die degradeert ook bij subduing damage.

Let op: `test/utils/take_personal_damage_test.dart` legt het foute gedrag voor M, E en X vast. Die verwachtingen moeten mee veranderen op basis van p. 186.

## Acceptatiecriteria

- [ ] M, B, E en X verlagen alle BAR-waarden met 1 bij ≥ 5 penetrerende schade
- [ ] Subduing (`D`) verlaagt de BAR nooit, in beide codepaden
- [ ] Tests voor 4 en 5 schade per type
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/armor-ba-vehicles.md` §2, p. 186
