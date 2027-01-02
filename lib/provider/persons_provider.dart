// ignore_for_file: non_constant_identifier_names

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:flutter_riverpod/legacy.dart';

import '../models/armor.dart';
import '../models/condition.dart';
import '../models/person.dart';
import '../models/skills.dart';
import '../data/archetypes.dart';
import '../data/catalogue_sync.dart';
import '../data/skills.dart';
import '../models/traits.dart';
import '../models/weapon.dart';
import '../repositories/person_repository.dart';
import '../repositories/repository_exception.dart';
import '../services/combat_calculator.dart';
import '../services/condition_rules.dart';
import '../services/end_phase.dart';
import '../services/movement_rules.dart';
import '../services/weapon_rules.dart';
import '../models/continuous_effect.dart';
import '../data/equipment.dart';

class PersonsNotifier extends StateNotifier<List<Person>> {
  final PersonRepository _repository;

  /// Called when the saved characters cannot be read. They are then left alone
  /// and nothing is saved until [resetAllToDefaults].
  final void Function(String message)? onUnreadable;

  /// What the repository holds, to save only what changed.
  final Map<String, String> _saved = {};
  List<String> _savedOrder = [];
  bool _loaded = false;
  bool _unreadable = false;

  PersonsNotifier([PersonRepository? repository, this.onUnreadable])
    : _repository = repository ?? LocalPersonRepository(),
      super(_defaults()) {
    _loadSavedCharacters();
  }

  /// Fresh copies, so damage never changes the archetypes themselves.
  static List<Person> _defaults() => [
    for (final archetype in archetypes)
      syncWithCatalogue(
        Person.fromJson(jsonDecode(jsonEncode(archetype.toJson()))),
      ),
  ];

  Future<void> _loadSavedCharacters() async {
    try {
      final saved = await _repository.loadAll();
      if (!mounted) return;
      _loaded = true;
      if (saved == null) {
        await _replaceAll(state);
      } else {
        _remember(saved);
        state = saved.map(syncWithCatalogue).toList();
      }
    } on RepositoryException catch (error) {
      _unreadable = true;
      if (mounted) onUnreadable?.call(error.message);
    }
  }

  void _remember(List<Person> persons) {
    _saved
      ..clear()
      ..addAll({
        for (final person in persons) person.id: jsonEncode(person.toJson()),
      });
    _savedOrder = [for (final person in persons) person.id];
  }

  Future<void> _replaceAll(List<Person> persons) async {
    _remember(persons);
    await _repository.replaceAll(persons);
  }

  Future<void> _save() async {
    if (!_loaded || _unreadable) return;
    final current = {
      for (final person in state) person.id: jsonEncode(person.toJson()),
    };
    final order = [for (final person in state) person.id];
    final changed = [
      for (final person in state)
        if (_saved[person.id] != current[person.id]) person,
    ];
    final removed = [
      for (final id in _saved.keys)
        if (!current.containsKey(id)) id,
    ];
    final reordered = !listEquals(
      order,
      [
        for (final id in _savedOrder)
          if (current.containsKey(id)) id,
        for (final id in order)
          if (!_saved.containsKey(id)) id,
      ],
    );
    _saved
      ..clear()
      ..addAll(current);
    _savedOrder = order;

    for (final id in removed) {
      await _repository.delete(id);
    }
    for (final person in changed) {
      await _repository.save(person);
    }
    if (reordered) await _repository.saveOrder(order);
  }

  Future<void> resetAllToDefaults() async {
    final defaults = _defaults();
    _unreadable = false;
    _loaded = true;
    state = defaults;
    await _replaceAll(defaults);
  }

  /// Saves edits and keeps what follows from the attributes in step: hit
  /// points, movement, and Fatigue within its limit.
  void updatePerson(int personIndex, Person updatedPerson) {
    updatedPerson.condition.hitPoints = ConditionRules.damageCapacity(
      updatedPerson,
    );
    updatedPerson.movement = MovementRules.ratesFor(updatedPerson);
    _addFatigue(updatedPerson, 0);
    state = [...state]..[personIndex] = updatedPerson;
    _save();
  }

