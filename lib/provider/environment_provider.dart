// todo toevoegen armor manipulatie

// ignore_for_file: non_constant_identifier_names

//import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/armor.dart';

class EnvironmentNotifier extends StateNotifier<List<Armor>> {
  EnvironmentNotifier()
    : super([
        //   Armor(melee: 5, ballistic: 5, energy: 5, explosive: 5, name: 'Barrier', type: 'Barrier'),
      ]); // Initiele functie
  /*
  swap(int first, int second) {
    List<Person> newState = [...state];

    final temp = newState[first];
    newState[first] = newState[second];
    newState[second] = temp;
    state = newState;
  }

  void damageArmor(int personIndex, String location, int tacdamage) {
    List<Person> newState = [...state];
    int? armorIndex;
    (location == 'Head')
        ? {
            armorIndex = newState[personIndex]
                .battleArmor!
                .armor
                .indexWhere((element) => element.name == 'Head'),
          }
        : (location == 'Chest' || location == 'Abdomen')
            ? {
                armorIndex = newState[personIndex]
                    .battleArmor!
                    .armor
                    .indexWhere((element) => element.name == 'Chest'),
              }
            : (location == 'Left arm' || location == 'Left hand')
                ? {
                    armorIndex = newState[personIndex]
                        .battleArmor!
                        .armor
                        .indexWhere((element) => element.name == 'Left arm'),
                  }
                : (location == 'Right arm' || location == 'Right hand')
                    ? {
                        armorIndex = newState[personIndex]
                            .battleArmor!
                            .armor
                            .indexWhere(
                                (element) => element.name == 'Right arm'),
                      }
                    : (location == 'Left leg' || location == 'Left foot')
                        ? {
                            armorIndex = newState[personIndex]
                                .battleArmor!
                                .armor
                                .indexWhere(
                                    (element) => element.name == 'Left leg'),
                          }
                        : (location == 'Right leg' || location == 'Right foot')
                            ? {
                                armorIndex = newState[personIndex]
                                    .battleArmor!
                                    .armor
                                    .indexWhere((element) =>
                                        element.name == 'Right leg'),
                              }
                            : print('no selection');
    newState[personIndex].battleArmor!.armor[armorIndex!].integrity = max(
        (newState[personIndex].battleArmor!.armor[armorIndex].integrity! -
            tacdamage),
        0);
    //newState[personIndex].battleArmor!.armor[armorIndex].maxIntegrity!);
    state = newState;
    return;
    //print('Armor degraded');
  }

  void degradeArmor(int personIndex, int armorIndex) {
    List<Person> newState = [...state];
    (newState[personIndex].armor[armorIndex].ballistic > 0)
        ? newState[personIndex].armor[armorIndex].ballistic -= 1
        : newState[personIndex].armor[armorIndex].ballistic = 0;
    (newState[personIndex].armor[armorIndex].energy > 0)
        ? newState[personIndex].armor[armorIndex].energy -= 1
        : newState[personIndex].armor[armorIndex].energy = 0;
    (newState[personIndex].armor[armorIndex].explosive > 0)
        ? newState[personIndex].armor[armorIndex].explosive -= 1
        : newState[personIndex].armor[armorIndex].explosive = 0;
    (newState[personIndex].armor[armorIndex].melee > 0)
        ? newState[personIndex].armor[armorIndex].melee -= 1
        : newState[personIndex].armor[armorIndex].melee = 0;
    state = newState;
    //print('Armor degraded');
  }
*/

  void addBarrier(Armor armor) {
    List<Armor> newState = [...state];
    newState.insert(0, armor);
    state = newState;
    return;
    //print('Armor added');
  }

  void damageBarrier(String barrierId, int integrityLoss) {
    final index = state.indexWhere((barrier) => barrier.id == barrierId);
    if (index == -1) return;
    final current = state[index].integrity ?? 0;
    final next = (current - integrityLoss).clamp(0, 1 << 30).toInt();
    state = [...state]..[index].integrity = next;
  }

  void setBarrierIntegrity(String barrierId, int newIntegrity) {
    final index = state.indexWhere((barrier) => barrier.id == barrierId);
    if (index == -1) return;
    state = [...state]
      ..[index].integrity = newIntegrity.clamp(0, 1 << 30).toInt();
  }

  void removeBarrierById(String barrierId) {
    state = state.where((barrier) => barrier.id != barrierId).toList();
  }

  void updateBarrier(int armorIndex, newIntegrity) {
    List<Armor> newState = [...state];
    if (newState[armorIndex].type == 'Barrier') {
      newState[armorIndex].integrity = newIntegrity;
    }
    state = newState;
    return;
    //print('Armor updated');
  }

