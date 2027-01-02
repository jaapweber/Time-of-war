import 'package:material_ui/material_ui.dart';

import '../models/person.dart';

/// The battle armor of a character, with a warning for personal armor under it
/// (errata v4.0 for p. 289).
class BattleArmorSummary extends StatelessWidget {
  final Person person;

  const BattleArmorSummary({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    final suit = person.battleArmor;
    if (suit?.name == null) return const Text('Select Battle Armor');
    final plate = suit!.armor[0];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${suit.name!} - BAR: ${plate.melee}/${plate.ballistic}/'
          '${plate.energy}/${plate.explosive} - Integrity: ${plate.integrity}',
        ),
        if (person.armor.any((armor) => armor.type == 'Personal'))
          const Text(
            'Personal armor cannot be worn with battle armor. It only counts '
            'when you step out of the suit.',
            style: TextStyle(color: Colors.red),
          ),
      ],
    );
  }
}
