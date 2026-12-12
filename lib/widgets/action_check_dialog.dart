import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/skills.dart';
import '../provider/persons_provider.dart';
import '../services/action_check_calculator.dart';

class ActionCheckDialog extends ConsumerStatefulWidget {
  final int personIndex;
  final Skill? skill;
  final String? attribute1;
  final String? attribute2;

  const ActionCheckDialog({
    super.key,
    required this.personIndex,
    this.skill,
    this.attribute1,
    this.attribute2,
  });

  @override
  ConsumerState<ActionCheckDialog> createState() => _ActionCheckDialogState();
}

class _ActionCheckDialogState extends ConsumerState<ActionCheckDialog> {
  ActionDifficulty _difficulty = ActionDifficulty.average;
  ActionCondition _condition = ActionCondition.normal;
  final TextEditingController _customController = TextEditingController(
    text: '0',
  );
  final TextEditingController _naturalRollController = TextEditingController();
  SpecialtyMatch _specialty = SpecialtyMatch.notSpecialized;
  int _edgeBefore = 0;
  int _edgeAfter = 0;
  String? _attribute2;

  static const _attributeNames = [
    'STR',
    'BOD',
    'DEX',
    'RFL',
    'INT',
    'WIL',
    'CHA',
    'EDG',
  ];

