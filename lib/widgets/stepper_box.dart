import 'package:material_ui/material_ui.dart';

/// A labelled number with minus and plus buttons.
class StepperBox extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final bool showSign;
  final ValueChanged<int> onChanged;

  const StepperBox({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.showSign = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget button(String tooltip, IconData icon, int next, bool enabled) =>
        IconButton(
          tooltip: '$tooltip $label',
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          icon: Icon(icon, size: 16),
          onPressed: enabled ? () => onChanged(next.clamp(min, max)) : null,
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text('$label: ', style: const TextStyle(fontSize: 12)),
          ),
          button('Less', Icons.remove, value - step, value > min),
          Text(
            showSign && value > 0 ? '+$value' : '$value',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          button('More', Icons.add, value + step, value < max),
        ],
      ),
    );
  }
}
