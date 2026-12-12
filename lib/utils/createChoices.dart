// ignore_for_file: file_names

import 'package:material_ui/material_ui.dart';

List<int> createChoices(int hp, int damage) {
  return List<int>.generate(hp + 1, (index) => (index - hp + damage) * -1);
}

Future<int?> showChoicesDialog(
  BuildContext context, {
  required String title,
  required int hp,
  required int damage,
}) {
  final choices = createChoices(hp, damage);

  return showDialog<int>(
    context: context,
    barrierDismissible: true,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final choice in choices)
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(choice),
            child: Text(
              choice.toString(),
              style: const TextStyle(fontSize: 12, color: Colors.black),
            ),
          ),
      ],
    ),
  );
}