  /// Fatigue beyond the limit knocks out and turns into Standard damage
  /// (p. 179).
  void _addFatigue(Person person, int points) {
    final result = ConditionRules.addFatigue(person, points);
    person.condition.fatigue = result.fatigue;
    if (result.overflow > 0) {
      person.condition.unconscious = true;
      person.condition.damageReceived += result.overflow;
    }
  }

  void deletePerson(int personIndex) {
    final newState = [...state]..removeAt(personIndex);
    state = newState;
    _save();
  }

void addEquipment(int personIndex, EquipmentItem item) {
    final newState = [...state];
    final person = newState[personIndex];
    person.equipment = [...person.equipment, item.createInventoryCopy()];
    state = newState;
    _save();
  }

  void removeEquipment(int personIndex, int equipmentIndex) {
    final newState = [...state];
    final person = newState[personIndex];
    final updated = [...person.equipment];
    if (equipmentIndex >= 0 && equipmentIndex < updated.length) {
      updated.removeAt(equipmentIndex);
    }
    person.equipment = updated;
    state = newState;
    _save();
  }

  /// Takes one use from a kit or consumable. An empty item stays in the
  /// inventory, so it can be restocked.
  void consumeEquipmentUse(int personIndex, int equipmentIndex) {
    final item = state[personIndex].equipment[equipmentIndex];
    final left = item.remainingUses;
    if (left == null || left <= 0) return;
    item.remainingUses = left - 1;
    state = [...state];
    _save();
  }

  void restockEquipment(int personIndex, int equipmentIndex) {
    final item = state[personIndex].equipment[equipmentIndex];
    item.remainingUses = item.uses;
    state = [...state];
    _save();
  }

  int getAttributeScore(String attribute, Person person) {
    final index = person.attributes.indexWhere((a) => a.statName == attribute);
    return index != -1 ? person.attributes[index].statValue : 0;
  }

  int getAttributeModifier(String attribute, Person person) {
    return CombatCalculator.attributeModifier(person, attribute);
  }

  void burnEdge(int personIndex, int points) {
    if (personIndex < 0 || personIndex >= state.length) return;

    final newState = [...state];
    final person = newState[personIndex];
    final edgeIndex = person.attributes.indexWhere(
      (attribute) => attribute.statName == 'EDG',
    );
    final maxEdge = edgeIndex == -1
        ? 0
        : person.attributes[edgeIndex].statValue;
    final burned = person.condition.burnedEdge + (points > 0 ? points : 0);
    person.condition.burnedEdge = burned.clamp(0, maxEdge).toInt();

    state = newState;
    _save();
  }

  void recoverEdge(int personIndex, int points) {
    if (personIndex < 0 || personIndex >= state.length) return;

    final newState = [...state];
    final person = newState[personIndex];
    final remaining = person.condition.burnedEdge - (points > 0 ? points : 0);
    person.condition.burnedEdge = remaining < 0 ? 0 : remaining;

    state = newState;
    _save();
  }

  void setDefenderCover(
    int personIndex, {
    required String coverLevel,
    String? barrierId,
  }) {
    if (personIndex < 0 || personIndex >= state.length) return;
    final newState = [...state];
    newState[personIndex].coverLevel = coverLevel;
    newState[personIndex].activeBarrierId = barrierId;
    state = newState;
    _save();
  }

  void clearDefenderCover(int personIndex) {
    if (personIndex < 0 || personIndex >= state.length) return;
    final newState = [...state];
    newState[personIndex].coverLevel = 'none';
    newState[personIndex].activeBarrierId = null;
    state = newState;
    _save();
  }

  void consumeWeaponAmmo(int personIndex, int weaponIndex, int shotsUsed) {
    if (personIndex < 0 || personIndex >= state.length) return;
    final person = state[personIndex];
    if (weaponIndex < 0 || weaponIndex >= person.weapons.length) return;
    final weapon = person.weapons[weaponIndex];
    final left = WeaponRules.shotsLeft(weapon);
    if (left == null) return;
    final newState = [...state];
    newState[personIndex].weapons[weaponIndex].shots = max(
      0,
      left - max(0, shotsUsed),
    );
    state = newState;
    _save();
  }

