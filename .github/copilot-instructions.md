# Copilot instructions for Time-of-war

## Project and commands

- This is a Flutter/Dart application for tabletop character sheets and combat support. The package name is `timeofwar` and uses a private SDK constraint of Dart `^3.14.3`.
- Install dependencies: `flutter pub get`
- Run the app: `flutter run`
- Build the web release used by deployment:
  `flutter build web --release --base-href /Time-of-war/`
- Analyze: `flutter analyze --no-fatal-infos` (warnings and errors must be fixed)
- Run the full test suite: `flutter test`
- Run one test file: `flutter test test/services/combat_calculator_test.dart`
- Run one widget test file: `flutter test test/widgets/ranged_combat_test.dart`
- The GitHub Pages workflow performs `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test`, and a release web build. Do not edit generated build output or platform-generated registrants.

## Domain rules (A Time of War)

- The rules live in `docs/specs/`: `core-stats-and-skills.md`, `combat-and-damage.md`, `armor-ba-vehicles.md`, `hit-locations.md`, `character-creation.md`. Check the spec and its page number before changing any rules math.
- Do not guess a rule. Mark anything unclear with `[CHECK PDF]`.
- Action checks: `2D6 + modifiers >= TN`; a natural 2 is always a fumble.
- MoS damage: ranged rounds down, `floor(MoS * 0.25)` (p. 179); melee rounds up, `ceil(Net MoS * 0.25)`, plus `ceil(STR / 4)` (p. 180).
- Armor (p. 185): if `AP < BAR`, reduce both AP and BD by `BAR - AP` (minimum 0); otherwise damage is not reduced. Resolve layers from outside to inside.
- Tiered skills (Martial Arts, Melee Weapons) use the Basic TN and links at levels 0-3 and the Advanced ones from level 4.
- `test/services/atow_golden_rules_test.dart` encodes rulebook examples. If one fails, fix `lib/`, not the assertion.
- Work on a `feat/...` or `fix/...` branch, never directly on `main`.

## Architecture

- `lib/main.dart` creates the root `ProviderScope`, declares `MaterialApp` routes, and sets the home screen. Existing routes pass character indexes in several places, so preserve or deliberately migrate that navigation contract rather than assuming IDs are always route arguments.
- Character data is centered on `Person` (`lib/models/person.dart`). It aggregates attributes, skills, weapons, armor, battle armor, movement, condition, traits, NPC/PC state, and persistent cover/barrier references.
- `PersonsNotifier` (`lib/provider/persons_provider.dart`) is the main state store for the character list. It initializes from `CharacterStorageService`, exposes CRUD/combat mutations, and persists the complete list through `SharedPreferences`.
- `CharacterStorageService` (`lib/services/character_storage.dart`) owns the `time_of_war_characters_v1` key. Missing or malformed saved JSON falls back to a copied list of archetypes.
- `EnvironmentNotifier` (`lib/provider/environment_provider.dart`) owns scene barriers. `Person.activeBarrierId` links a defender to a barrier instance shared with other defenders.
- `lib/data/` contains archetype and equipment catalogs. `lib/archetypes/` defines default character compositions. `lib/models/` contains serializable domain types; `lib/services/` contains pure or mostly pure calculations and storage; `lib/widgets/` contains reusable UI; `lib/screens/` contains top-level feature screens.
- Ranged combat, melee, damage, character editing, and action-check features are coordinated through Riverpod plus mutable domain objects. The ranged combat flow spans `lib/screens/ranged.dart`, `lib/services/combat_calculator.dart`, `lib/widgets/takeFire.dart`, `lib/widgets/cover_barrier_dialog.dart`, and the person/environment providers.

## Repository-specific conventions

- Use package imports for project code, for example `package:timeofwar/models/person.dart`, in tests and application code.
- Existing UI is mixed between `package:flutter/material.dart` and `package:material_ui/material_ui.dart`. Do not perform a broad package migration as part of a focused change. Follow the imports in the file or neighboring feature being changed; new ranged/combat UI should use `package:flutter/material.dart` unless a repository migration is explicitly in scope.
- Providers use `flutter_riverpod/legacy.dart` `StateNotifier` and `StateNotifierProvider`; see `personsNotifierProvider`, `EnvironmentNotifierProvider`, and `weaponProvider`. Mutations usually copy the state list, mutate the selected domain object, assign `state`, and call `_save()` when persistence is required.
- Character mutations must preserve serialization compatibility. JSON fields added to models should have safe fallbacks for older saved characters, and `toJson()`/`fromJson()` pairs must stay aligned. Use the helpers in `lib/utils/json_validation.dart` for structured JSON parsing where validation is required.
- Shared archetypes are mutable objects in several feature paths. When creating a character from a template, clone through JSON or another explicit copy mechanism and assign a new UUID; do not accidentally add the template instance itself to state.
- This app is a tabletop companion, not an automated dice roller. Never generate random dice results. Combat screens must calculate and display the target number, modifier breakdown, and `Need X+ on 2D6`, while the user enters the physical 2D6 roll.
- Combat calculations should remain in `lib/services/combat_calculator.dart` or another pure calculation utility rather than embedded in widgets. Cover hits, fire modes, LOS modes, extreme-range AP, hit locations, and damage effects have rule-specific behavior covered by tests.
- Cover is persistent and shareable: `Person.coverLevel` and `Person.activeBarrierId` are per-defender, while barrier integrity lives in `EnvironmentNotifier`. Barrier mutations update the shared barrier object so linked defenders observe the same integrity.
- The app supports web and native platforms. Web-only file download code is isolated behind `lib/utils/download_file.dart` and `download_file_web.dart`; keep native/web conditional implementations compatible.
- Test setup may require `SharedPreferences.setMockInitialValues({})` and `TestWidgetsFlutterBinding.ensureInitialized()`. Widget tests should be packaged in `ProviderScope` overrides when they depend on persons or environment state.
- Use file-specific test locations under `test/models`, `test/services`, `test/provider`, `test/widgets`, and `test/integration`. Test imports use `package:timeofwar/...`, and one test file can be run directly with `flutter test test/<path>/<file>.dart`.
