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
  });

  group('damageBarrier', () {
    test('reduces barrier integrity and remaining damage', () {
      final result = damageBarrier(
        createArmor(type: 'Barrier'),
        createDamage(),
      );
      final armor = result[0] as Armor;
      final remainingDamage = result[1] as Damage;

      expect(armor.integrity, 6);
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
