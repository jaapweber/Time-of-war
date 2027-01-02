import 'package:material_ui/material_ui.dart';

import '../services/condition_rules.dart';

String _signed(int value) => value >= 0 ? '+$value' : '$value';

/// Shows [check] and lets the player tap the 2D6 roll. The roll alone decides
/// the outcome: true for passed, false for failed, `null` when dismissed.
Future<bool?> showAttributeCheckDialog(
  BuildContext context, {
  required AttributeCheck check,
  required String who,
  required String reason,
  required String passedText,
  required String failedText,
  String? skipLabel,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _AttributeCheckDialog(
      check: check,
      who: who,
      reason: reason,
      passedText: passedText,
      failedText: failedText,
      skipLabel: skipLabel,
    ),
  );
}

class _AttributeCheckDialog extends StatefulWidget {
  final AttributeCheck check;
  final String who;
  final String reason;
  final String passedText;
  final String failedText;
  final String? skipLabel;

  const _AttributeCheckDialog({
    required this.check,
    required this.who,
    required this.reason,
    required this.passedText,
    required this.failedText,
    this.skipLabel,
  });

  @override
  State<_AttributeCheckDialog> createState() => _AttributeCheckDialogState();
}

class _AttributeCheckDialogState extends State<_AttributeCheckDialog> {
  int? _roll;
  int _bonus = 0;

  @override
  Widget build(BuildContext context) {
    final check = widget.check;
    final roll = _roll;
    final passed = roll == null ? null : check.passes(roll, bonus: _bonus);
    final askBonus = roll == 12 && check.neededRoll > 12;

    return AlertDialog(
      title: Text('${check.title}: ${widget.who}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.reason),
            const SizedBox(height: 10),
            Text(
              check.neededRoll > 12
                  ? 'Need 12 + bonus die'
                  : 'Need ${check.neededRoll}+ on 2D6',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'TN ${check.targetNumber} | '
              '${[for (final (name, value) in check.modifiers) '$name ${_signed(value)}'].join(', ')}'
              ' | Net ${_signed(check.totalModifier)}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Text(
              'You rolled (2D6):',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (int value = 2; value <= 12; value++)
                  _NumberButton(
                    key: Key('check_roll_$value'),
                    value: value,
                    selected: roll == value,
                    onPressed: () => setState(() {
                      _roll = value;
                      _bonus = 0;
                    }),
                  ),
              ],
            ),
            if (askBonus) ...[
              const SizedBox(height: 10),
              const Text('Natural 12: roll 1D6 more and add it (p. 41):'),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                children: [
                  for (int value = 1; value <= 6; value++)
                    _NumberButton(
                      key: Key('check_bonus_$value'),
                      value: value,
                      selected: _bonus == value,
                      onPressed: () => setState(() => _bonus = value),
                    ),
                ],
              ),
            ],
            if (passed != null) ...[
              const SizedBox(height: 12),
              Text(
                'Roll $roll${_bonus > 0 ? ' + $_bonus' : ''} '
                '${_signed(check.totalModifier)} = '
                '${check.total(roll!, bonus: _bonus)}',
              ),
              Text(
                passed
                    ? 'PASSED: ${widget.passedText}'
                    : 'FAILED: ${widget.failedText}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: passed ? Colors.green.shade800 : Colors.red.shade800,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (widget.skipLabel case final label?)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(label),
          ),
        FilledButton(
          onPressed: passed == null
              ? null
              : () => Navigator.of(context).pop(passed),
          child: const Text('Apply Effect'),
        ),
      ],
    );
  }
}

class _NumberButton extends StatelessWidget {
  final int value;
  final bool selected;
  final VoidCallback onPressed;

  const _NumberButton({
    super.key,
    required this.value,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 40,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: selected ? Colors.amber : null,
          foregroundColor: Colors.black87,
        ),
        onPressed: onPressed,
        child: Text('$value'),
      ),
    );
  }
}

/// Asks for a physical 1D6. Returns `null` when dismissed.
Future<int?> showD6Dialog(
  BuildContext context, {
  required String title,
  required String explanation,
}) {
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(explanation),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (int value = 1; value <= 6; value++)
                _NumberButton(
                  key: Key('d6_$value'),
                  value: value,
                  selected: false,
                  onPressed: () => Navigator.of(dialogContext).pop(value),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
