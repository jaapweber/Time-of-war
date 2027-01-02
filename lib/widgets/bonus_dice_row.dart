import 'package:material_ui/material_ui.dart';

import '../services/roll_rules.dart';

/// Asks for the extra 1D6 of a natural 12, and for the next one after a 6.
class BonusDiceRow extends StatelessWidget {
  final List<int> dice;
  final ValueChanged<List<int>> onChanged;
  final String keyPrefix;

  const BonusDiceRow({
    super.key,
    required this.dice,
    required this.onChanged,
    this.keyPrefix = 'bonus',
  });

  @override
  Widget build(BuildContext context) {
    final again = BonusDice.canAdd(dice);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          dice.isEmpty
              ? 'Natural 12: roll 1D6 more and add it (p. 41):'
              : BonusDice.isMiracle(12, dice)
              ? 'Natural 30: a miraculous feat, it always succeeds.'
              : again
              ? 'A 6: roll another 1D6:'
              : 'Bonus: ${dice.join(' + ')} = +${BonusDice.sum(dice)}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.deepOrange,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (again)
              for (int value = 1; value <= 6; value++)
                SizedBox(
                  width: 40,
                  height: 34,
                  child: OutlinedButton(
                    key: Key('${keyPrefix}_$value'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: Colors.black87,
                    ),
                    onPressed: () => onChanged([...dice, value]),
                    child: Text('$value'),
                  ),
                ),
            if (dice.isNotEmpty)
              TextButton(
                onPressed: () => onChanged(const []),
                child: const Text('Clear bonus'),
              ),
          ],
        ),
      ],
    );
  }
}
