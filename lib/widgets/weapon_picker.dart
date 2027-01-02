import 'package:material_ui/material_ui.dart';

import '../services/combat_calculator.dart';
import 'weaponDataTile.dart';

class WeaponOption {
  /// Identifies the weapon in `weapon_option_<id>` keys.
  final String id;
  final String name;
  final SkillRollResult roll;
  final String damage;
  final Widget details;

  const WeaponOption({
    required this.id,
    required this.name,
    required this.roll,
    required this.damage,
    required this.details,
  });
}

/// A list of weapons to tap. It folds up to the chosen one; "Change weapon"
/// opens it again.
class WeaponPicker extends StatefulWidget {
  final List<WeaponOption> options;
  final int? selected;

  /// Whether the player picked [selected], rather than it being a default.
  final bool chosen;
  final ValueChanged<int> onSelected;
  final String keyPrefix;

  const WeaponPicker({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.chosen = true,
    this.keyPrefix = 'weapon_option',
  });

  @override
  State<WeaponPicker> createState() => _WeaponPickerState();
}

class _WeaponPickerState extends State<WeaponPicker> {
  bool _reopened = false;

  @override
  Widget build(BuildContext context) {
    final folded = widget.chosen && widget.selected != null && !_reopened;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, option) in widget.options.indexed)
          if (!folded || index == widget.selected)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: index == widget.selected
                    ? Colors.amber.shade100
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: index == widget.selected
                        ? Colors.amber.shade800
                        : Colors.black26,
                  ),
                ),
                child: InkWell(
                  key: Key('${widget.keyPrefix}_${option.id}'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    setState(() => _reopened = folded);
                    if (!folded) widget.onSelected(index);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: WeaponSummary(
                      name: option.name,
                      roll: option.roll,
                      damage: option.damage,
                      details: option.details,
                    ),
                  ),
                ),
              ),
            ),
        if (folded && widget.options.length > 1)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.list, size: 18),
              label: const Text('Change weapon'),
              onPressed: () => setState(() => _reopened = true),
            ),
          ),
      ],
    );
  }
}
