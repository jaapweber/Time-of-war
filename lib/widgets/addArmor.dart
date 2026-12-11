import 'package:flutter/material.dart';

import '../models/armor.dart';
import '../data/armor.dart';

class addArmor extends StatefulWidget {
  addArmor({Key? key, required this.onAddArmor}) : super(key: key);
  List<Armor> myList = listofarmor;

  final Function onAddArmor;

  @override
  State<addArmor> createState() => _addArmorState();
}

class _addArmorState extends State<addArmor> {
  final queryController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Add armor')),
        body: Column(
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
                            'BAR: ${armor.melee}/${armor.ballistic}/${armor.energy}/${armor.explosive}'),
                        onTap: () {
                          widget.onAddArmor(armor);

                          Navigator.pop(context);
                        },
                      );
                    }))
          ],
        ));
  }

  void searchArmor(String value) {
    final filter = listofarmor.where((armor) {
      final armorName = armor.name!.toLowerCase();
      final input = value.toLowerCase();
      return armorName.contains(input);
    }).toList();

    setState(() {
      widget.myList = filter;
    });
  }
}
