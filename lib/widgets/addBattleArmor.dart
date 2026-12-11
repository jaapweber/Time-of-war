import 'package:flutter/material.dart';

import '../models/armor.dart';
import '../data/armor.dart';

class addBattleArmor extends StatefulWidget {
  addBattleArmor({Key? key, required this.onAddArmor}) : super(key: key);
  List<BattleArmor> myList = listOfBattleArmor;

  final Function onAddArmor;

  @override
  State<addBattleArmor> createState() => _addBattleArmorState();
}

class _addBattleArmorState extends State<addBattleArmor> {
  final queryController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Add armor')),
        body: Column(crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: TextField(
                controller: queryController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.amberAccent),
                  ),
                ),
                onChanged: searchArmor,
              ),
            ),
            Expanded(
                child: ListView.builder(
                    itemCount: widget.myList.length,
                    itemBuilder: (context, index) {
                      final armor = widget.myList[index];
                      return ListTile(
                        title: (armor.name != null) ? Text(armor.name!) : const Text(""),
                        trailing: Text(
                            'BAR: ${armor.armor[0].melee}/${armor.armor[0].ballistic}/${armor.armor[0].energy}/${armor.armor[0].explosive} - Integrity: ${armor.armor[0].integrity}'),
                        onTap: () {
                          widget.onAddArmor(armor);

                          Navigator.pop(context);
                        },
                      );
                    })),MaterialButton(
                    color: Colors.red,
                    textColor: Colors.white,
                    child: const Text('Remove Armor'),
                    onPressed: () {
                      setState(() {
                                                  widget.onAddArmor(null);

                        Navigator.pop(context);
                      });
                    },
                  ),
          ],
        ));
  }

  void searchArmor(String value) {
    final filter = listOfBattleArmor.where((armor) {
      final armorName = armor.name!.toLowerCase();
      final input = value.toLowerCase();
      return armorName.contains(input);
    }).toList();

    setState(() {
      widget.myList = filter;
    });
  }
}
