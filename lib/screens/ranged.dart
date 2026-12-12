// ignore_for_file: file_names, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/damage.dart';
import '../models/skills.dart';
import '../provider/persons_provider.dart';
import '../provider/environment_provider.dart';

import '../utils/MoSandEffect.dart';
import '../utils/armorLocation.dart';

import '../data/skills.dart';
import '../models/armor.dart';
import '../models/weapon.dart';
import '../models/person.dart';

import '../utils/modifiers.dart';
import '../services/combat_calculator.dart';
import '../widgets/addBarrier.dart';
import '../widgets/addWeapon.dart';
import '../widgets/armorsList.dart';
import '../widgets/battleArmorDiagram.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/determineToHitModifier.dart';
import '../widgets/enterDamage.dart';
import '../widgets/weaponDataTile.dart';
import '../widgets/takeFire.dart';
import '../widgets/myCard.dart';
import '../widgets/cover_barrier_dialog.dart';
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
  int? defenderDistance = 0;
  bool lineOfFire = false;
  int? attackerIndex;
  int attackerTN = 0;

  // Attacker state
  bool offhand = false;
  bool vsMelee = false;
  bool target = false;
  bool friendly = false;
  int carefulaim = 0;
  int carefulMax = 3;
  String moveAttacker = 'Walk';
  bool attackerStunned = false;
  bool attackerSurprised = false;

  // Defender state
  bool fromBehind = false;
  int movement = 0;
  int defenderTN = 0;
  bool BA = false;

  List<Armor> protection = [];
  String? _selectedMode = 'Select Mode';
  int shots = 0;
  int shotsPerMeter = 0;
  String losMode = 'direct';
  int customModifier = 0;
  int? naturalRoll;

  late final TextEditingController _aimController;
  late final TextEditingController _movementController;

  @override
  void initState() {
    super.initState();
    _aimController = TextEditingController(text: '0');
    _movementController = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    _aimController.dispose();
    _movementController.dispose();
    super.dispose();
  }

  String? get errorText {
    final text = _aimController.text;
    if (text.isEmpty) return 'Empty';
    final parsed = int.tryParse(text);
    if (parsed == null) return 'Invalid';
    if (parsed > carefulMax) return 'Max $carefulMax';
    if (parsed < 0) return 'Min 0';
    return null;
  }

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
      final formerAttackerMovement = moveAttacker;
      final preservedRange = totalDamage.range;
      attackerIndex = defenderIndex;
      defenderIndex = oldAttacker;
      totalDamage.range = preservedRange;
      moveAttacker = formerAttackerMovement;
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

    var modDam = modifyDamageForMoSandEffect(totalDamage, 0);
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
    attackerStunned = attacker.condition.stunned;

    final bool hasPatient = attacker.traits.any(
      (t) => t.traitName == 'Patient',
    );
    final bool hasImpatient = attacker.traits.any(
      (t) => t.traitName == 'Impatient',
    );
    carefulMax = hasPatient ? 4 : (hasImpatient ? 2 : 3);

    final bool useBattleArmor = BA && defender.battleArmor != null;
    final toHitResult = _calculateRangedToHit(persons);

    final envResolution = environment.isNotEmpty
        ? CombatCalculator.resolveArmorLayers([environment[0]], modDam)
        : null;
    final afterLayer1Step = envResolution?.steps.firstOrNull;
    final Damage firedamage = afterLayer1Step?.damageAfter ?? totalDamage;

    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isWideDesktop = screenWidth >= 980;

    final Widget leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildMatchupCard(persons, attacker, defender),
        _buildOwnDataCard(persons),
        _buildTargetDataCard(persons),
        _buildSpecialModifiersCard(attacker),
        myOutlineCard(
          addBarrier(
            barrier: (wall) {
              ref.read(EnvironmentNotifierProvider.notifier).addBarrier(wall);
            },
          ),
        ),
        if (environment.isNotEmpty)
          armorsList(
            armor: environment,
            title: 'Barriers',
            onArmorChanged: (armor) {
              setState(() {});
            },
          ),
      ],
    );

    final Widget rightColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildWeaponsOverview(persons),
        _buildSelectWeaponCard(attacker),
        _buildToHitCard(toHitResult, modDam),
        if (environment.isNotEmpty &&
            protection.isNotEmpty &&
            afterLayer1Step != null)
          myCard(
            Text(
              'Out of weapon: ${modDam.armorPiercing}${modDam.damageType}/${modDam.damage}${modDam.damageEffect}\n'
              'After ${afterLayer1Step.after.name}: ${afterLayer1Step.damageAfter.armorPiercing}${afterLayer1Step.damageAfter.damageType}/${afterLayer1Step.damageAfter.damage}${afterLayer1Step.damageAfter.damageEffect}',
            ),
            'After 1st Barrier',
          ),
        if (defender.battleArmor != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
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
          ),
          if (useBattleArmor)
            BattleArmorDiagram(defender.battleArmor!, defenderIndex),
        ],
        if (dropDownValue != 'Location')
          TakeFire(
            personIndex: defenderIndex,
            totalDamage: firedamage,
            function: (value) {
              setState(() {
                totalDamage = Damage(
                  0,
                  totalDamage.damageType,
                  0,
                  totalDamage.damageEffect,
                  0,
                  0,
                  ' ',
                  0,
                );
                dropDownValue = 'Location';
                _selectedMode = 'Select Mode';
              });
            },
            dropDownValue: dropDownValue,
            protection: protection,
            fireMode: _selectedMode,
            shotsFired: shots,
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
          TextButton.icon(
            onPressed: () => _swapCombatants(persons),
            icon: const Icon(Icons.swap_horiz, color: Colors.black87),
            label: const Text(
              '⇄ Return Fire',
              style: TextStyle(color: Colors.black87),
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
                  Expanded(flex: 5, child: leftColumn),
                  const SizedBox(width: 12),
                  Expanded(flex: 6, child: rightColumn),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [leftColumn, rightColumn],
              ),
      ),
    );
  }

  /// Side-by-side picker for Attacker and Target + quick combat status
  Widget _buildMatchupCard(
    List<Person> persons,
    Person attacker,
    Person defender,
  ) {
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: selectAttacker(persons, attacker)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: IconButton(
                  tooltip: 'Swap Attacker & Target',
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => _swapCombatants(persons),
                ),
              ),
              Expanded(child: selectPerson(persons, defender)),
            ],
          ),
          const SizedBox(height: 8),
          CombatDataWidget(personIndex: attackerIndex!),
        ],
      ),
      'Combatants (Shooter vs Target)',
    );
  }

  /// Compact, single-flow card for Own Data (no wasted whitespace)
  Widget _buildOwnDataCard(List<Person> persons) {
    return myCard(
      Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 75,
            child: TextField(
              controller: _movementController,
              keyboardType: TextInputType.number,
              onChanged: (input) {
                final val = int.tryParse(input) ?? 0;
                setState(() {
                  movement = val;
                  defenderDistance = val;
                });
              },
              decoration: const InputDecoration(
                isDense: true,
                labelText: 'Moved (m)',
              ),
            ),
          ),
          SizedBox(width: 145, child: selectMovement()),
          SizedBox(width: 130, child: selectSize()),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Stunned:'),
              Switch(
                value: attackerStunned,
                activeThumbColor: Colors.red,
                inactiveThumbColor: Colors.green,
                onChanged: (bool value) {
                  setState(() {
                    ref
                        .read(personsNotifierProvider.notifier)
                        .toggleStun(attackerIndex!);
                    attackerStunned = ref
                        .read(personsNotifierProvider)[attackerIndex!]
                        .condition
                        .stunned;
                  });
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Surprised:'),
              Switch(
                value: attackerSurprised,
                activeThumbColor: Colors.red,
                inactiveThumbColor: Colors.green,
                onChanged: (bool value) {
                  setState(() {
                    attackerSurprised = value;
                  });
                },
              ),
            ],
          ),
          enterOwnTN(
            onChanged: (int value) {
              setState(() {
                attackerTN = value;
              });
            },
            tn: calculateOwnModifier(persons),
          ),
          DropdownButtonFormField<String>(
            initialValue: losMode,
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Line of Sight',
            ),
            items: const [
              DropdownMenuItem(value: 'direct', child: Text('Direct')),
              DropdownMenuItem(value: 'blind', child: Text('Blind Fire (-4)')),
              DropdownMenuItem(
                value: 'indirect_spotter',
                child: Text('Indirect + Spotter (-2)'),
              ),
              DropdownMenuItem(
                value: 'indirect_no_spotter',
                child: Text('Indirect No Spotter (-4)'),
              ),
            ],
            onChanged: (value) => setState(() {
              losMode = value ?? 'direct';
              if (losMode != 'direct') aimed = false;
            }),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('GM'),
              IconButton(
                onPressed: customModifier > -10
                    ? () => setState(() => customModifier--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Text('$customModifier'),
              IconButton(
                onPressed: customModifier < 10
                    ? () => setState(() => customModifier++)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
      'Own Data',
    );
  }

  Widget _buildTargetDataCard(List<Person> persons) {
    final defender = persons[defenderIndex];
    final barrier = defender.activeBarrierId == null
        ? null
        : ref
              .watch(EnvironmentNotifierProvider)
              .where((armor) => armor.id == defender.activeBarrierId)
              .firstOrNull;
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              enterRange(
                onRangeChanged: (Damage damage) {
                  setState(() {
                    totalDamage = damage;
                  });
                },
                damage: totalDamage,
              ),
              SizedBox(width: 140, child: selectSize()),
              enterDefenseTN(
                onChanged: (int value) {
                  setState(() {
                    defenderTN = value;
                  });
                },
                tn: defenderTN,
              ),
            ],
          ),
          Text('Cover: ${defender.coverLevel}'),
          if (barrier != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${barrier.name ?? 'Barrier'}  '
                  'BAR ${barrier.ballistic}  '
                  'Integrity ${barrier.integrity ?? 0}/${barrier.maxIntegrity ?? 0}',
                ),
                LinearProgressIndicator(
                  value: (barrier.maxIntegrity ?? 0) == 0
                      ? 0
                      : (barrier.integrity ?? 0) / (barrier.maxIntegrity ?? 1),
                ),
              ],
            ),
          Wrap(
            children: [
              FilledButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      CoverBarrierDialog(defenderIndex: defenderIndex),
                ),
                child: const Text('Select / Share Cover'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: defender.coverLevel == 'none'
                    ? null
                    : () => ref
                          .read(personsNotifierProvider.notifier)
                          .clearDefenderCover(defenderIndex),
                child: const Text('Leave Cover'),
              ),
              if (barrier != null)
                OutlinedButton(
                  onPressed: () => ref
                      .read(EnvironmentNotifierProvider.notifier)
                      .damageBarrier(barrier.id, 1),
                  child: const Text('Damage Cover'),
                ),
            ],
          ),
        ],
      ),
      'Defender Position & Cover',
    );
  }

  Widget _buildSpecialModifiersCard(Person attacker) {
    return myCard(
      Wrap(
        spacing: 16,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _compactSwitch('From behind', fromBehind, (v) => fromBehind = v),
          _compactSwitch('Defending vs Melee', vsMelee, (v) => vsMelee = v),
          _compactSwitch('2nd target', target, (v) => target = v),
          _compactSwitch('Friendly in Melee', friendly, (v) => friendly = v),
          _compactSwitch('Friendly in LoF', lineOfFire, (v) => lineOfFire = v),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Dominant'),
              Switch(
                value: offhand,
                activeThumbColor: Colors.blue,
                inactiveThumbColor: Colors.green,
                onChanged: (v) => setState(() => offhand = v),
              ),
              const Text('Off hand'),
            ],
          ),
          if (!(_selectedMode == 'Burst' ||
              _selectedMode == 'Suppression' ||
              _selectedMode == 'Controlled'))
            SizedBox(
              width: 90,
              child: TextField(
                controller: _aimController,
                keyboardType: TextInputType.number,
                onChanged: (input) {
                  setState(() {
                    carefulaim = int.tryParse(input) ?? 0;
                  });
                },
                decoration: InputDecoration(
                  isDense: true,
                  errorText: errorText,
                  labelText: 'Aim (Max $carefulMax)',
                ),
              ),
            ),
          Text(
            'Fatigue: ${fatigueMod(attacker)} | Injury L/R: ${leftMod(attacker)}/${rightMod(attacker)}',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
      'Special Modifiers',
    );
  }

  Widget _compactSwitch(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        Switch(
          value: value,
          activeThumbColor: Colors.green,
          inactiveThumbColor: Colors.grey,
          onChanged: (v) => setState(() => onChanged(v)),
        ),
      ],
    );
  }

  Widget _buildWeaponsOverview(List<Person> persons) {
    final width = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (width > 685)
          WeaponDataTile(personIndex: attackerIndex!)
        else if (width > 607)
          WeaponDataTileMedium(personIndex: attackerIndex!)
        else if (width > 395)
          WeaponDataTileSmall(personIndex: attackerIndex!)
        else
          WeaponDataTileXSmall(personIndex: attackerIndex!),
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
    final bool useBattleArmor =
        BA &&
        ref.read(personsNotifierProvider)[defenderIndex].battleArmor != null;
    final defender = ref.read(personsNotifierProvider)[defenderIndex];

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
              SizedBox(width: 200, child: selectWeapon(attackerIndex!)),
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
          if (totalDamage.damageEffect == 'B' &&
              attacker.weapons.isNotEmpty &&
              selectedweaponIndex < attacker.weapons.length)
            burstFireWidget(
              totalDamage,
              attacker.weapons[selectedweaponIndex],
              _selectedMode!,
            ),
          if (_selectedWeapon != 'Select Weapon' &&
              selectedweaponIndex < attacker.weapons.length)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                'Skill: ${attacker.weapons[selectedweaponIndex].weaponSkill}',
              ),
            ),
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!(_selectedMode == 'Burst' ||
                      _selectedMode == 'Suppression') &&
                  losMode == 'direct')
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Aimed Shot:'),
                    Switch(
                      value: aimed,
                      activeThumbColor: Colors.green,
                      inactiveThumbColor: Colors.grey,
                      onChanged: (bool value) {
                        setState(() {
                          aimed = value;
                        });
                      },
                    ),
                  ],
                ),
              DropdownButton<String>(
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
                items:
                    const <String>[
                      'Location',
                      'Head',
                      'Chest',
                      'Abdomen',
                      'Left arm',
                      'Right arm',
                      'Right hand',
                      'Left hand',
                      'Left leg',
                      'Right leg',
                      'Left foot',
                      'Right foot',
                    ].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value,
                          style: const TextStyle(fontSize: 14.0),
                        ),
                      );
                    }).toList(),
              ),
            ],
          ),
        ],
      ),
      'Select Weapon & Target Location',
    );
  }

  Widget _buildToHitCard(RangedToHitResult toHitResult, Damage modDam) {
    final minimumRoll = (toHitResult.targetNumber - toHitResult.totalModifier)
        .clamp(3, 30);
    RangedToHitResult? rollResult;
    if (naturalRoll != null) {
      rollResult = CombatCalculator.evaluateRangedRoll(
        result: toHitResult,
        naturalRoll: naturalRoll!,
      );
      final modifiedRoll = naturalRoll! + toHitResult.totalModifier;
      final margin = modifiedRoll - toHitResult.targetNumber;
      totalDamage.MoS = margin;
    }
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need $minimumRoll+ on 2D6',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
            key: const Key('ranged_need_roll'),
          ),
          Text(
            'TN ${toHitResult.targetNumber}, Net Mod '
            '${toHitResult.totalModifier >= 0 ? '+' : ''}${toHitResult.totalModifier}',
          ),
          Wrap(
            spacing: 4,
            children: [
              for (int roll = 2; roll <= 12; roll++)
                OutlinedButton(
                  key: Key('ranged_roll_$roll'),
                  onPressed: () => setState(() => naturalRoll = roll),
                  child: Text('$roll'),
                ),
            ],
          ),
          if (naturalRoll != null)
            Text(
              'You rolled: $naturalRoll',
              key: const Key('ranged_natural_roll'),
            ),
          if (rollResult != null)
            Text(
              rollResult.isCoverHit
                  ? 'COVER HIT!'
                  : (naturalRoll! + toHitResult.totalModifier >=
                            toHitResult.targetNumber
                        ? 'SUCCESS'
                        : 'FAILURE'),
              key: const Key('ranged_roll_result'),
              style: TextStyle(
                color:
                    rollResult.isCoverHit ||
                        (naturalRoll! + toHitResult.totalModifier >=
                            toHitResult.targetNumber)
                    ? Colors.green
                    : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          Text(
            'Modified Outgoing Damage: '
            '${modDam.armorPiercing}${modDam.damageType}/${modDam.damage}'
            '${modDam.damageEffect}',
          ),
          Text(
            'MoS/MoF: ${totalDamage.MoS ?? 0}',
            key: const Key('ranged_mos_mof'),
          ),
          OutlinedButton(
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
                              : totalDamage.shotsFired ?? 1)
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
            child: const Text('Deduct Ammo'),
          ),
        ],
      ),
      'To Hit & Outgoing Damage',
    );
  }

  Widget burstFireWidget(Damage weaponDamage, Weapon weapon, String mode) {
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Burst: ${weapon.burst} '),
        Text('Recoil: ${weapon.recoil} '),
        selectFireMode(attackerIndex!),
        enterBurstDamage(
          burstRating: weapon.burst ?? 0,
          mode: mode,
          onShotsChanged: (int shotsVar, int shotsPerMeterVar) {
            setState(() {
              totalDamage.shotsFired = shotsVar;
              shotsPerMeter = shotsPerMeterVar;
            });
          },
          shots: totalDamage.shotsFired ?? 0,
          shotsPerMeter: shotsPerMeter,
        ),
      ],
    );
  }

  int calculateOwnModifier(List<Person> persons) {
    if (attackerIndex == null) return 0;
    return CombatCalculator.calculateRangedOwnDefenseModifier(
      person: persons[attackerIndex!],
      moveMode: moveAttacker,
      size: defenderSize,
      distanceMoved: movement,
      stunned: attackerStunned,
      surprised: attackerSurprised,
    );
  }

  RangedToHitResult _calculateRangedToHit(List<Person> persons) {
    if (attackerIndex == null) {
      return const RangedToHitResult(totalModifier: 0, targetNumber: 0);
    }
    return CombatCalculator.calculateRangedToHitModifiers(
      attacker: persons[attackerIndex!],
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
      fireMode: _selectedMode ?? 'Select Mode',
      shotsPerMeter: shotsPerMeter,
      defenderTN: defenderTN,
      skillModifiers: skillModifiers,
      carefulAim: carefulaim,
      losMode: losMode,
      customModifier: customModifier,
    );
  }

  int calculateTotalModifiers(List<Person> persons) {
    return _calculateRangedToHit(persons).totalModifier;
  }

  Widget selectAttacker(List<Person> persons, Person attacker) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        isDense: true,
        labelText: 'Attacker (Shooter)',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 14, color: const Color.fromARGB(160, 0, 0, 0)),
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
          attackerIndex = persons.indexWhere((element) => element.id == newId);
        });
      },
    );
  }

  Widget selectPerson(List<Person> persons, Person defender) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        isDense: true,
        labelText: 'Target (Defender)',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 14, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: defender.id,
      items: persons.map((Person p) {
        return DropdownMenuItem<String>(
          value: p.id,
          child: Text(
            p.name ?? 'Unnamed',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14.0),
          ),
        );
      }).toList(),
      onChanged: (newId) {
        if (newId == null) return;
        setState(() {
          defenderIndex = persons.indexWhere((element) => element.id == newId);
          BA = false;
          protection = protectionForLocation(
            persons[defenderIndex],
            dropDownValue,
            battleArmor: false,
          );
        });
      },
    );
  }

  Widget selectMovement() {
    const List<String> moveList = <String>[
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
    return DropdownButtonFormField<String>(
      isExpanded: true,
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        isDense: true,
        labelText: 'Movement Type',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 14, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: moveAttacker,
      items: moveList.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
      onChanged: (v) {
        setState(() {
          moveAttacker = v!;
        });
      },
    );
  }

  Widget selectWeapon(int attackerIndex) {
    final weaponList = ref
        .watch(personsNotifierProvider)[attackerIndex]
        .weapons;
    final List<Person> persons = ref.watch(personsNotifierProvider);

    final List<String> weaponNames = ['Select Weapon'];
    for (final w in weaponList) {
      weaponNames.add(w.weaponName);
    }

    return DropdownButtonFormField<String>(
      isExpanded: true,
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
      decoration: InputDecoration(
        isDense: true,
        labelText: 'Weapon',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 14, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: _selectedWeapon,
      onChanged: (newValue) {
        setState(() {
          _selectedWeapon = newValue;
          final weaponIndex = weaponList.indexWhere(
            (element) => element.weaponName == _selectedWeapon,
          );
          if (weaponIndex != -1) {
            totalDamage.damage = weaponList[weaponIndex].damage;
            totalDamage.armorPiercing = weaponList[weaponIndex].armorPiercing;
            totalDamage.damageEffect =
                weaponList[weaponIndex].damageEffect ?? ' ';
            totalDamage.damageType = weaponList[weaponIndex].damageType;
            totalDamage.MoS = 0;
            selectedweaponIndex = weaponIndex;
            GetWeaponMods(persons[attackerIndex], weaponIndex);
          }
          _selectedMode = 'Select Mode';
          shots = 0;
          shotsPerMeter = 0;
        });
      },
      items: weaponNames.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
    );
  }

  Widget selectFireMode(int attackerIndex) {
    const List<String> modes = [
      'Select Mode',
      'Burst',
      'Single',
      'Controlled',
      'Suppression',
    ];

    return DropdownButton<String>(
      value: _selectedMode,
      onChanged: (newValue) {
        setState(() {
          _selectedMode = newValue;
          totalDamage.fireMode = newValue;
          if (newValue == 'Burst' || newValue == 'Suppression') {
            aimed = false;
          }
        });
      },
      items: modes.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
      dropdownColor: const Color.fromARGB(150, 255, 214, 64),
      underline: Container(),
      isExpanded: false,
    );
  }

  int UntrainedSkillMods(Skill skill, Person person) {
    final String complexity = skill.complexity;
    int score = 0;

    switch (complexity) {
      case 'SB':
        score =
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) -
            4;
        setState(() => targetNumber = 12);
        break;
      case 'CB':
        score =
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) -
            5;
        setState(() => targetNumber = 12);
        break;
      case 'SA':
        score =
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) +
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link2!, person) -
            4;
        setState(() => targetNumber = 18);
        break;
      case 'CA':
        score =
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link1, person) +
            ref
                .read(personsNotifierProvider.notifier)
                .getAttributeScore(skill.link2!, person) -
            5;
        setState(() => targetNumber = 18);
        break;
    }
    return score;
  }

  dynamic GetWeaponMods(Person person, int weaponIndex) {
    final Skill mySkill = findSkillFromData(
      person.weapons[weaponIndex].weaponSkill,
    );
    final int skillIndex = person.skills.indexWhere(
      (element) => element.skillName == person.weapons[weaponIndex].weaponSkill,
    );

    if (skillIndex == -1 || person.skills[skillIndex].skillLevel == null) {
      return UntrainedSkillMods(mySkill, person);
    }

    int skillLevel = person.skills[skillIndex].skillLevel!;
    final int linkModifier1 = ref
        .read(personsNotifierProvider.notifier)
        .getAttributeModifier(mySkill.link1, person);
    final int linkModifier2 = mySkill.link2 != null
        ? ref
              .read(personsNotifierProvider.notifier)
              .getAttributeModifier(mySkill.link2!, person)
        : 0;
    final int link = linkModifier1 + linkModifier2;

    final bool hasSpecSkill =
        !(person.skills[skillIndex].specialisation == null ||
            person.skills[skillIndex].specialisation == '');
    final bool usesSpecSkill =
        (person.skills[skillIndex].specialisation ==
        person.weapons[weaponIndex].weaponSpecialisation);
    if (hasSpecSkill) {
      skillLevel += usesSpecSkill ? 1 : -1;
    }

    setState(() {
      targetNumber = mySkill.targetNumber;
    });
    return skillLevel + link;
  }

  Widget selectCover() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        labelText: 'Cover',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 14, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: defenderCover,
      onChanged: (newValue) {
        setState(() {
          defenderCover = newValue ?? 'none';
        });
      },
      items: cover.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
    );
  }

  Widget selectSize() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        labelText: 'Size',
        labelStyle: Theme.of(context).textTheme.titleMedium!
            .copyWith(fontSize: 14, color: const Color.fromARGB(160, 0, 0, 0)),
      ),
      initialValue: defenderSize,
      onChanged: (newValue) {
        setState(() {
          defenderSize = newValue ?? 'Medium';
        });
      },
      items: size.map<DropdownMenuItem<String>>((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value, style: const TextStyle(fontSize: 14.0)),
        );
      }).toList(),
      dropdownColor: const Color.fromARGB(250, 255, 214, 64),
    );
  }
}
