import 'package:material_ui/material_ui.dart';

import '../models/damage.dart';
import '../models/person.dart';
import '../models/weapon.dart';
import '../services/combat_calculator.dart';
import '../services/weapon_rules.dart';
import 'addWeapon.dart';
import 'enterDamage.dart';
import 'myCard.dart';
import 'stepper_box.dart';
import 'weaponDataTile.dart';
import 'weapon_picker.dart';

/// Picks a ranged weapon, its fire mode and the number of shots.
class RangedWeaponCard extends StatefulWidget {
  final Person attacker;

  /// Index in [Person.weapons].
  final int? weaponIndex;
  final ValueChanged<int> onWeaponSelected;
  final ValueChanged<Weapon> onWeaponAdded;
  final Damage damage;
  final ValueChanged<Damage> onDamageChanged;
  final FireMode fireMode;
  final ValueChanged<FireMode> onFireModeChanged;
  final int shots;
  final ValueChanged<int> onShotsChanged;
  final int shotsPerMeter;
  final ValueChanged<int> onShotsPerMeterChanged;

  const RangedWeaponCard({
    super.key,
    required this.attacker,
    required this.weaponIndex,
    required this.onWeaponSelected,
    required this.onWeaponAdded,
    required this.damage,
    required this.onDamageChanged,
    required this.fireMode,
    required this.onFireModeChanged,
    required this.shots,
    required this.onShotsChanged,
    required this.shotsPerMeter,
    required this.onShotsPerMeterChanged,
  });

  @override
  State<RangedWeaponCard> createState() => _RangedWeaponCardState();
}

class _RangedWeaponCardState extends State<RangedWeaponCard> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final attacker = widget.attacker;
    final indices = [
      for (final (index, weapon) in attacker.weapons.indexed)
        if (WeaponRules.isRanged(weapon)) index,
    ];
    final selected = widget.weaponIndex;
    final weapon = selected == null ? null : attacker.weapons[selected];
    final burstRating = weapon?.burst ?? 0;
    final canBurst =
        weapon != null &&
        burstRating > 1 &&
        (widget.damage.damageEffect ?? '').contains('B');

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (indices.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text('No ranged weapons. Add one to attack.'),
            )
          else
            WeaponPicker(
              key: ValueKey('picker_${attacker.id}'),
              selected: selected == null ? null : indices.indexOf(selected),
              onSelected: (position) =>
                  widget.onWeaponSelected(indices[position]),
              options: [
                for (final index in indices)
                  WeaponOption(
                    id: '${attacker.id}_${attacker.weapons[index].weaponName}',
                    name: attacker.weapons[index].weaponName,
                    roll: CombatCalculator.weaponSkillRoll(attacker, index),
                    damage: weaponDamageText(attacker.weapons[index]),
                    details: _RangeText(
                      ranges: WeaponRules.rangesFor(
                        attacker,
                        attacker.weapons[index],
                      ),
                      distance: widget.damage.range ?? 0,
                    ),
                  ),
              ],
            ),
          if (weapon != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      weapon.weaponSkill,
                      if (canBurst) 'Burst $burstRating',
                      if (canBurst) 'Recoil ${weapon.recoil ?? 0}',
                      if (weapon.shots != null) 'Ammo ${weapon.shots}',
                    ].join(' · '),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit damage',
                  isSelected: _editing,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => setState(() => _editing = !_editing),
                ),
              ],
            ),
            if (_editing)
              EnterDamage(
                damage: widget.damage,
                onDamageChanged: widget.onDamageChanged,
              ),
            if (canBurst) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final mode in FireMode.values)
                    ChoiceChip(
                      label: Text(mode.label),
                      selected: widget.fireMode == mode,
                      selectedColor: Colors.amber,
                      onSelected: (_) => widget.onFireModeChanged(mode),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: switch (widget.fireMode) {
                  FireMode.single => const SizedBox.shrink(),
                  FireMode.controlled => StepperBox(
                    label: 'Shots (2-3)',
                    value: widget.shots,
                    min: 2,
                    max: 3,
                    onChanged: widget.onShotsChanged,
                  ),
                  FireMode.burst => StepperBox(
                    label: 'Shots (max $burstRating)',
                    value: widget.shots,
                    min: 1,
                    max: burstRating,
                    onChanged: widget.onShotsChanged,
                  ),
                  FireMode.suppression => Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StepperBox(
                        label: 'Shots per meter (1-5)',
                        value: widget.shotsPerMeter,
                        min: 1,
                        max: 5,
                        onChanged: widget.onShotsPerMeterChanged,
                      ),
                      Text(
                        'Covers ${2 * burstRating ~/ widget.shotsPerMeter} m, '
                        'uses ${2 * burstRating} shots',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                },
              ),
            ],
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => AddWeapon(onAddWeapon: widget.onWeaponAdded),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add weapon'),
            ),
          ),
        ],
      ),
      'Weapon & Fire Mode',
    );
  }
}

/// The four ranges, with the one that [distance] falls in in bold.
class _RangeText extends StatelessWidget {
  final WeaponRanges? ranges;
  final int distance;

  const _RangeText({required this.ranges, required this.distance});

  @override
  Widget build(BuildContext context) {
    final ranges = this.ranges;
    if (ranges == null) return const Text('No range');
    final band = distance == 0
        ? null
        : WeaponRules.bandFor(distance, ranges);
    final values = [
      (RangeBand.short, ranges.short),
      (RangeBand.medium, ranges.medium),
      (RangeBand.long, ranges.long),
      (RangeBand.extreme, ranges.extreme),
    ];
    return Text.rich(
      TextSpan(
        children: [
          for (final (index, (rangeBand, meters)) in values.indexed) ...[
            if (index > 0) const TextSpan(text: ' / '),
            TextSpan(
              text: '$meters',
              style:
                  band == rangeBand ||
                      (band == RangeBand.pointBlank && index == 0)
                  ? const TextStyle(fontWeight: FontWeight.w900)
                  : null,
            ),
          ],
          const TextSpan(text: ' m'),
        ],
      ),
      textAlign: TextAlign.right,
    );
  }
}
