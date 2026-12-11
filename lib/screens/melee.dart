import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:time_of_war/utils/selectChar.dart';

import '../data/skills.dart';
import '../models/damage.dart';
import '../models/skills.dart';
import '../provider/persons_provider.dart';
import '../utils/modifiers.dart';
import '../utils/selectMovement.dart';
import '../utils/selectSize.dart';

import '../widgets/addBarrier.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/determineToHitModifier.dart';
import '../widgets/enterDamage.dart';
import '../widgets/meleeState.dart';
import '../widgets/myCard.dart';

import '../models/person.dart';

class MeleeSheet extends ConsumerStatefulWidget {
  final int args;

  const MeleeSheet(
    this.args, {
    Key? key,
  }) : super(key: key);

  static const routeName = '/MeleeSheet';
  @override
  ConsumerState<MeleeSheet> createState() => MeleeSheetState();
}

class MeleeSheetState extends ConsumerState<MeleeSheet> {
//  Damage attackerDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);
  Damage defenderDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);
  Damage outgoingDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);

  //String attackerLocation = 'Location';
  //String defenderLocation = 'Location';

  String attackerMove = 'Walk';
  String attackerSize = 'Medium';
  int attackerIndex = 0;
  int defenderIndex = 0;
  int movement = 0;

  // var _selectedAttacker;
  // var _selectedDefender;

  bool attackerSurprised = false;
  bool attackerStunned = false;
  bool aimed = false;

  int attackerTN = 0;
  int targetDefenseModifier = 0;
  //int attackerToHitModifier = 0;
  int attackerDefenseModifier = 0;

  int targetNumber = 0;
  int toHit = 0;

  var dropDownValue = 'Location';
  //int shots = 0; // Burst fire mode
  //int shotsPerMeter = 0;

  int selectedweaponIndex = 0;
  String? _selectedWeapon = 'Select Weapon';
  String _selectedMode = 'Single';
  int skillRoll = 0; // Skill level + attribute modifier + hand/arm penalty

  // Attacker state
  bool offhand = false; //[0] Attacker using offhand -1
  bool isDefending = false; //[1] Defending vs melee -1
  bool friendly = false; //[2] Friendly Character in Melee with Target+2
  bool ranged = false; //[3] Using Ranged Weapon in Melee Combat–2
  bool blindFire = false; //[7] full cover -4 [6]
  bool fromBehind = false; //[8] +1 for attacker

  @override
  void initState() {
    attackerIndex = widget.args;
    super.initState();
  }

  void updateDamage(damage) {
    setState(() {
      outgoingDamage = damage;
    });
  }

  void updateDefenderDamage(damage) {
    setState(() {
      defenderDamage = damage;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Person> persons = ref.watch(personsNotifierProvider);

    // if statement om ervoor te zorgen dat als van popje wordt gewisseld de damage en wapen selectie wordt gereset
    if (!(persons[attackerIndex]
            .weapons
            .any((item) => item.weaponName == _selectedWeapon) ||
        _selectedWeapon == "Martial Arts" ||
        _selectedWeapon == 'Select Weapon')) {
      _selectedWeapon = 'Select Weapon';
      outgoingDamage = Damage(0, 'B', 0, ' ', 0, 0, '', 0);
      _selectedMode = 'Single';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Melee'),
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.only(left: 10.0, right: 8.0, top: 16, bottom: 5.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(MediaQuery.of(context).size.width.toString()),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                myCard(
                    SizedBox(
                      width: 220,
                      child: SelectChar(
                          onChanged: (v) {
                            setState(() {
                              attackerIndex = v;
                              toHit = calculateToHitModifiers(persons);
                            });
                          },
                          index: attackerIndex),
                    ),
                    'Attacker'),
                if (MediaQuery.of(context).size.width > 583) ...[
                  CombatDataWidget(personIndex: attackerIndex)
                ],
              ],
            ),
            if (MediaQuery.of(context).size.width <= 583) ...[
              CombatDataWidget(personIndex: attackerIndex)
            ],
            if (MediaQuery.of(context).size.width > 440) ...[
              Row(
                children: [
                  myCard(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 60,
                                child: TextField(
                                  controller: TextEditingController.fromValue(
                                    TextEditingValue(
                                      text: movement.toString(),
                                      selection: TextSelection.collapsed(
                                          offset: movement.toString().length),
                                    ),
                                  ),
                                  onChanged: (input) {
                                    (input.isEmpty) ? input = '0' : {};
                                    setState(() {
                                      movement = int.parse(input);
                                      attackerDefenseModifier =
                                          calculateDefenseModifier(persons);

                                      //defenderDistance = int.parse(input);
                                    });
                                  },
                                  decoration: const InputDecoration(
                                      enabledBorder: UnderlineInputBorder(
                                          borderSide:
                                              BorderSide(color: Colors.white)),
                                      label: Text(
                                        'Movement',
                                        style: TextStyle(fontSize: 15),
                                      )),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              SizedBox(
                                width: 140,
                                child: SelectMovement(onChanged: (v) {
                                  attackerMove = v;
                                  setState(() {
                                    toHit = calculateToHitModifiers(persons);
                                    outgoingDamage.MoS = -3;
                                  });
                                }),
                              ),
                              SizedBox(
                                width: 135,
                                child: SelectSize(
                                  onChanged: (v) {
                                    attackerSize = v;
                                  },
                                  size: attackerSize,
                                ),
                              ),
                            ],
                          ),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Stunned:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: attackerStunned,
                                    activeColor: Colors.red,
                                    inactiveThumbColor: Colors.green,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        ref
                                            .read(personsNotifierProvider
                                                .notifier)
                                            .toggleStun(attackerIndex);
                                        attackerStunned = ref
                                            .read(personsNotifierProvider)[
                                                attackerIndex]
                                            .condition
                                            .stunned;
                                      });
                                    }),
                                const Text('Surprised:'),
                                Switch(
                                    // This bool value toggles the switch.
                                    value: attackerSurprised,
                                    activeColor: Colors.red,
                                    inactiveThumbColor: Colors.green,
                                    onChanged: (bool value) {
                                      // This is called when the user toggles the switch.
                                      setState(() {
                                        attackerSurprised = value;
                                      });
                                      toHit = calculateToHitModifiers(persons);
                                    }),
                                const SizedBox(
                                  width: 40,
                                ),
                                enterOwnTN(
                                    // Doet nu niets...
                                    onChanged: (int value) {
                                      setState(() {
                                        attackerTN = value;
                                      });
                                    },
                                    tn: calculateDefenseModifier(persons)),
                              ]),
                        ],
                      ),
                      "My Data"),
                  myOutlineCard(// attacker state
                      Padding(
                          padding: const EdgeInsets.only(
                              left: 20.0, top: 5, bottom: 7, right: 20),
                          child: MeleeStatusWidget(
                              attackerIndex: attackerIndex,
                              attackerStateFunction: (v) {
                                setState(() {
                                                                print('Melee status: $v');

                                  attackerDefenseModifier = v;
                                  toHit = calculateToHitModifiers(persons);
                                  //widget.stateFunction([
                                  //  outgoingDamage,
                                  //  dropDownValue,
                                  //  calculateDefenseModifiers()
                                  //]
                                  //);
                                });
                              }))),
                ],
              ),
            ],
            if (MediaQuery.of(context).size.width <= 440) ...[
              myCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 60,
                            child: TextField(
                              controller: TextEditingController.fromValue(
                                TextEditingValue(
                                  text: movement.toString(),
                                  selection: TextSelection.collapsed(
                                      offset: movement.toString().length),
                                ),
                              ),
                              onChanged: (input) {
                                (input.isEmpty) ? input = '0' : {};
                                setState(() {
                                  movement = int.parse(input);
                                  //defenderDistance = int.parse(input);
                                });
                              },
                              decoration: const InputDecoration(
                                  enabledBorder: UnderlineInputBorder(
                                      borderSide:
                                          BorderSide(color: Colors.white)),
                                  label: Text(
                                    'Movement',
                                    style: TextStyle(fontSize: 15),
                                  )),
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          SizedBox(
                            width: 140,
                            child: SelectMovement(onChanged: (v) {
                              attackerMove = v;
                            }),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 135,
                            child: SelectSize(
                              onChanged: (v) {
                                attackerSize = v;
                              },
                              size: attackerSize,
                            ),
                          ),
                          enterOwnTN(
                              // doet nu niets
                              onChanged: (int value) {
                                setState(() {
                                  attackerTN = value;
                                });
                              },
                              tn: calculateDefenseModifier(
                                persons,
                              )),
                        ],
                      ),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Stunned:'),
                            Switch(
                                // This bool value toggles the switch.
                                value: attackerStunned,
                                activeColor: Colors.red,
                                inactiveThumbColor: Colors.green,
                                onChanged: (bool value) {
                                  // This is called when the user toggles the switch.
                                  setState(() {
                                    ref
                                        .read(personsNotifierProvider.notifier)
                                        .toggleStun(attackerIndex);
                                    attackerStunned = ref
                                        .read(personsNotifierProvider)[
                                            attackerIndex]
                                        .condition
                                        .stunned;
                                  });
                                }),
                            const Text('Surprised:'),
                            Switch(
                                // This bool value toggles the switch.
                                value: attackerSurprised,
                                activeColor: Colors.red,
                                inactiveThumbColor: Colors.green,
                                onChanged: (bool value) {
                                  // This is called when the user toggles the switch.
                                  setState(() {
                                    attackerSurprised = value;
                                  });
                                  toHit = calculateToHitModifiers(persons);
                                }),
                          ]),
                    ],
                  ),
                  "My Data"),
              myOutlineCard(// attacker state
                  Padding(
                      padding: const EdgeInsets.only(
                          left: 20.0, top: 5, bottom: 7, right: 20),
                      child: MeleeStatusWidget(
                          attackerIndex: attackerIndex,
                          attackerStateFunction: (int v) {
                            setState(() {
                              print('Melee status: $v');
                              attackerDefenseModifier = v;
                              toHit = calculateToHitModifiers(persons);
                            });
                          }))),
            ],
            myOutlineCard(addBarrier(
              barrier: (wall) {
                ref
                    .watch(personsNotifierProvider.notifier)
                    .addBarrier(attackerIndex, wall);
              },
            )),
            myCard(
                SizedBox(
                  width: 530,
                  child: Column(children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            selectMeleeWeapon(attackerIndex),
                            const SizedBox(
                              width: 20,
                            ),
                            enterDamageSmall(
                              damage: outgoingDamage,
                              onDamageChanged: (Damage damage) {
                                updateDamage(damage);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (_selectedWeapon != 'Select Weapon' &&
                        _selectedWeapon != 'Martial Arts') ...[
                      Row(children: [
                        Text(
                            'Skill: ${persons[attackerIndex].weapons[persons[attackerIndex].weapons.indexWhere((element) => element.weaponName == _selectedWeapon)].weaponSkill}'),
                      ])
                    ],
                    if (_selectedWeapon == 'Martial Arts') ...[
                      const Row(children: [
                        Text('Skill: Martial Arts'),
                      ]),
                    ],
                    Row(children: [
                      const Text('Aimed Shot:'),
                      ...[
                        (_selectedMode == 'Burst' ||
                                _selectedMode == 'Suppression')
                            ? const Text('Not allowed')
                            : Switch(
                                value: aimed,
                                activeColor: Colors.green,
                                inactiveThumbColor: Colors.grey,
                                onChanged: (bool value) {
                                  setState(() {
                                    aimed = value;
                                    toHit = calculateToHitModifiers(persons);
                                  });
                                }),
                      ],
                      Container(
                        color: Colors.transparent,
                        padding: const EdgeInsets.only(left: 15),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                          ),
                          child: DropdownButton<String>(
                            focusColor: Colors.transparent,
                            underline: Container(color: Colors.transparent),
                            dropdownColor: Colors.amberAccent,
                            value: dropDownValue,
                            onChanged: (v) {
                              setState(() {
                                dropDownValue = v!;
                                toHit = calculateToHitModifiers(persons);
                              });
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
                      /*(toHit >= 0)
                          ? Text('TN $targetNumber: Roll +${toHit}')
                          : (toHit < -500)
                              ? const Text('Miss')
                              : Text('TN $targetNumber: Roll ${toHit}'),*/
                    ]),
                  ]),
                ),
                'Weapon'),
            myCard(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        (toHit >= 0)
                            ? Text('TN: $targetNumber, Roll +${toHit}')
                            : (toHit < -500)
                                ? const Text('Miss')
                                : Text('TN $targetNumber: Roll ${toHit}'),
                      ],
                    ),
                    Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          //const Text('MoS: '),
                          enterMoS(
                              onChanged: (Damage damage) {
                                updateDamage(damage);
                              },
                              inputDamage: outgoingDamage),
                        ]),
                  ],
                ),
                'To Hit'),
            myCard(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                        width: 220,
                        child: SelectChar(
                          onChanged: () {},
                        )),
                    enterDefenseTN(
                        onChanged: (int value) {
                          setState(() {
                            targetDefenseModifier = value;
                            toHit = calculateToHitModifiers(persons);
                          });
                        },
                        tn: targetDefenseModifier),
                    Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          //const Text('MoS: '),
                          enterMoS(
                              onChanged: (Damage damage) {
                                updateDefenderDamage(damage);
                              },
                              inputDamage: defenderDamage),
                        ]),
                  ],
                ),
                'Target Data'),
            myCard(
                Text(meleeResult(
                    outgoingDamage.MoS!,
                    defenderDamage.MoS!,
                    persons[attackerIndex].attributes[0].statValue,
                    persons[defenderIndex].attributes[0].statValue)),
                'Result'),
          ],
        ),
      ),
    );
  }

  int calculateDefenseModifier(List<Person> persons) {
// Movement defense modifier
    int moveOwnDefenseModifier = 0;
    switch (attackerMove) {
      case 'Stand':
      case 'Walk':
      case 'Treading water':
      case 'Swim':
      case 'Run':
        break;
      case 'Jump':
      case 'Glide':
      case 'Fly':
        moveOwnDefenseModifier = -2;
        break;
      case 'Evade':
        moveOwnDefenseModifier = acrobaticsMod(persons[attackerIndex]);
        break;
      case 'Immobile':
        moveOwnDefenseModifier = 4;
        break;
      case 'Crawl':
      case 'Prone':
        moveOwnDefenseModifier = 2;
        break;
    }
    int sizeMod = getSizeModifier(attackerSize);
    int moveMod = targetMovement(movement);

    int stunSurppriseMod = 0;

    (attackerStunned || attackerSurprised)
        ? stunSurppriseMod = 2
        : stunSurppriseMod = 0;

    return sizeMod + moveMod + moveOwnDefenseModifier + stunSurppriseMod;
  }

  int calculateToHitModifiers(List<Person> persons) {
    int moveAttackModifier = 0;
    switch (attackerMove) {
      case 'Stand':
        moveAttackModifier = 0;
        break;
      case 'Walk':
      case 'Treading water':
        moveAttackModifier = -1;
        break;
      case 'Run':
      case 'Crawl':
      case 'Swim':
        moveAttackModifier = -2;
        break;
      case 'Jump':
      case 'Glide':
      case 'Fly':
        moveAttackModifier = -3;
        break;
      case 'Evade':
        moveAttackModifier = -1000;
        break;
      case 'Immobile':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Immobile'),
            content: Text(
                'Unable to defend against melee.\n Defense failed with a MoS of -3'),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Failed')),
            ],
          ),
        );
        return -1000;
        break;
      case 'Prone':
        moveAttackModifier = 0;
        break;
    }
    // Weapon skill:

    // blast to hit
    int blast = 0;
    (persons[attackerIndex].weapons[selectedweaponIndex].damageEffect == 'A')
        ? blast = 2
        : blast = 0;

    int aimedMod = 0;
    (aimed) ? aimedMod = AimedShotModifier(dropDownValue) : aimedMod = 0;

    skillRoll = GetWeaponMods(attackerIndex, selectedweaponIndex);

    Person attacker = ref.read(personsNotifierProvider)[attackerIndex];

    if (attackerIndex == null) return 0;
    if (selectedweaponIndex >= attacker.weapons.length) return 0;

    int attackersurprisedMod = 0;
    (attackerSurprised) ? attackersurprisedMod = -6 : attackersurprisedMod = 0;

    int fatigueModifier = ref
        .read(personsNotifierProvider.notifier)
        .getFatigueModifier(attackerIndex);

    // Burst Weapons
    int burstMod = 0; // only Single shot allowed in code

    int total = targetDefenseModifier +
        attackersurprisedMod +
        moveAttackModifier +
        skillRoll +
        fatigueModifier +
        aimedMod +
        blast +
        attackerDefenseModifier +
        burstMod;
    return total;
  }

  Widget selectMeleeWeapon(int attackerIndex) {
    var weaponList = ref.watch(personsNotifierProvider)[attackerIndex].weapons;
    var person = ref.watch(personsNotifierProvider)[attackerIndex];
    var persons = ref.watch(personsNotifierProvider);

    List<String> weaponNames = ['Select Weapon'];
    int i = 0;
    while (weaponList.length > i) {
      weaponNames.add(weaponList[i].weaponName);
      i++;
    }
    int ma = person.skills
        .indexWhere((element) => element.skillName == 'Martial Arts');
    if (ma != -1) {
      weaponNames.add('Martial Arts');
    }
    return DropdownButton<String>(
      value: _selectedWeapon,
      onChanged: (newValue) {
        setState(() {
          _selectedWeapon = newValue;
          if (_selectedWeapon == 'Martial Arts') {
            outgoingDamage.damage = (person.attributes[0].statValue / 4).ceil();
            outgoingDamage.armorPiercing = 0;
            outgoingDamage.damageEffect = 'D';
            outgoingDamage.damageType = 'M';
            outgoingDamage.MoS = 0;
            outgoingDamage.range = 1;
            toHit = calculateToHitModifiers(persons);
            targetNumber = 8;
          } else {
            var weaponIndex = weaponList
                .indexWhere((element) => element.weaponName == _selectedWeapon);
            outgoingDamage.damage = weaponList[weaponIndex].damage;
            outgoingDamage.armorPiercing =
                weaponList[weaponIndex].armorPiercing;
            (weaponList[weaponIndex].damageEffect == null)
                ? outgoingDamage.damageEffect = ' '
                : outgoingDamage.damageEffect =
                    weaponList[weaponIndex].damageEffect;
            outgoingDamage.damageType = weaponList[weaponIndex].damageType;
            outgoingDamage.MoS = 0;
            selectedweaponIndex = weaponIndex;
            toHit = calculateToHitModifiers(persons);
            //shots = 0;
            //shotsPerMeter = 0;
            targetNumber =
                findSkillFromData(weaponList[weaponIndex].weaponSkill)
                    .targetNumber;
          }
        });
      },
      items: weaponNames.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: const TextStyle(fontSize: 14.0),
          ),
        );
      }).toList(),
      dropdownColor:
          const Color.fromARGB(250, 255, 214, 64), //dropdown background color
      underline: Container(), //remove underline
      isExpanded: false, //make true to make width 100%
    );
  }

