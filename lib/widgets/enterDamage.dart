// ignore_for_file: camel_case_types, file_names

import 'package:material_ui/material_ui.dart';

import '../models/damage.dart';

class EnterDamage extends StatelessWidget {
  const EnterDamage({
    super.key,
    required this.onDamageChanged,
    required this.damage,
  });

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
                        offset: damage.armorPiercing.toString().length,
                      ),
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
                    label: Text('AP', style: TextStyle(fontSize: 15)),
                  ),
                ),
              ),
              SizedBox(
                width: 30,
                child: TextField(
                  controller: TextEditingController.fromValue(
                    TextEditingValue(
                      text: damage.damageType.toString(),
                      selection: TextSelection.collapsed(
                        offset: damage.damageType.toString().length,
                      ),
                    ),
                  ),
                  onChanged: (String input) {
                    (input.isEmpty) ? input = '' : {};
                    damage.damageType = (input);
                    onDamageChanged(damage);
                  },
                  decoration: const InputDecoration(
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    label: Text('Type', style: TextStyle(fontSize: 15)),
                  ),
                ),
              ),
              SizedBox(
                width: 50,
                child: TextField(
                  controller: TextEditingController.fromValue(
                    TextEditingValue(
                      text: damage.damage.toString(),
                      selection: TextSelection.collapsed(
                        offset: damage.damage.toString().length,
                      ),
                    ),
                  ),
                  onChanged: (String input) {
                    (input.isEmpty) ? input = '0' : {};
                    damage.damage = int.parse(input);
                    onDamageChanged(damage);
                  },
                  decoration: const InputDecoration(
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    label: Text('Damage', style: TextStyle(fontSize: 15)),
                  ),
                ),
              ),
              SizedBox(
                width: 35,
                child: TextField(
                  controller: TextEditingController.fromValue(
                    TextEditingValue(
                      text: damage.damageEffect.toString(),
                      selection: TextSelection.collapsed(
                        offset: damage.damageEffect.toString().length,
                      ),
                    ),
                  ),
                  onChanged: (String input) {
                    (input.isEmpty) ? input = '' : {};
                    damage.damageEffect = (input);
                    onDamageChanged(damage);
                  },
                  decoration: const InputDecoration(
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    label: Text('Effect', style: TextStyle(fontSize: 15)),
                  ),
                ),
              ),
              SizedBox(
                width: 35,
                child: TextField(
                  controller: TextEditingController.fromValue(
                    TextEditingValue(
                      text: damage.mos.toString(),
                      selection: TextSelection.collapsed(
                        offset: damage.mos.toString().length,
                      ),
                    ),
                  ),
                  //controller: TextEditingController(text: damage.damageEffect.toString()),
                  onChanged: (String input) {
                    (input.isEmpty) ? input = '0' : {};
                    damage.mos = int.parse(input);
                    onDamageChanged(damage);
                  },
                  decoration: const InputDecoration(
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    label: Text('MoS', style: TextStyle(fontSize: 15)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EnterBurstDamage extends StatelessWidget {
  const EnterBurstDamage({
    super.key,
    required this.onShotsChanged,
    required this.mode,
    required this.burstRating,
    required this.shots,
    required this.shotsPerMeter,
  });

  final Function onShotsChanged;
  final String mode;
  final int burstRating;
  final int shots;
  final int shotsPerMeter;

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
                        offset: shots.toString().length,
                      ),
                    ),
                  ),
                  onChanged: (input) {
                    (input.isEmpty) ? input = '0' : {};
                    final newShots = int.parse(input);
                    final newShotsPerMeter = (mode != 'Suppression')
                        ? 0
                        : shotsPerMeter;
                    onShotsChanged(newShots, newShotsPerMeter);
                  },
                  decoration: InputDecoration(
                    label: Text(
                      '# (Max $max)',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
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
                          offset: shotsPerMeter.toString().length,
                        ),
                      ),
                    ),
                    onChanged: (String input) {
                      (input.isEmpty) ? input = '0' : {};
                      onShotsChanged(shots, int.parse(input));
                    },
                    decoration: const InputDecoration(
                      label: Text(
                        'P/M (Max 5)',
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