  void swap(int first, int second) {
    List<Person> newState = [...state];
    final temp = newState[first];
    newState[first] = newState[second];
    newState[second] = temp;
    state = newState;
    _save();
  }

  void reorderByIds(String oldId, String newId) {
    final newState = [...state];
    final oldIdx = newState.indexWhere((p) => p.id == oldId);
    final newIdx = newState.indexWhere((p) => p.id == newId);
    if (oldIdx == -1 || newIdx == -1) return;
    final item = newState.removeAt(oldIdx);
    newState.insert(newIdx, item);
    state = newState;
    _save();
  }

  void addPerson(Person p) {
    List<Person> newState = [...state];
    newState.add(p);
    state = newState;
    _save();
  }

  int findSkillIndex(String skillName, int personIndex) {
    var person = state[personIndex];
    return person.skills.indexWhere(
      (element) => element.skillName == skillName,
    );
  }

  int findNavigationGroundIndex(int personIndex) {
    var person = state[personIndex];
    return person.skills.indexWhere(
      (element) =>
          element.skillName == 'Navigation' && element.subSkill == 'Ground',
    );
  }

  int findTacticsLandIndex(int personIndex) {
    var person = state[personIndex];
    return person.skills.indexWhere(
      (element) => element.skillName == 'Tactics' && element.subSkill == 'Land',
    );
  }

  void changeTNSkill({
    required int tn,
    required String skillName,
    required int personIndex,
  }) {
    List<Person> newState = [...state];
    int skillIndex;
    if (skillName == 'Tactics') {
      skillIndex = findTacticsLandIndex(personIndex);
    } else if (skillName == 'Navigation') {
      skillIndex = findNavigationGroundIndex(personIndex);
    } else {
      skillIndex = findSkillIndex(skillName, personIndex);
    }
    if (skillIndex != -1) {
      newState[personIndex].skills[skillIndex].targetNumber = tn;
    }
    state = newState;
    _save();
  }

  void addSubSkill(String subskill, String skillName, int personIndex) {
    List<Person> newState = [...state];
    int skillIndex = findSkillIndex(skillName, personIndex);
    if (skillIndex != -1) {
      newState[personIndex].skills[skillIndex].subSkill = subskill;
      state = newState;
      _save();
    }
  }

  void addSpecSkill(String spec, String skillName, int personIndex) {
    List<Person> newState = [...state];
    int skillIndex = findSkillIndex(skillName, personIndex);
    if (skillIndex != -1) {
      newState[personIndex].skills[skillIndex].specialisation = spec;
      state = newState;
      _save();
    }
  }

  void AddSkill({
    required String skill,
    required int personIndex,
    int? skillLevel,
    String? subskill,
    String? specialisation,
  }) {
    Skill newSkill = createSkillFromData(
      name: skill,
      skillLevel: skillLevel,
      subskill: subskill,
      spec: specialisation,
    );
    List<Person> newState = [...state];
    newState[personIndex].skills.add(newSkill);
    state = newState;
    _save();
  }

  void setBattleArmorOptions(
    int personIndex, {
    bool? exoskeleton,
    bool? extendedLifeSupport,
    bool? fireResistant,
  }) {
    final newState = [...state];
    final battleArmor = newState[personIndex].battleArmor;
    if (battleArmor == null) return;
    for (final piece in battleArmor.armor) {
      piece.exoskeleton = exoskeleton ?? piece.exoskeleton;
      piece.extendedLifeSupport =
          extendedLifeSupport ?? piece.extendedLifeSupport;
      piece.fireResistant = fireResistant ?? piece.fireResistant;
    }
    state = newState;
    _save();
  }

