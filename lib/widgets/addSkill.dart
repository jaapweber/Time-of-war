// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';

import '../models/skills.dart';
import '../data/skills.dart';

class addSkill extends StatefulWidget {
  addSkill({Key? key, required this.onaddSkill}) : super(key: key);
  List<Skill> myList = skillList;

  final Function onaddSkill;

  @override
  State<addSkill> createState() => _addSkillState();
}

class _addSkillState extends State<addSkill> {
  final queryController = TextEditingController();
  final TextEditingController _intFieldController = TextEditingController();
  final TextEditingController SpecSkillFieldController =
      TextEditingController();
  final TextEditingController SubSkillFieldController = TextEditingController();

  var selected = 'Add Skill';

  var selectedSkill;
  var valueInt;
  var subskill;
  var specskill;

  @override
  void dispose() {
    _intFieldController.dispose();
    SpecSkillFieldController.dispose();
    SubSkillFieldController.dispose();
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
                onChanged: searchSkill,
              ),
            ),
            Expanded(
                child: ListView.builder(
                    itemCount: widget.myList.length,
                    itemBuilder: (context, index) {
                      final skill = widget.myList[index];
                      return ListTile(
                        title: (skill.skillName != null)
                            ? Text(skill.skillName)
                            : const Text(""),
                        onTap: () {
                          setState(() {
                            selectedSkill = skill;
                            selected = (skill.skillName);
                          });
                          //Navigator.pop(context);
                        },
                      );
                    })),
            if (selectedSkill != null) ...[
              TextField(
                onChanged: (String value) {
                  (value.isEmpty)
                      ? value = ''
                      : {
                          setState(() {
                            valueInt = int.parse(value);
                          })
                        };
                },
                controller: _intFieldController,
                decoration: const InputDecoration(hintText: "skill value"),
              ),
            ],
            if (selectedSkill != null) ...[
              TextField(
                onChanged: (String value) {
                  setState(() {
                    subskill = (value);
                  });
                },
                controller: SubSkillFieldController,
                decoration:
                    const InputDecoration(hintText: "Subskill description"),
              ),
            ],
            if (selectedSkill != null) ...[
              TextField(
                onChanged: (String value) {
                  setState(() {
                    specskill = (value);
                  });
                },
                controller: SpecSkillFieldController,
                decoration: const InputDecoration(
                    hintText: "Specialisation description"),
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
                        widget.onaddSkill(setSkill(
                            name: selected,
                            skillLevel: valueInt,
                            spec: specskill,
                            subskill: subskill));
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

  void searchSkill(String value) {
    final filter = skillList.where((skill) {
      final skillName = skill.skillName.toLowerCase();
      final input = value.toLowerCase();
      return skillName.contains(input);
    }).toList();

    setState(() {
      widget.myList = filter;
    });
  }
}
