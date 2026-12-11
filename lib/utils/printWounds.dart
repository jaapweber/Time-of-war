import 'package:material_ui/material_ui.dart';

Widget printWounds(List<String>? wounds) {
  if (wounds == null) {
    return const Text("No wounds");
  }
  String woundsString = '';

  for (var v in wounds) {
    woundsString = '$woundsString $v';
  }
  return Text(woundsString);
}
