import '../models/armor.dart';
import '../models/person.dart';
import '../models/weapon.dart';
import 'armor.dart';
import 'weapons.dart';

/// Characters keep their own copy of every item. This brings corrected
/// catalogue values to copies saved before the correction; ammo and wear stay.
Person syncWithCatalogue(Person person) {
  person.weapons = [for (final weapon in person.weapons) _weapon(weapon)];
  person.armor.forEach(_armor);
  _battleArmor(person.battleArmor);
  return person;
}

Weapon _weapon(Weapon saved) {
  for (final known in listofWeapons) {
    if (known.weaponName == saved.weaponName &&
        known.weaponSkill == saved.weaponSkill) {
      return known.copy()..shots = saved.shots;
    }
  }
  return saved;
}

void _battleArmor(BattleArmor? saved) {
  final known = listOfBattleArmor
      .where((suit) => suit.name == saved?.name)
      .firstOrNull;
  if (known != null) saved!.size = known.size;
}

void _armor(Armor saved) {
  if (saved.type != 'Personal') return;
  final known = listofarmor
      .where((armor) => armor.name == saved.name)
      .firstOrNull;
  if (known == null) return;

  saved.mass ??= known.mass;
  saved.notes = known.notes;
  // The BAR wears down, so only an unworn suit with the old values changes.
  if (saved.name == 'COMBAT SPACE SUIT' &&
      (saved.melee, saved.ballistic, saved.energy, saved.explosive) ==
          (2, 2, 3, 1)) {
    saved
      ..melee = known.melee
      ..ballistic = known.ballistic
      ..energy = known.energy
      ..explosive = known.explosive;
  }
}
