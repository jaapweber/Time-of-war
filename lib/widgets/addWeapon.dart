import 'package:flutter/material.dart';
import 'package:time_of_war/data/weapons.dart';

import '../models/weapon.dart';

class addWeapon extends StatefulWidget {
  addWeapon({Key? key, required this.onAddWeapon}) : super(key: key);
  List<Weapon> myList = listofWeapons;

  final Function onAddWeapon;

  @override
  State<addWeapon> createState() => _addWeaponState();
}

class _addWeaponState extends State<addWeapon> {
  final queryController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Add weapon')),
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
                onChanged: searchWeapon,
              ),
            ),
            Expanded(
                child: ListView.builder(
                    itemCount: widget.myList.length,
                    itemBuilder: (context, index) {
                      final weapon = widget.myList[index];
                      return ListTile(
                        title: Text(weapon.weaponName),
                        trailing: Text(weapon.weaponSkill),
                        onTap: () {
                          widget.onAddWeapon(weapon);

                          Navigator.pop(context);
                        },
                      );
                    }))
          ],
        ));
  }

  void searchWeapon(String value) {
    final filter = listofWeapons.where((weapon) {
      final weaponName = weapon.weaponName.toLowerCase();
      final input = value.toLowerCase();
      return weaponName.contains(input);
    }).toList();

    setState(() {
      widget.myList = filter;
    });
  }
}
