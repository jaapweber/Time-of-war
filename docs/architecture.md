# Architectuur: opslag en backend-voorbereiding

**Status:** ontwerp. De interfaces hieronder staan nog niet in `lib/`; het ticket is `docs/backlog/25-repository-interfaces.md`.

## Huidige situatie

| Onderdeel | Nu | Knelpunt voor een backend |
| --- | --- | --- |
| Karakters | `PersonsNotifier` maakt zelf een `CharacterStorageService` aan, die de hele lijst als JSON in `SharedPreferences` zet (`time_of_war_characters_v1`) | De opslag is niet te vervangen of te mocken via Riverpod |
| Barriers | `EnvironmentNotifier` bewaart alleen in het geheugen | Na een herstart zijn barriers weg, terwijl `Person.activeBarrierId` wel bewaard blijft en dan nergens naar verwijst |
| Fouten | Bij onleesbare JSON overschrijft `loadCharacters` de opslag met de archetypes | Eén beschadigd karakter wist de hele lijst. Bij een netwerkfout zou dit clouddata kunnen overschrijven |

## Ontwerp

UI en notifiers kennen alleen de interfaces. Welke implementatie draait, wordt op één plek gekozen: de provider.

```
Widgets -> PersonsNotifier      -> PersonRepository      -> Local... | Cloud...
        -> EnvironmentNotifier  -> EnvironmentRepository -> Local... | Cloud...
```

### Interfaces (`lib/repositories/`)

```dart
abstract interface class PersonRepository {
  /// Alle karakters in weergavevolgorde, of `null` als er nog nooit iets is
  /// opgeslagen. Gooit [RepositoryException] als de data onleesbaar is.
  Future<List<Person>?> loadAll();

  /// Voegt één karakter toe of werkt het bij, op basis van [Person.id].
  Future<void> save(Person person);

  Future<void> delete(String personId);

  /// Bewaart de weergavevolgorde.
  Future<void> saveOrder(List<String> personIds);

  /// Vervangt alles, voor reset en import.
  Future<void> replaceAll(List<Person> persons);

  /// Wijzigingen van andere apparaten. Lokaal een lege stream.
  Stream<List<Person>> watchRemote();
}

abstract interface class EnvironmentRepository {
  Future<List<Armor>> loadBarriers();
  Future<void> saveBarrier(Armor barrier);
  Future<void> deleteBarrier(String barrierId);
  Stream<List<Armor>> watchRemote();
}

class RepositoryException implements Exception {
  const RepositoryException(this.message, [this.cause]);
  final String message;
  final Object? cause;
}
```

### Keuzes

- **Opslaan per karakter.** Met alleen `saveAll(list)` overschrijven twee spelers elkaars karakters. Lokaal mag `save` intern nog steeds de hele lijst wegschrijven.
- **De repository kiest geen defaults.** `null` betekent "eerste start", en dan laadt de notifier de archetypes. Een fout is iets anders en mag de opslag nooit overschrijven.
- **`toJson` / `fromJson` blijven het contract.** Beide backends slaan dezelfde JSON op, dus er komt geen tweede datamodel.
- **State blijft leidend in de UI.** Notifiers werken eerst `state` bij en slaan daarna op, zoals nu.

### Providers

```dart
final personRepositoryProvider = Provider<PersonRepository>(
  (ref) => LocalPersonRepository(),
);

final personsNotifierProvider =
    StateNotifierProvider<PersonsNotifier, List<Person>>(
  (ref) => PersonsNotifier(ref.watch(personRepositoryProvider)),
);
```

De overstap naar de cloud is daarna een nieuwe implementatie plus een andere regel in deze provider. Tests gebruiken `overrideWithValue` met een in-memory versie.

## Stappen

1. **Interfaces en lokale implementatie** (backlog 25). Geen zichtbare wijziging, behalve dat barriers een herstart overleven. De bestaande sleutel `time_of_war_characters_v1` blijft, dus er is geen migratie.
2. **Cloud-implementatie** (later, één ticket): inloggen, `Cloud...Repository`, eenmalige upload van lokale karakters en toegangsregels per campagne.

## Backendkeuze

Beide opties passen achter deze interfaces. Controleer de actuele limieten van de gratis tiers bij het cloudticket; die wijzigen regelmatig en zijn hier niet nagezocht.

| | Firebase (Firestore) | Supabase (Postgres) |
| --- | --- | --- |
| Datamodel | Document per karakter, sluit direct aan op `toJson()` | Rij per karakter met een `jsonb`-kolom |
| Offline | Ingebouwde lokale cache | Zelf regelen, bijvoorbeeld met de lokale repository als cache |
| Toegang | Security Rules | Row Level Security (SQL) |
| Lock-in | Hoger | Lager: standaard Postgres |

**Voorlopig advies: Firebase**, omdat offline spelen aan tafel dan geen eigen synchronisatiecode vraagt. De keuze hoeft pas bij het cloudticket vast te staan.

Datastructuur voor beide: `campaigns/{campaignId}/persons/{personId}` en `campaigns/{campaignId}/barriers/{barrierId}`, met `updatedAt` en een `order`-veld per karakter.
