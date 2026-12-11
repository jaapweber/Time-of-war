// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';

import '../data/archetypes.dart';
import '../models/traits.dart';
import '../data/traits.dart';

class addTrait extends StatefulWidget {
  addTrait({Key? key, required this.onAddTrait}) : super(key: key);
  List<Trait> myList = traitList;

  final Function onAddTrait;

  @override
  State<addTrait> createState() => _addTraitState();
}

class _addTraitState extends State<addTrait> {
  final queryController = TextEditingController();
  final TextEditingController _textFieldController = TextEditingController();
  //final TextEditingController _intFieldController = TextEditingController();

  var selected = 'Add Trait';

  var selectedTrait;
  var valueText;
  var valueInt;

  @override
  void dispose() {
    _textFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text(selected)),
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
                onChanged: searchTrait,
              ),
            ),
            Expanded(
                child: ListView.builder(
                    itemCount: widget.myList.length,
                    itemBuilder: (context, index) {
                      final trait = widget.myList[index];
                      return ListTile(
                        title: (trait.traitName != null)
                            ? Text(trait.traitName)
                            : const Text(""),
                        trailing: (trait.traitValue != null)
                            ? Text(trait.traitValue.toString())
                            : const Text(""),
                        onTap: () {
                          setState(() {
                            selectedTrait = trait;
                            selected = (trait.traitName);
                            (trait.traitValue != null)
                                ? valueInt = trait.traitValue
                                : valueInt = 0;
                          });
                          //Navigator.pop(context);
                        },
                      );
                    })),
            if (selectedTrait != null) ...[
              TextField(
                keyboardType: TextInputType.numberWithOptions(signed: true),
                onChanged: (String value) {
                  //(value.isEmpty) ? value = '0' : {};
                  //(value == '-')
                  //    ? {value = '-', selectedTrait.traitValue = value}
                  //   : {};
                  if (value != '-' || value.isEmpty) {
                    //selectedTrait.traitValue = int.parse(value);
                    setState(() {
                      selectedTrait.traitValue = int.parse(value);
                      valueInt = int.parse(value);
                    });
                  }
                },
                controller: TextEditingController.fromValue(
                  TextEditingValue(
                    text: (selectedTrait.traitValue != null)
                        ? selectedTrait.traitValue.toString()
                        : '',
                    selection: const TextSelection.collapsed(offset: 0),
                  ),
                ),
                decoration: const InputDecoration(hintText: "Trait value"),
              ),
            ],
            if (selectedTrait != null &&
                (selectedTrait.traitName == 'Enemy' ||
                    selectedTrait.traitName == 'Bloodmark' ||
                    selectedTrait.traitName == 'Title/Bloodname' ||
                    selectedTrait.traitName == 'Extra Income' ||
                    selectedTrait.traitName == 'Wealth' ||
                    selectedTrait.traitName == 'Compulsion' ||
                    selectedTrait.traitName == 'Rank' ||
                    selectedTrait.traitName == 'Dependent' ||
                    selectedTrait.traitName == 'Dark Secret' ||
                    selectedTrait.traitName == 'Design Quirk' ||
                    selectedTrait.traitName == 'Connections' ||
                    selectedTrait.traitName == 'Alternate ID' ||
                    selectedTrait.traitName == 'Enemy' ||
                    selectedTrait.traitName == 'Property' ||
                    selectedTrait.traitName == 'Equipped' ||
                    selectedTrait.traitName == 'Reputation' ||
                    selectedTrait.traitName == 'Vehicle Level' ||
                    selectedTrait.traitName == 'Unlucky' ||
                    selectedTrait.traitName == 'Lost Limb' ||
                    selectedTrait.traitName == 'Natural Aptitude' ||
                    selectedTrait.traitName == 'Exceptional Attribute' ||
                    selectedTrait.traitName == 'In For Life' ||
                    selectedTrait.traitName == 'Handicap')) ...[
              TextField(
                onChanged: (String value) {
                  (value.isEmpty) ? value = '0' : {};
                  setState(() {
                    valueText = value;
                  });
                },
                controller: _textFieldController,
                decoration: const InputDecoration(hintText: "Description"),
              ),
            ],
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(
                    color: Colors.red,
                    textColor: Colors.white,
                    child: const Text('Cancel'),
                    onPressed: () {
                      setState(() {
                        Navigator.pop(context);
                      });
                    },
                  ),
                  const SizedBox(
                    width: 50,
                  ),
                  MaterialButton(
                    color: Colors.green,
                    textColor: Colors.white,
                    child: const Text('Add'),
                    onPressed: () {
                      setState(() {
                        widget.onAddTrait(setTrait(
                            selectedTrait.traitName, valueInt, valueText));
                        //codeDialog = valueText;
                        Navigator.pop(context);
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ));
  }

  void searchTrait(String value) {
    final filter = traitList.where((trait) {
      final traitName = trait.traitName.toLowerCase();
      final input = value.toLowerCase();
      return traitName.contains(input);
    }).toList();

    setState(() {
      widget.myList = filter;
    });
  }
}
