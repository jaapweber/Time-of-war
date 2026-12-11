// ignore_for_file: file_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/person.dart';
import '../utils/columnBuilder.dart';

import '../provider/persons_provider.dart';
import './myCard.dart';

class SkillsList extends ConsumerWidget {
  final Person person;
  final int personIndex;

  const SkillsList({Key? key, required this.person, required this.personIndex})
      : super(key: key);

  Widget showSkill(index) {
    String text;
    String? sub = person.skills[index].subSkill;
    String? spec = person.skills[index].specialisation;
    String skill = person.skills[index].skillName;

    bool hasSub = !(sub == '' || sub == null || sub == "");
    bool hasSpec = !(spec == '' || spec == null || spec == "");

    if (!hasSpec && !hasSub) {
      text = skill;
    } else if (hasSpec && !hasSub) {
      text = '$skill ($spec)';
    } else if (!hasSpec && hasSub) {
      text = '$skill/$sub';
    } else // (hasSpec && hasSub)
    {
      text = '$skill/$sub ($spec)';
    }
    return Text(text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return myCard(
            Column(
                children: [
                  const Row(mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Expanded(flex: 4,
                        child: Text('Skill', style: TextStyle(fontWeight: FontWeight.bold),),
                      ),
                      Expanded(
                        child: Text('Tier', style: TextStyle(fontWeight: FontWeight.bold),),
                      ),
                      Expanded(
                        child: Text('Level', style: TextStyle(fontWeight: FontWeight.bold),),
                      ),
                      Expanded(flex: 2,
                          child: Text('Link', style: TextStyle(fontWeight: FontWeight.bold),)),
                      Expanded(
                          child: Text('Mod', style: TextStyle(fontWeight: FontWeight.bold),)),
                      Expanded(
                          child: Text('Roll', style: TextStyle(fontWeight: FontWeight.bold),)),
                      Expanded(
                        child: Text('TN/C', style: TextStyle(fontWeight: FontWeight.bold),),
                      ),
                    ],
                  ),
                  ColumnBuilder(
                      itemCount: person.skills.length,
                      itemBuilder: (BuildContext ctxt, int index) {
                        String link1 = person.skills[index].link1;
                        String? link2 = person.skills[index].link2;
                        int linkModifier1 = ref
                            .read(personsNotifierProvider.notifier)
                            .getAttributeModifier(link1, person);
                        int linkModifier2 = 0;
                        (link2 != null)
                            ? linkModifier2 = ref
                                .read(personsNotifierProvider.notifier)
                                .getAttributeModifier(link2, person)
                            : linkModifier2 = 0;
                        int link = linkModifier1 + linkModifier2;

                        return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,
                          child: Row(mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Expanded(flex: 4,
                                child: showSkill(index),
                              ),
                              Expanded(
                                child: (person.skills[index].tier != null)
                                    ? Text(person.skills[index].tier!)
                                    : const Text(''),
                              ),
                              Expanded(
                                child: Text(
                                    ' +${person.skills[index].skillLevel.toString()} '),
                              ),
                              Expanded(flex: 2,
                                  child: Row(children: [
                                    Text(person.skills[index].link1),
                                    (person.skills[index].link2 == null)
                                        ? const Text('')
                                        : Text('+ ${person.skills[index].link2}'),
                                  ])),
                              Expanded(
                                  child: Row(children: [
                                    (link >= 0)
                                        ? Text('+$link')
                                        : Text(link.toString()),
                                  ])),
                                  Expanded(
                                  child:  
                                  (link+ person.skills[index].skillLevel! >= 0)
                                        ? Text('+${link+person.skills[index].skillLevel!}')
                                        : Text('${link+person.skills[index].skillLevel!}'),
                                  ),
                              
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(person.skills[index].targetNumber
                                        .toString()),
                                    const Text('/'),
                                    Text(person.skills[index].complexity),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                ],
              ),'Skills'
    );
  }
}

class SkillsListSmall extends ConsumerWidget {
  final Person person;
  final int personIndex;

  const SkillsListSmall(
      {Key? key, required this.person, required this.personIndex})
      : super(key: key);

  Widget showSkill(index) {
    String text;
    String? sub = person.skills[index].subSkill;
    String? spec = person.skills[index].specialisation;
    String skill = person.skills[index].skillName;

    bool hasSub = !(sub == '' || sub == null || sub == "");
    bool hasSpec = !(spec == '' || spec == null || spec == "");

    if (!hasSpec && !hasSub) {
      text = skill;
    } else if (hasSpec && !hasSub) {
      text = '$skill ($spec)';
    } else if (!hasSpec && hasSub) {
      text = '$skill/$sub';
    } else // (hasSpec && hasSub)
    {
      text = '$skill/$sub ($spec)';
    }
    return Text(text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return myCard(
        Column(
          children: [
            const Row(
              children: <Widget>[
                Expanded(
                  flex: 5,
                  child: Text('Skill', style: TextStyle(fontWeight: FontWeight.bold),),
                ),
                Expanded(child: Text('Roll', style: TextStyle(fontWeight: FontWeight.bold),)),
                Expanded(
                  child: Text('TN/C', style: TextStyle(fontWeight: FontWeight.bold),),
                ),
              ],
            ),
            ColumnBuilder(
                itemCount: person.skills.length,
                itemBuilder: (BuildContext ctxt, int index) {
                  String link1 = person.skills[index].link1;
                  String? link2 = person.skills[index].link2;
                  int linkModifier1 = ref
                      .read(personsNotifierProvider.notifier)
                      .getAttributeModifier(link1, person);
                  int linkModifier2 = 0;
                  (link2 != null)
                      ? linkModifier2 = ref
                          .read(personsNotifierProvider.notifier)
                          .getAttributeModifier(link2, person)
                      : linkModifier2 = 0;
                  int link = linkModifier1 + linkModifier2;
                  int totalmod = link + person.skills[index].skillLevel!;

                  return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          flex: 5,
                          child: showSkill(index),
                        ),
                        Expanded(
                          child: (totalmod >= 0)
                              ? Text('+$totalmod')
                              : Text(totalmod.toString()),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              Text(person.skills[index].targetNumber.toString()),
                              const Text('/'),
                              Text(person.skills[index].complexity),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
          ],
        ),
        'Skills');
  }
}

class SkillsListEdit extends ConsumerStatefulWidget {
  int personIndex;
  Person person;
  final Function onSkillChanged;

  SkillsListEdit({
    Key? key,
    required this.person,
    required this.personIndex,
    required this.onSkillChanged,
  }) : super(key: key);

  @override
  ConsumerState<SkillsListEdit> createState() => SkillsListEditState();
}

class SkillsListEditState extends ConsumerState<SkillsListEdit> {
  void remove(
    int index,
  ) =>
      setState(() {
        widget.person.skills.removeAt(index);
        widget.onSkillChanged(widget.person.skills);
      });

  Widget showSkill(index) {
    String text;
    String? sub = widget.person.skills[index].subSkill;
    String? spec = widget.person.skills[index].specialisation;
    String skill = widget.person.skills[index].skillName;

    bool hasSub = !(sub == '' || sub == null || sub == "");
    bool hasSpec = !(spec == '' || spec == null || spec == "");

    if (!hasSpec && !hasSub) {
      text = skill;
    } else if (hasSpec && !hasSub) {
      text = '$skill ($spec)';
    } else if (!hasSpec && hasSub) {
      text = '$skill/$sub';
    } else // (hasSpec && hasSub)
    {
      text = '$skill/$sub ($spec)';
    }
    return Text(text);
  }

  Widget skillTile(
      {required Person person,
      required int personIndex,
      required int index,
      required BuildContext context}) {
    String link1 = widget.person.skills[index].link1;
    String? link2 = widget.person.skills[index].link2;
    int linkModifier1 = ref
        .read(personsNotifierProvider.notifier)
        .getAttributeModifier(link1, widget.person);
    int linkModifier2 = 0;
    (link2 != null)
        ? linkModifier2 = ref
            .read(personsNotifierProvider.notifier)
            .getAttributeModifier(link2, widget.person)
        : linkModifier2 = 0;
    int link = linkModifier1 + linkModifier2;

    return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,
        key: ValueKey(index),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.15,
            child: showSkill(index),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.05,
            child: (widget.person.skills[index].tier != null)
                ? Text(widget.person.skills[index].tier!)
                : const Text(''),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.05,
            child:
                Text(' +${widget.person.skills[index].skillLevel.toString()} '),
          ),
          SizedBox(
              width: MediaQuery.of(context).size.width * 0.10,
              child: Row(children: [
                Text(widget.person.skills[index].link1),
                (widget.person.skills[index].link2 == null)
                    ? const Text('')
                    : Text('+ ${widget.person.skills[index].link2}'),
              ])),
          SizedBox(
              width: MediaQuery.of(context).size.width * 0.07,
              child: Row(children: [
                (link >= 0) ? Text('+$link') : Text(link.toString()),
              ])),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.05,
            child: Row(
              children: [
                Text(widget.person.skills[index].targetNumber.toString()),
                const Text('/'),
                Text(widget.person.skills[index].complexity),
              ],
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.05,
            child: IconButton(
              constraints: const BoxConstraints(),
              iconSize: 20,
              hoverColor: Colors.amberAccent,
              splashRadius: 20.0,
              padding: EdgeInsets.zero,
              visualDensity: const VisualDensity(horizontal: 0.0, vertical: -4.0),
              icon: const Icon(
                Icons.delete,
                color: Colors.black,
              ),
              onPressed: () => remove(index),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //final persons = Provider.of<Persons>(context);
    //var persons = ref.watch(personsNotifierProvider);
    return Stack(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 1.0,
          child: Padding(
            padding:
                const EdgeInsets.only(left: 0.0, top: 10, bottom: 7, right: 0),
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
                    left: 20.0, top: 25, bottom: 7, right: 0),
                child: Column(
                  children: [
                    Row(children: <Widget>[
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.15,
                        child: const Text('Skill'),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.05,
                        child: const Text('Tier'),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.05,
                        child: const Text('Level'),
                      ),
                      SizedBox(
                          width: MediaQuery.of(context).size.width * 0.10,
                          child: const Text('Link')),
                      SizedBox(
                          width: MediaQuery.of(context).size.width * 0.07,
                          child: const Text('Modifier')),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.05,
                        child: const Text('TN/C'),
                      ),
                    ]),
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          if (newIndex > oldIndex) newIndex--;
                          final item = widget.person.skills.removeAt(oldIndex);
                          widget.person.skills.insert(newIndex, item);
                        });
                      },
                      itemCount: widget.person.skills.length,
                      itemBuilder: (BuildContext ctxt, int index) {
                        return skillTile(
                            person: widget.person,
                            personIndex: widget.personIndex,
                            index: index,
                            context: context);
                      },
                    ),
                  ],
                ),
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
            padding: EdgeInsets.only(left: 20.0, top: 7, bottom: 7, right: 20),
            child: Text(
              'Skills',
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
