import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:time_of_war/models/person.dart';
import 'package:time_of_war/widgets/combatDataWidget.dart';

import '../provider/persons_provider.dart';
import 'weaponDataTile.dart';
import '../screens/charSheet.dart';
import './myCard.dart';

class CharDataTile extends ConsumerWidget {
  final String id;
  const CharDataTile({
    required this.id,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var persons = ref.watch(personsNotifierProvider);

    int index = persons.indexWhere((element) => element.id == id);
    Person person = persons[index];

    return GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed(
            CharSheet.routeName,
            arguments: index,
          );
        },
        child: Card(
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                //Text(MediaQuery.of(context).size.width.toString()),
                CharName(person: person),
                if (MediaQuery.of(context).size.width > 570) ...[
                  CombatDataBig(context, person, index, ref)
                ],
                if (MediaQuery.of(context).size.width <= 570) ...[
                  CombatDataSmall(context, person, index, ref),
                ],
                if (MediaQuery.of(context).size.width > 1187) ...[
                  WeaponDataTile(
                    personIndex: index,
                  )
                ],
                if (MediaQuery.of(context).size.width <= 1187 &&
                    MediaQuery.of(context).size.width > 920) ...[
                  WeaponDataTileSmall(
                    personIndex: index,
                  )
                ],
                if (MediaQuery.of(context).size.width <= 920) ...[
                  const SizedBox(
                    width: 1,
                  ),
                ],
              ],
            ),
          ),
        ));
  }
}

class CharName extends StatelessWidget {
  const CharName({
    Key? key,
    required this.person,
  }) : super(key: key);

  final Person person;

  @override
  Widget build(BuildContext context) {
    return myCard(
        SizedBox(
          width: 90,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              (person.name != null) ? Text(person.name!) : const Text(''),
              (person.squad != null) ? Text(person.squad!) : const Text("")
            ],
          ),
        ),
        'Character');
  }
}
