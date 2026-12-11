import 'package:flutter/material.dart';

class selectLocation extends StatefulWidget {
  selectLocation({
    Key? key,
    required this.onChanged,
  }) : super(key: key);

  Function onChanged;

  @override
  State<selectLocation> createState() => _selectLocationState();
}

class _selectLocationState extends State<selectLocation> {
  String dropDownValue = 'Location';

  @override
  Widget build(BuildContext context) {
    /*   return Row(children: [
      Container(
        color: Colors.transparent,
        padding: const EdgeInsets.only(left: 15),
        child: Theme(
          // <- Here
          data: Theme.of(context).copyWith(
            // <- Here
            splashColor: Colors.transparent, // <- Here
            highlightColor: Colors.transparent, // <- Here
            hoverColor: Colors.transparent, // <- Here
          ),
          child: DropdownButton<String>(
            focusColor: Colors.transparent,
            underline: Container(color: Colors.transparent),
            dropdownColor: Colors.amberAccent,
            value: dropDownValue,
            onChanged: (v) {
              setState(() {
              (v == null) ? dropDownValue = 'Location': 
              dropDownValue = v!;
                
              });
              widget.onChanged(
                  v); 
            },
            items: <String>[
              'Location',
              'Head',
              'Chest',
              'Abdomen',
              'Left arm',
              'Right arm',
              'Right hand',
              'Left hand',
              'Left leg',
              'Right leg',
              'Left foot',
              'Right foot',
            ].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: const TextStyle(fontSize: 14.0),
                ),
              );
            }).toList(),
          ),
        ),
      ),
      IconButton(
        icon: const Icon(Icons.info_outline_rounded),
        onPressed: () {}, // TODO add popup with location tabtle.
      ),
    ]);
  }
}



Widget selectEffect(BuildContext context) {
    //  var persons = ref.watch(personsNotifierProvider); */
    List<String> listitems = [
      'Location',
      'Head',
      'Chest',
      'Abdomen',
      'Left arm',
      'Right arm',
      'Right hand',
      'Left hand',
      'Left leg',
      'Right leg',
      'Left foot',
      'Right foot'
    ];

    return SizedBox(
        width: 100,
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
              enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)),
              labelText: 'Location',
              labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0))),
          style: TextStyle(fontSize: 15, color: Colors.black),
          value: dropDownValue,
          onChanged: (newValue) {
            (newValue == null)
                ? dropDownValue = 'Location'
                : dropDownValue = newValue;

            widget.onChanged(newValue);
          },
          items: listitems.map<DropdownMenuItem<String>>((value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: const TextStyle(fontSize: 15.0),
              ),
            );
          }).toList(),
          dropdownColor: const Color.fromARGB(
              250, 255, 214, 64), //dropdown background color
          //underline: Container(), //remove underline
          isExpanded: true, //make true to make width 100%
        ));
  }
}
