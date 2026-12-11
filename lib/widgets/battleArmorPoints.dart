// ignore_for_file: non_constant_identifier_names, file_names

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:standard_dialogs/standard_dialogs.dart';

import '../provider/persons_provider.dart';
import '../utils/columnBuilder.dart';
import '../utils/createChoices.dart';

class BattleArmorPoints extends ConsumerWidget {
  int? damagePoints;
  int? integrityPoints;
  String? location;
  int personIndex;

  BattleArmorPoints({
    required this.damagePoints,
    required this.integrityPoints,
    required this.location,
    required this.personIndex,
    Key? key,
  }) : super(key: key);

  Widget DamageRow(int open, int damage) {
    return Row(children: [
      RowBuilder(
          itemCount: damage,
          itemBuilder: (BuildContext ctxt, int index) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.red,
                border: Border.all(color: Colors.black),
                shape: BoxShape.circle,
              ),
              height: 10.0,
              width: 10.0,
            );
          }),
      RowBuilder(
          itemCount: open,
          itemBuilder: (BuildContext ctxt, int index) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.grey,
                border: Border.all(color: Colors.black),
                shape: BoxShape.circle,
              ),
              height: 10.0,
              width: 10.0,
            );
          })
    ]);
  }

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    List<Widget> returnList = [];
    int damage;
    int integrity;
    (damagePoints != null) ? damage = damagePoints! : damage = 0;
    (integrityPoints != null) ? integrity = integrityPoints! : integrity = 0;

/*
10 damage 10 integrity 0 points
dam > 3
dam > 3
dam > 3
dam 1 int 10 point 9 
dam > 0

10 damage 6 integrity 0 points
dam > 3
dam > 3
else > 
dam > 0
*/
    int points = 0;
    while (integrity - points > 0) {
      if (damage > 3) {
        returnList.add(DamageRow(0, 3));
        damage = damage - 3;
        points = points + 3;
      } else if (damage > 0 && integrity - points >= 3) {
        returnList.add(DamageRow(3 - damage, damage));
        damage = damage - 3;
        points = points + 3;
      } else if (damage > 0 ) {
        returnList.add(DamageRow(integrity- points-damage, damage));
        damage = damage - 3;
        points = points + 3;
      } else {
        (integrity - points >= 3)
            ? {returnList.add(DamageRow(3, 0)), points = points + 3}
            : {
                returnList.add(DamageRow(integrity - points, 0)),
                points = points + 3
              };
      }
    }
    return GestureDetector(
        onLongPress: () async {
          int damageRec;
          (damagePoints == null) ? damageRec = 0 : damageRec = damagePoints!;
          List<DialogChoice<String>> x =
              createChoices(integrityPoints!, damageRec);
          var result = await showChoicesButtonDialog<String>(context,
              title: const Text('Damage'),
              barrierColor: Colors.black54,
              barrierDismissible: true,
              choices: x);
          int value = 0;
          (result != null) ? value = int.parse(result) : {}; // * -1;
          ref
              .read(personsNotifierProvider.notifier)
              .damageArmor(personIndex, location!, value);
        },
        child: Column(children: returnList));
  }
}
