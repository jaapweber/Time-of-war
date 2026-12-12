import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/services/combat_calculator.dart';
import 'package:timeofwar/utils/TakePersonalDamage.dart';

void main() {
  test('detects a cover hit when cover is the only reason the roll misses', () {
    const result = RangedToHitResult(
      totalModifier: -2,
      targetNumber: 10,
      coverModifierApplied: -2,
    );

    final evaluated = CombatCalculator.evaluateRangedRoll(
      result: result,
      naturalRoll: 10,
    );

    expect(evaluated.isCoverHit, isTrue);
  });

  test('aimed shot modifiers match hit locations', () {
    expect(CombatCalculator.aimedShotModifier('Chest'), -2);
    expect(CombatCalculator.aimedShotModifier('Abdomen'), -3);
    expect(CombatCalculator.aimedShotModifier('Left arm'), -3);
    expect(CombatCalculator.aimedShotModifier('Head'), -5);
    expect(CombatCalculator.aimedShotModifier('Left hand'), -5);
  });

  test('extreme range reduces AP by one except Gyrojet', () {
    expect(
      CombatCalculator.effectiveArmorPiercing(
        armorPiercing: 4,
        range: 101,
        weaponRangeLong: 100,
        weaponNotes: null,
      ),
      3,
    );
    expect(
      CombatCalculator.effectiveArmorPiercing(
        armorPiercing: 4,
        range: 101,
        weaponRangeLong: 100,
        weaponNotes: 'Gyrojet ammunition',
      ),
      4,
    );
  });

  test(
    'personal armor degrades at five or more penetrating Standard damage',
    () {
      final armor = Armor(
        name: 'Vest',
        melee: 4,
        ballistic: 4,
        energy: 4,
        explosive: 4,
        type: 'Personal',
      );

      final result =
          damagePersonalArmor(
                armor,
                Damage(4, 'B', 5, null, 10, 0, 'Single', 1),
              )[0]
              as Armor;

      expect(result.ballistic, 3);
    },
  );
}
