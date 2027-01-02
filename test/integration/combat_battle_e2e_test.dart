import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/attributes.dart';
import 'package:timeofwar/models/condition.dart';
import 'package:timeofwar/models/movement.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/models/skills.dart';
import 'package:timeofwar/models/weapon.dart';
import 'package:timeofwar/provider/environment_provider.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/screens/ranged.dart';

Person _buildAttacker() {
  return Person(
    id: 'portia-e2e',
    name: 'Portia',
    squad: 'WoB Overwatch',
    attributes: [
      Stat('STR', 5),
      Stat('BOD', 5),
      Stat('DEX', 7), // +1 Link modifier
      Stat('RFL', 6),
      Stat('INT', 6),
      Stat('WIL', 5),
      Stat('CHA', 4),
      Stat('EDG', 4),
    ],
    skills: [
      Skill(
        skillName: 'Small Arms',
        skillLevel: 5,
        specialisation: 'Rifles',
        link1: 'DEX',
        targetNumber: 7,
        complexity: 'SB',
      ),
    ],
    armor: [
      Armor(
        name: 'Combat Jumpsuit',
        melee: 2,
        ballistic: 3,
        energy: 2,
        explosive: 2,
        chest: true,
        arms: true,
        legs: true,
      ),
    ],
    weapons: [
      Weapon(
        weaponName: 'FEDERATED LONG RIFLE',
        armorPiercing: 4,
        damageType: 'B',
        damage: 4,
        shots: 10,
        rangeShort: 35,
        rangeMedium: 85,
        rangeLong: 205,
        rangeExtreme: 450,
        weaponSkill: 'Small Arms',
        weaponSpecialisation: 'Rifles',
      ),
    ],
    movement: Movement(
      walk: 11,
      climb: 6,
      crawl: 3,
      run: 21,
      sprint: 42,
      swim: 6,
      evade: 21,
    ),
    condition: Condition(hitPoints: 10),
    isNPC: false,
  );
}

