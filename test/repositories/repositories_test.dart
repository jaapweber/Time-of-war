import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/data/archetypes.dart';
import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/provider/environment_provider.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/repositories/person_repository.dart';

import '../support/characters.dart';

class _MemoryRepository implements PersonRepository {
  final List<String> log = [];
  final List<Person> stored;

  _MemoryRepository(this.stored);

  @override
  Future<List<Person>?> loadAll() async => stored;
  @override
  Future<void> save(Person person) async => log.add('save ${person.id}');
  @override
  Future<void> delete(String personId) async => log.add('delete $personId');
  @override
  Future<void> saveOrder(List<String> personIds) async =>
      log.add('order ${personIds.join()}');
  @override
  Future<void> replaceAll(List<Person> persons) async => log.add('replaceAll');
  @override
  Stream<List<Person>> watchRemote() => const Stream.empty();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const key = LocalPersonRepository.storageKey;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  test('only the changed character is saved (#25)', () async {
    final repository = _MemoryRepository([character('A'), character('B')]);
    final container = ProviderContainer(
      overrides: [personRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(personsNotifierProvider.notifier);
    await settle();

    notifier.damagePerson(1, 1, false);
    await settle();
    expect(repository.log, ['save B']);

    repository.log.clear();
    notifier.reorderByIds('B', 'A');
    await settle();
    expect(repository.log, ['order BA']);

    repository.log.clear();
    notifier.deletePerson(0);
    await settle();
    expect(repository.log, ['delete B']);
  });

  test('existing data loads unchanged and survives a round trip', () async {
    final saved = jsonEncode([
      character('A').toJson(),
      character('B').toJson(),
    ]);
    SharedPreferences.setMockInitialValues({key: saved});
    final repository = LocalPersonRepository();
    final persons = (await repository.loadAll())!;
    expect(persons.map((p) => p.id), ['A', 'B']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(key), saved);

    await repository.saveOrder(['B', 'A']);
    await repository.save(persons.first..name = 'Anna');
    final reloaded = (await LocalPersonRepository().loadAll())!;
    expect(reloaded.map((p) => p.name), ['B', 'Anna']);
  });

  test('unreadable data is left alone until a reset, with a backup', () async {
    SharedPreferences.setMockInitialValues({key: '[{"id": broken'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(personsNotifierProvider.notifier);
    await settle();

    expect(container.read(storageProblemProvider), isNotNull);
    notifier.damagePerson(1, 0, false);
    await settle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(key), '[{"id": broken');

    await notifier.resetAllToDefaults();
    expect(prefs.getString(LocalPersonRepository.backupKey), isNotNull);
    expect(await LocalPersonRepository().loadAll(), isNotEmpty);
  });

  test('damage never reaches the archetypes', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(personsNotifierProvider.notifier);
    await settle();
    notifier.damagePerson(3, 0, false);
    expect(archetypes.first.condition.damageReceived, 0);
    await notifier.resetAllToDefaults();
    final first = container.read(personsNotifierProvider).first;
    expect(first.condition.damageReceived, 0);
  });

  test('barriers survive a restart (#25)', () async {
    SharedPreferences.setMockInitialValues({});
    Future<EnvironmentNotifier> restart() async {
      final notifier = EnvironmentNotifier();
      await settle();
      return notifier;
    }

    final first = await restart();
    first.addBarrier(
      Armor(
        id: 'wall',
        name: 'Wall',
        type: 'Barrier',
        melee: 4,
        ballistic: 4,
        energy: 4,
        explosive: 4,
        integrity: 10,
      ),
    );
    first.damageBarrier('wall', 3);
    await settle();

    final second = await restart();
    expect(second.state.single.integrity, 7);
    second.removeBarrierById('wall');
    await settle();
    expect((await restart()).state, isEmpty);
  });
}
