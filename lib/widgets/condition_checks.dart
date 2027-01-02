import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/person.dart';
import '../provider/persons_provider.dart';
import '../services/condition_rules.dart';
import 'attribute_check_dialog.dart';

/// Runs the checks that follow from damage, one dialog at a time. It keeps the
/// root context and provider container, so it survives the widget that started
/// it.
class ConditionChecks {
  final BuildContext _context;
  final ProviderContainer _container;
  final int personIndex;

  ConditionChecks._(this._context, this._container, this.personIndex);

  factory ConditionChecks.of(BuildContext context, int personIndex) =>
      ConditionChecks._(
        Navigator.of(context, rootNavigator: true).context,
        ProviderScope.containerOf(context, listen: false),
        personIndex,
      );

  PersonsNotifier get notifier =>
      _container.read(personsNotifierProvider.notifier);
  Person get person => _container.read(personsNotifierProvider)[personIndex];
  BuildContext get context => _context;

  Future<bool?> _ask(
    AttributeCheck check, {
    required String reason,
    required String passedText,
    required String failedText,
    String? skipLabel,
  }) async {
    if (!_context.mounted) return null;
    return showAttributeCheckDialog(
      _context,
      check: check,
      who: person.name ?? 'Unnamed',
      reason: reason,
      passedText: passedText,
      failedText: failedText,
      skipLabel: skipLabel,
    );
  }

  /// Flags that still stand are shown as buttons, so a dismissed dialog can be
  /// reopened.
  Future<void> runPending() async {
    if (person.condition.bleedingCheck) await bleeding();
    if (person.condition.knockDownCheck) await knockdown();
    if (person.condition.unconsciousCheck) await consciousness();
  }

  Future<void> consciousness() async {
    if (ConditionRules.isDead(person) || person.condition.unconscious) {
      notifier.toggleUnconsciousCheck(personIndex: personIndex, value: false);
      return;
    }
    final passed = await _ask(
      ConditionRules.consciousnessCheck(person),
      reason: 'Standard damage or a subduing hit (p. 184).',
      passedText: 'stays conscious',
      failedText: 'unconscious',
    );
    if (passed == null) return;
    if (!passed) notifier.failedConsiousCheck(personIndex);
    notifier.toggleUnconsciousCheck(personIndex: personIndex, value: false);
  }

  Future<void> bleeding() async {
    if (ConditionRules.isDead(person) || person.condition.bleeding) {
      notifier.setBleedingCheck(personIndex, false);
      return;
    }
    final passed = await _ask(
      ConditionRules.bleedingCheck(person),
      reason:
          'A severe wound. This check has no Injury or Fatigue modifiers '
          '(p. 184).',
      passedText: 'not bleeding',
      failedText: 'bleeding, 1 Standard damage every End Phase',
    );
    if (passed == null) return;
    if (!passed) notifier.failedBleedingCheck(personIndex);
    notifier.setBleedingCheck(personIndex, false);
  }

  Future<void> knockdown() async {
    if (ConditionRules.isDead(person) || person.condition.prone) {
      notifier.setKnockdownCheck(personIndex, false);
      return;
    }
    final passed = await _ask(
      ConditionRules.knockdownCheck(person),
      reason: 'The hit may knock the character down (p. 192).',
      passedText: 'stays standing',
      failedText: 'prone and stunned',
    );
    if (passed == null) return;
    if (!passed) notifier.failedKnockdownCheck(personIndex);
    notifier.setKnockdownCheck(personIndex, false);
  }

  /// Nothing to store: the player drops what the character was holding.
  Future<void> grip({required bool left}) => _ask(
    ConditionRules.gripCheck(person, left: left),
    reason:
        'Is the ${left ? 'left' : 'right'} hand holding something or '
        'grappling? Then roll to hold on (p. 191).',
    passedText: 'holds on',
    failedText: 'drops it or lets go',
    skipLabel: 'Not holding anything',
  );
}
