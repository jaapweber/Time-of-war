import 'package:material_ui/material_ui.dart';

import '../models/armor.dart';
import '../data/armor.dart';

class AddArmor extends StatefulWidget {
  const AddArmor({super.key, required this.onAddArmor});

  final Function onAddArmor;

  @override
  State<AddArmor> createState() => _AddArmorState();
}

class _AddArmorState extends State<AddArmor> {
  final queryController = TextEditingController();
  List<Armor> myList = listofarmor;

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
              itemCount: myList.length,
              itemBuilder: (context, index) {
                final armor = myList[index];
                return ListTile(
                  title: (armor.name != null)
                      ? Text(armor.name!)
                      : const Text(""),
                  trailing: Text(
                    'BAR: ${armor.melee}/${armor.ballistic}/${armor.energy}/${armor.explosive}',
                  ),
                  onTap: () {
                    widget.onAddArmor(armor.copy());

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

  void searchArmor(String value) {
    final filter = listofarmor.where((armor) {
      final armorName = armor.name!.toLowerCase();
      final input = value.toLowerCase();
      return armorName.contains(input);
    }).toList();

    setState(() {
      myList = filter;
    });
  }
}
