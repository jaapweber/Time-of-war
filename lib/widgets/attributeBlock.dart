// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:time_of_war/models/person.dart';
import 'package:time_of_war/widgets/myCard.dart';
import '../utils/columnBuilder.dart';

class AttributeBlock extends StatelessWidget {
  final Person person;
  const AttributeBlock({
    required this.person,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return myCard(
      Column(children: [
        const Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(""),
            ),
            SizedBox(
              width: 40,
              child: Text('Value'),
            ),
            SizedBox(
              width: 30,
              child: Text(
                'Link',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        ColumnBuilder(
          itemCount: person.attributes.length,
          itemBuilder: (BuildContext ctxt, int index) {
            return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(children: [
                    SizedBox(
                        width: 40,
                        child: Text(
                            textAlign: TextAlign.left,
                            person.attributes[index].statName)),
                    SizedBox(
                        width: 40,
                        child: Text(
                          person.attributes[index].statValue.toString(),
                          textAlign: TextAlign.center,
                        )),
                    SizedBox(
                      width: 30,
                      child: (person.attributes[index].statValue == 0)
                          ? const Text(
                              '-4',
                              textAlign: TextAlign.center,
                            )
                          : (person.attributes[index].statValue == 1)
                              ? const Text(
                                  '-2',
                                  textAlign: TextAlign.center,
                                )
                              : (person.attributes[index].statValue < 4)
                                  ? const Text(
                                      '-1',
                                      textAlign: TextAlign.center,
                                    )
                                  : (person.attributes[index].statValue < 7)
                                      ? const Text(
                                          '+0',
                                          textAlign: TextAlign.center,
                                        )
                                      : (person.attributes[index].statValue < 10)
                                          ? const Text(
                                              '+1',
                                              textAlign: TextAlign.center,
                                            )
                                          : const Text(
                                              '+2',
                                              textAlign: TextAlign.center,
                                            ),
                    ),
                  ]),
                ],
              ),
            );
          },
        )
      ]),
      'Atributes',
    );
  }
}

class AttributeBlockEdit extends StatelessWidget {
  final Person person;
  const AttributeBlockEdit({
    required this.person,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding:
              const EdgeInsets.only(left: 0.0, top: 10, bottom: 7, right: 5),
          child: Card(
            shape: BeveledRectangleBorder(
              //<-- 2. SEE HERE
              side: const BorderSide(
                color: Colors.black87,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                  left: 20.0, top: 20, bottom: 7, right: 5),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.03,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.04,
                        child: const Text('Score'),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.03,
                        child: const Text('Link'),
                      ),
                    ],
                  ),
                  ColumnBuilder(
                      itemCount: person.attributes.length,
                      itemBuilder: (BuildContext ctxt, int index) {
                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(children: [
                                SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.03,
                                    child: Text(
                                        textAlign: TextAlign.left,
                                        person.attributes[index].statName)),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.04,
                                  child: TextField(
                                    style: const TextStyle(fontSize: 15),
                                    controller: TextEditingController.fromValue(
                                      TextEditingValue(
                                        text: person.attributes[index].statValue
                                            .toString(),
                                        selection: TextSelection.collapsed(
                                            offset: person
                                                .attributes[index].statValue
                                                .toString()
                                                .length),
                                      ),
                                    ),
                                    onChanged: (input) {
                                      (input.isEmpty) ? input = '0' : {};
                                      person.attributes[index].statValue =
                                          int.parse(input);
                                    },
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          horizontal: 15, vertical: 7),
                                      //  border: InputBorder.none,
                                      //    label: Text(
                                      //  'Attribute',
                                      //  style: TextStyle(fontSize: 15),
                                      //)
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.03,
                                  child: (person.attributes[index].statValue ==
                                          0)
                                      ? const Text('-4')
                                      : (person.attributes[index].statValue ==
                                              1)
                                          ? const Text('-2')
                                          : (person.attributes[index]
                                                      .statValue <
                                                  4)
                                              ? const Text('-1')
                                              : (person.attributes[index]
                                                          .statValue <
                                                      7)
                                                  ? const Text('+0')
                                                  : (person.attributes[index]
                                                              .statValue <
                                                          10)
                                                      ? const Text('+1')
                                                      : const Text('+2'),
                                )
                              ])
                            ]);
                      })
                ],
              ),
            ),
          ),
        ),
        Card(
            color: Colors.black,
            shape: BeveledRectangleBorder(
              //<-- 2. SEE HERE
              side: const BorderSide(
                color: Colors.black87,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: const Padding(
                padding:
                    EdgeInsets.only(left: 20.0, top: 7, bottom: 7, right: 20),
                child: Text('Atributes',
                    style: TextStyle(
                      color: Colors.white,
                    )))),
      ],
    );
  }
}
