import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timeofwar/data/armor.dart';
import 'package:timeofwar/data/weapons.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/melee.dart';
import 'package:timeofwar/screens/ranged.dart';

import '../support/characters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Weapon listed(String name) =>
      listofWeapons.firstWhere((w) => w.weaponName == name).copyForTest();

  Person shooter([List<Weapon>? weapons]) => character(
    'Alpha',
    skills: [skill('Small Arms', 4), skill('Support Weapons', 4)],
    weapons: weapons ?? [pistol()],
  );
  Person target() => character('Bravo', weapons: [sword()]);

  Finder option(String name) => find.byKey(Key('weapon_option_Alpha_$name'));
  Finder rangedRoll(int value) => find.byKey(Key('ranged_roll_$value'));
  bool canRoll(WidgetTester tester) =>
      tester.widget<OutlinedButton>(rangedRoll(7)).onPressed != null;

  testWidgets('a natural 12 asks for the extra dice in Ranged (#74)', (
    tester,
  ) async {
    await pumpWithCharacters(tester, [
      shooter(),
      target(),
    ], const RangedCombatFire());
    await tapOn(tester, option('TEST PISTOL'));
    await tapOn(tester, rangedRoll(12));
    expect(find.textContaining('MoS +9)'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('ranged_bonus_6')));
    await tapOn(tester, find.byKey(const Key('ranged_bonus_3')));
    expect(find.textContaining('MoS +18)'), findsOneWidget);
    expect(find.byKey(const Key('ranged_bonus_1')), findsNothing);

    await tapOn(tester, rangedRoll(8));
    expect(find.textContaining('MoS +5)'), findsOneWidget);
  });

  testWidgets('Edge counts for the roll and is spent (#88)', (tester) async {
    final container = await pumpWithCharacters(tester, [
      shooter(),
      target(),
    ], const RangedCombatFire());
    int burned(int index) =>
        container.read(personsNotifierProvider)[index].condition.burnedEdge;

    await tapOn(tester, option('TEST PISTOL'));
    await tapOn(tester, find.text('Burn Edge'));
    await tapOn(tester, find.text('Burn 1: +2'));
    expect(burned(0), 1);
    await tapOn(tester, rangedRoll(6));
    expect(find.textContaining('MoS +5)'), findsOneWidget);

    await tapOn(tester, find.text('Burn 1: -1'));
    expect(burned(1), 1);
    expect(find.textContaining('MoS +4)'), findsOneWidget);

    await tapOn(tester, find.text('New attack'));
    expect(find.text('Burn 1: +2'), findsOneWidget);
    expect(burned(0), 1);
  });

  testWidgets('no attack while evading or inside minimum range (#81, #84)', (
    tester,
  ) async {
    await pumpWithCharacters(tester, [
      shooter([pistol(), listed('MORTAR, LIGHT')]),
      target(),
    ], const RangedCombatFire());
    await tapOn(tester, option('MORTAR, LIGHT'));
    await tapOn(tester, find.byTooltip('More Range (m)'));
    expect(find.textContaining('closer than 40 m'), findsOneWidget);
    expect(canRoll(tester), isFalse);
  });

  testWidgets('a weapon that recharges skips a turn (#81)', (tester) async {
    await pumpWithCharacters(tester, [
      shooter([listed('STARFIRE ER LASER RIFLE')]),
      target(),
    ], const RangedCombatFire());
    await tapOn(tester, option('STARFIRE ER LASER RIFLE'));
    await tapOn(tester, rangedRoll(7));
    await tapOn(tester, find.text('New attack'));
    expect(find.textContaining('Recharging: 2 more turns'), findsOneWidget);
    await tapOn(tester, find.textContaining('Next turn'));
    await tapOn(tester, find.textContaining('Next turn'));
    expect(find.textContaining('Recharging'), findsNothing);
  });

  testWidgets('battle armor makes the target Large (#83)', (tester) async {
    await pumpWithCharacters(tester, [
      shooter(),
      target()..battleArmor = listOfBattleArmor.first.copy(),
    ], const RangedCombatFire());
    expect(
      find.byKey(const ValueKey('defender_size_Large')),
      findsOneWidget,
    );
    expect(find.text('Defender Mod: +1'), findsOneWidget);
  });

  testWidgets('melee: bonus dice, Edge and an aimed counterstrike', (
    tester,
  ) async {
    Person fighter(String name) => character(
      name,
      skills: [skill('Martial Arts', 5), skill('Melee Weapons', 5)],
      weapons: [sword()],
    );
    final container = await pumpWithCharacters(
      tester,
      [fighter('Alpha'), fighter('Bravo')],
      const MeleeSheet(0),
      size: const Size(1400, 5000),
    );
    await tapOn(tester, find.byKey(const Key('melee_att_roll_12')));
    await tapOn(tester, find.byKey(const Key('melee_att_roll_bonus_4')));
    expect(find.text('Bonus: 4 = +4'), findsOneWidget);

    await tapOn(tester, find.text('Burn Edge').first);
    await tapOn(tester, find.text('Burn 1: reroll').first);
    expect(container.read(personsNotifierProvider)[0].condition.burnedEdge, 1);
    expect(find.text('Bonus: 4 = +4'), findsNothing);
    expect(find.text('Edge already burned on this roll.'), findsOneWidget);

    final aimed = find.text('Aimed counterstrike');
    await tapOn(
      tester,
      find.descendant(
        of: find.ancestor(of: aimed, matching: find.byType(Row)).first,
        matching: find.byType(Switch),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(DropdownButton<String>), findsWidgets);
  });
}

extension on Weapon {
  Weapon copyForTest() => Weapon.fromJson(toJson());
}