// Returns weaponskill + stat modifiers + specilisation modifier
  int GetWeaponMods(int attackerIndex, int weaponIndex) {
    Person person = ref.read(personsNotifierProvider)[attackerIndex];

    int skillint = 0; // int van het skill level, -1 voor unskilled
    int weaponRoll = 0;
    Skill mySkill = findSkillFromData(person.weapons[weaponIndex].weaponSkill);

    int skillIndex = person.skills.indexWhere((element) =>
        element.skillName == person.weapons[weaponIndex].weaponSkill);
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

    (skillint == -1) ? weaponRoll = -4 + link : weaponRoll = skillint + link;

    if (skillint != -1) {
      bool hasSpecSkill = !(person.skills[skillIndex].specialisation == null ||
          person.skills[skillIndex].specialisation ==
              ''); // Skill is specialised
      bool usesSpecSkill = (person.skills[skillIndex].specialisation ==
          person.weapons[weaponIndex]
              .weaponSpecialisation); // Specialised skill is used by weapon -> true +1, false -1
      (hasSpecSkill)
          ? (usesSpecSkill)
              ? weaponRoll = weaponRoll + 1
              : weaponRoll = weaponRoll - 1
          : {};
    }

    return weaponRoll;
  }

  String meleeResult(
      int attackerMoS, int defenderMoS, int attackStr, int targetStr) {
    String text = "";
    int attackerNettoMoS = attackerMoS - defenderMoS;
    int attackStrDam = (attackStr / 4).round();
    int targetStrDam = (attackStr / 4).round();
    int MoSDam = (attackerNettoMoS / 4).round();

    if (attackerMoS >= 0 && attackerNettoMoS >= 0) {
      text =
          'You damage your target with your weapon damage and an additional ${attackStrDam + MoSDam} damage.';
    }
    if (attackerMoS >= 0 && attackerNettoMoS < 0) {
      text =
          'Your target may choose to either block the attack completely, or allow both sides to deliver damage.\nYou damage your target with your weapon damage and an additional ${attackStrDam + MoSDam} damage.\nYour target damages you with weapon damage and an additional ${targetStrDam + (MoSDam * -1)} damage.';
    }
    if (attackerMoS < 0 && defenderMoS >= 0) {
      text =
          'You suffer damage from your target\'s counterstrike.\nYour target damages you with weapon damage and an additional ${targetStrDam + (MoSDam * -1)} damage.';
    }
    if (attackerMoS < 0 && defenderMoS < 0) {
      text = 'All attacks fail, nobody takes damage';
    }
    return text;
  }
}