  void removeBarrier(int armorIndex) {
    List<Armor> newState = [...state];
    if (newState[armorIndex].type == 'Barrier') {
      newState.removeAt(armorIndex);
    }
    state = newState;
    return;
    //print('Armor removed');
  }
  /*
  void damagePerson(int damage, int personIndex, bool noFatigue) {
    List<Person> newState = [...state];
    int hp = newState[personIndex].condition.hitPoints;
    (damage >= hp)
        ? newState[personIndex].condition.damageReceived = hp
        : (newState[personIndex].condition.damageReceived == null)
            ? newState[personIndex].condition.damageReceived = damage
            : (newState[personIndex].condition.damageReceived + damage < hp)
                ? newState[personIndex].condition.damageReceived =
                    newState[personIndex].condition.damageReceived + damage
                : newState[personIndex].condition.damageReceived = hp;

    (damage > 0) ? newState[personIndex].condition.stunned = true : {};

    state = newState;
    (noFatigue == true || damage == 0)
        ? {}
        : {
            fatiguePerson(1, personIndex),
            toggleUnconsciousCheck(personIndex: personIndex, value: true)
          };
  }

  bool addLeftHandModifier(int personIndex) {
    List<Person> newState = [...state];
    int HandModifier;
    bool limbshattered = false;
    (newState[personIndex].condition.leftHandModifier == null)
        ? HandModifier = 2
        : HandModifier = newState[personIndex].condition.leftHandModifier + 2;
    (HandModifier > 4)
        ? {limbshattered = true, HandModifier = 6}
        : limbshattered = false;
    (limbshattered) ? {} : addWound(personIndex, 'LH');
    newState[personIndex].condition.leftHandModifier = HandModifier;
    state = newState;
    return limbshattered;
  }

  bool addRightHandModifier(int personIndex) {
    List<Person> newState = [...state];
    int HandModifier;
    bool limbshattered = false;
    (newState[personIndex].condition.rightHandModifier == null)
        ? HandModifier = 2
        : HandModifier = newState[personIndex].condition.rightHandModifier + 2;
    (HandModifier > 4)
        ? {limbshattered = true, HandModifier = 6}
        : limbshattered = false;
    newState[personIndex].condition.rightHandModifier = HandModifier;
    (limbshattered) ? {} : addWound(personIndex, 'RH');
    state = newState;
    return limbshattered;
  }

  bool addRightArmModifier(int personIndex) {
    List<Person> newState = [...state];
    int Modifier;
    bool limbshattered = false;
    (newState[personIndex].condition.rightArmModifier == null)
        ? Modifier = 1
        : Modifier = newState[personIndex].condition.rightArmModifier + 1;
    (Modifier > 2)
        ? {limbshattered = true, Modifier = 3}
        : limbshattered = false;
    newState[personIndex].condition.rightArmModifier = Modifier;
    (limbshattered) ? {} : addWound(personIndex, 'RA');

    state = newState;
    return limbshattered;
  }

  bool addLeftArmModifier(int personIndex) {
    List<Person> newState = [...state];
    int Modifier;
    bool limbshattered = false;
    (newState[personIndex].condition.leftArmModifier == null)
        ? Modifier = 1
        : Modifier = newState[personIndex].condition.leftArmModifier + 1;
    (Modifier > 2)
        ? {limbshattered = true, Modifier = 3}
        : limbshattered = false;
    newState[personIndex].condition.leftArmModifier = Modifier;
    (limbshattered) ? {} : addWound(personIndex, 'LA');

    state = newState;
    return limbshattered;
  }

  void addWound(int personIndex, String wound) {
    List<Person> newState = [...state];
    String value = wound;
    if (wound == 'Left leg') {
      value = 'LL';
    }
    if (wound == 'Right leg') {
      value = 'RL';
    }
    if (wound == 'Left foot') {
      value = 'LF';
    }
    if (wound == 'Right foot') {
      value = 'RF';
    }
    if (wound == 'Chest') {
      value = 'Ch';
    }
    if (wound == 'Abdomen') {
      value = 'Ab';
    }
    if (wound == 'Head') {
      value = 'He';
    }
    (newState[personIndex].condition.wounds == null)
        ? newState[personIndex].condition.wounds = [value]
        : newState[personIndex].condition.wounds?.add(value);

    state = newState;
    return;
  }

  void setPoorHearing(int personIndex) {
    List<Person> newState = [...state];

    int traitIndex = newState[personIndex]
        .traits
        .indexWhere((element) => element.traitName == 'Poor Hearing');

    (traitIndex != -1)
        ? newState[personIndex].traits[traitIndex].traitValue = -3
        : newState[personIndex]
            .traits
            .add(Trait(traitName: 'Poor Hearing', traitValue: -3));
    state = newState;
  }

  void setPoorVision(int personIndex) {
    List<Person> newState = [...state];

    int traitIndex = newState[personIndex]
        .traits
        .indexWhere((element) => element.traitName == 'Poor Vision');

    (traitIndex != -1)
        ? newState[personIndex].traits[traitIndex].traitValue = -3
        : newState[personIndex]
            .traits
            .add(Trait(traitName: 'Poor Vision', traitValue: -3));
    state = newState;
  }

  void fatiguePerson(int damage, int personIndex) {
    List<Person> newState = [...state];

// apply trait modifiers to fatigue
    bool hasGlassJaw = newState[personIndex]
        .traits
        .any((element) => element.traitName == 'Glass Jaw');
    bool hasToughness = newState[personIndex]
        .traits
        .any((element) => element.traitName == 'Toughness');
    (hasGlassJaw)
        ? damage = damage * 2
        : (hasToughness)
            ? damage = (damage * 0.5).round()
            : {};

    int maxFatigue = newState[personIndex].attributes[5].statValue * 2;
    (damage >= maxFatigue)
        ? newState[personIndex].condition.fatigue = maxFatigue
        : (newState[personIndex].condition.fatigue == null)
            ? newState[personIndex].condition.fatigue = damage
            : (newState[personIndex].condition.fatigue + damage < maxFatigue)
                ? newState[personIndex].condition.fatigue =
                    newState[personIndex].condition.fatigue + damage
                : newState[personIndex].condition.fatigue = maxFatigue;
    state = newState;
  }

  void healPerson(int heal, int personIndex) {
    List<Person> newState = [...state];

    (newState[personIndex].condition.damageReceived == null)
        ? newState[personIndex].condition.damageReceived = 0
        : (newState[personIndex].condition.damageReceived - heal <= 0)
            ? newState[personIndex].condition.damageReceived = 0
            : newState[personIndex].condition.damageReceived =
                newState[personIndex].condition.damageReceived - heal;
    state = newState;
  }

  void toggleBleedingCheck(int personIndex) {
    List<Person> newState = [...state];

    (newState[personIndex].condition.bleedingCheck == false)
        ? newState[personIndex].condition.bleedingCheck = true
        : newState[personIndex].condition.bleedingCheck = false;
    state = newState;
  }

  void toggleUnconsciousCheck({required int personIndex, bool? value}) {
    List<Person> newState = [...state];

    if (value == null) {
      (newState[personIndex].condition.unconsciousCheck == false)
          ? newState[personIndex].condition.unconsciousCheck = true
          : newState[personIndex].condition.unconsciousCheck = false;
    } else {
      newState[personIndex].condition.unconsciousCheck = value;
    }
    state = newState;
  }

  void toggleKnockdownCheck(int personIndex) {
    List<Person> newState = [...state];

    (newState[personIndex].condition.knockDownCheck == false)
        ? newState[personIndex].condition.knockDownCheck = true
        : newState[personIndex].condition.knockDownCheck = false;
    state = newState;
  }

  void toggleKnockdown(int personIndex) {
    List<Person> newState = [...state];
    (newState[personIndex].condition.prone == false)
        ? newState[personIndex].condition.prone = true
        : newState[personIndex].condition.prone = false;
    state = newState;
  }

  void passedKnockdownCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.prone == false;
    state = newState;
  }

  void failedKnockdownCheck(int personIndex) {
    List<Person> newState = [...state];
    newState[personIndex].condition.prone == true;
    state = newState;
  }

  void toggleStun(int personIndex) {
    List<Person> newState = [...state];

    (newState[personIndex].condition.stunned == false)
        ? newState[personIndex].condition.stunned = true
        : newState[personIndex].condition.stunned = false;
    state = newState;
  }

  void setMeleeState(int personIndex, List<bool> meleeState) {
    List<Person> newState = [...state];
    newState[personIndex].meleeState = meleeState;
    state = newState;
  }

  void failedBleedingCheck(int personIndex) {
    List<Person> newState = [...state];

    newState[personIndex].condition.bleeding = true;
    state = newState;
  }

  void passedBleedingCheck(int personIndex) {
    List<Person> newState = [...state];

    newState[personIndex].condition.bleeding = false;
    state = newState;
  }

  void passedConsiousCheck(int personIndex) {
    List<Person> newState = [...state];

    newState[personIndex].condition.unconscious = false;
    state = newState;
  }

  void failedConsiousCheck(int personIndex) {
    List<Person> newState = [...state];

    newState[personIndex].condition.unconscious = true;
    state = newState;
  }

  void toggleConsious(int personIndex) {
    List<Person> newState = [...state];

    (newState[personIndex].condition.unconscious == false)
        ? newState[personIndex].condition.unconscious = true
        : newState[personIndex].condition.unconscious = false;
    state = newState;
  }

  void toggleBleeding(int personIndex) {
    List<Person> newState = [...state];

    (newState[personIndex].condition.bleeding == false)
        ? newState[personIndex].condition.bleeding = true
        : newState[personIndex].condition.bleeding = false;
    state = newState;
  }

  void setProne(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.prone = value;
    state = newState;
  }

  void setCrawling(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.crawling = value;
    state = newState;
  }

  void setWalking(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.walking = value;
    state = newState;
  }

  void setRunning(int personIndex, value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.running = value;
    state = newState;
  }

  void setImmobile(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.immobile = value;
    state = newState;
  }

  void setEvading(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.evading = value;
    state = newState;
  }

  void setJumping(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.jumping = value;
    state = newState;
  }

  void setGliding(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.gliding = value;
    state = newState;
  }

  void setFlying(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.flying = value;
    state = newState;
  }

  void setSurpised(int personIndex, bool value) {
    List<Person> newState = [...state];
    newState[personIndex].condition.surpised = value;
    state = newState;
  }

  applyMovementPenalty({required int personIndex, required int penalty}) {
    List<Person> newState = [...state];

    int str = newState[personIndex].attributes[0].statValue;
    int rfl = newState[personIndex].attributes[3].statValue;
    int movementPenalty = 0;
    (newState[personIndex].movement.movementPenalty == null)
        ? movementPenalty = penalty
        : movementPenalty =
            newState[personIndex].movement.movementPenalty! + penalty;

    int? swim;
    int swimskill = 0;
    int swimskillIndex = findSkillIndex('Swimming', personIndex);
    (swimskillIndex != -1)
        ? swim = newState[personIndex].skills[swimskillIndex].skillLevel!
        : {};

    int? climb;
    int climbskill = 0;

    int climbskillIndex = findSkillIndex('Climbing', personIndex);
    (climbskillIndex != -1)
        ? climbskill = newState[personIndex].skills[climbskillIndex].skillLevel!
        : {};

    int runskill = 0;
    int runskillIndex = findSkillIndex('Running', personIndex);
    (runskillIndex != -1)
        ? runskill = newState[personIndex].skills[runskillIndex].skillLevel!
        : {};

    int walk = max(str + rfl - movementPenalty, 0);
    int run = 10 + walk + runskill;
    int sprint = run * 2; // Gives fatigue each turn
    (climb != null)
        ? climbskill = (walk / 2).ceil() + climb
        : climbskill = (((walk / 2).ceil()) / 2).floor();
    int crawl = (walk / 4).ceil();
    int evade = run;
    (swim != null)
        ? swimskill = max((walk / 2).ceil() + swim - movementPenalty, 0)
        : swimskill =
            max((((walk / 2).ceil()) / 2).floor() - movementPenalty, 0);

    if (walk == 0) {
      run = 0;
      sprint = 0;
      climbskill = 0;
      crawl = 0;
      evade = 0;
      swimskill = 0;
    }

    Movement move = Movement(
        walk: walk,
        run: run,
        sprint: sprint,
        climb: climbskill,
        crawl: crawl,
        evade: evade,
        swim: swimskill,
        movementPenalty: movementPenalty);

    newState[personIndex].movement = move;
    state = newState;
  }

  checkContiousness(int personIndex, BuildContext context) {
// show dialog
// TN = 12 with 2D6
// Roll Modifier: rollmodifier
// actions: ToggleContiousness of OK

    List<Person> newState = [...state];

    int bod = newState[personIndex].attributes[1].statValue;
    int wil = newState[personIndex].attributes[5].statValue;
    int fatigue = 0;
    (newState[personIndex].condition.fatigue != null)
        ? fatigue = newState[personIndex].condition.fatigue
        : fatigue = 0;
    int fatigueModifier = max(fatigue - wil, 0);
    int damageReceived = 0;
    int hp = newState[personIndex].condition.hitPoints;
    (newState[personIndex].condition.damageReceived != null)
        ? damageReceived = newState[personIndex].condition.damageReceived
        : damageReceived = 0;
    int injuryModifier = 0;

    (damageReceived == 0)
        ? injuryModifier = 0
        : (damageReceived < (hp / 4).ceil())
            ? injuryModifier = 1
            : (damageReceived < (hp / 2).ceil())
                ? injuryModifier = 2
                : (damageReceived < (hp * 0.75).ceil())
                    ? injuryModifier = 3
                    : (damageReceived < hp)
                        ? injuryModifier = 4
                        : injuryModifier = 1000;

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
              child: const Text('Failed')),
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
    List<Person> newState = [...state];

    int wil = newState[personIndex].attributes[5].statValue;
    int fatigue = 0;
    (newState[personIndex].condition.fatigue != null)
        ? fatigue = newState[personIndex].condition.fatigue
        : fatigue = 0;
    int fatigueModifier = max(fatigue - wil, 0);
    return fatigueModifier;
  }

  int getInjuryModifier(int personIndex) {
    List<Person> newState = [...state];

    int damageReceived = 0;
    int hp = newState[personIndex].condition.hitPoints;
    (newState[personIndex].condition.damageReceived != null)
        ? damageReceived = newState[personIndex].condition.damageReceived
        : damageReceived = 0;
    int injuryModifier = 0;

    (damageReceived == 0)
        ? injuryModifier = 0
        : (damageReceived < (hp / 4).ceil())
            ? injuryModifier = 1
            : (damageReceived < (hp / 2).ceil())
                ? injuryModifier = 2
                : (damageReceived < (hp * 0.75).ceil())
                    ? injuryModifier = 3
                    : (damageReceived < hp)
                        ? injuryModifier = 4
                        : injuryModifier = 1000;
    return injuryModifier;
  }

  /*
  To determine if a character is bleeding after an attack, 
  every time he suffers Standard damage in excess of half his BOD score (rounded up), 
  the character must make an unmodifi ed BOD Attribute Check. 
  If successful, the character does not bleed. Otherwise, the character is bleeding.
  */
  checkKnockdown(int personIndex, BuildContext context) {
    List<Person> newState = [...state];

    int rfl = newState[personIndex].attributes[3].statValue;
    int injuryModifier = getInjuryModifier(personIndex);

    // pop-up
    // TN = 12 with 2D6
    // roll modifier
    int rollModifier = rfl - injuryModifier;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Knockdown Check'),
        content: Text('TN = 12\nRoll 2D6 plus $rollModifier'),
        actions: [
          TextButton(
              onPressed: () {
                (personIndex);
                toggleKnockdownCheck(personIndex);
                newState[personIndex].condition.prone = true;
                state = newState;

                Navigator.pop(context);
              },
              child: const Text('Failed')),
          TextButton(
            onPressed: () {
              toggleKnockdownCheck(personIndex);

              newState[personIndex].condition.prone = false;
              state = newState;

              Navigator.pop(context);
            },
            child: const Text('Passed'),
          ),
        ],
      ),
    );
    return;
  }

  checkBleeding(int personIndex, BuildContext context) {
    List<Person> newState = [...state];
    int damageReceived = 0;
    bool performBleedingCheck = false;
    int bod = newState[personIndex].attributes[1].statValue;
    int bleedingThreshold = (bod / 2).ceil();
    (newState[personIndex].condition.damageReceived != null)
        ? damageReceived = newState[personIndex].condition.damageReceived
        : damageReceived = 0;
    (damageReceived > bleedingThreshold)
        ? performBleedingCheck = true
        : performBleedingCheck = false;

    if (!performBleedingCheck) {
      showDialog(
          context: context,
          builder: (context) => AlertDialog(
                  title: const Text('Bleeding Check'),
                  content: const Text('No Check needed'),
                  actions: [
                    TextButton(
                        onPressed: () {
                          toggleBleedingCheck(personIndex);
                          Navigator.pop(context);
                        },
                        child: const Text('OK')),
                  ]));
    }
    //(performBleedingCheck) ? showdialog : {};
    // Dialog
    // TN = 12 for 2D6 + body
    // actions: Passed of Failed bleeding
    if (performBleedingCheck) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Bleeding Check'),
          content: Text('TN = 12\nRoll 2D6 plus $bod'),
          actions: [
            TextButton(
                onPressed: () {
                  failedBleedingCheck(personIndex);
                  toggleBleedingCheck(personIndex);
                  Navigator.pop(context);
                },
                child: const Text('Failed')),
            TextButton(
              onPressed: () {
                passedBleedingCheck(personIndex);
                toggleBleedingCheck(personIndex);
                Navigator.pop(context);
              },
              child: const Text('Passed'),
            ),
          ],
        ),
      );
    }

    return;
  }*/
}

final EnvironmentNotifierProvider =
    StateNotifierProvider<EnvironmentNotifier, List<Armor>>((ref) {
      return EnvironmentNotifier();
    });
