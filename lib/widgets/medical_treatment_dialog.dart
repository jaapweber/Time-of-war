// ignore_for_file: file_names

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/skills.dart';
import '../models/person.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../services/condition_rules.dart';
import '../services/equipment_rules.dart';
import '../data/equipment.dart';

enum MedicalProcedure { stopBleeding, stabilize, surgery, fieldStim }

enum MedicalEquipmentType {
  none,
  medicalKit,
  advancedMedicalKit,
  fieldSurgicalKit,
  hospitalFacility,
}

enum FieldStimType { none, stimpatch, clanStimpatch, medipack, clanLssu }

class MedicalTreatmentDialog extends ConsumerStatefulWidget {
  final int patientIndex;
  final MedicalProcedure initialProcedure;

  const MedicalTreatmentDialog({
    required this.patientIndex,
    this.initialProcedure = MedicalProcedure.stopBleeding,
    super.key,
  });

  @override
  ConsumerState<MedicalTreatmentDialog> createState() =>
      _MedicalTreatmentDialogState();
}

class _MedicalTreatmentDialogState
    extends ConsumerState<MedicalTreatmentDialog> {
  late MedicalProcedure _procedure;
  late int _medicIndex;
  MedicalEquipmentType _equipment = MedicalEquipmentType.medicalKit;
  FieldStimType _stimType = FieldStimType.stimpatch;

  bool _useMedipatch = false;
  bool _usePlastiflesh = false;
  bool _usePreservingSleeve = false;
  bool _usePortableMonitor = false;
  bool _useLifeSupportUnit = false;
  bool _outOfCombat = false;
  bool _hasSpecificWounds = false;
  bool _inadequateHospital = true;
  int _gmModifier = 0;
  int? _selectedRoll;

  /// The kit or dose this treatment uses up: owner and place in the inventory.
  (int owner, int item)? _supply;
  String _surgicalTarget = 'General Specific Wound';

  @override
  void initState() {
    super.initState();
    _procedure = widget.initialProcedure;
    final persons = ref.read(personsNotifierProvider);
    final patient = persons[widget.patientIndex];
    final wounds = patient.condition.wounds ?? const [];

    _hasSpecificWounds =
        wounds.isNotEmpty ||
        patient.condition.poorVision ||
        patient.condition.poorHearing;

    if (patient.condition.poorVision) {
      _surgicalTarget = 'Poor Vision';
    } else if (patient.condition.poorHearing) {
      _surgicalTarget = 'Poor Hearing';
    } else if (wounds.isNotEmpty) {
      _surgicalTarget = wounds.first;
    }

    _medicIndex = persons.length > 1
        ? (widget.patientIndex == 0 ? 1 : 0)
        : widget.patientIndex;

    if (_procedure == MedicalProcedure.surgery) {
      _equipment = MedicalEquipmentType.fieldSurgicalKit;
    }
    _supply = _supplies(
      persons,
    ).where((s) => !EquipmentRules.isEmpty(s.$2)).firstOrNull?.$1;
  }

  /// Medical items with a number of uses, of the medic and the patient.
  List<((int, int), EquipmentItem)> _supplies(List<Person> persons) => [
    for (final owner in {_medicIndex, widget.patientIndex})
      for (final (index, item) in persons[owner].equipment.indexed)
        if (item.category == 'Medical' && item.remainingUses != null)
          ((owner, index), item),
  ];

  List<String> _availableSurgicalTargets(Person patient) {
    final targets = <String>[
      if (patient.condition.poorVision) 'Poor Vision',
      if (patient.condition.poorHearing) 'Poor Hearing',
      ...(patient.condition.wounds ?? const <String>[]),
    ];
    if (targets.isEmpty) {
      targets.add('General Specific Wound');
    }
    return targets.toSet().toList();
  }

  int _medicSkillAndAttrModifier(Person medic, String skillName) {
    final skillData = findSkillFromData(skillName);
    final skillIdx = medic.skills.indexWhere((s) => s.skillName == skillName);
    if (skillIdx == -1 || medic.skills[skillIdx].skillLevel == null) {
      return CombatCalculator.untrainedSkillRoll(skillData, medic).rollModifier;
    }
    final level = medic.skills[skillIdx].skillLevel!;
    final link1 = CombatCalculator.attributeModifier(medic, skillData.link1);
    final link2 = skillData.link2 != null
        ? CombatCalculator.attributeModifier(medic, skillData.link2!)
        : 0;
    final medicFatigue = CombatCalculator.fatigueModifier(medic);
    final medicHandMod = CombatCalculator.handArmInjuryModifier(
      medic,
      offhand: false,
    );
    return level + link1 + link2 + medicFatigue + medicHandMod;
  }

  int _equipmentModifier() {
    if (_procedure == MedicalProcedure.surgery) {
      int mod = 0;
      if (_equipment == MedicalEquipmentType.fieldSurgicalKit) mod += 1;
      if (_usePreservingSleeve) mod += 1;
      return mod;
    }

    int mod = 0;
    switch (_equipment) {
      case MedicalEquipmentType.medicalKit:
        mod += 1;
      case MedicalEquipmentType.advancedMedicalKit:
      case MedicalEquipmentType.fieldSurgicalKit:
      case MedicalEquipmentType.hospitalFacility:
        mod += 2;
      case MedicalEquipmentType.none:
        break;
    }
    if (_useMedipatch) mod += 1; // Max +1 even if multiple used
    if (_usePreservingSleeve) mod += 1;
    // Page 313: Portable Medical Monitor +1 (+2 when used with Life-Support Unit)
    if (_usePortableMonitor) {
      mod += _useLifeSupportUnit ? 2 : 1;
    }
    return mod;
  }

  int _surgeryHours(Person medic, Person patient) {
    final skillIdx = medic.skills.indexWhere((s) => s.skillName == 'Surgery');
    final surgeryLevel = (skillIdx != -1
        ? (medic.skills[skillIdx].skillLevel ?? 0)
        : 0);
    final patientInj = ConditionRules.injuryModifier(patient); // negative
    final specificMod = _hasSpecificWounds ? -2 : 0;
    // Page 193: 12 minus (surgeon skill + injury mod + specific wound mod), min 2h
    final baseHours = (12 - (surgeryLevel + patientInj + specificMod)).clamp(
      2,
      24,
    );
    final isFullHospital =
        _equipment == MedicalEquipmentType.hospitalFacility &&
        !_inadequateHospital;
    return isFullHospital ? baseHours : baseHours * 2;
  }

  String _surgeryOutcomeLabel(int mos) {
    if (mos >= 3) {
      return 'FULL RECOVERY (MoS +$mos):$_surgicalTarget will be erased once all damage is healed.';
    }
    if (mos >= 0) {
      return 'PARTIAL RECOVERY (MoS +$mos): Minor lasting effect (-1 TP trait or -1 DEX/RFL mod) once healed.';
    }
    if (mos >= -2) {
      return 'LIMITED FUNCTIONALITY (MoF ${mos.abs()}): Significant lasting effect (-2 TP trait or -2 DEX/RFL mod).';
    }
    if (mos >= -5) {
      return 'PERMANENT EFFECT (MoF ${mos.abs()}): Permanent -3 TP trait / Lost Limb; stabilizes wound for healing.';
    }
    return 'SURGICAL COMPLICATION (MoF ${mos.abs()}): Patient suffers +1D6 bleeding damage! Repeat Surgery Check immediately.';
  }

  void _applyStimEffect(PersonsNotifier notifier, Person patient) {
    final currentFatigue = patient.condition.fatigue;
    switch (_stimType) {
      case FieldStimType.stimpatch:
        final newFatigue = max(currentFatigue - 2, 0);
        notifier.fatiguePerson(
          newFatigue - currentFatigue,
          widget.patientIndex,
          applyTraits: false,
        );
      case FieldStimType.clanStimpatch:
        final newFatigue = max(currentFatigue - 3, 0);
        notifier.fatiguePerson(
          newFatigue - currentFatigue,
          widget.patientIndex,
          applyTraits: false,
        );
        if (patient.condition.stunned) {
          notifier.toggleStun(widget.patientIndex);
        }
      case FieldStimType.medipack:
        final newFatigue = max(currentFatigue - 2, 0);
        notifier.fatiguePerson(
          newFatigue - currentFatigue,
          widget.patientIndex,
          applyTraits: false,
        );
        if (patient.condition.stunned) {
          notifier.toggleStun(widget.patientIndex);
        }
      case FieldStimType.clanLssu:
        final newFatigue = max(currentFatigue - 3, 0);
        notifier.fatiguePerson(
          newFatigue - currentFatigue,
          widget.patientIndex,
          applyTraits: false,
        );
        if (patient.condition.stunned) {
          notifier.toggleStun(widget.patientIndex);
        }
      case FieldStimType.none:
        break;
    }
  }

  void _resolveSurgeryOutcome(
    PersonsNotifier notifier,
    Person patient,
    int effectiveMos,
  ) {
    if (_surgicalTarget == 'Poor Hearing' && patient.condition.poorHearing) {
      if (effectiveMos >= 3) {
        notifier.setTemporaryPoorHearing(widget.patientIndex, false);
      } else if (effectiveMos >= 0) {
        notifier.setPoorHearing(widget.patientIndex, traitPoints: -1);
      } else if (effectiveMos >= -2) {
        notifier.setPoorHearing(widget.patientIndex, traitPoints: -2);
      } else if (effectiveMos >= -5) {
        notifier.setPoorHearing(widget.patientIndex, traitPoints: -3);
      }
      return;
    }

    if (_surgicalTarget == 'Poor Vision' && patient.condition.poorVision) {
      if (effectiveMos >= 3) {
        notifier.setTemporaryPoorVision(widget.patientIndex, false);
      } else if (effectiveMos >= 0) {
        notifier.setPoorVision(widget.patientIndex, traitPoints: -1);
      } else if (effectiveMos >= -2) {
        notifier.setPoorVision(widget.patientIndex, traitPoints: -2);
      } else if (effectiveMos >= -5) {
        notifier.setPoorVision(widget.patientIndex, traitPoints: -3);
      }
      return;
    }

    if (effectiveMos >= 3 &&
        (patient.condition.wounds ?? const <String>[]).contains(
          _surgicalTarget,
        )) {
      notifier.healWound(widget.patientIndex, _surgicalTarget);
    }
  }

  @override
  Widget build(BuildContext context) {
    final persons = ref.watch(personsNotifierProvider);
    final patient = persons[widget.patientIndex];
    final medic = persons[_medicIndex];
    final supplies = _supplies(persons);

    final bool isSurgery = _procedure == MedicalProcedure.surgery;
    final bool isFieldStim = _procedure == MedicalProcedure.fieldStim;

    final surgicalTargets = _availableSurgicalTargets(patient);
    final activeSurgicalTarget = surgicalTargets.contains(_surgicalTarget)
        ? _surgicalTarget
        : surgicalTargets.first;

    final skillName = isSurgery ? 'Surgery' : 'MedTech';
    final skillData = findSkillFromData(skillName);
    final skillIdx = medic.skills.indexWhere((s) => s.skillName == skillName);
    final bool isUntrained =
        skillIdx == -1 || medic.skills[skillIdx].skillLevel == null;
    final int targetNumber = isUntrained
        ? CombatCalculator.untrainedSkillRoll(skillData, medic).targetNumber
        : skillData.targetNumber;

    final int medicMod = _medicSkillAndAttrModifier(medic, skillName);
    final int patientInjuryMod = ConditionRules.injuryModifier(patient);
    final int equipMod = _equipmentModifier();
    final int outOfCombatMod =
        (_procedure == MedicalProcedure.stabilize && _outOfCombat) ? 2 : 0;
    final int specificWoundMod =
        ((_procedure == MedicalProcedure.stabilize || isSurgery) &&
            _hasSpecificWounds)
        ? -2
        : 0;
    final int facilityMod = (isSurgery && _inadequateHospital) ? -2 : 0;

    final int netModifier =
        medicMod +
        patientInjuryMod +
        equipMod +
        outOfCombatMod +
        specificWoundMod +
        facilityMod +
        _gmModifier;

    final int needRoll = (targetNumber - netModifier).clamp(3, 13);
    final bool autoStopsBleeding =
        _procedure == MedicalProcedure.stopBleeding &&
        (_usePlastiflesh || _useLifeSupportUnit);

    final int? totalRoll = _selectedRoll != null
        ? _selectedRoll! + netModifier
        : null;
    final int? margin = totalRoll != null ? totalRoll - targetNumber : null;
    final int effectiveMos = _selectedRoll == 2 ? -6 : (margin ?? 0);
    final bool passed =
        _selectedRoll != null && _selectedRoll != 2 && (margin ?? -1) >= 0;

    return AlertDialog(
      title: Text('Medical Treatment: ${patient.name}'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Procedure Selector
              SegmentedButton<MedicalProcedure>(
                segments: const [
                  ButtonSegment(
                    value: MedicalProcedure.stopBleeding,
                    label: Text('Stop Bleed'),
                  ),
                  ButtonSegment(
                    value: MedicalProcedure.stabilize,
                    label: Text('Stabilize'),
                  ),
                  ButtonSegment(
                    value: MedicalProcedure.surgery,
                    label: Text('Surgery'),
                  ),
                  ButtonSegment(
                    value: MedicalProcedure.fieldStim,
                    label: Text('Stims/Medipack'),
                  ),
                ],
                selected: {_procedure},
                onSelectionChanged: (selection) {
                  setState(() {
                    _procedure = selection.first;
                    _selectedRoll = null;
                    if (_procedure == MedicalProcedure.surgery &&
                        (_equipment == MedicalEquipmentType.none ||
                            _equipment == MedicalEquipmentType.medicalKit ||
                            _equipment ==
                                MedicalEquipmentType.advancedMedicalKit)) {
                      _equipment = MedicalEquipmentType.fieldSurgicalKit;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),

              if (supplies.isNotEmpty) ...[
                DropdownButtonFormField<(int, int)?>(
                  key: ValueKey('supply_$_medicIndex'),
                  isExpanded: true,
                  initialValue: _supply,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Use up one from the inventory',
                  ),
                  items: [
                    const DropdownMenuItem(child: Text('Nothing')),
                    for (final (place, item) in supplies)
                      DropdownMenuItem(
                        value: place,
                        enabled: !EquipmentRules.isEmpty(item),
                        child: Text(
                          '${item.name} (${persons[place.$1].name}), '
                          '${EquipmentRules.isEmpty(item) ? 'empty' : '${item.remainingUses} left'}',
                          overflow: TextOverflow.ellipsis,
                          style: EquipmentRules.isEmpty(item)
                              ? const TextStyle(color: Colors.black38)
                              : null,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _supply = value),
                ),
                const SizedBox(height: 12),
              ],

              if (isFieldStim) ...[
                DropdownButtonFormField<FieldStimType>(
                  isExpanded: true,
                  initialValue: _stimType,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Select Stimpatch / Medipack (p. 313)',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: FieldStimType.stimpatch,
                      child: Text(
                        'Stimpatch (-2 Fatigue, +1 Knockout, Drug Str 3)',
                      ),
                    ),
                    DropdownMenuItem(
                      value: FieldStimType.clanStimpatch,
                      child: Text(
                        'Clan Stimpatch (-3 Fatigue, Negate Stun, +2 Knockout, Drug Str 4)',
                      ),
                    ),
                    DropdownMenuItem(
                      value: FieldStimType.medipack,
                      child: Text(
                        'Medipack (-2 Fatigue, Negate Stun, +1 Injury Mod 15m, Drug Str 2)',
                      ),
                    ),
                    DropdownMenuItem(
                      value: FieldStimType.clanLssu,
                      child: Text(
                        'Clan LSSU (-3 Fatigue, Negate Stun, +2 Injury Mod 15m, Drug Str 3)',
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _stimType = val);
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'Note: Multiple doses do not stack; roll BOD + WIL check vs. Drug Strength when effects wear off (p. 321).',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ] else ...[
                // 2. Specific Surgical Injury Selector (p. 193: 1 injury per Surgery check)
                if (isSurgery) ...[
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: activeSurgicalTarget,
                    decoration: const InputDecoration(
                      isDense: true,
                      labelText: 'Specific Injury Being Treated (1 per Surgery)',
                    ),
                    items: [
                      for (final target in surgicalTargets)
                        DropdownMenuItem<String>(
                          value: target,
                          child: Text(target),
                        ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _surgicalTarget = val;
                          _selectedRoll = null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                ],

                // 3. Medic / Surgeon Picker
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _medicIndex,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: isSurgery
                        ? 'Attending Surgeon (Surgery Skill)'
                        : 'Attending Medic (MedTech Skill)',
                  ),
                  items: [
                    for (int i = 0; i < persons.length; i++)
                      DropdownMenuItem<int>(
                        value: i,
                        child: Text(
                          i == widget.patientIndex
                              ? '${persons[i].name} (Self-Treatment)'
                              : (persons[i].name ?? 'Unnamed'),
                        ),
                      ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _medicIndex = val;
                        _supply = null;
                        _selectedRoll = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),

                // 4. Medical Equipment Selector
                DropdownButtonFormField<MedicalEquipmentType>(
                  isExpanded: true,
                  initialValue: _equipment,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Primary Medical Kit / Facility (p. 313)',
                  ),
                  items: [
                    if (!isSurgery) ...[
                      const DropdownMenuItem(
                        value: MedicalEquipmentType.none,
                        child: Text('None / Improvised (+0)'),
                      ),
                      const DropdownMenuItem(
                        value: MedicalEquipmentType.medicalKit,
                        child: Text('Medical Kit — 1 use (+1 MedTech)'),
                      ),
                      const DropdownMenuItem(
                        value: MedicalEquipmentType.advancedMedicalKit,
                        child: Text(
                          'Advanced Medical Kit — 4 uses (+2 MedTech)',
                        ),
                      ),
                    ],
                    const DropdownMenuItem(
                      value: MedicalEquipmentType.fieldSurgicalKit,
                      child: Text(
                        'Field Surgical Kit — 2 uses (+2 MedTech, +1 Surgery)',
                      ),
                    ),
                    const DropdownMenuItem(
                      value: MedicalEquipmentType.hospitalFacility,
                      child: Text(
                        'Hospital / Surgical Bay (+2 MedTech, +0 Surgery)',
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _equipment = val;
                        if (val == MedicalEquipmentType.hospitalFacility) {
                          _inadequateHospital = false;
                        } else if (val ==
                            MedicalEquipmentType.fieldSurgicalKit) {
                          _inadequateHospital = true;
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),

                // 5. Consumables, Monitoring & Situational Toggles
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (!isSurgery) ...[
                      FilterChip(
                        label: const Text('Medipatch (+1 max)'),
                        selected: _useMedipatch,
                        onSelected: (v) => setState(() => _useMedipatch = v),
                      ),
                      FilterChip(
                        label: const Text(
                          'Plastiflesh Bandage (Stops 1 bleed)',
                        ),
                        selected: _usePlastiflesh,
                        onSelected: (v) => setState(() => _usePlastiflesh = v),
                      ),
                      FilterChip(
                        label: const Text('Portable Medical Monitor (+1)'),
                        selected: _usePortableMonitor,
                        onSelected: (v) => setState(() {
                          _usePortableMonitor = v;
                          if (!v) _useLifeSupportUnit = false;
                        }),
                      ),
                      if (_usePortableMonitor)
                        FilterChip(
                          label: const Text('+ Life-Support Unit (+2 total)'),
                          selected: _useLifeSupportUnit,
                          onSelected: (v) =>
                              setState(() => _useLifeSupportUnit = v),
                        ),
                    ],
                    FilterChip(
                      label: const Text('Preserving Sleeve (+1 limb)'),
                      selected: _usePreservingSleeve,
                      onSelected: (v) =>
                          setState(() => _usePreservingSleeve = v),
                    ),
                    if (_procedure == MedicalProcedure.stabilize)
                      FilterChip(
                        label: const Text('Out of Combat (+2)'),
                        selected: _outOfCombat,
                        onSelected: (v) => setState(() => _outOfCombat = v),
                      ),
                    if (_procedure == MedicalProcedure.stabilize || isSurgery)
                      FilterChip(
                        label: const Text('Specific Wounds (-2)'),
                        selected: _hasSpecificWounds,
                        onSelected: (v) =>
                            setState(() => _hasSpecificWounds = v),
                      ),
                    if (isSurgery)
                      FilterChip(
                        label: const Text(
                          'Field / Inadequate Facility (-2, ×2 hrs)',
                        ),
                        selected: _inadequateHospital,
                        onSelected: (v) =>
                            setState(() => _inadequateHospital = v),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('GM / Condition Mod: '),
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18),
                      onPressed: _gmModifier > -10
                          ? () => setState(() => _gmModifier--)
                          : null,
                    ),
                    Text(
                      '${_gmModifier >= 0 ? '+' : ''}$_gmModifier',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18),
                      onPressed: _gmModifier < 10
                          ? () => setState(() => _gmModifier++)
                          : null,
                    ),
                  ],
                ),
                const Divider(),

                if (autoStopsBleeding)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Text(
                      _useLifeSupportUnit
                          ? 'Life-Support Unit active: Stops all continuous damage effects immediately and allows critical transport (-20% healing time).'
                          : 'Plastiflesh Bandage applied: Stops 1 Bleeding effect immediately! (Roll MedTech below if also reducing healing time by 50%.)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  needRoll > 12
                      ? 'Need 12 + Edge/Bonus (TN $targetNumber)'
                      : 'Need $needRoll+ on 2D6',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (isSurgery)
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0, bottom: 6.0),
                    child: Text(
                      'Estimated Surgery Duration: ${_surgeryHours(medic, patient)} hours',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$skillName Modifier Breakdown (TN$targetNumber):',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '• ${medic.name}$skillName + Attrs/Condition: '
                        '${medicMod >= 0 ? '+$medicMod' : '$medicMod'}',
                      ),
                      Text(
                        '• ${patient.name} Base Injury Mod: '
                        '${patientInjuryMod >= 0 ? '+$patientInjuryMod' : '$patientInjuryMod'}',
                      ),
                      Text(
                        '• Equipment & Consumables: '
                        '${equipMod >= 0 ? '+$equipMod' : '$equipMod'}',
                      ),
                      if (!isSurgery && _usePortableMonitor)
                        Text(
                          '  (Includes Portable Medical Monitor${_useLifeSupportUnit ? ' + Life-Support Unit: +2' : ': +1'})',
                        ),
                      if (outOfCombatMod != 0)
                        const Text('• Out of Combat Stabilization: +2'),
                      if (specificWoundMod != 0)
                        const Text('• Specific Wound Effects: -2'),
                      if (facilityMod != 0)
                        const Text('• Inadequate Surgical Facility: -2'),
                      if (_gmModifier != 0)
                        Text(
                          '• GM Modifier: ${_gmModifier >= 0 ? '+$_gmModifier' : '$_gmModifier'}',
                        ),
                      Text(
                        '• Net Roll Modifier: '
                        '${netModifier >= 0 ? '+$netModifier' : '$netModifier'}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                const Text(
                  'Tap physical 2D6 roll:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (int roll = 2; roll <= 12; roll++)
                      SizedBox(
                        width: 40,
                        height: 36,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: _selectedRoll == roll
                                ? Colors.amber
                                : null,
                          ),
                          onPressed: () => setState(() => _selectedRoll = roll),
                          child: Text(
                            '$roll',
                            style: TextStyle(
                              fontWeight: _selectedRoll == roll
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (_selectedRoll != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Roll $_selectedRoll${netModifier >= 0 ? '+ $netModifier' : '-${netModifier.abs()}'} = $totalRoll vs TN$targetNumber',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isSurgery
                        ? _surgeryOutcomeLabel(effectiveMos)
                        : passed
                        ? (_procedure == MedicalProcedure.stopBleeding
                              ? 'SUCCESS (MoS +$margin): Bleeding stopped!'
                              : 'SUCCESS (MoS +$margin): Bleeding stopped & patient stabilized!')
                        : 'FAILED (MoF ${margin!.abs()}): Condition persists.',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: (isSurgery ? effectiveMos >= 0 : passed)
                          ? Colors.green.shade800
                          : Colors.red.shade800,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed:
              (!isFieldStim && _selectedRoll == null && !autoStopsBleeding)
              ? null
              : () {
                  final notifier = ref.read(personsNotifierProvider.notifier);
                  if (_supply case (final owner, final item)) {
                    notifier.consumeEquipmentUse(owner, item);
                  }
                  if (isFieldStim) {
                    _applyStimEffect(notifier, patient);
                    Navigator.of(context).pop();
                  } else if (!isSurgery) {
                    if (passed || autoStopsBleeding) {
                      notifier.passedBleedingCheck(widget.patientIndex);
                    }
                    Navigator.of(context).pop();
                  } else {
                    _surgicalTarget = activeSurgicalTarget;
                    _resolveSurgeryOutcome(notifier, patient, effectiveMos);
                    Navigator.of(context).pop();
                    if (effectiveMos <= -6 && mounted) {
                      notifier.failedBleedingCheck(widget.patientIndex);
                      _showSurgicalBleedingDamageDialog(
                        context,
                        widget.patientIndex,
                        notifier,
                      );
                    }
                  }
                },
          child: Text(isFieldStim ? 'Administer Dose' : 'Apply Result'),
        ),
      ],
    );
  }

  Future<void> _showSurgicalBleedingDamageDialog(
    BuildContext context,
    int patientIndex,
    PersonsNotifier notifier,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Surgical Complication (MoF 6+)'),
        content: const Text(
          'Roll 1D6 additional bleeding damage (Surgery Check must be repeated immediately):',
        ),
        actions: [
          for (int roll = 1; roll <= 6; roll++)
            TextButton(
              onPressed: () {
                notifier.damagePerson(roll, patientIndex, false);
                Navigator.of(dialogContext).pop();
              },
              child: Text('$roll'),
            ),
        ],
      ),
    );
  }
}