import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';

Person createPerson() {
  return Person(
    id: 'person-1',
    name: 'Test Character',
    squad: 'Alpha',
    attributes: [],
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
    condition: Condition(hitPoints: 10, encumberance: Encumberance.encumbered),
    handedNess: HandedNess.left,
    isNPC: false,
  );
}

void main() {
  group('Person JSON', () {
    test('serializes and restores enum values', () {
      final person = createPerson();

      final encoded = jsonEncode(person.toJson());
      final restored = Person.fromJson(jsonDecode(encoded));

      expect(restored.handedNess, HandedNess.left);
      expect(restored.condition.encumberance, Encumberance.encumbered);
      expect(restored.id, person.id);
      expect(restored.name, person.name);
    });

    test('rejects a non-object document', () {
      expect(
        () => Person.fromJson([]),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('character must be a JSON object'),
          ),
        ),
      );
    });

    test('rejects an invalid handedness value', () {
      final json = createPerson().toJson();
      json['handedNess'] = 'unknown';

      expect(
        () => Person.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('handedNess has an invalid value'),
          ),
        ),
      );
    });

    test('rejects a missing required list', () {
      final json = createPerson().toJson();
      json.remove('weapons');

      expect(
        () => Person.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('weapons must be a JSON array'),
          ),
        ),
      );
    });
  });
}
