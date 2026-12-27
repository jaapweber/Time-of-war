// ignore_for_file: file_names, non_constant_identifier_names

import 'dart:core';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../models/person.dart';
import '../models/weapon.dart';
import '../provider/environment_provider.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../utils/MoSandEffect.dart';
import '../utils/armorLocation.dart';
import '../utils/modifiers.dart';
import '../widgets/addWeapon.dart';
import '../widgets/battleArmorDiagram.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/cover_barrier_dialog.dart';
import '../widgets/encumbrance_dropdown.dart';
import '../widgets/enterDamage.dart';
import '../widgets/myCard.dart';
import '../widgets/takeFire.dart';
import '../widgets/weaponDataTile.dart';
import 'home_screen.dart';

class RangedCombatFire extends ConsumerStatefulWidget {
  const RangedCombatFire({super.key});

  static const routeName = '/RangedCombatFire';
  @override
  ConsumerState<RangedCombatFire> createState() => RangedCombatFireState();
}

class RangedCombatFireState extends ConsumerState<RangedCombatFire> {
  Damage totalDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);
  int selectedweaponIndex = 0;
  String? _selectedWeapon = 'Select Weapon';
  int defenderIndex = 0;
  int targetNumber = 0;
  int skillModifiers = 0;
  String defenderCover = 'none';
  String defenderSize = 'Medium';
  String dropDownValue = 'Location';
  bool aimed = false;
  bool lineOfFire = false;
  int? attackerIndex;

  // Attacker state
  bool offhand = false;
  bool vsMelee = false;
  bool target = false;
  bool friendly = false;
  int carefulaim = 0;
  int carefulMax = 3;
  String moveAttacker = 'Stand';
  bool attackerSurprised = false;
  String losMode = 'direct';
  int customModifier = 0;
  int? naturalRoll;

  // Defender state
  bool fromBehind = false;
  String moveDefender = 'Stand';
  int defenderDistanceMoved = 0;
  int defenderTN = 0;
  bool BA = false;
  List<Armor> protection = [];
  String _selectedMode = 'Select Mode';
  int shots = 0;
  int shotsPerMeter = 0;

  static const List<String> _moveModes = <String>[
    'Stand',
    'Walk',
    'Treading water',
    'Run',
    'Crawl',
    'Swim',
    'Jump',
    'Glide',
    'Fly',
    'Evade',
    'Immobile',
    'Prone',
  ];

  static const _hitLocationOptions = [
    {'value': 'Location', 'label': 'Select Hit Location'},
    {'value': 'Head', 'label': '2: Head (-5)'},
    {'value': 'Left arm', 'label': '3–4: Left Arm (-3)'},
    {'value': 'Left hand', 'label': '5: Left Hand (-5)'},
    {'value': 'Chest', 'label': '6–8: Chest (-2)'},
    {'value': 'Abdomen', 'label': '9: Abdomen (-3)'},
    {'value': 'Right arm', 'label': '10: Right Arm (-3)'},
    {'value': 'Right hand', 'label': '11: Right Hand (-5)'},
    {'value': 'Left leg', 'label': '12: Left Leg (-3)'},
    {'value': 'Right leg', 'label': '12: Right Leg (-3)'},
    {'value': 'Left foot', 'label': '12: Left Foot (-5)'},
    {'value': 'Right foot', 'label': '12: Right Foot (-5)'},
  ];

  void _handleBackNavigation() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(Home.routeName);
    }
  }

  void _swapCombatants(List<Person> persons) {
    if (attackerIndex == null || persons.length < 2) return;
    setState(() {
      final oldAttacker = attackerIndex!;
      final formerAttackerMove = moveAttacker;
      final formerDefenderMove = moveDefender;
      final preservedRange = totalDamage.range;

      attackerIndex = defenderIndex;
      defenderIndex = oldAttacker;

      totalDamage.range = preservedRange;
      moveAttacker = formerDefenderMove;
      moveDefender = formerAttackerMove;
      defenderDistanceMoved = 0;

      _selectedWeapon = 'Select Weapon';
      _selectedMode = 'Select Mode';
      selectedweaponIndex = 0;
      BA = false;
      aimed = false;
      carefulaim = 0;
      naturalRoll = null;
      totalDamage.MoS = 0;
      dropDownValue = 'Location';
      protection = protectionForLocation(
        persons[defenderIndex],
        dropDownValue,
        battleArmor: false,
      );
    });
  }

  int _defenderMovementPenalty() {
    final moveDistMod = CombatCalculator.targetMovementModifier(
      defenderDistanceMoved,
    );
    final defPerson = ref.read(personsNotifierProvider)[defenderIndex];
    final moveModeMod = CombatCalculator.movementDefenseModifier(
      defPerson,
      moveDefender,
      isMelee: false,
    );
    final conditionMod = (defPerson.condition.stunned) ? 2 : 0;
    return moveDistMod + moveModeMod + conditionMod;
  }

  @override
  Widget build(BuildContext context) {
    final List<Person> persons = ref.watch(personsNotifierProvider);
    final List<Armor> environment = ref.watch(EnvironmentNotifierProvider);

    if (persons.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBackNavigation,
          ),
          title: const Text('Ranged Combat'),
        ),
        body: const Center(child: Text('No characters available.')),
      );
    }

    // Safely resolve route argument (handles direct URL / browser refresh)
    if (attackerIndex == null) {
      final routeArg = ModalRoute.of(context)?.settings.arguments;
      if (routeArg is int && routeArg >= 0 && routeArg < persons.length) {
        attackerIndex = routeArg;
      } else {
        attackerIndex = 0;
      }
      if (defenderIndex == attackerIndex && persons.length > 1) {
        defenderIndex = attackerIndex == 0 ? 1 : 0;
      }
    }

    if (attackerIndex! >= persons.length) attackerIndex = 0;
    if (defenderIndex >= persons.length) defenderIndex = 0;

    final Person attacker = persons[attackerIndex!];
    final Person defender = persons[defenderIndex];
    defenderCover = defender.coverLevel;

    // Reset selected weapon if switching to an attacker who doesn't own it
    if (_selectedWeapon != 'Select Weapon' &&
        !attacker.weapons.any((w) => w.weaponName == _selectedWeapon)) {
      _selectedWeapon = 'Select Weapon';
      selectedweaponIndex = 0;
      _selectedMode = 'Select Mode';
    }

    final bool hasPatient = attacker.traits.any(
      (t) => t.traitName == 'Patient',
    );
    final bool hasImpatient = attacker.traits.any(
      (t) => t.traitName == 'Impatient',
    );
    carefulMax = hasPatient ? 4 : (hasImpatient ? 2 : 3);
    if (carefulaim > carefulMax) carefulaim = carefulMax;

    final int effectiveDefenderTN = defenderTN + _defenderMovementPenalty();
    final toHitResult = CombatCalculator.calculateRangedToHitModifiers(
      attacker: attacker,
      selectedWeaponIndex: selectedweaponIndex,
      range: totalDamage.range,
      moveAttacker: moveAttacker,
      defenderCover: defenderCover,
      lineOfFire: lineOfFire,
      aimed: aimed,
      hitLocation: dropDownValue,
      offhand: offhand,
      vsMelee: vsMelee,
      secondTarget: target,
      friendlyInMelee: friendly,
      fromBehind: fromBehind,
      fireMode: _selectedMode,
      shotsPerMeter: shotsPerMeter,
      defenderTN: effectiveDefenderTN,
      skillModifiers: skillModifiers,
      carefulAim: carefulaim,
      losMode: losMode,
      customModifier: customModifier,
    );

    if (naturalRoll != null) {
      final modifiedRoll = naturalRoll! + toHitResult.totalModifier;
      totalDamage.MoS = modifiedRoll - toHitResult.targetNumber;
    }

    final Damage modDam = modifyDamageForMoSandEffect(totalDamage, 0);
    if (_selectedWeapon != 'Select Weapon' &&
        selectedweaponIndex >= 0 &&
        selectedweaponIndex < attacker.weapons.length) {
      final weapon = attacker.weapons[selectedweaponIndex];
      modDam.armorPiercing = CombatCalculator.effectiveArmorPiercing(
        armorPiercing: modDam.armorPiercing,
        range: totalDamage.range ?? 0,
        weaponRangeLong: weapon.rangeLong,
        weaponNotes: weapon.notes,
      );
    }

    // Look up the defender's specific linked barrier (persistent across swaps)
    final Armor? activeBarrier = defender.activeBarrierId == null
        ? null
        : environment
              .where((armor) => armor.id == defender.activeBarrierId)
              .firstOrNull;

    final barrierResolution =
        (activeBarrier != null && (activeBarrier.integrity ?? 0) > 0)
        ? CombatCalculator.resolveArmorLayers([activeBarrier], modDam)
        : null;
    final afterBarrierStep = barrierResolution?.steps.firstOrNull;
    final Damage fireDamage = afterBarrierStep?.damageAfter ?? modDam;

    final bool useBattleArmor = BA && defender.battleArmor != null;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isWideDesktop = screenWidth >= 960;

    final Widget attackerColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSideBanner(
          title: 'ATTACKER',
          subtitle: attacker.name ?? 'Shooter',
          color: Colors.amber.shade700,
          icon: Icons.gps_fixed,
        ),
        const SizedBox(height: 8),
        _buildAttackerIdentityCard(persons, attacker),
        _buildAttackerDataCard(attacker),
        _buildWeaponsOverview(persons),
        _buildSelectWeaponCard(attacker),
        _buildToHitCard(toHitResult, modDam, activeBarrier),
      ],
    );

    final Widget defenderColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSideBanner(
          title: 'DEFENDER',
          subtitle: defender.name ?? 'Target',
          color: Colors.blueGrey.shade700,
          icon: Icons.shield,
        ),
        const SizedBox(height: 8),
        _buildDefenderIdentityCard(persons, defender),
        _buildDefenderPositionAndCoverCard(
          attacker: attacker,
          defender: defender,
          barrier: activeBarrier,
          afterBarrierStep: afterBarrierStep,
        ),
        _buildDefenderHitAndArmorCard(
          defender: defender,
          useBattleArmor: useBattleArmor,
          fireDamage: fireDamage,
          activeBarrier: activeBarrier,
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: _handleBackNavigation,
        ),
        title: Text('Ranged Combat: ${attacker.name} vs ${defender.name}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.black87,
                foregroundColor: Colors.amber,
              ),
              onPressed: () => _swapCombatants(persons),
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Return Fire'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: isWideDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 1, child: attackerColumn),
                  const SizedBox(width: 14),
                  Expanded(flex: 1, child: defenderColumn),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  attackerColumn,
                  const Divider(height: 28, thickness: 2),
                  defenderColumn,
                ],
              ),
      ),
    );
  }

  Widget _buildSideBanner({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            '$title: ',
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 0.8,
            ),
          ),
          Expanded(
            child: Text(
              subtitle,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // LEFT COLUMN: ATTACKER WIDGETS
  // ===========================================================================

  Widget _buildAttackerIdentityCard(List<Person> persons, Person attacker) {
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey('attacker_${attacker.id}'),
            isExpanded: true,
            dropdownColor: const Color.fromARGB(250, 255, 214, 64),
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Select Shooter',
            ),
            initialValue: attacker.id,
            items: persons.map((Person p) {
              return DropdownMenuItem<String>(
                value: p.id,
                child: Text(
                  p.name ?? 'Unnamed',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: (newId) {
              if (newId == null) return;
              setState(() {
                _selectedWeapon = 'Select Weapon';
                _selectedMode = 'Select Mode';
                selectedweaponIndex = 0;
                attackerIndex = persons.indexWhere((e) => e.id == newId);
              });
            },
          ),
          const SizedBox(height: 8),
          CombatDataWidget(personIndex: attackerIndex!),
        ],
      ),
      'Attacker Status',
    );
  }

  Widget _buildAttackerDataCard(Person attacker) {
    final bool canAim =
        losMode == 'direct' &&
        _selectedMode != 'Burst' &&
        _selectedMode != 'Suppression';

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 155,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('attacker_move_$moveAttacker'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Attacker Movement',
                  ),
                  initialValue: moveAttacker,
                  items: _moveModes.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => moveAttacker = v);
                  },
                ),
              ),
              SizedBox(
                width: 195,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('los_$losMode'),
                  isExpanded: true,
                  initialValue: losMode,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Line of Sight',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'direct',
                      child: Text('Direct', style: TextStyle(fontSize: 13)),
                    ),
                    DropdownMenuItem(
                      value: 'blind',
                      child: Text(
                        'Blind Fire (-4)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'indirect_spotter',
                      child: Text(
                        'Indirect + Spotter (-2)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'indirect_no_spotter',
                      child: Text(
                        'Indirect No Spotter (-4)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() {
                    losMode = value ?? 'direct';
                    if (losMode != 'direct') {
                      aimed = false;
                      carefulaim = 0;
                    }
                  }),
                ),
              ),
              _stepperBox(
                label: 'Careful Aim (Max $carefulMax)',
                value: carefulaim,
                min: 0,
                max: canAim ? carefulMax : 0,
                onChanged: (val) => setState(() => carefulaim = val),
              ),
              EncumbranceDropdown(personIndex: attackerIndex!),
              _stepperBox(
                label: 'GM Mod',
                value: customModifier,
                min: -10,
                max: 10,
                showSign: true,
                onChanged: (val) => setState(() => customModifier = val),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _compactSwitch(
                'Stunned',
                attacker.condition.stunned,
                (v) => ref
                    .read(personsNotifierProvider.notifier)
                    .toggleStun(attackerIndex!),
                activeColor: Colors.red,
              ),
              _compactSwitch(
                'Surprised',
                attackerSurprised,
                (v) => attackerSurprised = v,
                activeColor: Colors.red,
              ),
              _compactSwitch('Off-hand', offhand, (v) => offhand = v),
              _compactSwitch('Defending vs Melee', vsMelee, (v) => vsMelee = v),
              _compactSwitch('2nd target', target, (v) => target = v),
              _compactSwitch(
                'Friendly in Melee',
                friendly,
                (v) => friendly = v,
              ),
              _compactSwitch(
                'Friendly in LoF',
                lineOfFire,
                (v) => lineOfFire = v,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Text(
              'Fatigue mod: ${fatigueMod(attacker)} | Encumbrance mod: ${CombatCalculator.encumbranceModifier(attacker)} | Injury L/R: ${leftMod(attacker)}/${rightMod(attacker)}',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
      'Attacker Data & Modifiers',
    );
  }

  Widget _buildWeaponsOverview(List<Person> persons) {
    final width = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (width > 1250)
          WeaponDataTile(personIndex: attackerIndex!)
        else if (width > 1100)
          WeaponDataTileMedium(personIndex: attackerIndex!)
        else
          WeaponDataTileSmall(personIndex: attackerIndex!),
        TextButton.icon(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) {
                return addWeapon(
                  onAddWeapon: (weapon) {
                    setState(() {
                      persons[attackerIndex!].weapons.add(weapon);
                    });
                  },
                );
              },
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Add weapon'),
        ),
      ],
    );
  }

  Widget _buildSelectWeaponCard(Person attacker) {
    final weaponList = attacker.weapons;
    final List<String> weaponNames = ['Select Weapon'];
    for (final w in weaponList) {
      weaponNames.add(w.weaponName);
    }

    final Weapon? selectedWeaponObj =
        (_selectedWeapon != 'Select Weapon' &&
            selectedweaponIndex >= 0 &&
            selectedweaponIndex < weaponList.length)
        ? weaponList[selectedweaponIndex]
        : null;

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 210,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('weapon_${attacker.id}_$_selectedWeapon'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Weapon',
                  ),
                  initialValue: _selectedWeapon,
                  items: weaponNames.map<DropdownMenuItem<String>>((value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedWeapon = newValue;
                      final weaponIndex = weaponList.indexWhere(
                        (e) => e.weaponName == _selectedWeapon,
                      );
                      if (weaponIndex != -1) {
                        totalDamage.damage = weaponList[weaponIndex].damage;
                        totalDamage.armorPiercing =
                            weaponList[weaponIndex].armorPiercing;
                        totalDamage.damageEffect =
                            weaponList[weaponIndex].damageEffect ?? ' ';
                        totalDamage.damageType =
                            weaponList[weaponIndex].damageType;
                        totalDamage.incendiary =
                            (weaponList[weaponIndex].notes ?? '')
                                .toUpperCase()
                                .contains('INCENDIARY');
                        totalDamage.MoS = 0;
                        selectedweaponIndex = weaponIndex;
                      }
                      _selectedMode = 'Select Mode';
                      shots = 0;
                      shotsPerMeter = 0;
                    });
                  },
                ),
              ),
              enterDamage(
                damage: totalDamage,
                onDamageChanged: (Damage damage) {
                  setState(() {
                    totalDamage = damage;
                  });
                },
              ),
            ],
          ),
          if (selectedWeaponObj != null)
            Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: Text(
                'Skill: ${selectedWeaponObj.weaponSkill}'
                '${selectedWeaponObj.shots != null ? ' | Ammo: ${selectedWeaponObj.shots}' : ''}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          if (totalDamage.damageEffect == 'B' && selectedWeaponObj != null)
            Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Burst: ${selectedWeaponObj.burst ?? 0}'),
                  Text('Recoil: ${selectedWeaponObj.recoil ?? 0}'),
                  DropdownButton<String>(
                    value: _selectedMode,
                    underline: Container(),
                    dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                    items:
                        const [
                          'Select Mode',
                          'Single',
                          'Controlled',
                          'Burst',
                          'Suppression',
                        ].map((value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              style: const TextStyle(fontSize: 13),
                            ),
                          );
                        }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        _selectedMode = newValue!;
                        totalDamage.fireMode = newValue;
                        if (newValue == 'Burst' || newValue == 'Suppression') {
                          aimed = false;
                        }
                      });
                    },
                  ),
                  enterBurstDamage(
                    burstRating: selectedWeaponObj.burst ?? 0,
                    mode: _selectedMode,
                    onShotsChanged: (int shotsVar, int shotsPerMeterVar) {
                      setState(() {
                        shots = shotsVar;
                        totalDamage.shotsFired = shotsVar;
                        shotsPerMeter = shotsPerMeterVar;
                      });
                    },
                    shots: totalDamage.shotsFired ?? 0,
                    shotsPerMeter: shotsPerMeter,
                  ),
                ],
              ),
            ),
        ],
      ),
      'Weapon & Fire Mode',
    );
  }

  Widget _buildToHitCard(
    RangedToHitResult toHitResult,
    Damage modDam,
    Armor? activeBarrier,
  ) {
    final minimumRoll = (toHitResult.targetNumber - toHitResult.totalModifier)
        .clamp(3, 30);
    final RangedToHitResult? rollResult = naturalRoll != null
        ? CombatCalculator.evaluateRangedRoll(
            result: toHitResult,
            naturalRoll: naturalRoll!,
          )
        : null;

    final bool isHit =
        naturalRoll != null &&
        naturalRoll != 2 &&
        (naturalRoll! + toHitResult.totalModifier >= toHitResult.targetNumber);

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                minimumRoll > 12
                    ? 'Need 12 + Bonus!'
                    : 'Need $minimumRoll+ on 2D6',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                key: const Key('ranged_need_roll'),
              ),
              Chip(
                label: Text(
                  'TN ${toHitResult.targetNumber} | Net '
                  '${toHitResult.totalModifier >= 0 ? '+' : ''}${toHitResult.totalModifier}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'You rolled (2D6):',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (int roll = 2; roll <= 12; roll++)
                SizedBox(
                  width: 40,
                  height: 34,
                  child: OutlinedButton(
                    key: Key('ranged_roll_$roll'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: naturalRoll == roll
                          ? Colors.amber
                          : null,
                      side: BorderSide(
                        color: naturalRoll == roll
                            ? Colors.black87
                            : Colors.black26,
                        width: naturalRoll == roll ? 1.5 : 1,
                      ),
                    ),
                    onPressed: () => setState(() => naturalRoll = roll),
                    child: Text(
                      '$roll',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: naturalRoll == roll
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (naturalRoll != null) ...[
            const SizedBox(height: 6),
            Text(
              'You rolled: $naturalRoll',
              key: const Key('ranged_natural_roll'),
            ),
          ],
          if (rollResult != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                naturalRoll == 2
                    ? 'FUMBLE!'
                    : rollResult.isCoverHit
                    ? 'COVER HIT! (Missed target due to cover — apply damage to barrier)'
                    : isHit
                    ? 'SUCCESS (MoS +${totalDamage.MoS ?? 0})'
                    : 'FAILURE (MoF ${totalDamage.MoS ?? 0})',
                key: const Key('ranged_roll_result'),
                style: TextStyle(
                  color: rollResult.isCoverHit
                      ? Colors.deepOrange
                      : isHit
                      ? Colors.green.shade800
                      : Colors.red.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Text(
            'MoS/MoF: ${totalDamage.MoS ?? 0}',
            key: const Key('ranged_mos_mof'),
          ),
          Text(
            'Modified Outgoing Damage: '
            '${modDam.armorPiercing}${modDam.damageType}/${modDam.damage}'
            '${modDam.damageEffect}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.remove_circle_outline, size: 18),
                onPressed:
                    attackerIndex == null ||
                        selectedweaponIndex < 0 ||
                        _selectedWeapon == 'Select Weapon'
                    ? null
                    : () {
                        final shotsUsed =
                            _selectedMode == 'Burst' ||
                                _selectedMode == 'Controlled'
                            ? (_selectedMode == 'Controlled'
                                  ? 3
                                  : (totalDamage.shotsFired ?? 1))
                            : _selectedMode == 'Suppression'
                            ? (shotsPerMeter > 0 ? shotsPerMeter : 1)
                            : 1;
                        ref
                            .read(personsNotifierProvider.notifier)
                            .consumeWeaponAmmo(
                              attackerIndex!,
                              selectedweaponIndex,
                              shotsUsed,
                            );
                      },
                label: const Text('Deduct Ammo'),
              ),
              if (rollResult != null &&
                  rollResult.isCoverHit &&
                  activeBarrier != null)
                FilledButton.icon(
                  icon: const Icon(Icons.broken_image, size: 18),
                  onPressed: () {
                    final barrierRes = CombatCalculator.resolveArmorLayers([
                      activeBarrier,
                    ], modDam);
                    final newInt =
                        barrierRes.updatedLayers.first.integrity ?? 0;
                    ref
                        .read(EnvironmentNotifierProvider.notifier)
                        .setBarrierIntegrity(activeBarrier.id, newInt);
                  },
                  label: Text('Apply Cover Hit to ${activeBarrier.name}'),
                ),
            ],
          ),
        ],
      ),
      'To Hit & Outgoing Damage',
    );
  }

  // ===========================================================================
  // RIGHT COLUMN: DEFENDER WIDGETS
  // ===========================================================================

  Widget _buildDefenderIdentityCard(List<Person> persons, Person defender) {
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey('defender_${defender.id}'),
            isExpanded: true,
            dropdownColor: const Color.fromARGB(250, 255, 214, 64),
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Select Target',
            ),
            initialValue: defender.id,
            items: persons.map((Person p) {
              return DropdownMenuItem<String>(
                value: p.id,
                child: Text(
                  p.name ?? 'Unnamed',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: (newId) {
              if (newId == null) return;
              setState(() {
                defenderIndex = persons.indexWhere((e) => e.id == newId);
                BA = false;
                protection = protectionForLocation(
                  persons[defenderIndex],
                  dropDownValue,
                  battleArmor: false,
                );
              });
            },
          ),
          const SizedBox(height: 8),
          CombatDataWidget(personIndex: defenderIndex),
        ],
      ),
      'Defender Status',
    );
  }

  Widget _buildDefenderPositionAndCoverCard({
    required Person attacker,
    required Person defender,
    required Armor? barrier,
    required ArmorLayerStep? afterBarrierStep,
  }) {
    final Weapon? weapon =
        (_selectedWeapon != 'Select Weapon' &&
            selectedweaponIndex >= 0 &&
            selectedweaponIndex < attacker.weapons.length)
        ? attacker.weapons[selectedweaponIndex]
        : null;

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _stepperBox(
                label: 'Range (m)',
                value: totalDamage.range ?? 0,
                min: 0,
                max: 2500,
                step: 5,
                onChanged: (val) => setState(() => totalDamage.range = val),
              ),
              if (weapon != null) ...[
                _rangePresetChip('PB (1m)', 1),
                _rangePresetChip(
                  'Short (${weapon.rangeShort}m)',
                  weapon.rangeShort,
                ),
                if (weapon.rangeMedium != null)
                  _rangePresetChip(
                    'Med (${weapon.rangeMedium}m)',
                    weapon.rangeMedium!,
                  ),
                if (weapon.rangeLong != null)
                  _rangePresetChip(
                    'Long (${weapon.rangeLong}m)',
                    weapon.rangeLong!,
                  ),
                if (weapon.rangeExtreme != null)
                  _rangePresetChip(
                    'Ext (${weapon.rangeExtreme}m)',
                    weapon.rangeExtreme!,
                  ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 150,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('defender_move_$moveDefender'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Defender Movement',
                  ),
                  initialValue: moveDefender,
                  items: _moveModes.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => moveDefender = v);
                  },
                ),
              ),
              _stepperBox(
                label: 'Defender Moved (m)',
                value: defenderDistanceMoved,
                min: 0,
                max: 300,
                step: 10,
                onChanged: (val) => setState(() => defenderDistanceMoved = val),
              ),
              SizedBox(
                width: 135,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('defender_size_$defenderSize'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Defender Size',
                  ),
                  initialValue: defenderSize,
                  items:
                      const <String>[
                        'Monstrous',
                        'VeryLarge',
                        'Large',
                        'Medium',
                        'Small',
                        'VerySmall',
                        'ExtremelySmall',
                        'Tiny',
                      ].map<DropdownMenuItem<String>>((value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value,
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                  onChanged: (newValue) {
                    setState(() => defenderSize = newValue ?? 'Medium');
                  },
                ),
              ),
              _compactSwitch(
                'Hit from behind',
                fromBehind,
                (v) => fromBehind = v,
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cover Level: ${defender.coverLevel.toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Defender Mod: ${_defenderMovementPenalty() >= 0 ? '+' : ''}${_defenderMovementPenalty()}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
          if (barrier != null) ...[
            const SizedBox(height: 6),
            Text(
              '${barrier.name ?? 'Barrier'} — BAR ${barrier.ballistic} | '
              'Integrity ${barrier.integrity ?? 0}/${barrier.maxIntegrity ?? 0}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (barrier.maxIntegrity ?? 0) == 0
                  ? 0
                  : (barrier.integrity ?? 0) / (barrier.maxIntegrity ?? 1),
            ),
            if (afterBarrierStep != null)
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  'After Barrier: ${afterBarrierStep.damageAfter.armorPiercing}'
                  '${afterBarrierStep.damageAfter.damageType}/'
                  '${afterBarrierStep.damageAfter.damage}'
                  '${afterBarrierStep.damageAfter.damageEffect}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.security, size: 18),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      CoverBarrierDialog(defenderIndex: defenderIndex),
                ),
                label: const Text('Select / Share Cover'),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.directions_walk, size: 18),
                onPressed: defender.coverLevel == 'none'
                    ? null
                    : () => ref
                          .read(personsNotifierProvider.notifier)
                          .clearDefenderCover(defenderIndex),
                label: const Text('Leave Cover'),
              ),
              if (barrier != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.remove, size: 18),
                  onPressed: () => ref
                      .read(EnvironmentNotifierProvider.notifier)
                      .damageBarrier(barrier.id, 1),
                  label: const Text('Damage Cover'),
                ),
            ],
          ),
        ],
      ),
      'Defender Position & Cover',
    );
  }

  Widget _buildBattleArmorOptions(Person defender) {
    final suit = defender.battleArmor!.armor.firstOrNull;
    if (suit == null) return const SizedBox.shrink();
    final notifier = ref.read(personsNotifierProvider.notifier);

    return Wrap(
      spacing: 14,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _compactSwitch(
          'Exoskeleton',
          suit.exoskeleton,
          (v) => notifier.setBattleArmorOptions(defenderIndex, exoskeleton: v),
        ),
        if (suit.exoskeleton)
          _compactSwitch(
            'Extended Life Support',
            suit.extendedLifeSupport,
            (v) => notifier.setBattleArmorOptions(
              defenderIndex,
              extendedLifeSupport: v,
            ),
          ),
        _compactSwitch(
          'Fire-Resistant',
          suit.fireResistant,
          (v) =>
              notifier.setBattleArmorOptions(defenderIndex, fireResistant: v),
        ),
        _compactSwitch(
          'Incendiary hit',
          totalDamage.incendiary,
          (v) => totalDamage.incendiary = v,
          activeColor: Colors.deepOrange,
        ),
      ],
    );
  }

  Widget _buildDefenderHitAndArmorCard({
    required Person defender,
    required bool useBattleArmor,
    required Damage fireDamage,
    required Armor? activeBarrier,
  }) {
    final bool canAim =
        losMode == 'direct' &&
        _selectedMode != 'Burst' &&
        _selectedMode != 'Suppression';

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (canAim)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Aimed Shot:'),
                    Switch(
                      value: aimed,
                      activeThumbColor: Colors.green,
                      inactiveThumbColor: Colors.grey,
                      onChanged: (bool value) => setState(() => aimed = value),
                    ),
                  ],
                ),
              SizedBox(
                width: 210,
                child: DropdownButton<String>(
                  isExpanded: true,
                  focusColor: Colors.transparent,
                  underline: Container(color: Colors.transparent),
                  dropdownColor: Colors.amberAccent,
                  value: dropDownValue,
                  onChanged: (v) {
                    setState(() {
                      dropDownValue = v!;
                      protection = protectionForLocation(
                        defender,
                        dropDownValue,
                        battleArmor: useBattleArmor,
                      );
                    });
                  },
                  items: _hitLocationOptions.map((item) {
                    return DropdownMenuItem<String>(
                      value: item['value'],
                      child: Text(
                        item['label']!,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          if (defender.battleArmor != null) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Personal Armor'),
                Switch(
                  value: useBattleArmor,
                  activeThumbColor: Colors.blue,
                  inactiveThumbColor: Colors.amber,
                  onChanged: (bool value) {
                    setState(() {
                      BA = value;
                      protection = protectionForLocation(
                        defender,
                        dropDownValue,
                        battleArmor: BA,
                      );
                    });
                  },
                ),
                const Text('Battle Armor'),
              ],
            ),
            if (useBattleArmor) ...[
              _buildBattleArmorOptions(defender),
              BattleArmorDiagram(defender.battleArmor!, defenderIndex),
            ],
          ],
          if (dropDownValue != 'Location') ...[
            const SizedBox(height: 8),
            TakeFire(
              personIndex: defenderIndex,
              totalDamage: fireDamage,
              function: (value) {
                if (activeBarrier != null &&
                    (activeBarrier.integrity ?? 0) > 0) {
                  final barrierRes = CombatCalculator.resolveArmorLayers([
                    activeBarrier,
                  ], modifyDamageForMoSandEffect(totalDamage, 0));
                  final newIntegrity =
                      barrierRes.updatedLayers.first.integrity ?? 0;
                  ref
                      .read(EnvironmentNotifierProvider.notifier)
                      .setBarrierIntegrity(activeBarrier.id, newIntegrity);
                }
                setState(() {
                  totalDamage = Damage(
                    0,
                    totalDamage.damageType,
                    0,
                    totalDamage.damageEffect,
                    totalDamage.range,
                    0,
                    ' ',
                    0,
                    incendiary: totalDamage.incendiary,
                  );
                  dropDownValue = 'Location';
                  _selectedMode = 'Select Mode';
                  naturalRoll = null;
                });
              },
              dropDownValue: dropDownValue,
              protection: protection,
              fireMode: _selectedMode,
              shotsFired: shots,
            ),
          ],
        ],
      ),
      'Hit Location & Armor Resolution',
    );
  }

  // ===========================================================================
  // SHARED iPad-FRIENDLY UI HELPERS
  // ===========================================================================

  Widget _stepperBox({
    required String label,
    required int value,
    required int min,
    required int max,
    int step = 1,
    bool showSign = false,
    required ValueChanged<int> onChanged,
  }) {
    final String display = showSign && value > 0 ? '+$value' : '$value';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(fontSize: 12)),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(Icons.remove, size: 16),
            onPressed: value > min
                ? () => onChanged((value - step).clamp(min, max))
                : null,
          ),
          Text(
            display,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(Icons.add, size: 16),
            onPressed: value < max
                ? () => onChanged((value + step).clamp(min, max))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _rangePresetChip(String label, int meters) {
    final bool isSelected = totalDamage.range == meters;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: isSelected,
      selectedColor: Colors.amber,
      onSelected: (_) => setState(() => totalDamage.range = meters),
    );
  }

  Widget _compactSwitch(
    String label,
    bool value,
    ValueChanged<bool> onChanged, {
    Color activeColor = Colors.green,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        Switch(
          value: value,
          activeThumbColor: activeColor,
          inactiveThumbColor: Colors.grey,
          onChanged: (v) => setState(() => onChanged(v)),
        ),
      ],
    );
  }
}
