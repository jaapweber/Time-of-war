# Skill: Rule-to-Code (*A Time of War*)

Gebruik deze skill wanneer je een spelregel uit *BattleTech: A Time of War* omzet naar Dart-code in dit project.

## Stappenplan
1. **Zoek de bron op:** Lees eerst de relevante specificatie in `docs/specs/` (`core-stats-and-skills.md`, `combat-and-damage.md`, `armor-ba-vehicles.md`, `hit-locations.md` of `character-creation.md`).
2. **Controleer op gaten:** Staat een detail gemarkeerd als `[CHECK PDF]` of ontbreekt een paginanummer? **Gok niet.** Stop of markeer het duidelijk als `TODO [CHECK PDF]` en vraag de gebruiker om bevestiging.
3. **Schrijf pure business logic:** Implementeer de rekenregel als een pure, testbare functie (bij voorkeur in `lib/services/combat_calculator.dart` of een dedicated service), losgekoppeld van Flutter UI-widgets.
4. **Voeg Golden Rule & Edge-Case Tests toe:**
   - Voeg minimaal één test toe op basis van een regelboek-voorbeeld in `test/services/atow_golden_rules_test.dart` (met paginanummer in de testnaam).
   - Voeg randgevallen toe (bijv. 0 damage, fumble op 2D6, afronding `ceil` vs `floor`, BAR 0, negatieve modifiers).
5. **Verifieer:** Draai `flutter analyze && flutter test` en los alle waarschuwingen en fouten op voordat je klaar bent.