import 'package:material_ui/material_ui.dart';

import '../data/weapons.dart';

import '../models/weapon.dart';

class AddWeapon extends StatefulWidget {
  const AddWeapon({super.key, required this.onAddWeapon});

  final Function onAddWeapon;

  @override
  State<AddWeapon> createState() => _AddWeaponState();
}

class _AddWeaponState extends State<AddWeapon> {
  final queryController = TextEditingController();
  List<Weapon> myList = listofWeapons;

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
              itemCount: myList.length,
              itemBuilder: (context, index) {
                final weapon = myList[index];
                return ListTile(
                  title: Text(weapon.weaponName),
                  trailing: Text(weapon.weaponSkill),
                  onTap: () {
                    widget.onAddWeapon(weapon.copy());

                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void searchWeapon(String value) {
    final filter = listofWeapons.where((weapon) {
      final weaponName = weapon.weaponName.toLowerCase();
      final input = value.toLowerCase();
      return weaponName.contains(input);
    }).toList();

    setState(() {
      myList = filter;
    });
  }
}