  void damageArmor(int personIndex, String location, int tacdamage) {
    List<Person> newState = [...state];
    String? targetName;
    if (location == 'Head') {
      targetName = 'Head';
    } else if (location == 'Chest' || location == 'Abdomen') {
      targetName = 'Chest';
    } else if (location == 'Left arm' || location == 'Left hand') {
      targetName = 'Left arm';
    } else if (location == 'Right arm' || location == 'Right hand') {
      targetName = 'Right arm';
    } else if (location == 'Left leg' || location == 'Left foot') {
      targetName = 'Left leg';
    } else if (location == 'Right leg' || location == 'Right foot') {
      targetName = 'Right leg';
    }

    if (targetName == null || newState[personIndex].battleArmor == null) return;

    int armorIndex = newState[personIndex].battleArmor!.armor.indexWhere(
      (element) => element.name == targetName,
    );
    if (armorIndex == -1) return;

    newState[personIndex].battleArmor!.armor[armorIndex].integrity = max(
      (newState[personIndex].battleArmor!.armor[armorIndex].integrity! -
          tacdamage),
      0,
    );
    state = newState;
    _save();
  }

  void degradeArmor(int personIndex, int armorIndex) {
    List<Person> newState = [...state];
    final armor = newState[personIndex].armor[armorIndex];
    armor.ballistic = max(armor.ballistic - 1, 0);
    armor.energy = max(armor.energy - 1, 0);
    armor.explosive = max(armor.explosive - 1, 0);
    armor.melee = max(armor.melee - 1, 0);
    state = newState;
    _save();
  }

  void addBarrier(int personIndex, Armor armor) {
    Armor newArmor = Armor(
      name: armor.name,
      melee: armor.melee,
      ballistic: armor.ballistic,
      energy: armor.energy,
      explosive: armor.explosive,
      type: armor.type,
      integrity: armor.integrity,
      head: armor.head,
      arms: armor.arms,
      hands: armor.hands,
      chest: armor.chest,
      legs: armor.legs,
      feet: armor.feet,
    );
    List<Person> newState = [...state];
    newState[personIndex].armor.insert(0, newArmor);
    state = newState;
    _save();
  }

  void updateBarrier(int personIndex, int armorIndex, int newIntegrity) {
    List<Person> newState = [...state];
    if (newState[personIndex].armor[armorIndex].type == 'Barrier') {
      newState[personIndex].armor[armorIndex].integrity = newIntegrity;
    }
    state = newState;
    _save();
  }

  void removeBarrier(int personIndex, int armorIndex) {
    List<Person> newState = [...state];
    if (newState[personIndex].armor[armorIndex].type == 'Barrier') {
      newState[personIndex].armor.removeAt(armorIndex);
    }
    state = newState;
    _save();
  }

  /// Standard damage from an attack: stuns and, unless [noFatigue], tires by 1
  /// (pp. 180, 184). A negative value corrects earlier damage.
  void damagePerson(int damage, int personIndex, bool noFatigue) {
    final person = state[personIndex];
    person.condition.damageReceived = max(
      person.condition.damageReceived + damage,
      0,
    );
    if (damage > 0) {
      if (!noFatigue) {
        _addFatigue(person, _fatigueWithTraits(person, 1));
        person.condition.unconsciousCheck = true;
      }
      _stun(person);
    }
    state = [...state];
    _save();
  }

  void _stun(Person person) {
    if (!ConditionRules.ignoresStun(person)) person.condition.stunned = true;
  }

  int _fatigueWithTraits(Person person, int points) {
    if (points <= 0) return points;
    if (ConditionRules.hasTrait(person, 'Glass Jaw')) return points * 2;
    if (ConditionRules.hasTrait(person, 'Toughness')) {
      return (points * 0.5).ceil();
    }
    return points;
  }

  bool addLeftHandModifier(int personIndex) {
    List<Person> newState = [...state];
    bool limbshattered = false;
    int handModifier = newState[personIndex].condition.leftHandModifier + 2;
    if (handModifier > 4) {
      limbshattered = true;
      handModifier = 6;
    } else {
      addWound(personIndex, 'LH');
    }
    newState[personIndex].condition.leftHandModifier = handModifier;
    state = newState;
    _save();
    return limbshattered;
  }

