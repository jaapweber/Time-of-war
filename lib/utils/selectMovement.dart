import 'package:flutter/material.dart';

class SelectMovement extends StatefulWidget {
  const SelectMovement({
    Key? key,
    required this.onChanged,
  }) : super(key: key);

  final Function onChanged;

  @override
  State<SelectMovement> createState() => _SelectMovementState();
}

class _SelectMovementState extends State<SelectMovement> {
  String dropDownValue = 'Walk';

  @override
  Widget build(BuildContext context) {
    List<String> moveList = <String>[
      'Stand',
      'Walk',
      'Treading water',
      'Run',
      'Crawl',
      'Swim',
      'Jump',
      'Glide',
      'Fly',
      'Evade',
      'Immobile',
      'Prone',
    ];
    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
        labelText: 'Movement',
        labelStyle: Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      value: dropDownValue,
      focusColor: Colors.white,
      items: moveList.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 15.0)),
        );
      }).toList(),
      onChanged: (v) {
        setState(() {
          dropDownValue = v!;
          widget.onChanged(v);
        });
      },
    );
  }
}
