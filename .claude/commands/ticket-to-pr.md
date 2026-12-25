# Skill: Ticket-to-PR (AFK-modus)

Gebruik deze skill om een GitHub Issue zelfstandig (AFK) uit te voeren, van ticket tot open pull request. De gebruiker reviewt en mergt de PR.

## Stappenplan
1. **Lees het ticket:** Haal het GitHub Issue op (via `gh issue view <nummer>` of de gegeven beschrijving). Controleer doel, acceptatiecriteria en eventuele paginanummers uit `docs/specs/`.
2. **Veiligheidsnet (Branch):**
   - Controleer de working tree (`git status`). Losse wijzigingen van de gebruiker blijven ongecommit staan; noem ze in de samenvatting.
   - Werk **nooit** rechtstreeks op `main`. Maak een feature branch vanaf de nieuwste `main`: `git fetch origin && git switch --no-track -c feat/issue-<nummer>-<korte-naam> origin/main` (of `fix/...`).
3. **Kort plan:** Schrijf een beknopt uitvoeringsplan (welke bestanden je aanpast en welke testen je toevoegt/bijwerkt).
4. **Implementeer:**
   - Houd je aan `CLAUDE.md`, Riverpod-patronen en `docs/specs/`.
   - Beperk wijzigingen tot de scope van het ticket; raak geen ongerelateerde schermen aan.
5. **Kwaliteitspoort (Loop tot groen):**
   - Draai de verificatiepoort uit `CLAUDE.md`.
   - Bij fouten: analyseer en fix totdat **alles** 100% groen is. Verzwak nooit bestaande testen om ze groen te krijgen.
6. **Commit:** Maak kleine, duidelijke commits op de feature branch (bijv. `feat: apply melee damage via TakeFire (#12)`), met alleen bestanden die bij het ticket horen.
7. **Push & pull request:**
   - **Poort groen en alle acceptatiecriteria gehaald:** push de branch en open direct een PR naar `main`. De gebruiker heeft hier vooraf toestemming voor gegeven, dus vraag er niet om.
     - `git push -u origin <branch>` en daarna `gh pr create --base main`.
     - De PR-tekst bevat: `Closes #<nummer>`, wat er voor de speler verandert, welke testen zijn gedraaid, en openstaande `[CHECK PDF]`-vragen.
   - **Poort rood of een criterium niet gehaald:** houd de branch lokaal, meld wat er ontbreekt en vraag hoe verder.
   - De toestemming stopt bij de open PR. Mergen doet de gebruiker, want een merge naar `main` deployt de webapp.
8. **CI & samenvatting:**
   - Wacht op de CI (`gh pr checks <pr> --watch`). Bij rood: fix op dezelfde branch, ga terug naar stap 5 en push opnieuw.
   - Klaar als de CI groen is. Geef dan de PR-link, wat is gewijzigd en de openstaande vragen voor review.