  bool addRightHandModifier(int personIndex) {
    List<Person> newState = [...state];
    bool limbshattered = false;
    int handModifier = newState[personIndex].condition.rightHandModifier + 2;
    if (handModifier > 4) {
      limbshattered = true;
      handModifier = 6;
    } else {
      addWound(personIndex, 'RH');
    }
    newState[personIndex].condition.rightHandModifier = handModifier;
    state = newState;
    _save();
    return limbshattered;
  }

  bool addRightArmModifier(int personIndex) {
    List<Person> newState = [...state];
    bool limbshattered = false;
    int modifier = newState[personIndex].condition.rightArmModifier + 1;
    if (modifier > 2) {
      limbshattered = true;
      modifier = 3;
    } else {
      addWound(personIndex, 'RA');
    }
    newState[personIndex].condition.rightArmModifier = modifier;
    state = newState;
    _save();
    return limbshattered;
  }

  bool addLeftArmModifier(int personIndex) {
    List<Person> newState = [...state];
    bool limbshattered = false;
    int modifier = newState[personIndex].condition.leftArmModifier + 1;
    if (modifier > 2) {
      limbshattered = true;
      modifier = 3;
    } else {
      addWound(personIndex, 'LA');
    }
    newState[personIndex].condition.leftArmModifier = modifier;
    state = newState;
    _save();
    return limbshattered;
  }

  void addWound(int personIndex, String wound) {
    List<Person> newState = [...state];
    const map = {
      'Left leg': 'LL',
      'Right leg': 'RL',
      'Left foot': 'LF',
      'Right foot': 'RF',
      'Chest': 'Ch',
      'Abdomen': 'Ab',
      'Head': 'He',
    };
    final value = map[wound] ?? wound;
    newState[personIndex].condition.wounds ??= [];
    newState[personIndex].condition.wounds!.add(value);
    state = newState;
    _save();
  }

 /// Inflicts temporary Head-hit sensory impairment (cleared by Full Heal or MoS +3 Surgery).
  void setTemporaryPoorHearing(int personIndex, bool value) {
    final newState = [...state];
    newState[personIndex].condition.poorHearing = value;
    state = newState;
    _save();
  }

  void setTemporaryPoorVision(int personIndex, bool value) {
    final newState = [...state];
    newState[personIndex].condition.poorVision = value;
    state = newState;
    _save();
  }

  /// Grants or updates the PERMANENT Poor Hearing trait (p. 193 Surgery outcomes: -1, -2, or -3 TP).
  void setPoorHearing(int personIndex, {int traitPoints = -3}) {
    final newState = [...state];
    final person = newState[personIndex];
    person.condition.poorHearing = false;
    final mutableTraits = [...person.traits];
    final existingIdx =
        mutableTraits.indexWhere((t) => t.traitName == 'Poor Hearing');
    if (existingIdx != -1) {
      mutableTraits[existingIdx] = Trait(
        traitName: 'Poor Hearing',
        traitValue: traitPoints,
      );
    } else {
      mutableTraits.add(
        Trait(traitName: 'Poor Hearing', traitValue: traitPoints),
      );
    }
    person.traits = mutableTraits;
    state = newState;
    _save();
  }

  /// Grants or updates the PERMANENT Poor Vision trait (p. 193 Surgery outcomes: -1, -2, or -3 TP).
  void setPoorVision(int personIndex, {int traitPoints = -3}) {
    final newState = [...state];
    final person = newState[personIndex];
    person.condition.poorVision = false; // Converted from temporary condition to permanent trait
    final mutableTraits = [...person.traits];
    final existingIdx = person.traits.indexWhere((t) => t.traitName == 'Poor Vision');
    if (existingIdx != -1) {
      mutableTraits[existingIdx] = Trait(
        traitName: 'Poor Vision',
        traitValue: traitPoints,
      );
    } else {
      mutableTraits.add(Trait(traitName: 'Poor Vision', traitValue: traitPoints));
    }
    person.traits = mutableTraits;
    state = newState;
    _save();
  }

