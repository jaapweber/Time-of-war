import 'package:flutter/material.dart';

class SelectGrap extends StatefulWidget {
  const SelectGrap({
    Key? key,
    required this.onChanged,
  }) : super(key: key);

  final Function onChanged;

  @override
  State<SelectGrap> createState() => _SelectGrapState();
}

class _SelectGrapState extends State<SelectGrap> {
  String dropDownValue = ' ';

  @override
  Widget build(BuildContext context) {
    List<String> moveList = <String>[
      ' ',
      'Attempt',
      'Grappling',
      'Grappled',
    ];
    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
        labelText: 'Grapple',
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
