import 'package:flutter_test/flutter_test.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/utils/TakePersonalDamage.dart';

Damage createDamage({
  int armorPiercing = 2,
  int damage = 6,
  String damageType = 'B',
}) {
  return Damage(armorPiercing, damageType, damage, null, 0, 0, null, 0);
}

Armor createArmor({required String type, int integrity = 10}) {
  return Armor(
    name: 'Test armor',
    melee: 4,
    ballistic: 4,
    energy: 4,
    explosive: 4,
    type: type,
    integrity: integrity,
    maxIntegrity: integrity,
  );
}

void main() {
  group('damagePersonalArmor', () {
    test('reduces damage and armor piercing when damage is absorbed', () {
      final result = damagePersonalArmor(
        createArmor(type: 'Personal'),
        createDamage(),
      );
      final remainingDamage = result[1] as Damage;

      expect(remainingDamage.damage, 4);
      expect(remainingDamage.armorPiercing, 0);
    });

    test('passes damage through when armor piercing meets the rating', () {
      final result = damagePersonalArmor(
        createArmor(type: 'Personal'),
        createDamage(armorPiercing: 4),
      );
      final remainingDamage = result[1] as Damage;

      expect(remainingDamage.damage, 6);
      expect(remainingDamage.armorPiercing, 4);
    });

    for (final damageType in ['M', 'B', 'E', 'X']) {
      test(
        'applies personal armor degradation rule for $damageType damage >= 5',
        () {
          final result = damagePersonalArmor(
            createArmor(type: 'Personal'),
            createDamage(armorPiercing: 2, damage: 7, damageType: damageType),
          );
          final armor = result[0] as Armor;
          final remainingDamage = result[1] as Damage;

          expect(remainingDamage.damage, 5);
          expect(armor.melee, 3);
          expect(armor.ballistic, 3);
          expect(armor.energy, 3);
          expect(armor.explosive, 3);
        },
      );

      test(
        'applies penetration degradation rule for $damageType damage >= 5',
        () {
          final result = damagePersonalArmor(
            createArmor(type: 'Personal'),
            createDamage(armorPiercing: 4, damage: 5, damageType: damageType),
          );
          final armor = result[0] as Armor;
          final remainingDamage = result[1] as Damage;

          expect(remainingDamage.damage, 5);
          expect(armor.melee, 3);
          expect(armor.ballistic, 3);
          expect(armor.energy, 3);
          expect(armor.explosive, 3);
        },
      );

      test('does not degrade below 5 $damageType damage (p. 186)', () {
        final result = damagePersonalArmor(
          createArmor(type: 'Personal'),
          createDamage(armorPiercing: 4, damage: 4, damageType: damageType),
        );
        final armor = result[0] as Armor;

        expect((result[1] as Damage).damage, 4);
        expect(armor.melee, 4);
        expect(armor.ballistic, 4);
        expect(armor.energy, 4);
        expect(armor.explosive, 4);
      });

      test('never degrades from subduing $damageType damage (p. 186)', () {
        final result = damagePersonalArmor(
          createArmor(type: 'Personal'),
          createDamage(armorPiercing: 4, damage: 9, damageType: damageType)
            ..damageEffect = 'D',
        );
        final armor = result[0] as Armor;

        expect((result[1] as Damage).damage, 9);
        expect(armor.melee, 4);
        expect(armor.ballistic, 4);
        expect(armor.energy, 4);
        expect(armor.explosive, 4);
      });
    }

    test('destroys armor when melee rating degrades to zero', () {
      final armorInput = Armor(
        name: 'Fragile melee armor',
        melee: 1,
        ballistic: 3,
        energy: 3,
        explosive: 3,
        type: 'Personal',
      );

      final result = damagePersonalArmor(
        armorInput,
        createDamage(armorPiercing: 1, damage: 7, damageType: 'B'),
      );
      final armor = result[0] as Armor;

      expect(armor.melee, 0);
      expect(armor.ballistic, 2);
      expect(armor.energy, 2);
      expect(armor.explosive, 2);
    });
  });

  group('damageBarrier', () {
    test('reduces barrier integrity and remaining damage', () {
      final result = damageBarrier(
        createArmor(type: 'Barrier'),
        createDamage(),
      );
      final armor = result[0] as Armor;
      final remainingDamage = result[1] as Damage;

      expect(armor.integrity, 9); // (6 - 2) / 4 = 1 (p. 188)
      expect(remainingDamage.damage, 4);
      expect(remainingDamage.armorPiercing, 0);
    });
  });

  group('damageBattleArmor', () {
    test('reduces location integrity and transfers remaining damage', () {
      final result = damageBattleArmor(
        createArmor(type: 'Battle Armor'),
        createDamage(),
      );
      final armor = result[0] as Armor;
      final remainingDamage = result[1] as Damage;

      expect(armor.integrity, 9);
      expect(remainingDamage.damage, 0);
    });
  });
}