  /// Set [applyTraits] to false when Glass Jaw and Toughness are already
  /// included in [damage], or for a correction by hand.
  void fatiguePerson(int damage, int personIndex, {bool applyTraits = true}) {
    final person = state[personIndex];
    _addFatigue(
      person,
      applyTraits ? _fatigueWithTraits(person, damage) : damage,
    );
    state = [...state];
    _save();
  }

  void healPerson(int heal, int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.damageReceived = max(
      newState[personIndex].condition.damageReceived - heal,
      0,
    );
    state = newState;
    _save();
  }

  void toggleUnconsciousCheck({required int personIndex, bool? value}) {
    List<Person> newState = [...state];
    newState[personIndex].condition.unconsciousCheck =
        value ?? !newState[personIndex].condition.unconsciousCheck;
    state = newState;
    _save();
  }

  void toggleKnockdown(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.prone =
        !newState[personIndex].condition.prone;
    state = newState;
    _save();
  }

  /// The character falls and is stunned (p. 192).
  void failedKnockdownCheck(int personIndex) {
    final person = state[personIndex];
    person.condition.prone = true;
    _stun(person);
    state = [...state];
    _save();
  }

  /// Flags a Knockdown Check that still has to be rolled.
  void setKnockdownCheck(int personIndex, bool value) {
    state[personIndex].condition.knockDownCheck = value;
    state = [...state];
    _save();
  }

  /// Flags a Bleeding Check that still has to be rolled.
  void setBleedingCheck(int personIndex, bool value) {
    state[personIndex].condition.bleedingCheck = value;
    state = [...state];
    _save();
  }

  void toggleStun(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.stunned =
        !newState[personIndex].condition.stunned;
    state = newState;
    _save();
  }

  /// Any damage or Fatigue from an attack stuns (p. 184).
  void stunPerson(int personIndex) {
    _stun(state[personIndex]);
    state = [...state];
    _save();
  }

  void addWeapon(int personIndex, Weapon weapon) {
    final person = state[personIndex];
    person.weapons = [...person.weapons, weapon];
    state = [...state];
    _save();
  }

  /// Picks a level by hand, or with `null` goes back to the carried weight.
  void setEncumbrance(int personIndex, Encumberance? level) {
    if (personIndex < 0 || personIndex >= state.length) return;
    final condition = state[personIndex].condition;
    condition.manualEncumbrance = level != null;
    condition.encumberance = level ?? Encumberance.normal;
    state = [...state];
    _save();
  }

  void setMeleeState(int personIndex, List<bool> meleeState) {
    List<Person> newState = [...state];
    newState[personIndex].meleeState = meleeState;
    state = newState;
    _save();
  }

