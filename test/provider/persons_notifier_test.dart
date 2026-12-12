import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/data/archetypes.dart';
import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/provider/persons_provider.dart';

Person createTestPerson({
  required String id,
  String name = 'Test Trooper',
  int bod = 5,
  int wil = 5,
  bool isNPC = false,
}) {
  return Person(
    id: id,
    name: name,
    squad: 'Bravo',
    attributes: [
      Stat('STR', 5),
      Stat('BOD', bod),
      Stat('DEX', 5),
      Stat('RFL', 5),
      Stat('INT', 5),
      Stat('WIL', wil),
      Stat('CHA', 5),
      Stat('EDG', 5),
    ],
    skills: [],
    armor: [],
    weapons: [],
    movement: Movement(
      walk: 10,
      climb: 5,
      crawl: 3,
      run: 20,
      sprint: 40,
      swim: 5,
      evade: 20,
    ),
    condition: Condition(hitPoints: bod * 2),
    isNPC: isNPC,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PersonsNotifier persistence & CRUD', () {
    test('loads default archetypes on first launch', () async {
      final notifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.length, archetypes.length);
    });

    test('adds a person and persists across notifier instances', () async {
      final notifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      final custom = createTestPerson(id: 'custom-1', name: 'Kai Allard');
      notifier.addPerson(custom);
      await Future<void>.delayed(Duration.zero);

      // Simuleer herstart van de app met een nieuwe PersonsNotifier
      final reloadedNotifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      final found = reloadedNotifier.state.where((p) => p.id == 'custom-1');
      expect(found.length, 1);
      expect(found.first.name, 'Kai Allard');
    });

    test(
      'updatePerson updates stats, recalculates HP (BOD * 2), and saves',
      () async {
        final notifier = PersonsNotifier();
        await Future<void>.delayed(Duration.zero);

        final custom = createTestPerson(
          id: 'custom-2',
          name: 'Natasha',
          bod: 5,
        );
        notifier.addPerson(custom);

        final index = notifier.state.indexWhere((p) => p.id == 'custom-2');
        final updated = notifier.state[index];
        updated.name = 'Natasha Kerensky';
        // Verhoog BOD van 5 naar 8 -> hitPoints moet 16 worden
        updated.attributes[1].statValue = 8;

        notifier.updatePerson(index, updated);
        await Future<void>.delayed(Duration.zero);

        final reloadedNotifier = PersonsNotifier();
        await Future<void>.delayed(Duration.zero);

        final restored = reloadedNotifier.state.firstWhere(
          (p) => p.id == 'custom-2',
        );
        expect(restored.name, 'Natasha Kerensky');
        expect(restored.condition.hitPoints, 16);
      },
    );

    test('deletePerson removes character and persists removal', () async {
      final notifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      notifier.addPerson(createTestPerson(id: 'delete-me', name: 'Temp NPC'));
      final index = notifier.state.indexWhere((p) => p.id == 'delete-me');
      expect(index, isNot(-1));

      notifier.deletePerson(index);
      await Future<void>.delayed(Duration.zero);

      final reloadedNotifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      expect(reloadedNotifier.state.any((p) => p.id == 'delete-me'), isFalse);
    });

    test('reorderByIds swaps character order and persists', () async {
      final notifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      final firstId = notifier.state[0].id;
      final secondId = notifier.state[1].id;

      notifier.reorderByIds(firstId, secondId);
      await Future<void>.delayed(Duration.zero);

      final reloadedNotifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      expect(reloadedNotifier.state[0].id, secondId);
      expect(reloadedNotifier.state[1].id, firstId);
    });

    test('resetAllToDefaults restores original archetypes', () async {
      final notifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      notifier.addPerson(createTestPerson(id: 'temp-1', name: 'Extra'));
      expect(notifier.state.length, archetypes.length + 1);

      await notifier.resetAllToDefaults();

      expect(notifier.state.length, archetypes.length);
      expect(notifier.state.any((p) => p.id == 'temp-1'), isFalse);
    });
  });

  group('PersonsNotifier combat & condition state', () {
    test('burnEdge and recoverEdge clamp and persist burned edge', () async {
      final notifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      notifier.addPerson(createTestPerson(id: 'edge-1'));
      final index = notifier.state.indexWhere((p) => p.id == 'edge-1');

      notifier.burnEdge(index, 3);
      expect(notifier.state[index].condition.burnedEdge, 3);

      notifier.burnEdge(index, 99);
      expect(notifier.state[index].condition.burnedEdge, 5);

      notifier.recoverEdge(index, 2);
      expect(notifier.state[index].condition.burnedEdge, 3);

      notifier.recoverEdge(index, 99);
      expect(notifier.state[index].condition.burnedEdge, 0);
      await Future<void>.delayed(Duration.zero);

      final reloadedNotifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);
      final restored = reloadedNotifier.state.firstWhere(
        (p) => p.id == 'edge-1',
      );
      expect(restored.condition.burnedEdge, 0);
    });

    test('damagePerson applies damage, stuns, and adds fatigue', () async {
      final notifier = PersonsNotifier();
      await Future<void>.delayed(Duration.zero);

      notifier.addPerson(createTestPerson(id: 'combat-1', bod: 6, wil: 5));
      final index = notifier.state.indexWhere((p) => p.id == 'combat-1');

      notifier.damagePerson(4, index, false);

      final person = notifier.state[index];
      expect(person.condition.damageReceived, 4);
      expect(person.condition.stunned, isTrue);
      expect(person.condition.fatigue, 1);
      expect(person.condition.unconsciousCheck, isTrue);
    });

    test(
      'passedKnockdownCheck and failedKnockdownCheck update prone state',
      () async {
        final notifier = PersonsNotifier();
        await Future<void>.delayed(Duration.zero);

        notifier.addPerson(createTestPerson(id: 'prone-1'));
        final index = notifier.state.indexWhere((p) => p.id == 'prone-1');

        notifier.failedKnockdownCheck(index);
        expect(notifier.state[index].condition.prone, isTrue);

        notifier.passedKnockdownCheck(index);
        expect(notifier.state[index].condition.prone, isFalse);
      },
    );
  });
}
