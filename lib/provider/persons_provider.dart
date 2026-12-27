// ignore_for_file: non_constant_identifier_names

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/armor.dart';
import '../models/condition.dart';
import '../models/person.dart';
import '../models/skills.dart';
import '../data/archetypes.dart';
import '../data/skills.dart';
import '../models/movement.dart';
import '../models/traits.dart';
import '../services/character_storage.dart';
import '../data/equipment.dart';

class PersonsNotifier extends StateNotifier<List<Person>> {
  final CharacterStorageService _storage = CharacterStorageService();

  PersonsNotifier() : super([...archetypes]) {
    _loadSavedCharacters();
  }

  Future<void> _loadSavedCharacters() async {
    state = await _storage.loadCharacters();
  }

  Future<void> _save() async {
    await _storage.saveCharacters(state);
  }

  Future<void> resetAllToDefaults() async {
    state = await _storage.resetToDefaults();
  }

  void updatePerson(int personIndex, Person updatedPerson) {
    final newState = [...state];
    // Keep Hit Points synchronized with BOD * 2
    final bodIndex = updatedPerson.attributes.indexWhere(
      (element) => element.statName == 'BOD',
    );
    if (bodIndex != -1) {
      updatedPerson.condition.hitPoints =
          updatedPerson.attributes[bodIndex].statValue * 2;
    }
    newState[personIndex] = updatedPerson;
    state = newState;
    _save();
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

  /// Decrements 1 use from a consumable/kit. Removes it if remainingUses hits 0.
  void consumeEquipmentUse(int personIndex, String itemName) {
    final newState = [...state];
    final person = newState[personIndex];
    final updated = [...person.equipment];
    final idx = updated.indexWhere((e) => e.name == itemName);
    if (idx == -1) return;

    final item = updated[idx];
    if (item.remainingUses != null) {
      final nextUses = item.remainingUses! - 1;
      if (nextUses <= 0) {
        updated.removeAt(idx);
      } else {
        item.remainingUses = nextUses;
      }
      person.equipment = updated;
      state = newState;
      _save();
    }
  }

  int getAttributeScore(String attribute, Person person) {
    final index = person.attributes.indexWhere((a) => a.statName == attribute);
    return index != -1 ? person.attributes[index].statValue : 0;
  }

  int getAttributeModifier(String attribute, Person person) {
    final value = getAttributeScore(attribute, person);
    if (value == 0) return -4;
    if (value == 1) return -2;
    if (value < 4) return -1;
    if (value < 7) return 0;
    if (value < 10) return 1;
    return 2;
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
    if (weapon.shots == null) return;
    final newState = [...state];
    newState[personIndex].weapons[weaponIndex].shots = max(
      0,
      weapon.shots! - max(0, shotsUsed),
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

  void addSkill({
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

  void damagePerson(int damage, int personIndex, bool noFatigue) {
    final newState = [...state];
    final condition = newState[personIndex].condition;
    final hitPoints = condition.hitPoints;

    condition.damageReceived = damage >= hitPoints
        ? hitPoints
        : min(condition.damageReceived + damage, hitPoints);

    if (damage > 0) {
      condition.stunned = true;
    }

    state = newState;

    if (!noFatigue && damage != 0) {
      fatiguePerson(1, personIndex);
      toggleUnconsciousCheck(personIndex: personIndex, value: true);
    } else {
      _save();
    }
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
  /// included in [damage].
  void fatiguePerson(int damage, int personIndex, {bool applyTraits = true}) {
    List<Person> newState = [...state];
    bool hasGlassJaw = newState[personIndex].traits.any(
      (element) => element.traitName == 'Glass Jaw',
    );
    bool hasToughness = newState[personIndex].traits.any(
      (element) => element.traitName == 'Toughness',
    );
    if (applyTraits && hasGlassJaw) {
      damage = damage * 2;
    } else if (applyTraits && hasToughness) {
      damage = (damage * 0.5).round();
    }

    int maxFatigue = newState[personIndex].attributes[5].statValue * 2;
    newState[personIndex].condition.fatigue = min(
      newState[personIndex].condition.fatigue + damage,
      maxFatigue,
    );
    state = newState;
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

  void toggleBleedingCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.bleedingCheck =
        !newState[personIndex].condition.bleedingCheck;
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

  void toggleKnockdownCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.knockDownCheck =
        !newState[personIndex].condition.knockDownCheck;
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

  void passedKnockdownCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.prone = false;
    state = newState;
    _save();
  }

  void failedKnockdownCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.prone = true;
    state = newState;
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
    final newState = [...state];
    newState[personIndex].condition.stunned = true;
    state = newState;
    _save();
  }

  void setEncumbrance(int personIndex, Encumberance level) {
    if (personIndex < 0 || personIndex >= state.length) return;
    final newState = [...state];
    newState[personIndex].condition.encumberance = level;
    state = newState;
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

  void applyMovementPenalty({required int personIndex, required int penalty}) {
    List<Person> newState = [...state];

    int str = newState[personIndex].attributes[0].statValue;
    int rfl = newState[personIndex].attributes[3].statValue;
    int movementPenalty =
        (newState[personIndex].movement.movementPenalty ?? 0) + penalty;

    int? swim;
    int swimskillIndex = findSkillIndex('Swimming', personIndex);
    if (swimskillIndex != -1) {
      swim = newState[personIndex].skills[swimskillIndex].skillLevel!;
    }

    int climb = 0;
    int climbskillIndex = findSkillIndex('Climbing', personIndex);
    if (climbskillIndex != -1) {
      climb = newState[personIndex].skills[climbskillIndex].skillLevel!;
    }

    int runskill = 0;
    int runskillIndex = findSkillIndex('Running', personIndex);
    if (runskillIndex != -1) {
      runskill = newState[personIndex].skills[runskillIndex].skillLevel!;
    }

    int walk = max(str + rfl - movementPenalty, 0);
    int run = 10 + walk + runskill;
    int sprint = run * 2;
    int climbskill = (walk / 2).ceil() + climb;
    int crawl = (walk / 4).ceil();
    int evade = run;
    int swimskill = (swim != null)
        ? max(walk + swim - movementPenalty, 0)
        : max((walk / 2).floor() - movementPenalty, 0);

    if (walk == 0) {
      run = 0;
      sprint = 0;
      climbskill = 0;
      crawl = 0;
      evade = 0;
      swimskill = 0;
    }

    newState[personIndex].movement = Movement(
      walk: walk,
      run: run,
      sprint: sprint,
      climb: climbskill,
      crawl: crawl,
      evade: evade,
      swim: swimskill,
      movementPenalty: movementPenalty,
    );
    state = newState;
    _save();
  }

  void checkContiousness(int personIndex, BuildContext context) {
    List<Person> newState = [...state];
    int bod = newState[personIndex].attributes[1].statValue;
    int wil = newState[personIndex].attributes[5].statValue;
    int fatigue = newState[personIndex].condition.fatigue;
    int fatigueModifier = max(fatigue - wil, 0);
    int injuryModifier = getInjuryModifier(personIndex);
    int rollModifier = bod + wil - injuryModifier - fatigueModifier;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Consciousness Check'),
        content: Text('TN = 12\nRoll 2D6 plus $rollModifier'),
        actions: [
          TextButton(
            onPressed: () {
              failedConsiousCheck(personIndex);
              toggleUnconsciousCheck(personIndex: personIndex, value: false);
              Navigator.pop(context);
            },
            child: const Text('Failed'),
          ),
          TextButton(
            onPressed: () {
              passedConsiousCheck(personIndex);
              toggleUnconsciousCheck(personIndex: personIndex, value: false);
              Navigator.pop(context);
            },
            child: const Text('Passed'),
          ),
        ],
      ),
    );
  }

  int getFatigueModifier(int personIndex) {
    int wil = state[personIndex].attributes[5].statValue;
    int fatigue = state[personIndex].condition.fatigue;
    return max(fatigue - wil, 0);
  }

  int getInjuryModifier(int personIndex) {
    int hp = state[personIndex].condition.hitPoints;
    int damageReceived = state[personIndex].condition.damageReceived;
    if (damageReceived == 0) return 0;
    if (damageReceived < (hp / 4).ceil()) return 1;
    if (damageReceived < (hp / 2).ceil()) return 2;
    if (damageReceived < (hp * 0.75).ceil()) return 3;
    if (damageReceived < hp) return 4;
    return 1000;
  }

  void checkKnockdown(int personIndex, BuildContext context) {
    List<Person> newState = [...state];
    int rfl = newState[personIndex].attributes[3].statValue;
    int injuryModifier = getInjuryModifier(personIndex);
    int rollModifier = rfl - injuryModifier;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Knockdown Check'),
        content: Text('TN = 12\nRoll 2D6 plus $rollModifier'),
        actions: [
          TextButton(
            onPressed: () {
              toggleKnockdownCheck(personIndex);
              newState[personIndex].condition.prone = true;
              state = newState;
              _save();
              Navigator.pop(context);
            },
            child: const Text('Failed'),
          ),
          TextButton(
            onPressed: () {
              toggleKnockdownCheck(personIndex);
              newState[personIndex].condition.prone = false;
              state = newState;
              _save();
              Navigator.pop(context);
            },
            child: const Text('Passed'),
          ),
        ],
      ),
    );
  }

  void checkBleeding(
    int personIndex,
    BuildContext context, {
    int? attackStandardDamage,
  }) {
    final person = state[personIndex];

    // Page 184: Once bleeding, no further Bleeding Checks are required
    if (person.condition.bleeding) {
      return;
    }

    final bodIndex = person.attributes.indexWhere((a) => a.statName == 'BOD');
    final int bod = bodIndex != -1 ? person.attributes[bodIndex].statValue : 0;
    final int bleedingThreshold = (bod / 2).ceil();
    final int damageToCheck =
        attackStandardDamage ?? person.condition.damageReceived;

    if (damageToCheck <= bleedingThreshold) {
      return;
    }

    const int targetNumber = 12;
    final int netModifier =
        bod; // Page 184: unmodified BOD Single Attribute Check
    final int needRoll = (targetNumber - netModifier).clamp(3, 13);
    int? selectedRoll;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final int? total = selectedRoll != null
              ? selectedRoll! + netModifier
              : null;
          final bool? passed = selectedRoll != null
              ? (selectedRoll != 2 && total! >= targetNumber)
              : null;

          return AlertDialog(
            title: const Text('Bleeding Check (Unmodified BOD)'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${person.name} suffered $damageToCheck Standard damage '
                    '(exceeds BOD/2 threshold of $bleedingThreshold).',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    needRoll > 12
                        ? 'Need 12 + Edge/Bonus (TN $targetNumber)'
                        : 'Need $needRoll+ on 2D6',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Modifier Breakdown (p. 184):',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('• Base Single Attribute TN: $targetNumber'),
                        Text('• BOD Attribute: ${bod >= 0 ? '+$bod' : '$bod'}'),
                        const Text(
                          '• Injury / Fatigue Mods: +0 (Unmodified check)',
                        ),
                        Text(
                          '• Net Roll Modifier: ${netModifier >= 0 ? '+$netModifier' : '$netModifier'}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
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
                              backgroundColor: selectedRoll == roll
                                  ? Colors.amber
                                  : null,
                            ),
                            onPressed: () =>
                                setDialogState(() => selectedRoll = roll),
                            child: Text(
                              '$roll',
                              style: TextStyle(
                                fontWeight: selectedRoll == roll
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (selectedRoll != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Roll $selectedRoll ${netModifier >= 0 ? '+ $netModifier' : '- ${netModifier.abs()}'} = $total vs TN $targetNumber',
                    ),
                    Text(
                      passed! ? 'PASSED — Not Bleeding' : 'FAILED — Bleeding (1 Standard damage per End Phase)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: passed
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  failedBleedingCheck(personIndex);
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Failed (Bleeding)'),
              ),
              FilledButton(
                onPressed: () {
                  if (passed == false) {
                    failedBleedingCheck(personIndex);
                  } else {
                    passedBleedingCheck(personIndex);
                  }
                  Navigator.of(dialogContext).pop();
                },
                child: Text(
                  selectedRoll == null
                      ? 'Passed'
                      : (passed! ? 'Confirm Passed' : 'Confirm Bleeding'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Applies 1 point of End-Phase bleeding damage (p. 184) and triggers a UI rebuild.
  void applyBleedingTurnDamage(int personIndex) {
    if (personIndex < 0 || personIndex >= state.length) return;
    final newState = [...state];
    final person = newState[personIndex];
    final maxHp = person.condition.hitPoints;
    person.condition.damageReceived = (person.condition.damageReceived + 1)
        .clamp(0, maxHp);
    state = newState;
    _save();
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

    final str =
        person.attributes
            .where((a) => a.statName == 'STR')
            .firstOrNull
            ?.statValue ??
        5;
    final rfl =
        person.attributes
            .where((a) => a.statName == 'RFL')
            .firstOrNull
            ?.statValue ??
        5;
    person.movement.walk = str + rfl;
    person.movement.run = 10 + str + rfl;
    person.movement.sprint = 20 + ((str + rfl) * 2);

    state = newState;
    _save();
  }
}

final personsNotifierProvider =
    StateNotifierProvider<PersonsNotifier, List<Person>>((ref) {
      return PersonsNotifier();
    });
