// ToDo: Toevoegen methode om nieuwe wapen toe te voegen en te verwijderen
// Add link modifiers

// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:time_of_war/models/person.dart';
import 'package:time_of_war/utils/columnBuilder.dart';

import '../data/skills.dart';
import '../models/skills.dart';
import '../models/weapon.dart';
import '../provider/persons_provider.dart';
import '../screens/ranged.dart';
import 'myCard.dart';

class MeleeWeaponDataTile extends ConsumerWidget {
  int personIndex;

  int maLink = 0;
  int strDam = 0;
  int matn = 0;

  MeleeWeaponDataTile({Key? key, required this.personIndex}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Person person = ref.watch(personsNotifierProvider)[personIndex];

// Get Martial Arts info:
    int maIndex = person.skills
        .indexWhere((element) => element.skillName == 'Martial Arts');

    if (maIndex != -1) {
      String? maLink2 = person.skills[maIndex].link2;
      String maLink1 = person.skills[maIndex].link1;
      int linkMod2 = 0;
      (person.skills[maIndex].link2 != null)
          ? linkMod2 = ref
              .read(personsNotifierProvider.notifier)
              .getAttributeModifier(maLink2!, person)
          : linkMod2 = 0;
      int linkMod1 = ref
          .read(personsNotifierProvider.notifier)
          .getAttributeModifier(maLink1, person);
      maLink = linkMod1 + linkMod2;

      int str = person.attributes[0].statValue;
      strDam = (str / 4).ceil();
      matn = person.skills[maIndex].targetNumber;
    } // Martial Arts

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
                  left: 20.0, top: 25, bottom: 7, right: 5),
              child: Column(
                children: [
                  Row(
                    children: <Widget>[
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.17,
                        child: const Text("Weapon"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.05,
                        child: const Text("Modifier"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.03,
                        child: const Text("Link"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.05,
                        child: const Text("AP/BD"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.12,
                        child: const Text('TN'),
                      ),
                    ],
                  ),
                  ColumnBuilder(
                    itemCount: person.weapons.length,
                    itemBuilder: (BuildContext ctxt, int index) {
                      int skillint = 0;
                      int tn = 0;
                      String skillLevel;
                      Skill mySkill =
                          findSkillFromData(person.weapons[index].weaponSkill);

                      int skillIndex = person.skills.indexWhere((element) =>
                          element.skillName ==
                          person.weapons[index].weaponSkill);

                      (skillIndex == -1)
                          ? skillint = -1
                          : (person.skills[skillIndex].skillLevel == null)
                              ? skillint = 0
                              : {
                                  skillint =
                                      person.skills[skillIndex].skillLevel!,
                                  tn = person.skills[skillIndex].targetNumber
                                };
                      String link1 = mySkill.link1;
                      String? link2 = mySkill.link2;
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
                      (skillint == -1)
                          ? skillLevel = 'Untrained'
                          : skillLevel = '+$skillint';
                      if (skillint != -1) {
                        bool hasSpecSkill =
                            !(person.skills[skillIndex].specialisation ==
                                    null ||
                                person.skills[skillIndex].specialisation ==
                                    ''); // Skill is specialised
                        bool usesSpecSkill = (person
                                .skills[skillIndex].specialisation ==
                            person.weapons[index]
                                .weaponSpecialisation); // Specialised skill is used by weapon -> true +1, false -1
                        (hasSpecSkill)
                            ? (usesSpecSkill)
                                ? skillint = skillint + 1
                                : skillint = skillint - 1
                            : {};
                      }

                      return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.17,
                              child: Text(person.weapons[index].weaponName),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.05,
                              child: Text('$skillLevel '),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.03,
                              child: (link >= 0)
                                  ? Text('+$link')
                                  : Text(link.toString()),
                            ),
                            SizedBox(
                                width: MediaQuery.of(context).size.width * 0.05,
                                child: Row(
                                  children: [
                                    Text(person.weapons[index].armorPiercing
                                        .toString()),
                                    Text(person.weapons[index].damageType),
                                    Text(
                                        '/${person.weapons[index].damage.toString()}'),
                                    (person.weapons[index].damageEffect != null)
                                        ? Text(
                                            person.weapons[index].damageEffect!)
                                        : const Text(''),
                                  ],
                                )),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.12,
                              child: Text('$tn'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  if (maIndex != -1) ...[
                    Row(
                      children: <Widget>[
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.17,
                          child: const Text("Martial Arts"),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.05,
                          child: Text((person.skills[maIndex].skillLevel! >= 0)
                              ? '+${person.skills[maIndex].skillLevel}'
                              : person.skills[maIndex].skillLevel.toString()),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.03,
                          child: Text((maLink >= 0) ? '+$maLink' : '$maLink'),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.05,
                          child: Text("0M/${strDam}D"),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.12,
                          child: Text('$matn'),
                        ),
                      ],
                    ),
                  ],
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
            padding: EdgeInsets.only(left: 20.0, top: 7, bottom: 7, right: 20),
            child: Text(
              'Weapons',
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

class WeaponDataTile extends ConsumerWidget {
  int personIndex;

  WeaponDataTile({Key? key, required this.personIndex}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Person person = ref.watch(personsNotifierProvider)[personIndex];
    return GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed(
            RangedCombatFire.routeName,
            arguments: personIndex,
          );
        },
        child: myCard(
            Column(
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      width: 250, //MediaQuery.of(context).size.width * 0.17,
                      child: Text("Weapon"),
                    ),
                    SizedBox(
                      width: 70, //MediaQuery.of(context).size.width * 0.05,
                      child: Text("Modifier"),
                    ),
                    SizedBox(
                      width: 50, //MediaQuery.of(context).size.width * 0.03,
                      child: Text("Link"),
                    ),
                    SizedBox(
                      width: 70, //MediaQuery.of(context).size.width * 0.05,
                      child: Text("AP/BD"),
                    ),
                    SizedBox(
                      width: 150, //MediaQuery.of(context).size.width * 0.12,
                      child: Text('Range'),
                    ),
                  ],
                ),
                ColumnBuilder(
                  itemCount: person.weapons.length,
                  itemBuilder: (BuildContext ctxt, int index) {
                    int skillint = 0;
                    String skillLevel;
                    Skill mySkill =
                        findSkillFromData(person.weapons[index].weaponSkill);

                    int skillIndex = person.skills.indexWhere((element) =>
                        element.skillName == person.weapons[index].weaponSkill);

                    (skillIndex == -1)
                        ? skillint = -1
                        : (person.skills[skillIndex].skillLevel == null)
                            ? skillint = 0
                            : skillint = person.skills[skillIndex].skillLevel!;
                    String link1 = mySkill.link1;
                    String? link2 = mySkill.link2;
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
                    (skillint == -1)
                        ? skillLevel = 'No skill'
                        : skillLevel = '+$skillint';
                    if (skillint != -1) {
                      bool hasSpecSkill =
                          !(person.skills[skillIndex].specialisation == null ||
                              person.skills[skillIndex].specialisation ==
                                  ''); // Skill is specialised
                      bool usesSpecSkill = (person
                              .skills[skillIndex].specialisation ==
                          person.weapons[index]
                              .weaponSpecialisation); // Specialised skill is used by weapon -> true +1, false -1
                      (hasSpecSkill)
                          ? (usesSpecSkill)
                              ? skillint = skillint + 1
                              : skillint = skillint - 1
                          : {};
                    }

                    return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          SizedBox(
                            width:
                                250, //MediaQuery.of(context).size.width * 0.17,
                            child: Text(person.weapons[index].weaponName),
                          ),
                          SizedBox(
                            width: 70, //MediaQuery.of(context).size.width * 0.05,
                            child: Text('$skillLevel '),
                          ),
                          SizedBox(
                            width: 50, //MediaQuery.of(context).size.width * 0.03,
                            child: (link >= 0)
                                ? Text('+$link')
                                : Text(link.toString()),
                          ),
                          SizedBox(
                              width:
                                  70, // MediaQuery.of(context).size.width * 0.05,
                              child: Row(
                                children: [
                                  Text(person.weapons[index].armorPiercing
                                      .toString()),
                                  Text(person.weapons[index].damageType),
                                  Text(
                                      '/${person.weapons[index].damage.toString()}'),
                                  (person.weapons[index].damageEffect != null)
                                      ? Text(person.weapons[index].damageEffect!)
                                      : const Text(''),
                                ],
                              )),
                          SizedBox(
                            width:
                                150, //MediaQuery.of(context).size.width * 0.12,
                            child: (person.weapons[index].rangeMedium != null)
                                ? Text(
                                    '[ ${person.weapons[index].rangeShort} / ${person.weapons[index].rangeMedium} / ${person.weapons[index].rangeLong} / ${person.weapons[index].rangeExtreme} ]')
                                : const Text('[ Melee ]'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            'Weapons'));
  }
}

class WeaponDataTileMedium extends ConsumerWidget {
  int personIndex;

  WeaponDataTileMedium({Key? key, required this.personIndex}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Person person = ref.watch(personsNotifierProvider)[personIndex];
    return GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed(
            RangedCombatFire.routeName,
            arguments: personIndex,
          );
        },
        child: myCard(
            Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      width: 250, //MediaQuery.of(context).size.width * 0.17,
                      child: Text("Weapon"),
                    ),
                    SizedBox(
                      width: 70, //MediaQuery.of(context).size.width * 0.05,
                      child: Text("Roll"),
                    ),
                    SizedBox(
                      width: 150, //MediaQuery.of(context).size.width * 0.12,
                      child: Text('Range'),
                    ),
                  ],
                ),
                ColumnBuilder(
                  itemCount: person.weapons.length,
                  itemBuilder: (BuildContext ctxt, int index) {
                    int skillint = 0;
                    String skillLevel;
                    Skill mySkill =
                        findSkillFromData(person.weapons[index].weaponSkill);

                    int skillIndex = person.skills.indexWhere((element) =>
                        element.skillName == person.weapons[index].weaponSkill);

                    (skillIndex == -1)
                        ? skillint = -1
                        : (person.skills[skillIndex].skillLevel == null)
                            ? skillint = 0
                            : skillint = person.skills[skillIndex].skillLevel!;
                    String link1 = mySkill.link1;
                    String? link2 = mySkill.link2;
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
                    (skillint == -1)
                        ? skillLevel = '3D6'
                        : skillLevel = '+$skillint';
                    if (skillint != -1) {
                      bool hasSpecSkill =
                          !(person.skills[skillIndex].specialisation == null ||
                              person.skills[skillIndex].specialisation ==
                                  ''); // Skill is specialised
                      bool usesSpecSkill = (person
                              .skills[skillIndex].specialisation ==
                          person.weapons[index]
                              .weaponSpecialisation); // Specialised skill is used by weapon -> true +1, false -1
                      (hasSpecSkill)
                          ? (usesSpecSkill)
                              ? skillint = skillint + 1
                              : skillint = skillint - 1
                          : {};
                    }
                    String roll = '';
                    int temp;
                    if (skillint == -1 && link == 0) {
                      roll = '3D6';
                    }
                    if (skillint == -1 && link < 0) {
                      roll = '3D6 $link';
                    }
                    if (skillint == -1 && link > 0) {
                      roll = '3D6 +$link';
                    }
                    if (skillint != -1) {
                      roll = '+${link + skillint}';
                    }

                    return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          SizedBox(
                            width:
                                250, //MediaQuery.of(context).size.width * 0.17,
                            child: Text(person.weapons[index].weaponName),
                          ),
                          SizedBox(
                            width: 70, //MediaQuery.of(context).size.width * 0.05,
                            child: Text(roll),
                          ),
                          SizedBox(
                            width:
                                150, //MediaQuery.of(context).size.width * 0.12,
                            child: (person.weapons[index].rangeMedium != null)
                                ? Text(
                                    '[ ${person.weapons[index].rangeShort} / ${person.weapons[index].rangeMedium} / ${person.weapons[index].rangeLong} / ${person.weapons[index].rangeExtreme} ]')
                                : const Text('[ Melee ]'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            'Weapons'));
  }
}

class WeaponDataTileSmall extends ConsumerWidget {
  int personIndex;

  WeaponDataTileSmall({Key? key, required this.personIndex}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Person person = ref.watch(personsNotifierProvider)[personIndex];
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          RangedCombatFire.routeName,
          arguments: personIndex,
        );
      },
      child: myCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(width: 200, child: Text("Weapon")),
                  Text('Range'),
                ],
              ),
              ColumnBuilder(
                crossAxisAlignment: CrossAxisAlignment.start,
                itemCount: person.weapons.length,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                            width: 200,
                            child: Text(person.weapons[index].weaponName)),
                        (person.weapons[index].rangeMedium != null)
                            ? Text(
                                '[${person.weapons[index].rangeShort}/${person.weapons[index].rangeMedium}/${person.weapons[index].rangeLong}/${person.weapons[index].rangeExtreme}]')
                            : const Text('[ Melee ]'),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          'Weapons'),
    );
  }
}


class WeaponDataTileXSmall extends ConsumerWidget {
  int personIndex;

