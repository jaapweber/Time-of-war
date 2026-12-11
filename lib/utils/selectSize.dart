import 'package:flutter/material.dart';

class SelectSize extends StatefulWidget {
  SelectSize({
    Key? key,
    required this.onChanged,
    required this.size,
  }) : super(key: key);

  final Function onChanged;
  String size;

  @override
  State<SelectSize> createState() => _SelectSizeState();
}

class _SelectSizeState extends State<SelectSize> {
  //String dropDownValue = 'Medium';

  @override
  Widget build(BuildContext context) {
    List<String> size = [
      'Monstrous',
      'VeryLarge',
      'Large',
      'Medium',
      'Small',
      'VerySmall',
      'ExtremelySmall',
      'Tiny',
    ];
    return DropdownButtonFormField<String>(
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white)),
        labelText: 'Size',
        labelStyle: Theme.of(context)
            .textTheme
            .titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      value: widget.size,
      focusColor: Colors.white,
      items: size.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 15.0)),
        );
      }).toList(),
      onChanged: (v) {
        setState(() {
          widget.size = v!;
          widget.onChanged(v);
        });
      },
    );
  }
}