Person _buildDefender() {
  return Person(
    id: 'gavin-e2e',
    name: 'Gavin',
    squad: 'FedSuns Security',
    attributes: [
      Stat('STR', 5),
      Stat('BOD', 5), // HP = 10, Bleeding threshold = ceil(5 / 2) = 3
      Stat('DEX', 6),
      Stat('RFL', 6),
      Stat('INT', 5),
      Stat('WIL', 5),
      Stat('CHA', 5),
      Stat('EDG', 3),
    ],
    skills: [
      Skill(
        skillName: 'Small Arms',
        skillLevel: 3,
        specialisation: 'SMG',
        link1: 'DEX',
        targetNumber: 7,
        complexity: 'SB',
      ),
    ],
    armor: [
      Armor(
        name: 'Flak Vest',
        melee: 1,
        ballistic: 5,
        energy: 1,
        explosive: 3,
        chest: true,
      ),
    ],
    weapons: [
      Weapon(
        weaponName: 'GUNTHER MP-20',
        armorPiercing: 4,
        damageType: 'B',
        damage: 3,
        damageEffect: 'B',
        shots: 30,
        burst: 10,
        recoil: -1,
        rangeShort: 4,
        rangeMedium: 12,
        rangeLong: 30,
        rangeExtreme: 50,
        weaponSkill: 'Small Arms',
        weaponSpecialisation: 'SMG',
      ),
    ],
    movement: Movement(
      walk: 11,
      climb: 6,
      crawl: 3,
      run: 21,
      sprint: 42,
      swim: 6,
      evade: 21,
    ),
    condition: Condition(hitPoints: 10),
    isNPC: true,
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'End-to-End Ranged Battle: Cover Hit, Barrier Penetration, Return Fire Swap, and Armor Degradation',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final personsNotifier = PersonsNotifier();
      await personsNotifier.resetAllToDefaults();
      final environmentNotifier = EnvironmentNotifier();

      final portia = _buildAttacker();
      final gavin = _buildDefender();
      personsNotifier.addPerson(portia);
      personsNotifier.addPerson(gavin);

      final portiaIdx = personsNotifier.state.indexWhere(
        (p) => p.id == portia.id,
      );
      final gavinIdx = personsNotifier.state.indexWhere(
        (p) => p.id == gavin.id,
      );

      // Place Gavin behind Heavy Cover (Brick Wall: BAR 5, Integrity 10)
      final brickWall = Armor(
        id: 'wall-brick-1',
        name: 'Sandbags / Brick Wall',
        coverLevel: 'heavy',
        type: 'Barrier',
        melee: 5,
        ballistic: 5,
        energy: 5,
        explosive: 5,
        integrity: 10,
        maxIntegrity: 10,
      );
      environmentNotifier.addBarrier(brickWall);
      personsNotifier.setDefenderCover(
        gavinIdx,
        coverLevel: 'heavy',
        barrierId: brickWall.id,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            personsNotifierProvider.overrideWith((ref) => personsNotifier),
            environmentNotifierProvider.overrideWith(
              (ref) => environmentNotifier,
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateRoute: (settings) => MaterialPageRoute(
              settings: RouteSettings(arguments: portiaIdx),
              builder: (_) => const RangedCombatFire(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify side-by-side Attacker (Left) vs Defender (Right) layout
      expect(find.text('ATTACKER: '), findsOneWidget);
      expect(find.text('DEFENDER: '), findsOneWidget);

      // Select Gavin as Defender
      await _tapVisible(
        tester,
        find.byKey(ValueKey('defender_${personsNotifier.state[0].id}')),
      );
      await tester.tap(find.text('Gavin').last);
      await tester.pumpAndSettle();

      expect(find.text('Cover Level: HEAVY'), findsOneWidget);

      // -----------------------------------------------------------------------
      // ROUND 1: Portia selects Rifle & fires at Medium Range (85m)
      // -----------------------------------------------------------------------
      await _tapVisible(
        tester,
        find.byKey(ValueKey('weapon_${portia.id}_Select Weapon')),
      );
      await tester.tap(find.text('FEDERATED LONG RIFLE').last);
      await tester.pumpAndSettle();

      // Tap the Medium range preset chip (85m -> -2 range modifier)
      await _tapVisible(tester, find.text('Med (85m)'));

      // Net Mod: +5 (Skill) + 1 (Spec) + 1 (DEX) - 2 (Med) - 3 (Heavy Cover) = +2
      // Against TN 7 -> Need 5+ on 2D6
      expect(find.text('Need 5+ on 2D6'), findsOneWidget);

      // 1A. Roll a 4 -> 4 + 2 = 6 (Misses TN 7 by 1, within -3 Heavy Cover -> COVER HIT!)
      await _tapVisible(tester, find.byKey(const Key('ranged_roll_4')));
      expect(find.textContaining('COVER HIT!'), findsOneWidget);

      // Apply Cover Hit to the Brick Wall barrier
      await _tapVisible(
        tester,
        find.text('Apply Cover Hit to Sandbags / Brick Wall'),
      );

      final wallAfterCoverHit = environmentNotifier.state.firstWhere(
        (b) => b.id == brickWall.id,
      );
      expect(wallAfterCoverHit.integrity, lessThan(10));

      // 1B. Roll a 9 -> 9 + 2 = 11 (TN 7 -> MoS +4 -> +1 bonus damage = 4B/5)
      await _tapVisible(tester, find.byKey(const Key('ranged_roll_9')));
      expect(find.text('SUCCESS (MoS +4)'), findsOneWidget);
      expect(find.text('Modified Outgoing Damage: 4B/5 '), findsOneWidget);

      // Deduct 1 round of ammo from Portia's Rifle (10 -> 9)
      await _tapVisible(tester, find.text('Deduct Ammo'));
      expect(personsNotifier.state[portiaIdx].weapons.first.shots, 9);

      // Select Chest hit location on Defender and apply hit through Barrier + Flak Vest
      await _tapVisible(tester, find.text('Select Hit Location'));
      await tester.tap(find.text('6 / 8: Chest [1–4] (-2)').last);
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.text('Apply hit'));

      // Dismiss all post-damage dialogs (Torso/Head hit, Consciousness, Bleeding, Knockdown)
      while (find.byType(AlertDialog).evaluate().isNotEmpty) {
        if (find.text('1-3: No effect').evaluate().isNotEmpty) {
          await tester.tap(find.text('1-3: No effect').first);
        } else if (find.text('Confirm Passed').evaluate().isNotEmpty) {
          await tester.tap(find.text('Confirm Passed').first);
        } else if (find.text('Passed').evaluate().isNotEmpty) {
          await tester.tap(find.text('Passed').first);
        } else if (find.text('OK').evaluate().isNotEmpty) {
          await tester.tap(find.text('OK').first);
        } else {
          final NavigatorState nav = tester.state(find.byType(Navigator).last);
          nav.pop();
        }
        await tester.pumpAndSettle();
      }

      // Dismiss the Chest follow-up and any Consciousness/Bleeding dialogs
      // triggered by taking damage.
      if (find.text('No effect').evaluate().isNotEmpty) {
        await tester.tap(find.text('No effect').first);
        await tester.pumpAndSettle();
      }
      while (find.text('Passed').evaluate().isNotEmpty) {
        await tester.tap(find.text('Passed').first);
        await tester.pumpAndSettle();
      }
      while (find.text('OK').evaluate().isNotEmpty) {
        await tester.tap(find.text('OK').first);
        await tester.pumpAndSettle();
      }

      // Verify Gavin took damage, is Stunned, suffered +1 Fatigue,
      // and his Flak Vest BAR did NOT degrade (penetrating damage < 5 per p. 186)
      final gavinAfterRound1 = personsNotifier.state[gavinIdx];
      expect(gavinAfterRound1.condition.damageReceived, greaterThan(0));
      expect(gavinAfterRound1.condition.stunned, isTrue);
      expect(gavinAfterRound1.condition.fatigue, greaterThanOrEqualTo(1));
      expect(gavinAfterRound1.armor.first.ballistic, 5);

      // -----------------------------------------------------------------------
      // ROUND 2: Return Fire Swap (Gavin becomes Attacker, Portia becomes Defender)
      // -----------------------------------------------------------------------
      await _tapVisible(tester, find.text('Return Fire'));

      // Verify roles swapped cleanly while Portia has no cover ('NONE')
      expect(find.text('Cover Level: NONE'), findsOneWidget);

      // Gavin selects his Gunther MP-20 SMG
      await _tapVisible(
        tester,
        find.byKey(ValueKey('weapon_${gavin.id}_Select Weapon')),
      );
      await tester.tap(find.text('GUNTHER MP-20').last);
      await tester.pumpAndSettle();

      // Gavin rolls a 10 and fires back
      await _tapVisible(tester, find.byKey(const Key('ranged_roll_10')));
      await _tapVisible(tester, find.text('Deduct Ammo'));
      expect(personsNotifier.state[gavinIdx].weapons.first.shots, 29);

      // -----------------------------------------------------------------------
      // ROUND 3: Swap back to Portia -> Gavin's damaged Brick Wall is still remembered!
      // -----------------------------------------------------------------------
      await _tapVisible(tester, find.text('Return Fire'));

      expect(find.text('Cover Level: HEAVY'), findsOneWidget);
      final persistedWall = environmentNotifier.state.firstWhere(
        (b) => b.id == brickWall.id,
      );
      expect(persistedWall.integrity, lessThan(10));
    },
  );
}