  WeaponDataTileXSmall({Key? key, required this.personIndex}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Person person = ref.watch(personsNotifierProvider)[personIndex];
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          RangedCombatFire
.routeName,
          arguments: personIndex,
        );
      },
      child: myCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(width: 150, child: Text("Weapon")),
                  Text('Range', overflow: TextOverflow.ellipsis,),
                ],
              ),
              ColumnBuilder(
                crossAxisAlignment: CrossAxisAlignment.start,
                itemCount: person.weapons.length,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                            width: 150,
                            child: Text(person.weapons[index].weaponName, overflow: TextOverflow.ellipsis,),),
                        (person.weapons[index].rangeMedium != null)
                            ? Text(
                                '[${person.weapons[index].rangeShort}/${person.weapons[index].rangeMedium}/${person.weapons[index].rangeLong}/${person.weapons[index].rangeExtreme}]')
                            : const Text('[ Melee ]'),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          'Weapons'),
    );
  }
}


class WeaponDataTileEdit extends ConsumerStatefulWidget {
  int personIndex;
  Person person;
  final Function onWeaponChanged;

  WeaponDataTileEdit({
    Key? key,
    required this.person,
    required this.personIndex,
    required this.onWeaponChanged,
  }) : super(key: key);

  @override
  ConsumerState<WeaponDataTileEdit> createState() => WeaponDataTileEditState();
}