  void failedBleedingCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.bleeding = true;
    state = newState;
    _save();
  }

  void passedBleedingCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.bleeding = false;
    state = newState;
    _save();
  }

  void passedConsiousCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.unconscious = false;
    state = newState;
    _save();
  }

  void failedConsiousCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.unconscious = true;
    state = newState;
    _save();
  }

  void toggleConsious(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.unconscious =
        !newState[personIndex].condition.unconscious;
    state = newState;
    _save();
  }

  void toggleBleeding(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.bleeding =
        !newState[personIndex].condition.bleeding;
    state = newState;
    _save();
  }

  void setProne(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.prone = value;
    state = newState;
    _save();
  }

  void setImmobile(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.immobile = value;
    state = newState;
    _save();
  }

  void setEvading(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.evading = value;
    state = newState;
    _save();
  }

  /// Meters per turn lost to a leg or foot wound (p. 191). Returns true when
  /// Walking would drop below 0, which shatters the limb.
  bool applyMovementPenalty({required int personIndex, required int penalty}) {
    final person = state[personIndex];
    final lost = (person.movement.movementPenalty ?? 0) + penalty;
    final shattered = MovementRules.walkingBeforeFloor(person, lost) < 0;
    person.movement = MovementRules.ratesFor(person, penalty: max(lost, 0));
    state = [...state];
    _save();
    return shattered;
  }

  /// Takes away one treated wound together with its modifier or movement loss.
  void healWound(int personIndex, String wound) {
    final person = state[personIndex];
    final condition = person.condition;
    if (!(condition.wounds?.remove(wound) ?? false)) return;
    switch (wound) {
      case 'LA':
        condition.leftArmModifier = max(condition.leftArmModifier - 1, 0);
      case 'RA':
        condition.rightArmModifier = max(condition.rightArmModifier - 1, 0);
      case 'LH':
        condition.leftHandModifier = max(condition.leftHandModifier - 2, 0);
      case 'RH':
        condition.rightHandModifier = max(condition.rightHandModifier - 2, 0);
      case 'LL' || 'RL':
        applyMovementPenalty(personIndex: personIndex, penalty: -2);
      case 'LF' || 'RF':
        applyMovementPenalty(personIndex: personIndex, penalty: -1);
    }
    state = [...state];
    _save();
  }

  void addContinuousEffect(int personIndex, ContinuousEffect effect) {
    final condition = state[personIndex].condition;
    condition.continuousEffects = [...condition.continuousEffects, effect];
    state = [...state];
    _save();
  }

  void removeContinuousEffect(int personIndex, int effectIndex) {
    final condition = state[personIndex].condition;
    condition.continuousEffects = [...condition.continuousEffects]
      ..removeAt(effectIndex);
    state = [...state];
    _save();
  }

  /// Bleeding, Continuous damage and recovery at the end of a turn
  /// (pp. 180-181, 189). [rested] is a Complex Action with at most walking.
  /// Returns true when the damage calls for a Consciousness Check.
  bool applyEndPhase(int personIndex, {bool rested = false}) {
    final person = state[personIndex];
    final wasUnconscious = person.condition.unconscious;
    final outcome = EndPhase.resolve(person);

    for (final wear in outcome.armorWear) {
      if (wear.battleArmorLocation case final location?) {
        damageArmor(personIndex, location, wear.tacticalDamage);
      } else {
        degradeArmor(personIndex, wear.armorIndex);
      }
    }
    person.condition.damageReceived += outcome.standardDamage;
    _addFatigue(person, outcome.fatigue);
    person.condition.continuousEffects = outcome.remainingEffects;

    if (rested || wasUnconscious) {
      person.condition.fatigue = max(
        person.condition.fatigue -
            CombatCalculator.attributeScore(person, 'BOD'),
        0,
      );
    }
    final needsCheck = outcome.standardDamage > 0 || outcome.fatigue > 0;
    if (needsCheck) person.condition.unconsciousCheck = true;
    state = [...state];
    _save();
    return needsCheck;
  }

  /// Fully heals all Standard damage, Fatigue, specific wounds, limb/sensory
  /// penalties, bleeding, stun, and unconsciousness (Full Recovery / GM Reset).
  void fullHealPerson(int personIndex) {
    if (personIndex < 0 || personIndex >= state.length) return;
    final newState = [...state];
    final person = newState[personIndex];

    person.condition.damageReceived = 0;
    person.condition.fatigue = 0;
    person.condition.bleeding = false;
    person.condition.bleedingCheck = false;
    person.condition.stunned = false;
    person.condition.unconscious = false;
    person.condition.unconsciousCheck = false;
    person.condition.knockDownCheck = false;
    person.condition.wounds?.clear();

    // Clear limb/hand injury modifiers and restore base movement
    person.condition.leftArmModifier = 0;
    person.condition.rightArmModifier = 0;
    person.condition.leftHandModifier = 0;
    person.condition.rightHandModifier = 0;
    person.condition.poorHearing = false;
    person.condition.poorVision = false;

    person.condition.continuousEffects = [];
    person.movement = MovementRules.ratesFor(person, penalty: 0);

    state = newState;
    _save();
  }
}

final personsNotifierProvider =
    StateNotifierProvider<PersonsNotifier, List<Person>>((ref) {
      return PersonsNotifier(
        ref.watch(personRepositoryProvider),
        (message) => ref.read(storageProblemProvider.notifier).state = message,
      );
    });

/// Set when the saved characters could not be read.
final storageProblemProvider = StateProvider<String?>((ref) => null);
