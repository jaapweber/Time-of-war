// ignore_for_file: camel_case_types, file_names

import 'package:flutter/material.dart';

import '../models/damage.dart';

class enterDamage extends StatelessWidget {
  const enterDamage(
      {Key? key, required this.onDamageChanged, required this.damage})
      : super(key: key);

  final Function onDamageChanged;
  final Damage damage;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                SizedBox(
                  width: 25,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.armorPiercing.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.armorPiercing.toString().length),
                      ),
                    ),
                    onChanged: (input) {
                      (input.isEmpty) ? input = '0' : {};
                      damage.armorPiercing = int.parse(input);
                      onDamageChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                        label: Text(
                          'AP',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
                SizedBox(
                  width: 30,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.damageType.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.damageType.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '' : {};
                      damage.damageType = (input);
                      onDamageChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'Type',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.damage.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.damage.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '0' : {};
                      damage.damage = int.parse(input);
                      onDamageChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'Damage',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
                SizedBox(
                  width: 35,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.damageEffect.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.damageEffect.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '' : {};
                      damage.damageEffect = (input);
                      onDamageChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'Effect',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
                SizedBox(
                  width: 35,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.MoS.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.MoS.toString().length),
                      ),
                    ),
                    //controller: TextEditingController(text: damage.damageEffect.toString()),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '0' : {};
                      damage.MoS = int.parse(input);
                      onDamageChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'MoS',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
              ],
            ),
          ],
        ));
  }
}

class enterDamageSmall extends StatelessWidget {
  const enterDamageSmall(
      {Key? key,
      required this.onDamageChanged,
      required this.damage,
      //required this.context
      })
      : super(key: key);

  final Function onDamageChanged;
  final Damage damage;
  //final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                SizedBox(
                  width: 25,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.armorPiercing.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.armorPiercing.toString().length),
                      ),
                    ),
                    onChanged: (input) {
                      (input.isEmpty) ? input = '0' : {};
                      damage.armorPiercing = int.parse(input);
                      onDamageChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                        label: Text(
                          'AP',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
                selectType(context),
                SizedBox(
                  width: 50,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.damage.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.damage.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '0' : {};
                      damage.damage = int.parse(input);
                      onDamageChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'Damage',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
                selectEffect(context),
              ],
            ),
          ],
        ));
  }

  Widget selectEffect(BuildContext context) {
    //  var persons = ref.watch(personsNotifierProvider);
    List<String> listitems = [' ', 'A', 'B', 'S', 'D'];

    return SizedBox(
        width: 50,
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
              enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)),
              labelText: 'Effect',
              labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0))),
          style: TextStyle(fontSize: 15, color: Colors.black),
          value: (damage.damageType == null) ? ' ' : damage.damageEffect,
          onChanged: (newValue) {
            (newValue == null)
                ? damage.damageEffect = ''
                : damage.damageEffect = newValue;

            onDamageChanged(damage);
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

  Widget selectType(BuildContext context) {
    //  var persons = ref.watch(personsNotifierProvider);
    List<String> listitems = ['M', 'B', 'E', 'X'];

    return SizedBox(
        width: 50,
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
              enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)),
              labelText: 'Type',
              labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontSize: 15, color: const Color.fromARGB(160, 0, 0, 0))),
          style: TextStyle(fontSize: 15, color: Colors.black),
          value: (damage.damageType == ' ') ? 'B' : damage.damageType,
          onChanged: (newValue) {
            (newValue == null || newValue == ' ' || damage.damageType == ' ')
                ? damage.damageType = 'B'
                : damage.damageType = newValue;

            onDamageChanged(damage);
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

class enterMoS extends StatefulWidget {
  const enterMoS({Key? key, required this.onChanged, required this.inputDamage})
      : super(key: key);

  final Function onChanged;
  final Damage inputDamage;

  @override
  State<enterMoS> createState() => _enterMoSState();
}

class _enterMoSState extends State<enterMoS> {
  @override
  Widget build(BuildContext context) {
  Damage damage = Damage(
      widget.inputDamage.armorPiercing,
      widget.inputDamage.damageType,
      widget.inputDamage.damage,
      widget.inputDamage.damageEffect,
      widget.inputDamage.range,
      widget.inputDamage.MoS,
      widget.inputDamage.fireMode,
      widget.inputDamage.shotsFired);

    return Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                SizedBox(
                  width: 55,
                  child: TextField(
                    keyboardType: TextInputType.numberWithOptions(signed: true),
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.MoS.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.MoS.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
              (input.isEmpty || input == '-') ? {} : {
                setState(() {
                  
                damage.MoS = int.parse(input);
              widget.onChanged(damage);
              
                })
              };  
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'MoS',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
              ],
            ),
          ],
        ));

