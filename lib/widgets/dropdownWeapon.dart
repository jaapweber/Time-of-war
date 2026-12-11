// ignore_for_file: file_names

import '../models/person.dart';

import '../models/weapon.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class DropdownWeapon extends StatelessWidget {
  Person person;

  DropdownWeapon({Key? key, required this.person}) : super(key: key);

  late List<Weapon> weapons = person.weapons; //as List<Weapon>;
  List<DropdownMenuItem<String>> dropdownItems = [];
  var loadout = [];
  @override
  Widget build(BuildContext context) {
    var selectedValue = person.id;

    if (weapons.isNotEmpty) {
      List weaponItems = List.generate(
        weapons.length,
        (index) => weapons[index].weaponName,
      );
      loadout = person.weapons; // as List;
    }

    if (loadout.isEmpty) {
      dropdownItems = [];
    }

    if (loadout.isNotEmpty) {
      dropdownItems = List.generate(
        loadout.length,
        (index) => DropdownMenuItem(
          value: index.toString(),
          child: Text(
            loadout[index],
          ),
        ),
      );
    }
    return Column(
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              fixedSize: const Size(130, 30),
              backgroundColor: Colors.amber), //Elevated Button Background
          onPressed: () {}, //make onPressed callback empty
          child: DropdownButton(
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black,
            ),
            value: selectedValue,
            items: dropdownItems,
            underline: Container(),
            alignment: const Alignment(0.60, 0.0),
            focusColor: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(9),
            onChanged: print,
          ),
        ),
      ],
    );
  }
}
