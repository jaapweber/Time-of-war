import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timeofwar/main.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/ranged.dart';

import '../support/characters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final smg = pistol()
    ..weaponName = 'TEST SMG'
    ..damageEffect = 'B'
    ..burst = 10
    ..recoil = -1
    ..shots = 30;

  Future<ProviderContainer> pumpRanged(
    WidgetTester tester, {
    Size size = const Size(1400, 4000),
  }) => pumpWithCharacters(tester, [
    character(
      'Alpha',
      skills: [skill('Small Arms', 4)],
      weapons: [sword(), pistol(), smg],
    ),
    character('Bravo', weapons: [sword()]),
  ], const RangedCombatFire(), size: size);

  Finder option(String name) => find.byKey(Key('weapon_option_Alpha_$name'));
  Finder need(String text) => find.text(text);

  testWidgets('only ranged weapons, folded after choosing (#52, #54)', (
    tester,
  ) async {
    await pumpRanged(tester);
    expect(option('TEST SWORD'), findsNothing);
    expect(need('Choose a weapon'), findsOneWidget);
    expect(find.text('+4 · TN 7'), findsNWidgets(2));
    expect(find.text('3B/4'), findsOneWidget);

    // The sword comes first in the list, so the index must not shift.
    await tapOn(tester, option('TEST PISTOL'));
    expect(need('Need 3+ on 2D6'), findsOneWidget);
    expect(find.text('Modified Outgoing Damage: 3B/4 '), findsOneWidget);
    expect(option('TEST SMG'), findsNothing);

    await tapOn(tester, find.text('Change weapon'));
    await tapOn(tester, option('TEST SMG'));
    expect(option('TEST PISTOL'), findsNothing);
    expect(find.text('Modified Outgoing Damage: 3B/4B'), findsOneWidget);
  });

  testWidgets('without a ranged weapon there is a hint', (tester) async {
    await pumpRanged(tester);
    await tapOn(tester, find.text('Return Fire'));
    expect(find.text('No ranged weapons. Add one to attack.'), findsOneWidget);
    expect(find.text('Add weapon'), findsOneWidget);
  });

  testWidgets('the weapon card comes before the modifiers (#52)', (
    tester,
  ) async {
    for (final size in const [Size(1400, 4000), Size(420, 8000)]) {
      await pumpRanged(tester, size: size);
      double top(String title) => tester.getTopLeft(find.text(title)).dy;
      expect(
        top('Attacker Status') < top('Weapon & Fire Mode') &&
            top('Weapon & Fire Mode') < top('Attacker Data & Modifiers') &&
            top('Attacker Data & Modifiers') < top('To Hit & Outgoing Damage'),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('each fire mode uses its own ammo (#52)', (tester) async {
    final container = await pumpRanged(tester);
    int? ammo() =>
        container.read(personsNotifierProvider).first.weapons[2].shots;

    await tapOn(tester, option('TEST SMG'));
    await tapOn(tester, find.text('Deduct Ammo (1 of 30)'));
    expect(ammo(), 29);

    await tapOn(tester, find.text('Controlled'));
    await tapOn(tester, find.byTooltip('Less Shots (2-3)'));
    await tapOn(tester, find.text('Deduct Ammo (2 of 29)'));
    expect(ammo(), 27);

    await tapOn(tester, find.text('Suppression'));
    await tapOn(tester, find.text('Deduct Ammo (20 of 27)'));
    expect(ammo(), 7);
    expect(find.text('Only 7 left for 20 shots.'), findsOneWidget);
  });

  testWidgets('out of range blocks the roll and the ammo (#56)', (
    tester,
  ) async {
    await pumpRanged(tester);
    await tapOn(tester, option('TEST PISTOL'));
    await tapOn(tester, find.text('Ext (105m)'));
    expect(need('Need 9+ on 2D6'), findsOneWidget); // 7 - 4 + 6
    await tapOn(tester, find.byTooltip('More Range (m)'));
    expect(need('Out of range'), findsOneWidget);
    final roll = tester.widget<OutlinedButton>(
      find.byKey(const Key('ranged_roll_12')),
    );
    expect(roll.onPressed, isNull);
  });

  testWidgets('a stunned or surprised target and its size count (#44)', (
    tester,
  ) async {
    final container = await pumpRanged(tester);
    Finder defenderSwitch(String label) => find.descendant(
      of: find
          .ancestor(of: find.text(label), matching: find.byType(Row))
          .first,
      matching: find.byType(Switch),
    );
    Finder mod(String value) => find.text('Defender Mod: $value');

    expect(mod('+0'), findsOneWidget);
    expect(find.text('Surprised'), findsOneWidget); // not for the attacker
    await tapOn(tester, defenderSwitch('Surprised'));
    expect(mod('+2'), findsOneWidget);
    container.read(personsNotifierProvider.notifier).toggleStun(1);
    await tester.pumpAndSettle();
    expect(mod('+2'), findsOneWidget); // both together are still +2

    await tapOn(tester, find.byKey(const ValueKey('defender_size_Medium')));
    await tapOn(tester, find.text('Large').last);
    expect(mod('+3'), findsOneWidget);

    // The next defender starts clean.
    await tapOn(tester, find.text('Return Fire'));
    expect(mod('+0'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('defender_size_Medium')),
      findsOneWidget,
    );
  });

  testWidgets('a stunned attacker shakes off the Stun first (#44)', (
    tester,
  ) async {
    final container = await pumpRanged(tester);
    await tapOn(tester, option('TEST PISTOL'));
    container.read(personsNotifierProvider.notifier).toggleStun(0);
    await tester.pumpAndSettle();
    expect(need('Stunned: no attack'), findsOneWidget);
    await tapOn(tester, find.text('Shake off Stun'));
    expect(need('Need 3+ on 2D6'), findsOneWidget);
  });

  testWidgets('a missed indirect grenade scatters (#22)', (tester) async {
    await pumpWithCharacters(tester, [
      character(
        'Alpha',
        skills: [skill('Small Arms', 4)],
        weapons: [
          pistol()
            ..damageType = 'X'
            ..damage = 12
            ..damageEffect = 'A',
        ],
      ),
      character('Bravo'),
    ], const RangedCombatFire());
    await tapOn(tester, option('TEST PISTOL'));
    await tapOn(tester, find.text('Direct').last);
    await tapOn(tester, find.textContaining('Indirect').last);
    // +4 skill, +2 blast, -4 or -2 indirect; a 3 misses TN 7.
    await tapOn(tester, find.byKey(const Key('ranged_roll_3')));
    final text = tester
        .widget<Text>(find.textContaining('Scatters '))
        .data!;
    final meters = int.parse(RegExp(r'Scatters (\d+) m').firstMatch(text)![1]!);
    expect(meters, greaterThan(0));
    final ap = (3 - meters).clamp(0, 3);
    expect(
      find.text('Modified Outgoing Damage: ${ap}X/${12 - meters}A'),
      findsOneWidget,
    );
    await tapOn(tester, find.byKey(const Key('scatter_1')));
    expect(
      find.text('$meters m directly away from the attacker.'),
      findsOneWidget,
    );
  });

  testWidgets('switching between Ranged and Melee keeps both fighters (#3)', (
    tester,
  ) async {
    await pumpWithCharacters(
      tester,
      [character('Alpha'), character('Bravo'), character('Charlie')],
      const SizedBox(),
      size: const Size(2400, 4000),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SizedBox).first),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(RangedCombatFire.routeName, arguments: 2);
    await tester.pumpAndSettle();
    expect(find.text('Ranged Combat: Charlie vs Alpha'), findsOneWidget);
    await tapOn(tester, find.text('Return Fire'));

    for (int i = 0; i < 3; i++) {
      await tapOn(tester, find.byTooltip('To Melee Combat'));
      expect(find.text('Melee Combat: Alpha vs Charlie'), findsOneWidget);
      await tapOn(tester, find.byTooltip('To Ranged Combat'));
      expect(find.text('Ranged Combat: Alpha vs Charlie'), findsOneWidget);
    }
    navigator.pop();
    await tester.pumpAndSettle();
    expect(navigator.canPop(), isFalse);
  });
}
