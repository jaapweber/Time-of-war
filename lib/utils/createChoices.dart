// ignore_for_file: avoid_function_literals_in_foreach_calls, file_names

import 'package:material_ui/material_ui.dart';
import 'package:standard_dialogs/standard_dialogs.dart';

List<DialogChoice<String>> createChoices(int hp, int damage) {
    List<int> list = List<int>.generate(hp + 1, (i) => (i - hp + damage) * -1);
    List<DialogChoice<String>> choices = [];

    list.forEach((v) {
      DialogChoice<String> choice = DialogChoice(
          title: Text(
            v.toString(),
            style:
                const TextStyle(height: 0, fontSize: 12, color: Colors.black),
          ),
          value: v.toString());
      return choices.add(choice);
    });
    return choices;
  }