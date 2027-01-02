import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/equipment.dart';
import '../models/person.dart';
import '../models/skills.dart';
import '../provider/persons_provider.dart';
import '../services/action_check_calculator.dart';
import '../services/combat_calculator.dart';
import '../services/equipment_rules.dart';
import '../services/roll_rules.dart';
import 'bonus_dice_row.dart';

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
  }) : assert(
         skill != null || attribute1 != null,
         'Either skill or attribute1 must be provided.',
       );

  @override
  ConsumerState<ActionCheckDialog> createState() => _ActionCheckDialogState();
}

class _ActionCheckDialogState extends ConsumerState<ActionCheckDialog> {
  static const List<String> _allAttributes = [
    'STR',
    'BOD',
    'DEX',
    'RFL',
    'INT',
    'WIL',
    'CHA',
    'EDG',
  ];

  late SpecialtyMatch _specialtyMatch;
  ActionDifficulty _difficulty = ActionDifficulty.average;
  ActionCondition _condition = ActionCondition.normal;
  String? _secondAttribute;

  int _customModifier = 0;
  int _edgeBeforeRoll = 0;
  int _edgeAfterRoll = 0;
  int? _naturalRoll;
  List<int> _bonusDice = const [];
  EquipmentItem? _gear;

  /// The check relies on arms or hands, so wounds there count.
  late bool _usesHands = ActionCheckCalculator.usesHands(
    widget.skill == null
        ? [widget.attribute1, widget.attribute2]
        : [widget.skill!.link1, widget.skill!.link2],
  );

  late final TextEditingController _rollController;
  late final TextEditingController _customModController;

  @override
  void initState() {
    super.initState();
    _secondAttribute = widget.attribute2;
    _rollController = TextEditingController();
    _customModController = TextEditingController(text: '0');

    final hasSpec =
        widget.skill?.specialisation != null &&
        widget.skill!.specialisation!.trim().isNotEmpty;
    _specialtyMatch = hasSpec
        ? SpecialtyMatch.applies
        : SpecialtyMatch.notSpecialized;
  }

  @override
  void dispose() {
    _rollController.dispose();
    _customModController.dispose();
    super.dispose();
  }

  String _formatDifficulty(ActionDifficulty diff) {
    final name = switch (diff) {
      ActionDifficulty.veryEasy => 'Very Easy',
      ActionDifficulty.easy => 'Easy',
      ActionDifficulty.average => 'Average',
      ActionDifficulty.difficult => 'Difficult',
      ActionDifficulty.veryDifficult => 'Very Difficult',
      ActionDifficulty.extremelyDifficult => 'Extremely Difficult',
    };
    final sign = diff.modifier >= 0 ? '+' : '';
    return '$name ($sign${diff.modifier})';
  }

  String _formatCondition(ActionCondition cond) {
    final name = switch (cond) {
      ActionCondition.good => 'Good',
      ActionCondition.normal => 'Normal',
      ActionCondition.poor => 'Poor',
      ActionCondition.bad => 'Bad',
    };
    final sign = cond.modifier >= 0 ? '+' : '';
    return '$name ($sign${cond.modifier})';
  }

  String _formatSigned(int value) => value >= 0 ? '+$value' : '$value';

