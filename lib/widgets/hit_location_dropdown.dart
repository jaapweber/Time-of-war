import 'package:material_ui/material_ui.dart';

import '../services/hit_locations.dart';

/// Picks a hit location from the table on p. 190. The value is `Location` as
/// long as nothing is selected.
class HitLocationDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const HitLocationDropdown({
    required this.value,
    required this.onChanged,
    super.key,
  });

  static const help =
      '2D6, with [1D6] for torso and legs. From the left -1, from the '
      'right +1 (also on the leg 1D6). From above: reroll legs once. '
      'From below: reroll head once.';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: DropdownButton<String>(
        isExpanded: true,
        focusColor: Colors.transparent,
        underline: Container(color: Colors.transparent),
        dropdownColor: Colors.amberAccent,
        value: value,
        onChanged: (location) => onChanged(location!),
        items: [
          for (final (location, label) in [
            ('Location', 'Select Hit Location'),
            for (final row in hitLocationTable) (row.location, row.label),
          ])
            DropdownMenuItem<String>(
              value: location,
              child: Text(label, style: const TextStyle(fontSize: 13.5)),
            ),
        ],
      ),
    );
  }
}
