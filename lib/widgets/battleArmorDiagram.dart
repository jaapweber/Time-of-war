// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors, file_names, non_constant_identifier_names

import 'package:material_ui/material_ui.dart';

import '../models/armor.dart';

import 'battleArmorPoints.dart';

Widget BattleArmorDiagram(BattleArmor battleArmor, int personIndex) {
  int headIndex = battleArmor.armor.indexWhere(
    (element) => element.name == 'Head',
  );
  int chestIndex = battleArmor.armor.indexWhere(
    (element) => element.name == 'Chest',
  );
  int laIndex = battleArmor.armor.indexWhere(
    (element) => element.name == 'Left arm',
  );
  int llIndex = battleArmor.armor.indexWhere(
    (element) => element.name == 'Left leg',
  );
  int raIndex = battleArmor.armor.indexWhere(
    (element) => element.name == 'Right arm',
  );
  int rlIndex = battleArmor.armor.indexWhere(
    (element) => element.name == 'Right leg',
  );

  return SizedBox(
    width: 400,
    child: Stack(
      children: <Widget>[
        Container(
          decoration: BoxDecoration(border: Border.all(width: 2)),
          child: Image(
            fit: BoxFit.cover,
            image: AssetImage('lib/assets/ClanBattleArmor.png'),
          ),
        ),
        Positioned(
          top: 300,
          left: 300,
          child: Column(
            children: [
              Stack(
                children: <Widget>[
                  // Stroked text as border.
                  Text(
                    'Left leg',
                    style: TextStyle(
                      fontSize: 20,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = Colors.black,
                    ),
                  ),
                  // Solid text as fill.
                  Text(
                    'Left leg',
                    style: TextStyle(fontSize: 20, color: Colors.blue),
                  ),
                ],
              ),

              BattleArmorPoints(
                personIndex: personIndex,
                location: 'Left leg',
                damagePoints:
                    (battleArmor.armor[llIndex].maxIntegrity! -
                    battleArmor.armor[llIndex].integrity!),
                integrityPoints: battleArmor.armor[llIndex].maxIntegrity,
              ),
            ],
          ),
        ),
        Positioned(
          top: 300,
          right: 200,
          child: Column(
            children: [
              Stack(
                children: <Widget>[
                  // Stroked text as border.
                  Text(
                    'Right leg',
                    style: TextStyle(
                      fontSize: 20,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = Colors.black,
                    ),
                  ),
                  // Solid text as fill.
                  Text(
                    'Right leg',
                    style: TextStyle(fontSize: 20, color: Colors.blue),
                  ),
                ],
              ),
              BattleArmorPoints(
                personIndex: personIndex,
                location: 'Right leg',
                damagePoints:
                    (battleArmor.armor[rlIndex].maxIntegrity! -
                    battleArmor.armor[rlIndex].integrity!),
                integrityPoints: battleArmor.armor[rlIndex].maxIntegrity,
              ),
            ],
          ),
        ),
        Positioned(
          top: 75,
          right: 150,
          child: Column(
            children: [
              Stack(
                children: <Widget>[
                  // Stroked text as border.
                  Text(
                    'Head',
                    style: TextStyle(
                      fontSize: 20,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = Colors.black,
                    ),
                  ),
                  // Solid text as fill.
                  Text(
                    'Head',
                    style: TextStyle(fontSize: 20, color: Colors.blue),
                  ),
                ],
              ),
              BattleArmorPoints(
                personIndex: personIndex,
                location: 'Head',
                damagePoints:
                    (battleArmor.armor[headIndex].maxIntegrity! -
                    battleArmor.armor[headIndex].integrity!),
                integrityPoints: battleArmor.armor[headIndex].maxIntegrity,
              ),
            ],
          ),
        ),
        Positioned(
          top: 150,
          left: 100,
          child: Column(
            children: [
              Stack(
                children: <Widget>[
                  // Stroked text as border.
                  Text(
                    'Right arm',
                    style: TextStyle(
                      fontSize: 20,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = Colors.black,
                    ),
                  ),
                  // Solid text as fill.
                  Text(
                    'Right arm',
                    style: TextStyle(fontSize: 20, color: Colors.blue),
                  ),
                ],
              ),
              BattleArmorPoints(
                personIndex: personIndex,
                location: 'Right arm',
                damagePoints:
                    (battleArmor.armor[raIndex].maxIntegrity! -
                    battleArmor.armor[raIndex].integrity!),
                integrityPoints: battleArmor.armor[raIndex].maxIntegrity,
              ),
            ],
          ),
        ),
        Positioned(
          top: 150,
          right: 30,
          child: Column(
            children: [
              Stack(
                children: <Widget>[
                  // Stroked text as border.
                  Text(
                    'Left arm',
                    style: TextStyle(
                      fontSize: 20,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = Colors.black,
                    ),
                  ),
                  // Solid text as fill.
                  Text(
                    'Left arm',
                    style: TextStyle(fontSize: 20, color: Colors.blue),
                  ),
                ],
              ),
              BattleArmorPoints(
                personIndex: personIndex,
                location: 'Left arm',
                damagePoints:
                    (battleArmor.armor[laIndex].maxIntegrity! -
                    battleArmor.armor[laIndex].integrity!),
                integrityPoints: battleArmor.armor[laIndex].maxIntegrity,
              ),
            ],
          ),
        ),
        Positioned(
          top: 170,
          right: 140,
          child: Column(
            children: [
              Stack(
                children: <Widget>[
                  // Stroked text as border.
                  Text(
                    'Torso',
                    style: TextStyle(
                      fontSize: 20,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = Colors.black,
                    ),
                  ),
                  // Solid text as fill.
                  Text(
                    'Torso',
                    style: TextStyle(fontSize: 20, color: Colors.blue),
                  ),
                ],
              ),
              BattleArmorPoints(
                personIndex: personIndex,
                location: 'Chest',
                damagePoints:
                    (battleArmor.armor[chestIndex].maxIntegrity! -
                    battleArmor.armor[chestIndex].integrity!),
                integrityPoints: battleArmor.armor[chestIndex].maxIntegrity,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
