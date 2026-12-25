# Skill: Test-Repair (Zonder Regels te Breken)

Gebruik deze skill wanneer één of meer testen falen na een wijziging of refactor.

## Regels
- **Verzwak nooit een assertie** en verwijder nooit een test alleen om `flutter test` groen te krijgen.
- **Domeinregels gaan voor:** Als een test uit `atow_golden_rules_test.dart` faalt, zit de fout bijna altijd in de applicatiecode, niet in de test.

## Stappenplan
1. **Reproduceer:** Draai de falende test specifiek met `flutter test <pad-naar-test>`.
2. **Classificeer de oorzaak:**
   - *Type A — Data/Label-wijziging:* Bijv. een hernoemde categorie of armor-naam (`FLW GLOVES` → `FWL GLOVES`). Controleer of de nieuwe naam klopt volgens het regelboek en werk daarna de test of data consistent bij.
   - *Type B — Constructor/Model-wijziging:* Werk test-helpers (zoals `_makePerson`) bij zonder de inhoudelijke verwachtingen te veranderen.
   - *Type C — Business logic bug:* Vergelijk de uitkomst met `docs/specs/*.md` en fix de code in `lib/`.
3. **Volledige regressiecheck:** Draai na de fix altijd de volledige suite: `flutter analyze && flutter test`.