  @override
  void initState() {
    super.initState();
    _attribute2 = widget.attribute2;
    if (widget.skill?.specialisation != null &&
        widget.skill!.specialisation!.isNotEmpty) {
      _specialty = SpecialtyMatch.applies;
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    _naturalRollController.dispose();
    super.dispose();
  }

  int _attributeScore(dynamic person, String name) {
    final index = person.attributes.indexWhere(
      (attribute) => attribute.statName == name,
    );
    return index == -1 ? 0 : person.attributes[index].statValue as int;
  }

  String _signed(int value) => value >= 0 ? '+$value' : '$value';

  ActionCheckSetup _setup(dynamic person) {
    final calculator = ActionCheckCalculator();
    final attributeScores = <String, int>{
      for (final name in _attributeNames) name: _attributeScore(person, name),
    };
    final customModifier = int.tryParse(_customController.text) ?? 0;
    if (widget.skill != null) {
      final skill = widget.skill!;
      final isTrained = skill.skillLevel != null;
      return calculator.buildSkillCheck(
        skill: skill,
        attributeScores: attributeScores,
        isTrained: isTrained,
        specialtyMatch: isTrained ? _specialty : SpecialtyMatch.notSpecialized,
        difficulty: _difficulty,
        condition: _condition,
        hitPoints: person.condition.hitPoints,
        damageReceived: person.condition.damageReceived,
        fatigue: person.condition.fatigue,
        wil: _attributeScore(person, 'WIL'),
        edgeBurnedBeforeRoll: _edgeBefore,
        customModifier: customModifier,
        title: skill.skillName,
      );
    }

    return calculator.buildAttributeCheck(
      attributeName: widget.attribute1!,
      attributeScore: _attributeScore(person, widget.attribute1!),
      secondAttributeName: _attribute2,
      secondAttributeScore: _attribute2 == null
          ? null
          : _attributeScore(person, _attribute2!),
      difficulty: _difficulty,
      condition: _condition,
      hitPoints: person.condition.hitPoints,
      damageReceived: person.condition.damageReceived,
      fatigue: person.condition.fatigue,
      wil: _attributeScore(person, 'WIL'),
      edgeBurnedBeforeRoll: _edgeBefore,
      customModifier: customModifier,
      title:
          '${widget.attribute1}${_attribute2 == null ? '' : ' + $_attribute2'}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final person = ref.watch(personsNotifierProvider)[widget.personIndex];
    final edg = _attributeScore(person, 'EDG');
    final availableEdge = edg - person.condition.burnedEdge;
    if (_edgeBefore > availableEdge) {
      _edgeBefore = availableEdge;
    }
    if (_edgeAfter > availableEdge) {
      _edgeAfter = availableEdge;
    }
    final setup = _setup(person);
    final naturalRoll = int.tryParse(_naturalRollController.text);
    final validNaturalRoll =
        naturalRoll != null && naturalRoll >= 2 && naturalRoll <= 30;
    final result = validNaturalRoll
        ? ActionCheckCalculator().evaluateRoll(
            setup: setup,
            naturalRoll: naturalRoll,
            edgeBurnedAfterRoll: _edgeBefore == 0 ? _edgeAfter : 0,
          )
        : null;

    final minimum = setup.minimumDiceRollNeeded;
    final modifierText = _signed(setup.totalModifier);
    final physicalPrompt = minimum <= 12
        ? 'Roll 2D6 $modifierText vs TN ${setup.targetNumber} '
              '(Need $minimum+ on 2D6)'
        : 'Need $minimum+ (requires Stunning Success on 12)';

    return AlertDialog(
      title: Text(
        widget.skill?.skillName ??
            '${widget.attribute1}${_attribute2 == null ? '' : ' + $_attribute2'} Check',
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TN ${setup.targetNumber}',
                        key: const Key('action_check_tn'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text('Total Roll Modifier: $modifierText'),
                      const SizedBox(height: 4),
                      Text(
                        physicalPrompt,
                        key: const Key('action_check_required_roll'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (widget.skill != null &&
                  widget.skill?.specialisation != null &&
                  widget.skill!.specialisation!.isNotEmpty)
                DropdownButtonFormField<SpecialtyMatch>(
                  initialValue: _specialty,
                  decoration: const InputDecoration(
                    labelText: 'Specialty Match',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: SpecialtyMatch.applies,
                      child: Text('Specialty Applies (+1)'),
                    ),
                    DropdownMenuItem(
                      value: SpecialtyMatch.doesNotApply,
                      child: Text('Specialty Does Not Apply (-1)'),
                    ),
                  ],
                  onChanged: (value) => setState(() => _specialty = value!),
                ),
              if (widget.attribute1 != null)
                DropdownButtonFormField<String>(
                  initialValue: _attribute2,
                  decoration: const InputDecoration(
                    labelText: 'Optional Second Attribute',
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('None'),
                    ),
                    ..._attributeNames
                        .where((name) => name != widget.attribute1)
                        .map(
                          (name) =>
                              DropdownMenuItem(value: name, child: Text(name)),
                        ),
                  ],
                  onChanged: (value) => setState(() {
                    _attribute2 = value;
                    _edgeAfter = 0;
                  }),
                ),
              DropdownButtonFormField<ActionDifficulty>(
                initialValue: _difficulty,
                decoration: const InputDecoration(labelText: 'Difficulty'),
                items: ActionDifficulty.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _difficulty = value ?? _difficulty),
              ),
              DropdownButtonFormField<ActionCondition>(
                initialValue: _condition,
                decoration: const InputDecoration(labelText: 'Conditions'),
                items: ActionCondition.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _condition = value ?? _condition),
              ),
              TextField(
                key: const Key('action_check_custom_modifier'),
                controller: _customController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Custom / GM Modifier',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Text(
                'Available Edge: $availableEdge',
                key: const Key('action_check_available_edge'),
              ),
              if (edg > 0 && availableEdge > 0) ...[
                const Text(
                  'Burning Edge before roll adds +2 per point '
                  '(max 1x per check).',
                ),
                Row(
                  children: [
                    const Text('Edge Before Roll'),
                    IconButton(
                      tooltip: 'Decrease Edge',
                      onPressed: _edgeBefore > 0
                          ? () => setState(() => _edgeBefore--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$_edgeBefore'),
                    IconButton(
                      tooltip: 'Increase Edge',
                      onPressed: _edgeBefore < availableEdge
                          ? () => setState(() => _edgeBefore++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ] else
                const Text(
                  'Edge cannot be burned: no available Edge.',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ExpansionTile(
                key: const Key('action_check_breakdown'),
                title: const Text('Modifier Breakdown'),
                children: setup.modifierBreakdown.entries
                    .where((entry) => entry.value != 0)
                    .map(
                      (entry) => ListTile(
                        dense: true,
                        title: Text(entry.key),
                        trailing: Text(_signed(entry.value)),
                      ),
                    )
                    .toList(),
              ),
              TextField(
                key: const Key('action_check_natural_roll'),
                controller: _naturalRollController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Natural 2D6 Roll (2–30)',
                  helperText: 'Enter the player\'s physical roll',
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (naturalRoll == 12)
                const Text(
                  'Natural 12! Roll an extra 1D6 (keep rolling on 6s up to '
                  'max 30) and enter total natural roll.',
                  style: TextStyle(color: Colors.orange),
                ),
              if (_edgeBefore == 0 && availableEdge > 0) ...[
                const SizedBox(height: 8),
                const Text('Edge After Roll (+1 per point)'),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Decrease Edge',
                      onPressed: _edgeAfter > 0
                          ? () => setState(() => _edgeAfter--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$_edgeAfter'),
                    IconButton(
                      tooltip: 'Increase Edge',
                      onPressed: _edgeAfter < availableEdge
                          ? () => setState(() => _edgeAfter++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const Text(
                  'Burning 1 Edge after a roll also allows a physical reroll.',
                ),
              ],
              Wrap(
                children: [2, 7, 9, 10, 12, 30]
                    .map(
                      (roll) => Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: OutlinedButton(
                          key: Key('quick_roll_$roll'),
                          onPressed: () {
                            _naturalRollController.text = '$roll';
                            setState(() {});
                          },
                          child: Text('$roll'),
                        ),
                      ),
                    )
                    .toList(),
              ),
              if (result != null) ...[
                const SizedBox(height: 8),
                Card(
                  key: const Key('action_check_result'),
                  color: result.isSuccess ? Colors.green[100] : Colors.red[100],
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Modified Roll: ${result.modifiedRoll}',
                          key: const Key('action_check_modified_roll'),
                        ),
                        Text(
                          result.isFumble
                              ? 'FUMBLE'
                              : result.isSuccess
                              ? 'SUCCESS (MoS ${result.margin})'
                              : 'FAILURE (MoF ${-result.margin})',
                          key: const Key('action_check_mos_mof'),
                          style: TextStyle(
                            color: result.isSuccess
                                ? Colors.green[900]
                                : Colors.red[900],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          result.qualityLabel,
                          key: const Key('action_check_quality'),
                        ),
                        if (result.isStunningSuccess)
                          const Text('Stunning Success'),
                        if (result.isMiraculousFeat)
                          const Text('Miraculous Feat'),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        if (_edgeBefore + (_edgeBefore == 0 ? _edgeAfter : 0) > 0)
          FilledButton(
            key: const Key('action_check_commit_edge'),
            onPressed: () {
              final total = _edgeBefore + (_edgeBefore == 0 ? _edgeAfter : 0);
              ref
                  .read(personsNotifierProvider.notifier)
                  .burnEdge(widget.personIndex, total);
              Navigator.of(context).pop();
            },
            child: const Text('Commit Edge & Close'),
          ),
      ],
    );
  }
}
