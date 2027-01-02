// ignore_for_file: file_names

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/person.dart';
import '../models/weapon.dart';
import '../provider/persons_provider.dart';
import '../screens/ranged.dart';
import '../services/combat_calculator.dart';
import 'myCard.dart';

String _signed(int value) => value >= 0 ? '+$value' : '$value';

/// Skill and link modifiers together, with the target number. Range, cover and
/// other circumstances are not included.
String weaponRollText(SkillRollResult roll) =>
    '${_signed(roll.rollModifier)} · TN ${roll.targetNumber}';

String weaponDamageText(Weapon weapon) =>
    '${weapon.armorPiercing}${weapon.damageType}/${weapon.damage}'
    '${(weapon.damageEffect ?? '').trim()}';

String weaponRangeText(Weapon weapon) => weapon.rangeMedium == null
    ? 'Melee'
    : '${weapon.rangeShort} / ${weapon.rangeMedium} / '
          '${weapon.rangeLong} / ${weapon.rangeExtreme}';

/// All weapons of a character, as a table or in two lines per weapon when
/// [compact].
class WeaponDataTile extends ConsumerWidget {
  final int personIndex;
  final bool compact;

  const WeaponDataTile({
    super.key,
    required this.personIndex,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personsNotifierProvider)[personIndex];
    return GestureDetector(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(RangedCombatFire.routeName, arguments: personIndex),
      child: myCard(
        compact
            ? _WeaponLines(person: person)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _WeaponColumns(
                    name: 'Weapon',
                    roll: 'Roll',
                    damage: 'AP/BD',
                    range: 'Range',
                  ),
                  for (final (index, weapon) in person.weapons.indexed)
                    _WeaponColumns.of(person, index, weapon),
                ],
              ),
        'Weapons',
      ),
    );
  }
}

class _WeaponLines extends StatelessWidget {
  final Person person;

  const _WeaponLines({required this.person});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, weapon) in person.weapons.indexed)
            Container(
              color: index.isEven ? Colors.grey[200] : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: WeaponSummary(
                name: weapon.weaponName,
                roll: CombatCalculator.weaponSkillRoll(person, index),
                damage: weaponDamageText(weapon),
                details: Text(weaponRangeText(weapon)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Name and roll on the first line, damage and [details] on the second.
class WeaponSummary extends StatelessWidget {
  final String name;
  final SkillRollResult roll;
  final String damage;
  final Widget details;

  const WeaponSummary({
    super.key,
    required this.name,
    required this.roll,
    required this.damage,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Text(weaponRollText(roll)),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(damage),
            const SizedBox(width: 12),
            Expanded(
              child: Align(alignment: Alignment.topRight, child: details),
            ),
          ],
        ),
      ],
    );
  }
}

class _WeaponColumns extends StatelessWidget {
  final String name;
  final String roll;
  final String damage;
  final String range;
  final Color? color;

  const _WeaponColumns({
    required this.name,
    required this.roll,
    required this.damage,
    required this.range,
    this.color,
  });

  factory _WeaponColumns.of(Person person, int index, Weapon weapon) => _WeaponColumns(
    name: weapon.weaponName,
    roll: weaponRollText(CombatCalculator.weaponSkillRoll(person, index)),
    damage: weaponDamageText(weapon),
    range: weaponRangeText(weapon),
    color: index.isEven ? Colors.grey[200] : Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 250, child: Text(name)),
          SizedBox(width: 90, child: Text(roll)),
          SizedBox(width: 75, child: Text(damage)),
          SizedBox(width: 165, child: Text(range)),
        ],
      ),
    );
  }
}

/// The weapon list on the edit screen: drag to reorder, tap the bin to remove.
class WeaponDataTileEdit extends StatefulWidget {
  final int personIndex;
  final Person person;
  final Function onWeaponChanged;

  const WeaponDataTileEdit({
    super.key,
    required this.person,
    required this.personIndex,
    required this.onWeaponChanged,
  });

  @override
  State<WeaponDataTileEdit> createState() => _WeaponDataTileEditState();
}

class _WeaponDataTileEditState extends State<WeaponDataTileEdit> {
  void _remove(int index) => setState(() {
    widget.person.weapons.removeAt(index);
    widget.onWeaponChanged(widget.person.weapons);
  });

  @override
  Widget build(BuildContext context) {
    final person = widget.person;
    return myCard(
      SizedBox(
        width: 560,
        child: ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorderItem: (oldIndex, newIndex) => setState(() {
            person.weapons.insert(newIndex, person.weapons.removeAt(oldIndex));
          }),
          itemCount: person.weapons.length,
          itemBuilder: (context, index) {
            final weapon = person.weapons[index];
            return Container(
              key: ObjectKey(weapon),
              color: index.isEven ? Colors.grey[200] : Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: WeaponSummary(
                      name: weapon.weaponName,
                      roll: CombatCalculator.weaponSkillRoll(person, index),
                      damage: weaponDamageText(weapon),
                      details: Text(weaponRangeText(weapon)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove weapon',
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(index),
                  ),
                  const SizedBox(width: 28),
                ],
              ),
            );
          },
        ),
      ),
      'Weapons',
    );
  }
}