  void _setNaturalRoll(int? value) {
    setState(() {
      _bonusDice = const [];
      if (value == null) {
        _naturalRoll = null;
      } else {
        final clamped = value.clamp(2, 12);
        _naturalRoll = clamped;
        if (_rollController.text != clamped.toString()) {
          _rollController.text = clamped.toString();
          _rollController.selection = TextSelection.collapsed(
            offset: _rollController.text.length,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final persons = ref.watch(personsNotifierProvider);
    if (widget.personIndex < 0 || widget.personIndex >= persons.length) {
      return const SizedBox.shrink();
    }

    final Person person = persons[widget.personIndex];
    final int edgScore = ActionCheckCalculator.getAttributeScore(person, 'EDG');
    final int availableEdge = max(0, edgScore - person.condition.burnedEdge);

    if (_edgeBeforeRoll > availableEdge) {
      _edgeBeforeRoll = availableEdge;
    }
    if (_edgeAfterRoll > availableEdge) {
      _edgeAfterRoll = availableEdge;
    }

    final bool isTrainedSkill =
        widget.skill != null && widget.skill!.skillLevel != null;
    final bool hasSpecialty =
        isTrainedSkill &&
        widget.skill!.specialisation != null &&
        widget.skill!.specialisation!.trim().isNotEmpty;

    final gearOptions = widget.skill == null
        ? const <EquipmentItem>[]
        : EquipmentRules.bonusItems(person, widget.skill!);
    if (!gearOptions.contains(_gear)) _gear = null;

    final ActionCheckSetup setup = widget.skill != null
        ? ActionCheckCalculator.createSkillCheck(
            person: person,
            skill: widget.skill!,
            isTrained: isTrainedSkill,
            specialtyMatch: hasSpecialty
                ? _specialtyMatch
                : SpecialtyMatch.notSpecialized,
            difficulty: _difficulty,
            condition: _condition,
            edgeBurnedBeforeRoll: _edgeBeforeRoll,
            customModifier: _customModifier,
            woundedHands: _usesHands,
            equipment: _gear == null
                ? null
                : (_gear!.name, _gear!.skillBonus!),
          )
        : ActionCheckCalculator.createAttributeCheck(
            person: person,
            attribute1: widget.attribute1!,
            attribute2: _secondAttribute,
            difficulty: _difficulty,
            condition: _condition,
            edgeBurnedBeforeRoll: _edgeBeforeRoll,
            customModifier: _customModifier,
            woundedHands: _usesHands,
          );

    final ActionCheckResult? result =
        (_naturalRoll != null && _naturalRoll! >= 2 && _naturalRoll! <= 12)
        ? ActionCheckCalculator.evaluateActionRoll(
            setup: setup,
            naturalRoll: _naturalRoll! + BonusDice.sum(_bonusDice),
            edgeBurnedAfterRoll: _edgeBeforeRoll == 0 ? _edgeAfterRoll : 0,
          )
        : null;

    final int totalEdgeBurned =
        _edgeBeforeRoll + (_edgeBeforeRoll == 0 ? _edgeAfterRoll : 0);

    return AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(
              setup.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Chip(
            label: Text(
              'Edge: $availableEdge / $edgScore',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, minWidth: 320),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 185,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 5, child: _buildSummaryCard(setup)),
                    const SizedBox(width: 10),
                    Expanded(flex: 5, child: _buildBreakdownCard(setup)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _buildModifiersSection(
                hasSpecialty: hasSpecialty,
                availableEdge: availableEdge,
              ),
              if (CombatCalculator.handArmInjuryModifier(
                    person,
                    offhand: false,
                  ) !=
                  0)
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Uses arms or hands: wounds count'),
                  value: _usesHands,
                  onChanged: (value) => setState(() => _usesHands = value),
                ),
              if (gearOptions.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Gear, one item per check:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final item in gearOptions)
                      ChoiceChip(
                        label: Text(
                          '${item.name} (${_formatSigned(item.skillBonus!)})',
                        ),
                        selected: item == _gear,
                        selectedColor: Colors.amber,
                        onSelected: (selected) =>
                            setState(() => _gear = selected ? item : null),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _buildRollInputSection(availableEdge: availableEdge),
              if (result != null) ...[
                const SizedBox(height: 12),
                _buildResultCard(result),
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
        if (totalEdgeBurned > 0)
          ElevatedButton(
            key: const Key('action_check_commit_edge'),
            onPressed: () {
              ref
                  .read(personsNotifierProvider.notifier)
                  .burnEdge(widget.personIndex, totalEdgeBurned);
              Navigator.of(context).pop();
            },
            child: Text('Commit Edge ($totalEdgeBurned) & Close'),
          ),
      ],
    );
  }

  Widget _buildSummaryCard(ActionCheckSetup setup) {
    final int needed = setup.minimumDiceRollNeeded;
    final String needHeadline = needed > 12
        ? 'Need 12 + Bonus!'
        : 'Need $needed+ on 2D6';

    return Card(
      color: Colors.amber.shade50,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.amber.shade700, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  needHeadline,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'TN ${setup.targetNumber}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Text(
              needed > 12
                  ? 'Requires a natural 12 (Stunning Success) plus exploding 1D6.'
                  : 'Roll 2D6 (${_formatSigned(setup.totalModifier)}) against TN ${setup.targetNumber}.',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownCard(ActionCheckSetup setup) {
    final entries = setup.modifierBreakdown.entries.toList();

    return Card(
      key: const Key('action_check_breakdown'),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Colors.black26),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Modifier Breakdown',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Net: ${_formatSigned(setup.totalModifier)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const Divider(height: 10),
            Expanded(
              child: entries.isEmpty
                  ? const Center(
                      child: Text(
                        'No modifiers (+0)',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1.5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Text(
                                  _formatSigned(entry.value),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModifiersSection({
    required bool hasSpecialty,
    required int availableEdge,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<ActionDifficulty>(
                isExpanded: true,
                initialValue: _difficulty,
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: 'Difficulty',
                  border: OutlineInputBorder(),
                ),
                items: ActionDifficulty.values.map((diff) {
                  return DropdownMenuItem(
                    value: diff,
                    child: Text(
                      _formatDifficulty(diff),
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _difficulty = val);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<ActionCondition>(
                isExpanded: true,
                initialValue: _condition,
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: 'Conditions',
                  border: OutlineInputBorder(),
                ),
                items: ActionCondition.values.map((cond) {
                  return DropdownMenuItem(
                    value: cond,
                    child: Text(
                      _formatCondition(cond),
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _condition = val);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (hasSpecialty)
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<SpecialtyMatch>(
                  isExpanded: true,
                  initialValue: _specialtyMatch,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Specialty (${widget.skill!.specialisation})',
                    border: const OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: SpecialtyMatch.applies,
                      child: Text(
                        'Applies (+1)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    DropdownMenuItem(
                      value: SpecialtyMatch.doesNotApply,
                      child: Text(
                        'Does Not Apply (-1)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _specialtyMatch = val);
                  },
                ),
              ),
            if (widget.skill == null)
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: _secondAttribute,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: '2nd Attribute (Double Check)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text(
                        'None (Single Check, TN 12)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    ..._allAttributes.map(
                      (attr) => DropdownMenuItem<String?>(
                        value: attr,
                        child: Text(
                          '$attr (Double Check, TN 18)',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _secondAttribute = val),
                ),
              ),
            if (hasSpecialty || widget.skill == null) const SizedBox(width: 10),
            Expanded(
              flex: 1,
              child: TextField(
                controller: _customModController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  labelText: 'GM / Other Mod',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  setState(() {
                    _customModifier = int.tryParse(val) ?? 0;
                  });
                },
              ),
            ),
          ],
        ),
        if (availableEdge > 0) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Burn Edge Before Roll (+2/pt):',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Decrease Edge',
                icon: const Icon(Icons.remove_circle_outline, size: 20),
                onPressed: _edgeBeforeRoll > 0
                    ? () => setState(() => _edgeBeforeRoll--)
                    : null,
              ),
              Text(
                '$_edgeBeforeRoll',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                tooltip: 'Increase Edge',
                icon: const Icon(Icons.add_circle_outline, size: 20),
                onPressed: _edgeBeforeRoll < availableEdge
                    ? () => setState(() {
                        _edgeBeforeRoll++;
                        _edgeAfterRoll = 0;
                      })
                    : null,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildRollInputSection({required int availableEdge}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'You rolled:',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 90,
              child: TextField(
                key: const Key('action_check_natural_roll'),
                controller: _rollController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: '2–12',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  if (val.isEmpty) {
                    _setNaturalRoll(null);
                    return;
                  }
                  final parsed = int.tryParse(val);
                  if (parsed != null && parsed >= 2 && parsed <= 12) {
                    setState(() {
                      _naturalRoll = parsed;
                      _bonusDice = const [];
                    });
                  }
                },
              ),
            ),
            if (_naturalRoll != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  _rollController.clear();
                  _setNaturalRoll(null);
                },
                child: const Text('Clear'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(11, (index) {
            final int rollValue = index + 2; // 2 through 12
            final bool isSelected = _naturalRoll == rollValue;
            return SizedBox(
              width: 42,
              height: 36,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: isSelected ? Colors.amber : null,
                  foregroundColor: Colors.black87,
                  side: BorderSide(
                    color: isSelected ? Colors.black87 : Colors.black26,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                onPressed: () => _setNaturalRoll(rollValue),
                child: Text(
                  '$rollValue',
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          }),
        ),
        if (_naturalRoll == 12)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: BonusDiceRow(
              keyPrefix: 'action_bonus',
              dice: _bonusDice,
              onChanged: (dice) => setState(() => _bonusDice = dice),
            ),
          ),
        if (_naturalRoll != null &&
            _edgeBeforeRoll == 0 &&
            availableEdge > 0) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Burn Edge After Roll (+1/pt):',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Decrease Edge',
                icon: const Icon(Icons.remove_circle_outline, size: 20),
                onPressed: _edgeAfterRoll > 0
                    ? () => setState(() => _edgeAfterRoll--)
                    : null,
              ),
              Text(
                '$_edgeAfterRoll',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                tooltip: 'Increase Edge',
                icon: const Icon(Icons.add_circle_outline, size: 20),
                onPressed: _edgeAfterRoll < availableEdge
                    ? () => setState(() => _edgeAfterRoll++)
                    : null,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildResultCard(ActionCheckResult result) {
    final Color statusColor = result.isSuccess
        ? Colors.green.shade800
        : Colors.red.shade800;
    final String marginText = result.isFumble
        ? 'FUMBLE'
        : result.isSuccess
        ? 'SUCCESS (MoS +${result.margin})'
        : 'FAILURE (MoF ${result.margin})';

    return Card(
      color: result.isSuccess ? Colors.green.shade50 : Colors.red.shade50,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: statusColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              marginText,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Modified Roll: ${result.modifiedRoll}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text(result.qualityLabel, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
