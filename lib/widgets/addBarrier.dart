// ignore_for_file: camel_case_types, file_names

import 'package:flutter/material.dart';
import 'package:time_of_war/models/armor.dart';

class addBarrier extends StatefulWidget {
  addBarrier({
    Key? key,
    required this.barrier,
  }) : super(key: key);

  final Function barrier;

  @override
  State<addBarrier> createState() => _addBarrierState();
}

class _addBarrierState extends State<addBarrier> {
  //String? name;

  Armor wall = Armor(
    name: 'Barrier',
    melee: 0,
    ballistic: 0,
    energy: 0,
    explosive: 0,
    type: 'Barrier',
    integrity: 0,
    head: true,
    arms: true,
    hands: true,
    chest: true,
    legs: true,
    feet: true,
  );

  final TextEditingController _bar = TextEditingController();
  final TextEditingController _interity = TextEditingController();
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _bar.dispose();
    _interity.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 35,
              child: TextFormField(
                keyboardType: TextInputType.number,
                controller: _bar,
                decoration: const InputDecoration(
                    label: Text(
                  'BAR',
                  style: TextStyle(fontSize: 15),
                )),
              ),
            ),
            const SizedBox(
              width: 5,
            ),
            SizedBox(
              width: 60,
              child: TextFormField(
                keyboardType: TextInputType.number,
                controller: _interity,
                decoration: const InputDecoration(
                    label: Text(
                  'Integrity',
                  style: TextStyle(fontSize: 15),
                )),
              ),
            ),
            const SizedBox(
              width: 5,
            ),
            SizedBox(
              width: 60,
              child: TextFormField(
                keyboardType: TextInputType.text,
                controller: _name,
                decoration: const InputDecoration(
                    label: Text(
                  'Name',
                  style: TextStyle(fontSize: 15),
                )),
              ),
            ),
            if (MediaQuery.of(context).size.width > 408) ...[
              TextButton(
                onPressed: () {
                  (_bar.text == ' ' || _bar.text.isEmpty)
                      ? _bar.text = '0'
                      : {};
                  wall.melee = int.parse(_bar.text);
                  wall.ballistic = int.parse(_bar.text);
                  wall.energy = int.parse(_bar.text);
                  wall.explosive = int.parse(_bar.text);

                  (_interity.text == ' ' || _interity.text.isEmpty)
                      ? wall.integrity = 0
                      : {wall.integrity = int.parse(_interity.text)};

                  (_name.text == '' || _name.text == ' ' || _name.text.isEmpty)
                      ? wall.name = 'Barrier'
                      : wall.name = _name.text;

                  widget.barrier(wall);
                },
                child: const Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.amberAccent,
                    ),
                    Text('Add Barrier'),
                  ],
                ),
              ),
            ],
          ],
        ),
        if (MediaQuery.of(context).size.width <= 408) ...[
          TextButton(
            onPressed: () {
              (_bar.text == ' ' || _bar.text.isEmpty) ? _bar.text = '0' : {};
              wall.melee = int.parse(_bar.text);
              wall.ballistic = int.parse(_bar.text);
              wall.energy = int.parse(_bar.text);
              wall.explosive = int.parse(_bar.text);

              (_interity.text == ' ' || _interity.text.isEmpty)
                  ? wall.integrity = 0
                  : {wall.integrity = int.parse(_interity.text)};

              (_name.text == '' || _name.text == ' ' || _name.text.isEmpty)
                  ? wall.name = 'Barrier'
                  : wall.name = _name.text;

              widget.barrier(wall);
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add,
                  color: Colors.amberAccent,
                ),
                Text('Add Barrier'),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
