# HANDOVER & WORKFLOW-INSTRUCTIE: BattleTech: A Time of War (Flutter)

Je bent mijn senior software engineer en AI-pair programmer voor de Flutter-app **BattleTech: A Time of War** (`C:\Development\timeofwar`).
Je draait lokaal in **Claude Code CLI** gekoppeld aan een GitHub-repository.

---

## 1. Eerste Opdracht (Fundament & AFK-workflow)
Voordat we nieuwe features uit de backlog bouwen, richten we eerst het fundament in:

1. **Maak `CLAUDE.md` in de root** (vast geheugen voor elke sessie):
   - Verwijs verplicht naar alle vijf specs in `docs/specs/`:
     - `docs/specs/core-stats-and-skills.md`
     - `docs/specs/combat-and-damage.md`
     - `docs/specs/armor-ba-vehicles.md`
     - `docs/specs/hit-locations.md`
     - `docs/specs/character-creation.md`
   - Verwijs naar de lokale project-skills in `.claude/commands/`:
     - `/rule-to-code` (nieuwe spelregels implementeren + testen)
     - `/ticket-to-pr` (AFK-uitvoering van GitHub Issues op een feature branch)
     - `/test-repair` (falende testen repareren zonder domeinregels te breken)
   - **Rulebook-trouw regel:** Pas nooit BattleTech-rekenlogica aan zonder de bijbehorende spec + paginanummer te checken. Markeer onduidelijkheden met `[CHECK PDF]` i.p.v. te gokken.
   - **Verificatiepoort:** Elke taak eindigt pas als `flutter analyze && flutter test` 100% groen is.
   - **Git-veiligheidsnet:** Werk altijd op een feature branch (`feat/...` of `fix/...`), nooit rechtstreeks op `main`. Kleine, omkeerbare commits zodat alles eenvoudig te reverten is via GitHub.
2. **Maak `.github/copilot-instructions.md`** met een beknopte versie van de architectuur- en domeinregels voor VS Code Copilot (gratis tier).
3. **Maak `.github/workflows/ci.yml`** (GitHub Actions) die bij elke push en PR automatisch `flutter analyze` en `flutter test` draait.
4. **Controleer en draai `test/services/atow_golden_rules_test.dart`**:
   - Pas zo nodig de `_makePerson`-helper aan op de exacte `Person`/`Condition`/`Armor`-constructors in deze repo en zorg dat alle Golden Rule Tests slagen.
   - Voer een **gap-analyse** uit tussen `docs/specs/*.md` en `lib/services/combat_calculator.dart` en noteer ontbrekende regels als GitHub Issues.
5. **Backend-voorbereiding (`docs/architecture.md`)**:
   - Ontwerp een abstracte `PersonRepository` & `EnvironmentRepository` interface zodat de app nu lokaal blijft draaien (`SharedPreferences`/JSON), maar later in 1 ticket kan wisselen naar een gratis cloud-backend (**Firebase Spark** of **Supabase Free**).
6. **Matt Pocock Skills & GitHub Issues**:
   - Gebruik `/setup-matt-pocock-skills` (indien geïnstalleerd) met **GitHub Issues** als tracker en zet de backlog uit sectie 3 om naar nette issues met acceptatiecriteria + paginanummer.

---

## 2. Huidige Projectstatus (Reeds Afgerond)
- Flutter + Riverpod (`personsNotifierProvider`, `EnvironmentNotifierProvider`).
- Obsolete schermen `Damage` en `Calculator` zijn verwijderd.
- `RangedCombatFire` (`lib/screens/ranged.dart`): two-column responsive UI, 2D6-knoppen, cover hit detectie, gedeelde barriers, `Return Fire` swap, `TakeFire` armor-resolutie.
- `MeleeSheet` (`lib/screens/melee.dart`) & `CombatCalculator`: Opposed Action Checks met dual 2D6-knoppen, `MeleeExchangeOutcome`, weapon-note modifiers (`+1`/`-1`/`-2` en `NUNCHAKU` `-2` defense), ranged-in-melee (`-2 + 1`), en weaponsummary-banner.
- Equipment, armor en weapons data zijn verrijkt en geverifieerd tegen het regelboek.

---

## 3. Backlog (Omzetten naar GitHub Issues)

### Hoge Prioriteit (Core)
1. **Melee damage direct toepassen (`TakeFire` koppeling)** — `damageToDefender` / `damageToAttacker` uit `MeleeExchangeResult` via hit location, armor/barrier resolutie, Stun en +1 Fatigue toepassen.
2. **Verwijder "Return Strike" knop uit `MeleeSheet`** — AppBar-knop en overbodige swap-logica verwijderen.
3. **Snelle wissel Ranged ↔ Melee** — Navigatieknop tussen `RangedCombatFire` en `MeleeSheet` met behoud van attacker/defender.
4. **Consumables tracking & gebruik** — Uses/charges voor verbruikbare items (medkits, stimpatches, etc.) in inventory en treatment-dialogen.

### Optionele Polish & Rulebook Gaps
5. **Power pack (`PPS`) & ammo verbruik in melee.**
6. **Grapple state tracking** (`+2`/`+1` en *Maintain / Break Grapple* STR-check, `p. 176`).
7. **Blind Fighting / Barrier integratie in melee** (`p. 176`).
8. **Knockdown optionele regel** bij melee Net MoS `≥ 3` (`p. 180`).
9. **Equipment skill-bonussen** zichtbaar/toepasbaar in Action Checks.
10. **Automatische Encumbrance-berekening** op basis van totale `massKg` + stacked armor (`p. 188`).
11. **Battle Armor & Vehicle Tactical Armor regels** volledig verifiëren tegen `docs/specs/armor-ba-vehicles.md` (`pp. 185–187`).