import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timeofwar/models/armor.dart';
import 'package:timeofwar/models/damage.dart';
import 'package:timeofwar/models/person.dart';
import 'package:timeofwar/provider/persons_provider.dart';
import 'package:timeofwar/widgets/combatDataWidget.dart';
import 'package:timeofwar/widgets/takeFire.dart';

import '../support/characters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> pumpHit(
    WidgetTester tester,
    Damage damage,
    String location, {
    Person? person,
  }) => pumpWithCharacters(
    tester,
    [person ?? character('Alpha')],
    Scaffold(
      body: Column(
        children: [
          const CombatDataWidget(personIndex: 0),
          TakeFire(
            personIndex: 0,
            totalDamage: damage,
            function: (_) {},
            dropDownValue: location,
            protection: const <Armor>[],
          ),
        ],
      ),
    ),
  );

  Person alpha(ProviderContainer container) =>
      container.read(personsNotifierProvider).first;

  Finder dialog(String title) => find.text('$title: Alpha');

  Future<void> roll(WidgetTester tester, int value) async {
    await tapOn(tester, find.byKey(Key('check_roll_$value')));
    await tapOn(tester, find.text('Apply Effect'));
  }

  Damage standard(int bd) => Damage(5, 'B', bd, '', 0, 0, '', 0);

  testWidgets('the roll decides and nothing happens without one (#55)', (
    tester,
  ) async {
    final container = await pumpHit(tester, standard(6), 'Left arm');
    await tapOn(tester, find.text('Apply hit'));

    // 3 Standard damage on the arm is not above ceil(5 / 2): no Bleeding.
    expect(dialog('Consciousness Check'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Apply Effect'),
    );
    expect(button.onPressed, isNull);

    // WIL 5 + BOD 5 - 2 for Injury: needs 4.
    expect(find.text('Need 4+ on 2D6'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('check_roll_3')));
    expect(find.text('FAILED: unconscious'), findsOneWidget);
    // Another roll before applying replaces the first.
    await roll(tester, 4);
    expect(alpha(container).condition.unconscious, isFalse);
  });

  testWidgets('a leg hit asks for Bleeding, Knockdown, Consciousness (#43)', (
    tester,
  ) async {
    final container = await pumpHit(tester, standard(6), 'Left leg');
    await tapOn(tester, find.text('Apply hit'));

    expect(dialog('Bleeding Check'), findsOneWidget); // ceil(4.5) = 5 > 3
    await roll(tester, 3);
    expect(alpha(container).condition.bleeding, isTrue);

    expect(dialog('Knockdown Check'), findsOneWidget);
    await roll(tester, 2);
    expect(alpha(container).condition.prone, isTrue);

    expect(dialog('Consciousness Check'), findsOneWidget);
    await roll(tester, 2);
    expect(alpha(container).condition.unconscious, isTrue);
    expect(alpha(container).movement.walk, 8);
    expect(find.byType(AlertDialog), findsNothing);
  });

  for (final (walking, shattered) in [(3, false), (2, false), (1, true)]) {
    testWidgets('a leg hit at Walking $walking, shattered: $shattered (#43)', (
      tester,
    ) async {
      final container = await pumpHit(
        tester,
        standard(1),
        'Left leg',
        person: character('Alpha', scores: {'STR': walking, 'RFL': 0}),
      );
      await tapOn(tester, find.text('Apply hit'));
      expect(
        dialog('Bleeding Check'),
        shattered ? findsOneWidget : findsNothing,
      );
      expect(alpha(container).movement.walk, walking > 2 ? walking - 2 : 0);
    });
  }

  testWidgets('a hand hit asks to hold on, with the new wound counted (#43)', (
    tester,
  ) async {
    await pumpHit(tester, standard(1), 'Right hand');
    await tapOn(tester, find.text('Apply hit'));
    expect(dialog('Hold On Check'), findsOneWidget);
    // DEX 5 - 1 Injury - 2 hand = +2 against TN 12.
    expect(find.text('Need 10+ on 2D6'), findsOneWidget);
    await tapOn(tester, find.text('Not holding anything'));
    expect(dialog('Consciousness Check'), findsOneWidget);
  });

  testWidgets('more than 2 x BOD kills and stops the checks (#17)', (
    tester,
  ) async {
    final container = await pumpHit(tester, standard(6), 'Head');
    await tapOn(tester, find.text('Apply hit'));
    expect(alpha(container).condition.damageReceived, 12);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('DEAD'), findsOneWidget);
  });

  testWidgets('Fatigue above 2 x WIL knocks out without a check (#17)', (
    tester,
  ) async {
    final container = await pumpHit(
      tester,
      Damage(0, 'M', 12, 'D', 0, 0, '', 0),
      'Chest',
    );
    await tapOn(tester, find.text('Apply hit'));
    final condition = alpha(container).condition;
    expect(condition.fatigue, 10);
    expect(condition.damageReceived, 2);
    expect(condition.unconscious, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('a C weapon returns in the End Phase and can be stopped (#46)', (
    tester,
  ) async {
    final container = await pumpHit(
      tester,
      Damage(5, 'E', 4, 'C', 0, 0, '', 0),
      'Left arm',
    );
    await tapOn(tester, find.text('Apply hit'));
    await roll(tester, 12);
    expect(alpha(container).condition.damageReceived, 2);

    container.read(personsNotifierProvider.notifier).toggleStun(0);
    await tapOn(tester, find.text('End Phase'));
    await tapOn(tester, find.text('Apply End Phase'));
    await roll(tester, 12);
    final condition = alpha(container).condition;
    expect(condition.damageReceived, 3); // half of 4, times 0.5
    expect(condition.fatigue, 2);
    expect(condition.stunned, isFalse); // no Stun from Continuous damage
    expect(condition.continuousEffects.single.damage, 1);

    await tapOn(tester, find.text('End Phase'));
    await tapOn(tester, find.text('Stop'));
    expect(alpha(container).condition.continuousEffects, isEmpty);
  });

  testWidgets('resting and being unconscious recover BOD Fatigue (#19)', (
    tester,
  ) async {
    final container = await pumpWithCharacters(tester, [
      character('Alpha')..condition.fatigue = 8,
    ], const Scaffold(body: CombatDataWidget(personIndex: 0)));

    await tapOn(tester, find.text('End Phase'));
    await tapOn(tester, find.byType(CheckboxListTile));
    await tapOn(tester, find.text('Apply End Phase'));
    expect(alpha(container).condition.fatigue, 3);

    container.read(personsNotifierProvider.notifier).toggleConsious(0);
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('End Phase'));
    expect(find.text('Unconscious: recovers 5 Fatigue.'), findsOneWidget);
    await tapOn(tester, find.text('Apply End Phase'));
    expect(alpha(container).condition.fatigue, 0); // never negative
  });

  test('editing recalculates movement and limits, keeping wounds (#24)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(personsNotifierProvider.notifier);
    final person = character('Zed')..condition.fatigue = 9;
    notifier.addPerson(person);
    final index = container
        .read(personsNotifierProvider)
        .indexWhere((p) => p.id == 'Zed');
    notifier.applyMovementPenalty(personIndex: index, penalty: 2);

    Person current() => container.read(personsNotifierProvider)[index];
    void setScore(String name, int value) =>
        current().attributes.firstWhere((a) => a.statName == name).statValue =
            value;
    setScore('STR', 7);
    setScore('BOD', 6);
    setScore('WIL', 4);
    notifier.updatePerson(index, current());

    expect(current().movement.walk, 10); // 7 + 5 - 2
    expect(current().condition.hitPoints, 12);
    expect(current().condition.fatigue, 8);
    expect(current().condition.unconscious, isTrue);
    expect(current().condition.damageReceived, 1);
  });
}
