# Skill: Ticket-to-PR (AFK-modus)

Gebruik deze skill om een GitHub Issue zelfstandig (AFK) van begin tot eind uit te voeren met een veilig Git-vangnet.

## Stappenplan
1. **Lees het ticket:** Haal het GitHub Issue op (via `gh issue view <nummer>` of de gegeven beschrijving). Controleer doel, acceptatiecriteria en eventuele paginanummers uit `docs/specs/`.
2. **Veiligheidsnet (Branch):**
   - Controleer of de working tree schoon is (`git status`).
   - Werk **nooit** rechtstreeks op `main`. Maak een nieuwe feature branch aan: `git checkout -b feat/issue-<nummer>-<korte-naam>` (of `fix/...`).
3. **Kort plan:** Schrijf een beknopt uitvoeringsplan (welke bestanden je aanpast en welke testen je toevoegt/bijwerkt).
4. **Implementeer:**
   - Houd je aan `CLAUDE.md`, Riverpod-patronen en `docs/specs/`.
   - Beperk wijzigingen tot de scope van het ticket; raak geen ongerelateerde schermen aan.
5. **Kwaliteitspoort (Loop tot groen):**
   - Draai `flutter analyze && flutter test`.
   - Bij fouten: analyseer en fix totdat **alles** 100% groen is. Verzwak nooit bestaande testen om ze groen te krijgen.
6. **Commit & Samenvatting:**
   - Maak kleine, duidelijke commits op de feature branch (bijv. `feat: apply melee damage via TakeFire (#12)`).
   - Geef een korte samenvatting: wat is gewijzigd, welke testen zijn gedraaid, en eventuele openstaande vragen voor review.