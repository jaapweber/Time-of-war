# Bug: MoS-schade telt dubbel bij het toepassen van een treffer

Labels: bug, ready-for-agent

## Context

`modifyDamageForMoSandEffect` verwerkt de MoS-bonus al in de schade die `ranged.dart` aan `TakeFire` geeft. `absorbTopArmorLayer` (`lib/widgets/hit_location_resolution.dart`) roept daarna per beschermingslaag opnieuw `applyFireModeMosBonus` aan. Een doelwit met meer lagen krijgt zo méér bonusschade. Vastgesteld door de code te lezen, nog niet met een test.

Onderliggend probleem: het afhandelen van armor bestaat twee keer, in `CombatCalculator.resolveArmorLayers` en in `absorbTopArmorLayer`.

## Acceptatiecriteria

- [ ] Eerst een falende test: MoS 4 met Single fire tegen 0, 1 en 2 lagen
- [ ] De MoS-bonus wordt precies één keer toegepast
- [ ] `TakeFire` gebruikt `resolveArmorLayers`, zodat getoonde en toegepaste schade gelijk zijn
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §1, pp. 179, 182; `docs/specs/armor-ba-vehicles.md` §5, pp. 188–189
