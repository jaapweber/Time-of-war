// ToDo's
// ipv person lijst van armor meegeven
// Battle Armor weergeven

// ignore_for_file: file_names, camel_case_types

import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:time_of_war/widgets/myCard.dart';

import '../models/armor.dart';

class armorsList extends ConsumerStatefulWidget {
  final List<Armor> armor;
  final Function onArmorChanged;

  //int personIndex;
  String title;

  armorsList({
    Key? key,
    required this.armor,
    required this.title,
    required this.onArmorChanged,
  }) : super(key: key);

  @override
  ConsumerState<armorsList> createState() => armorsListState();
}

class armorsListState extends ConsumerState<armorsList> {
  @override
  Widget build(BuildContext context) {
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              const SizedBox(
                width: 150,
                child: Text("Name"),
              ),
              if (MediaQuery.of(context).size.width > 550) ...[
                const SizedBox(
                  width: 100,
                  child: Text("Type"),
                ),
              ],
              const SizedBox(
                width: 100,
                child: Text(
                  '[M/B/E/X]',
                  style: TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (MediaQuery.of(context).size.width > 450) ...[
                const SizedBox(
                  width: 75,
                  child: Text('Integrity'),
                ),
              ],
            ],
          ),
          SizedBox(
            width: 475,
            child: ReorderableListView.builder(
              shrinkWrap: true,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final item = widget.armor.removeAt(oldIndex);
                  widget.armor.insert(newIndex, item);
                  widget.onArmorChanged(widget.armor);
                });
              },
              itemCount: widget.armor.length,
              itemBuilder: (BuildContext ctxt, int index) {
                return ArmorTile(
                    armor: widget.armor, index: index, context: context);
              },
            ),
          ),
        ],
      ),
      widget.title,
    );
  }

  void remove(int index) => setState(() {
        widget.armor.removeAt(index);

        widget.onArmorChanged(widget.armor);
      });

  Widget ArmorTile(
      {required List<Armor> armor,
      required int index,
      required BuildContext context}) {
    return Ink(
      color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,
      key: ValueKey(index),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 150,
            child: Text(armor[index].name!),
          ),
          if (MediaQuery.of(context).size.width > 550) ...[
            SizedBox(
              width: 100,
              child: Text(armor[index].type),
            ),
          ],
          SizedBox(
            width: 100,
            child: Text(
              '[${armor[index].melee}/${armor[index].ballistic}/${armor[index].energy}/${armor[index].explosive}]',
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (MediaQuery.of(context).size.width > 450) ...[
            SizedBox(
              width: 75,
              child: (armor[index].integrity != null)
                  ? Text('${armor[index].integrity}')
                  : const Text(''),
            ),
          ],
          if (armor[index].type != 'Battle Armor') ...[
            IconButton(
              constraints: const BoxConstraints(),
              iconSize: 20,
              padding: EdgeInsets.zero,
              hoverColor: Colors.amberAccent,
              splashRadius: 20.0,
              visualDensity:
                  const VisualDensity(horizontal: 0.0, vertical: -4.0),
              icon: const Icon(
                Icons.delete,
                color: Colors.black,
              ),
              onPressed: () => remove(index),
            ),
          ], //;
        ],
      ),
    );
  }
}
