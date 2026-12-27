import 'package:flutter_test/flutter_test.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/services/hit_locations.dart';

void main() {
  group('Hit Locations Table (p. 190)', () {
    test('every 2D6 result without a second roll', () {
      const expected = {
        2: 'Head',
        3: 'Left foot',
        4: 'Left hand',
        5: 'Left arm',
        9: 'Right arm',
        10: 'Right hand',
        11: 'Right foot',
        12: 'Head',
      };
      expected.forEach((roll, location) {
        expect(hitLocationForRoll(roll), location, reason: 'roll $roll');
      });
    });

    test('6 and 8 are the torso: 1-4 Chest, 5-6 Abdomen', () {
      for (final roll in [6, 8]) {
        expect(hitLocationForRoll(roll), isNull);
        for (var second = 1; second <= 6; second++) {
          expect(
            hitLocationForRoll(roll, secondRoll: second),
            second <= 4 ? 'Chest' : 'Abdomen',
          );
        }
      }
    });

    test('7 is a leg: 1-3 left, 4-6 right', () {
      expect(hitLocationForRoll(7), isNull);
      for (var second = 1; second <= 6; second++) {
        expect(
          hitLocationForRoll(7, secondRoll: second),
          second <= 3 ? 'Left leg' : 'Right leg',
        );
      }
    });

    test('attack direction shifts the location and the leg roll', () {
      // Logan (p. 191): 8 from the left becomes 7, a leg hit.
      expect(
        hitLocationForRoll(
          8,
          secondRoll: 3,
          direction: AttackDirection.fromLeft,
        ),
        'Left leg',
      );
      expect(
        hitLocationForRoll(
          8,
          secondRoll: 4,
          direction: AttackDirection.fromLeft,
        ),
        'Left leg',
      );
      expect(
        hitLocationForRoll(
          6,
          secondRoll: 3,
          direction: AttackDirection.fromRight,
        ),
        'Right leg',
      );
      // The direction does not change the torso 1D6.
      expect(
        hitLocationForRoll(
          7,
          secondRoll: 5,
          direction: AttackDirection.fromLeft,
        ),
        'Abdomen',
      );
    });

    test('results outside the table count as a head hit', () {
      expect(
        hitLocationForRoll(2, direction: AttackDirection.fromLeft),
        'Head',
      );
      expect(
        hitLocationForRoll(12, direction: AttackDirection.fromRight),
        'Head',
      );
    });

    test('labels show the rolls and the Aimed Shot modifier', () {
      final labels = {
        for (final row in hitLocationTable) row.location: row.label,
      };
      expect(labels, hasLength(11));
      expect(labels['Head'], '2 / 12: Head (-5)');
      expect(labels['Chest'], '6 / 8: Chest [1–4] (-2)');
      expect(labels['Right leg'], '7: Right leg [4–6] (-3)');
      expect(CombatCalculator.aimedShotModifier('Left foot'), -5);
      expect(labels['Left foot'], '3: Left foot (-5)');
    });
  });
}