/*
    return Row(
      children: <Widget>[
        SizedBox(
          width: 30,
          child: TextField(
            style: TextStyle(fontSize: 15),
            controller: TextEditingController.fromValue(
              TextEditingValue(
                text: damage.MoS.toString(),
                selection: TextSelection.collapsed(
                    offset: damage.MoS.toString().length),
              ),
            ),
            onChanged: (String input) {
              (input.isEmpty || input == '-') ? {} : {
                setState(() {
                  
                damage.MoS = int.parse(input);
              widget.onChanged(damage);
              
                })
              };   
            },
            decoration: const InputDecoration(
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)),
            ),
          ),
        ),
      ],
    );*/
  }
}

class enterRange extends StatelessWidget {
  const enterRange(
      {Key? key, required this.onRangeChanged, required this.damage})
      : super(key: key);

  final Function onRangeChanged;
  final Damage damage;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                SizedBox(
                  width: 35,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: damage.range.toString(),
                        selection: TextSelection.collapsed(
                            offset: damage.range.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '0' : {};
                      damage.range = int.parse(input);
                      onRangeChanged(damage);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'Range',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
              ],
            ),
          ],
        ));
  }
}

class enterDefenseTN extends StatelessWidget {
  enterDefenseTN({Key? key, required this.onChanged, required this.tn})
      : super(key: key);

  final Function onChanged;
  int tn;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                SizedBox(
                  width: 55,
                  child: TextField(
                    keyboardType: TextInputType.numberWithOptions(signed: true),
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: tn.toString(),
                        selection: TextSelection.collapsed(
                            offset: tn.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty || input == '-')
                          ? {}
                          : {
                              tn = int.parse(input),
                              onChanged(tn),
                            };
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'Def. Mod.',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
              ],
            ),
          ],
        ));
  }
}

class enterOwnTN extends StatelessWidget {
  enterOwnTN({Key? key, required this.onChanged, required this.tn})
      : super(key: key);

  final Function onChanged;
  int tn;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                SizedBox(
                  width: 55,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: tn.toString(),
                        selection: TextSelection.collapsed(
                            offset: tn.toString().length),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '0' : {};
                      tn = int.parse(input);
                      onChanged(tn);
                    },
                    decoration: const InputDecoration(
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white)),
                        label: Text(
                          'Def. Mod.',
                          style: TextStyle(fontSize: 15),
                        )),
                  ),
                ),
              ],
            ),
          ],
        ));
  }
}

class enterBurstDamage extends StatelessWidget {
  enterBurstDamage({
    Key? key,
    required this.onShotsChanged,
    required this.mode,
    required this.burstRating,
    required this.shots,
    required this.shotsPerMeter,
  }) : super(key: key);

  final Function onShotsChanged;
  final String mode;
  final int burstRating;
  int shots;
  int shotsPerMeter;

// burst ==> shots mod recoil, max shots == burst --> MoS --> extra damage op basis van shots // no careful aim, no aimed shot
// single ==> no mod
// controlled ==> 2/3 shots --> mod -1, aimed shot allowed, not carefull aim
// suppression total shots mod recoil + -6 +#shots per meter max 5 shots // all targets passing throught during the turn
//

// max == burstRating van het wapen of mode
// shots, return
// #shots per meter voor suppression return
  @override
  Widget build(BuildContext context) {
    int max = 0;
    (mode == 'Controlled') ? max = 3 : {};
    (mode == 'Single') ? max = 1 : {};
    (mode == 'Burst') ? max = burstRating : {};
    (mode == 'Suppression') ? max = burstRating * 2 : {};

    return Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                SizedBox(
                  width: 60,
                  child: TextField(
                    controller: TextEditingController.fromValue(
                      TextEditingValue(
                        text: shots.toString(),
                        selection: TextSelection.collapsed(
                            offset: shots.toString().length),
                      ),
                    ),
                    onChanged: (input) {
                      (input.isEmpty) ? input = '0' : {};
                      shots = int.parse(input);
                      (mode != 'Suppression') ? shotsPerMeter = 0 : {};
                      onShotsChanged(shots, shotsPerMeter);
                    },
                    decoration: InputDecoration(
                        label: Text(
                      '# (Max $max)',
                      style: const TextStyle(fontSize: 15),
                    )),
                  ),
                ),
                if (mode == 'Suppression') ...[
                  SizedBox(
                    width: 70,
                    child: TextField(
                      controller: TextEditingController.fromValue(
                        TextEditingValue(
                          text: shotsPerMeter.toString(),
                          selection: TextSelection.collapsed(
                              offset: shotsPerMeter.toString().length),
                        ),
                      ),
                      onChanged: (String input) {
                        (input.isEmpty) ? input = '0' : {};
                        shotsPerMeter = int.parse(input);
                        onShotsChanged(shots, shotsPerMeter);
                      },
                      decoration: const InputDecoration(
                          label: Text(
                        'P/M (Max 5)',
                        style: TextStyle(fontSize: 15),
                      )),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ));
  }
}
