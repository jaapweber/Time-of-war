// ignore_for_file: file_names, non_constant_identifier_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/environment_provider.dart';
import '../provider/weapon_provider.dart';

import '../utils/MoSandEffect.dart';
import '../utils/armorLocation.dart';
import '../utils/TakePersonalDamage.dart';
import '../utils/selectLocation.dart';

import '../models/damage.dart';
import '../models/armor.dart';
import '../models/weapon.dart';

import '../widgets/addBarrier.dart';
import '../widgets/addWeapon.dart';
import '../widgets/addArmor.dart';
import '../widgets/armorsList.dart';
import '../widgets/enterDamage.dart';
import '../widgets/weaponDataTile.dart';
import '../widgets/myCard.dart';

// TODO: Battle armor / tactical damage calculator toevoegen

class RangedDamageCalculator extends ConsumerStatefulWidget {
  const RangedDamageCalculator({super.key});

  static const routeName = '/RangedDamageCalculator';
  @override
  ConsumerState<RangedDamageCalculator> createState() =>
      RangedDamageCalculatorState();
}

class RangedDamageCalculatorState
    extends ConsumerState<RangedDamageCalculator> {
  String? _selectedWeapon = 'Select Weapon';
  Damage totalDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);
  String? _selectedMode = 'Select Mode';
  List<Armor> protection = [];

  int shotsPerMeter = 0;
  int shots = 0;

  var location;

  void updateDamage(damage) {
    setState(() {
      totalDamage = damage;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Armor> environment = ref.watch(EnvironmentNotifierProvider);
    List<Weapon> weapons = ref.watch(WeaponNotifierProvider);
    Damage modDam = modifyDamageForMoSandEffect(totalDamage, 0);
    List afterlayer1 = [];
    List afterlayer2 = [];
    List afterlayer3 = [];
    List afterlayer4 = [];
    List damageResult = [];

    if (protection.isEmpty) {
      damageResult = DamageOnPerson(
        damageOnLocation: modDam.damage,
        dropdownvalue: location,
      );
    }

    if (protection.isNotEmpty) {
      (protection[0].type != 'Barrier')
          ? afterlayer1 = damagePersonalArmor(protection[0], modDam)
          : afterlayer1 = damageBarrier(protection[0], modDam);
      damageResult = DamageOnPerson(
        damageOnLocation: afterlayer1[1].damage,
        dropdownvalue: location,
      );
    }
    if (protection.length > 1) {
      (protection[1].type != 'Barrier')
          ? afterlayer2 = damagePersonalArmor(protection[1], afterlayer1[1])
          : afterlayer2 = damageBarrier(protection[1], afterlayer1[1]);
      damageResult = DamageOnPerson(
        damageOnLocation: afterlayer2[1].damage,
        dropdownvalue: location,
      );
    }
    if (protection.length > 2) {
      (protection[2].type != 'Barrier')
          ? afterlayer3 = damagePersonalArmor(protection[2], afterlayer2[1])
          : afterlayer3 = damageBarrier(protection[2], afterlayer2[1]);
      damageResult = DamageOnPerson(
        damageOnLocation: afterlayer3[1].damage,
        dropdownvalue: location,
      );
    }
    if (protection.length > 3) {
      (protection[2].type != 'Barrier')
          ? afterlayer4 = damagePersonalArmor(protection[3], afterlayer3[1])
          : afterlayer4 = damageBarrier(protection[3], afterlayer3[1]);
      damageResult = DamageOnPerson(
        damageOnLocation: afterlayer3[1].damage,
        dropdownvalue: location,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Ranged fire calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 30.0,
          right: 8.0,
          top: 16,
          bottom: 5.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (MediaQuery.of(context).size.width > 685) ...[
              WeaponCalculationTile(weapons: weapons),
            ],
            if (MediaQuery.of(context).size.width <= 685) ...[
              WeaponCalculationTileSmall(weapons: weapons),
            ],
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return addWeapon(
                      onAddWeapon: (weapon) {
                        setState(() {
                          weapons.add(weapon);
                        });
                      },
                    );
                  },
                );
              },
              child: const Row(children: [Icon(Icons.add), Text('Add weapon')]),
            ), //],),
            myCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 200, child: selectWeapon(weapons)),
                          const SizedBox(width: 20),
                          if (MediaQuery.of(context).size.width > 495) ...[
                            enterDamage(
                              damage: totalDamage,
                              onDamageChanged: (Damage damage) {
                                updateDamage(damage);
                              },
                            ),
                          ],
                        ],
                      ),
                      if (MediaQuery.of(context).size.width <= 495) ...[
                        enterDamage(
                          damage: totalDamage,
                          onDamageChanged: (Damage damage) {
                            updateDamage(damage);
                          },
                        ),
                      ],
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (totalDamage.damageEffect == 'B') ...[
                            burstFireWidget(
                              totalDamage,
                              weapons[ref
                                  .watch(WeaponNotifierProvider)
                                  .indexWhere(
                                    (element) =>
                                        element.weaponName == _selectedWeapon,
                                  )],
                              _selectedMode!,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  if (_selectedWeapon != 'Select Weapon') ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Skill: ${weapons[weapons.indexWhere((element) => element.weaponName == _selectedWeapon)].weaponSkill}',
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              'Select weapon',
            ),
            myCard(
              Text(
                'Modified damage: AP: ${modDam.armorPiercing}, Type: ${modDam.damageType}, Damage: ${modDam.damage}, Effect: ${modDam.damageEffect}',
              ),
              'Modified damage',
            ),
            armorsList(
              armor: environment,
              title: 'Barriers & Personal',
              onArmorChanged: (armor) {
                setState(() {
                  environment = armor;
                });
              },
            ),
            Row(
              children: [
                myOutlineCard(
                  addBarrier(
                    barrier: (wall) {
                      ref
                          .watch(EnvironmentNotifierProvider.notifier)
                          .addBarrier(wall);
                    },
                  ),
                ),
                if (MediaQuery.of(context).size.width > 600) ...[
                  myOutlineCard(
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AddArmor(
                                    onAddArmor: (armor) {
                                      setState(() {
                                        environment.add(armor);
                                      });
                                    },
                                  );
                                },
                              );
                            },
                            child: const Row(
                              children: [Icon(Icons.add), Text('Add armor')],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (MediaQuery.of(context).size.width <= 600) ...[
              myOutlineCard(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AddArmor(
                                onAddArmor: (armor) {
                                  setState(() {
                                    environment.add(armor);
                                  });
                                },
                              );
                            },
                          );
                        },
                        child: const Row(
                          children: [Icon(Icons.add), Text('Add armor')],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            myCard(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  selectLocation(
                    onChanged: (v) {
                      setState(() {
                        location = v;
                      });
                      (v == 'Head')
                          ? setState(() {
                              protection = headArmor(environment);
                            })
                          : (v == 'Chest' || v == 'Abdomen')
                          ? setState(() {
                              protection = chestArmor(environment);
                            })
                          : (v == 'Left arm' || v == 'Right arm')
                          ? setState(() {
                              protection = armsArmor(environment);
                            })
                          : (v == 'Left leg' || v == 'Right leg')
                          ? setState(() {
                              protection = legsArmor(environment);
                            })
                          : (v == 'Right foot' || v == 'Left foot')
                          ? setState(() {
                              protection = feetArmor(environment);
                            })
                          : (v == 'Right hand' || v == 'Left hand')
                          ? setState(() {
                              protection = handsArmor(environment);
                            })
                          : print('no selection');
                    },
                  ),
                ],
              ),
              'Select location',
            ),
            armorsList(
              armor: protection,
              title: 'Barriers & Personal',
              onArmorChanged: (armor) {
                setState(() {
                  protection = armor;
                });
              },
            ),
            myCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (protection.isNotEmpty) ...[
                    Text(
                      'Damage out of weapon: ${modDam.armorPiercing}${modDam.damageType}/${modDam.damage}${modDam.damageEffect}\nDamage after hitting ${afterlayer1[0].name}: ${afterlayer1[1].armorPiercing}${afterlayer1[1].damageType}/${afterlayer1[1].damage}${afterlayer1[1].damageEffect}',
                    ),
                  ],
                  if (protection.length > 1) ...[
                    Text(
                      'Damage after hitting ${afterlayer2[0].name}: ${afterlayer2[1].armorPiercing}${afterlayer2[1].damageType}/${afterlayer2[1].damage}${afterlayer2[1].damageEffect}',
                    ),
                  ],
                  if (protection.length > 2) ...[
                    Text(
                      'Damage after hitting ${afterlayer3[0].name}: ${afterlayer3[1].armorPiercing}${afterlayer3[1].damageType}/${afterlayer3[1].damage}${afterlayer3[1].damageEffect}',
                    ),
                  ],

                  if (protection.length > 3) ...[
                    Text(
                      'Damage after hitting ${afterlayer4[0].name}: ${afterlayer4[1].armorPiercing}${afterlayer4[1].damageType}/${afterlayer3[1].damage}${afterlayer4[1].damageEffect}',
                    ),
                  ],
                  if (protection.length > 4) ...[const Text('To many layers')],
                  if (damageResult.isNotEmpty) ...[
                    Text(
                      '\nDamage on Person: ${damageResult[0]}\n${damageResult[1]} ',
                    ),
                  ],
                ],
              ),
              'Result',
            ),
          ],
        ),
      ),
    );
  }

  Widget burstFireWidget(Damage weaponDamage, Weapon weapon, String mode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          //B = Burst (Burst, Single, Controlled Burst - 2/3 shots, -1 Mod, Suppressionfire),

          children: [
            Text('Burst: ${weapon.burst} '),
            Text('Recoil: ${weapon.recoil} '),
            selectFireMode(),
            if (MediaQuery.of(context).size.width > 465) ...[
              enterBurstDamage(
                burstRating: (weapon.burst == null) ? 0 : weapon.burst!,
                mode: mode,
                onShotsChanged: (int shotsVar, int shotsPerMeterVar) {
                  setState(() {
                    totalDamage.shotsFired = shotsVar;
                    shotsPerMeter = shotsPerMeterVar;
                  });
                },
                shots: totalDamage.shotsFired!,
                shotsPerMeter: shotsPerMeter,
              ),
            ],
          ],
        ),
        if (MediaQuery.of(context).size.width <= 465) ...[
          enterBurstDamage(
            burstRating: (weapon.burst == null) ? 0 : weapon.burst!,
            mode: mode,
            onShotsChanged: (int shotsVar, int shotsPerMeterVar) {
              setState(() {
                totalDamage.shotsFired = shotsVar;
                shotsPerMeter = shotsPerMeterVar;
              });
            },
            shots: totalDamage.shotsFired!,
            shotsPerMeter: shotsPerMeter,
          ),
        ],
      ],
    );
  }

  Widget selectWeapon(List<Weapon> weaponList) {
    //var weaponList = ref.watch(personsNotifierProvider)[attackerIndex].weapons;
    List<String> weaponNames = ['Select Weapon'];
    int i = 0;
    while (weaponList.length > i) {
      weaponNames.add(weaponList[i].weaponName);
      i++;
    }

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        labelText: 'Weapon',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0)),
      ),

      initialValue: _selectedWeapon,
      onChanged: (newValue) {
        setState(() {
          _selectedWeapon = newValue;
          var weaponIndex = weaponList.indexWhere(
            (element) => element.weaponName == _selectedWeapon,
          );
          totalDamage.damage = weaponList[weaponIndex].damage;
          totalDamage.armorPiercing = weaponList[weaponIndex].armorPiercing;
          (weaponList[weaponIndex].damageEffect == null)
              ? totalDamage.damageEffect = ' '
              : totalDamage.damageEffect = weaponList[weaponIndex].damageEffect;
          totalDamage.damageType = weaponList[weaponIndex].damageType;
          totalDamage.MoS = 0;
          _selectedMode = 'Select Mode';
          shots = 0;
          shotsPerMeter = 0;
        });
      },
      items: weaponNames.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
      dropdownColor: const Color.fromARGB(
        250,
        255,
        214,
        64,
      ), //dropdown background color
      //underline: Container(), //remove underline
      isExpanded: true, //make true to make width 100%
      itemHeight: null,
      isDense: false,
    );
  }

  Widget selectFireMode() {
    List<String> modes = [
      'Select Mode',
      'Burst',
      'Single',
      'Controlled',
      'Suppression',
    ];

    return DropdownButton<String>(
      //   focusColor: Colors.amber,
      //   style: TextStyle(backgroundColor: Colors.amber,  color: Colors.black ),
      value: _selectedMode,
      onChanged: (newValue) {
        setState(() {
          _selectedMode = newValue;
          totalDamage.fireMode = newValue;
        });
      },
      items: modes.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
      dropdownColor: const Color.fromARGB(
        250,
        255,
        214,
        64,
      ), //dropdown background color
      underline: Container(), //remove underline
      isExpanded: false, //make true to make width 100%
    );
  }
}