class WeaponDataTileEditState extends ConsumerState<WeaponDataTileEdit> {
  void remove(
    int index,
  ) =>
      setState(() {
        widget.person.weapons.removeAt(index);
        widget.onWeaponChanged(widget.person.weapons);
      });

  Widget weaponTile(
      {required Person person,
      required int personIndex,
      required int index,
      required BuildContext context}) {
    int skillint = 0;
    String skillLevel;
    Skill mySkill = findSkillFromData(person.weapons[index].weaponSkill);

    int skillIndex = person.skills.indexWhere(
        (element) => element.skillName == person.weapons[index].weaponSkill);

    (skillIndex == -1)
        ? skillint = -1
        : (person.skills[skillIndex].skillLevel == null)
            ? skillint = 0
            : skillint = person.skills[skillIndex].skillLevel!;
    String link1 = mySkill.link1;
    String? link2 = mySkill.link2;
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
    (skillint == -1) ? skillLevel = 'Untrained' : skillLevel = '+$skillint';
    if (skillint != -1) {
      bool hasSpecSkill = !(person.skills[skillIndex].specialisation == null ||
          person.skills[skillIndex].specialisation ==
              ''); // Skill is specialised
      bool usesSpecSkill = (person.skills[skillIndex].specialisation ==
          person.weapons[index]
              .weaponSpecialisation); // Specialised skill is used by weapon -> true +1, false -1
      (hasSpecSkill)
          ? (usesSpecSkill)
              ? skillint = skillint + 1
              : skillint = skillint - 1
          : {};
    }

    return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        key: ValueKey(index),
        children: <Widget>[
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.17,
            child: Text(person.weapons[index].weaponName),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.05,
            child: Text('$skillLevel '),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.03,
            child: (link >= 0) ? Text('+$link') : Text(link.toString()),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.05,
            child: Row(
              children: [
                Text(person.weapons[index].armorPiercing.toString()),
                Text(person.weapons[index].damageType),
                Text('/${person.weapons[index].damage.toString()}'),
                (person.weapons[index].damageEffect != null)
                    ? Text(person.weapons[index].damageEffect!)
                    : const Text(''),
              ],
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.12,
            child: (person.weapons[index].rangeMedium != null)
                ? Text(
                    '[ ${person.weapons[index].rangeShort} / ${person.weapons[index].rangeMedium} / ${person.weapons[index].rangeLong} / ${person.weapons[index].rangeExtreme} ]')
                : const Text('[ Melee ]'),
          ),
          IconButton(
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
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Person person = ref.watch(personsNotifierProvider)[widget.personIndex];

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
                    children: <Widget>[
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.17,
                        child: const Text("Weapon"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.05,
                        child: const Text("Modifier"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.03,
                        child: const Text("Link"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.05,
                        child: const Text("AP/BD"),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.12,
                        child: const Text('Range'),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.50,
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          if (newIndex > oldIndex) newIndex--;
                          final item = widget.person.weapons.removeAt(oldIndex);
                          widget.person.weapons.insert(newIndex, item);
                        });
                      },
                      itemCount: widget.person.weapons.length,
                      itemBuilder: (BuildContext ctxt, int index) {
                        return weaponTile(
                            person: person,
                            personIndex: widget.personIndex,
                            index: index,
                            context: context);
                      },
                    ),
                  ),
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
            padding: EdgeInsets.only(left: 20.0, top: 7, bottom: 7, right: 20),
            child: Text(
              'Weapons',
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

class WeaponCalculationTile extends StatelessWidget {
  WeaponCalculationTile({Key? key, required this.weapons}) : super(key: key);

  List<Weapon> weapons;

  @override
  Widget build(BuildContext context) {
    return myCard(
  Column(
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: 250, //MediaQuery.of(context).size.width * 0.17,
                    child: Text("Weapon", overflow: TextOverflow.ellipsis,),
                  ),
                  SizedBox(
                    width: 150, //MediaQuery.of(context).size.width * 0.05,
                    child: Text("Skill", overflow: TextOverflow.ellipsis,),
                  ),
                  SizedBox(
                    width: 70, //MediaQuery.of(context).size.width * 0.05,
                    child: Text("AP/BD", overflow: TextOverflow.ellipsis,),
                  ),
                  SizedBox(
                    width: 130, //MediaQuery.of(context).size.width * 0.12,
                    child: Text('Range', overflow: TextOverflow.ellipsis,),
                  ),
                ],
              ),
              ColumnBuilder(
                itemCount: weapons.length,
                itemBuilder: (BuildContext ctxt, int index) {
                  return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        SizedBox(
                          width: 250, //MediaQuery.of(context).size.width * 0.17,
                          child: Text(
                            weapons[index].weaponName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(
                          width: 150, //MediaQuery.of(context).size.width * 0.05,
                          child: Text(
                            weapons[index].weaponSkill,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(
                            width: 70, // MediaQuery.of(context).size.width * 0.05,
                            child: Row(
                              children: [
                                (weapons[index].damageEffect != null)
                                    ? 
                                Text('${weapons[index].armorPiercing}${weapons[index].damageType}/${weapons[index].damage}${weapons[index].damageEffect!}', overflow: TextOverflow.ellipsis,
                          )
                                    : Text('${weapons[index].armorPiercing}${weapons[index].damageType}/${weapons[index].damage}', overflow: TextOverflow.ellipsis,
                          )
                              ],
                            )),
                        SizedBox(
                          width: 130, //MediaQuery.of(context).size.width * 0.12,
                          child: (weapons[index].rangeMedium != null)
                              ? Text(
                                  '[${weapons[index].rangeShort}/${weapons[index].rangeMedium}/${weapons[index].rangeLong}/${weapons[index].rangeExtreme}]', overflow: TextOverflow.ellipsis
                                  ,)
                              : const Text('[ Melee ]'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          
        ),
        'Weapons');
  }
}


class WeaponCalculationTileSmall extends StatelessWidget {
  WeaponCalculationTileSmall({Key? key, required this.weapons}) : super(key: key);

  List<Weapon> weapons;

  @override
  Widget build(BuildContext context) {
    return myCard(
        Column(
          children: [
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  width: 100, //MediaQuery.of(context).size.width * 0.17,
                  child: Text("Weapon", overflow: TextOverflow.ellipsis,),
                ), SizedBox(
                        width: 5,),
                SizedBox(
                  width: 60, //MediaQuery.of(context).size.width * 0.05,
                  child: Text("AP/BD", overflow: TextOverflow.ellipsis,),
                ),
                SizedBox(
                  width: 140, //MediaQuery.of(context).size.width * 0.12,
                  child: Text('Range', overflow: TextOverflow.ellipsis,),
                ),
              ],
            ),
            ColumnBuilder(
              itemCount: weapons.length,
              itemBuilder: (BuildContext ctxt, int index) {
                return Ink(color: (index % 2 == 0) ? Colors.grey[200] : Colors.white,key: ValueKey(index),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      SizedBox(
                        width: 100, //MediaQuery.of(context).size.width * 0.17,
                        child: Text(
                          weapons[index].weaponName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                       const SizedBox(
                          width: 5,),
                      SizedBox(
                          width: 60, // MediaQuery.of(context).size.width * 0.05,
                          child: Row(
                            children: [
                              (weapons[index].damageEffect != null)
                                  ? 
                              Text('${weapons[index].armorPiercing}${weapons[index].damageType}/${weapons[index].damage}${weapons[index].damageEffect!}', overflow: TextOverflow.ellipsis,
                        )
                                  : Text('${weapons[index].armorPiercing}${weapons[index].damageType}/${weapons[index].damage}', overflow: TextOverflow.ellipsis,
                        )
                            ],
                          )),
                      SizedBox(
                        width: 140, //MediaQuery.of(context).size.width * 0.12,
                        child: (weapons[index].rangeMedium != null)
                            ? Text(
                                '[${weapons[index].rangeShort}/${weapons[index].rangeMedium}/${weapons[index].rangeLong}/${weapons[index].rangeExtreme}]', overflow: TextOverflow.ellipsis,)
                            : const Text('[ Melee ]'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        'Weapons');
  }
}
