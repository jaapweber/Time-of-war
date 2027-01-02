// ignore_for_file: file_names, non_constant_identifier_names

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../models/person.dart';
import '../models/weapon.dart';
import '../provider/combat_turn_provider.dart';
import '../provider/environment_provider.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../services/roll_rules.dart';
import '../services/weapon_rules.dart';
import '../utils/MoSandEffect.dart';
import '../utils/armorLocation.dart';
import '../utils/modifiers.dart';
import '../widgets/battleArmorDiagram.dart';
import '../widgets/bonus_dice_row.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/cover_barrier_dialog.dart';
import '../widgets/edge_panel.dart';
import '../widgets/encumbrance_dropdown.dart';
import '../widgets/hit_location_dropdown.dart';
import '../widgets/myCard.dart';
import '../widgets/takeFire.dart';
import '../widgets/ranged_weapon_card.dart';
import '../widgets/stepper_box.dart';
import '../utils/combat_pair.dart';
import 'home_screen.dart';
import 'melee.dart';

class RangedCombatFire extends ConsumerStatefulWidget {
  const RangedCombatFire({super.key});

  static const routeName = '/RangedCombatFire';
  @override
  ConsumerState<RangedCombatFire> createState() => RangedCombatFireState();
}

class RangedCombatFireState extends ConsumerState<RangedCombatFire> {
  Damage totalDamage = Damage(0, 'B', 0, ' ', 0, 0, ' ', 0);
  int? _weaponIndex;
  int defenderIndex = 0;
  int skillModifiers = 0;
  String defenderCover = 'none';
  /// Picked by hand; otherwise it follows from the battle armor.
  String? _pickedSize;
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
  String losMode = 'direct';
  int customModifier = 0;
  int? naturalRoll;
  List<int> _bonusDice = const [];
  EdgeOnRoll _edge = const EdgeOnRoll();

  // Defender state
  bool fromBehind = false;
  String moveDefender = 'Stand';
  int defenderDistanceMoved = 0;
  bool defenderSurprised = false;

  /// Meters from the impact point, for area-effect weapons.
  int? _blastDistance;
  int? _scatterRoll;
  bool BA = false;
  List<Armor> protection = [];
  FireMode _fireMode = FireMode.single;
  int shots = 2;
  int shotsPerMeter = 1;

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

  void _handleBackNavigation() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(Home.routeName);
    }
  }

  /// Drops everything that belonged to the previous weapon.
  void _clearWeapon() {
    _weaponIndex = null;
    _fireMode = FireMode.single;
    totalDamage = Damage(0, 'B', 0, ' ', totalDamage.range, 0, ' ', 0);
    _clearAttack();
  }

  /// The next attack starts without roll or Edge.
  void _clearAttack() {
    _clearRoll();
    _edge = const EdgeOnRoll();
  }

  void _clearRoll() {
    naturalRoll = null;
    _bonusDice = const [];
    _scatterRoll = null;
    _blastDistance = null;
    totalDamage.mos = 0;
  }

  void _selectWeapon(Person attacker, int index) {
    final weapon = attacker.weapons[index];
    setState(() {
      _clearWeapon();
      _weaponIndex = index;
      totalDamage = Damage(
        weapon.armorPiercing,
        weapon.damageType,
        weapon.damage,
        weapon.damageEffect ?? ' ',
        totalDamage.range,
        0,
        FireMode.single.label,
        1,
        incendiary: (weapon.notes ?? '').toUpperCase().contains('INCENDIARY'),
        special: WeaponRules.specialDamageOf(weapon),
        barrierApPenalty: WeaponRules.isNeedler(weapon) ? 2 : 0,
        uselessFromBar: WeaponRules.uselessFromBar(weapon),
      );
    });
  }

  void _setFireMode(Weapon weapon, FireMode mode) {
    setState(() {
      _fireMode = mode;
      shots = switch (mode) {
        FireMode.controlled => 3,
        FireMode.burst => weapon.burst ?? 1,
        _ => shots,
      };
      shotsPerMeter = 1;
      if (mode == FireMode.burst || mode == FireMode.suppression) {
        aimed = false;
      }
    });
  }

  /// A new defender has not been measured yet.
  void _clearDefender() {
    defenderSurprised = false;
    _pickedSize = null;
    defenderDistanceMoved = 0;
    fromBehind = false;
  }

  void _swapCombatants(List<Person> persons) {
    if (attackerIndex == null || persons.length < 2) return;
    setState(() {
      final oldAttacker = attackerIndex!;
      final formerAttackerMove = moveAttacker;

      attackerIndex = defenderIndex;
      defenderIndex = oldAttacker;

      // The new attacker has not picked a weapon yet.
      _clearWeapon();
      _clearDefender();
      moveAttacker = moveDefender;
      moveDefender = formerAttackerMove;
      aimed = false;
      carefulaim = 0;
      dropDownValue = 'Location';
      _resetProtection(persons[defenderIndex]);
    });
  }

  String _sizeOf(Person defender) =>
      _pickedSize ?? CombatCalculator.sizeOf(defender);

  /// Somebody with battle armor is normally wearing it.
  void _resetProtection(Person defender) {
    BA = defender.battleArmor != null;
    protection = protectionForLocation(
      defender,
      dropDownValue,
      battleArmor: BA,
    );
  }

  int _defenderModifier(Person defender) =>
      CombatCalculator.calculateRangedOwnDefenseModifier(
        person: defender,
        moveMode: moveDefender,
        size: _sizeOf(defender),
        distanceMoved: defenderDistanceMoved,
        stunned: defender.condition.stunned,
        surprised: defenderSurprised,
      );

  @override
  Widget build(BuildContext context) {
    final List<Person> persons = ref.watch(personsNotifierProvider);
    final List<Armor> environment = ref.watch(environmentNotifierProvider);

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
      final pair = CombatPair.from(ModalRoute.of(context)?.settings.arguments);
      attackerIndex = pair.attacker;
      defenderIndex = pair.defender ?? 0;
      if (defenderIndex == attackerIndex && persons.length > 1) {
        defenderIndex = attackerIndex == 0 ? 1 : 0;
      }
      if (defenderIndex < persons.length) {
        _resetProtection(persons[defenderIndex]);
      }
    }

    if (attackerIndex! >= persons.length) attackerIndex = 0;
    if (defenderIndex >= persons.length) defenderIndex = 0;

    final Person attacker = persons[attackerIndex!];
    final Person defender = persons[defenderIndex];
    defenderCover = defender.coverLevel;

    // The weapon may have been removed on another screen.
    if (_weaponIndex case final index? when index >= attacker.weapons.length) {
      _clearWeapon();
    }
    final weapon = _weaponIndex == null
        ? null
        : attacker.weapons[_weaponIndex!];

    final bool hasPatient = attacker.traits.any(
      (t) => t.traitName == 'Patient',
    );
    final bool hasImpatient = attacker.traits.any(
      (t) => t.traitName == 'Impatient',
    );
    carefulMax = hasPatient ? 4 : (hasImpatient ? 2 : 3);
    if (carefulaim > carefulMax) carefulaim = carefulMax;

    final toHitResult = CombatCalculator.calculateRangedToHitModifiers(
      attacker: attacker,
      selectedWeaponIndex: _weaponIndex ?? -1,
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
      fireMode: _fireMode,
      shotsPerMeter: shotsPerMeter,
      defenderTN: _defenderModifier(defender),
      skillModifiers: skillModifiers,
      carefulAim: carefulaim,
      losMode: losMode,
      customModifier: customModifier + _edge.modifier,
    );

    if (naturalRoll != null) {
      final modifiedRoll =
          naturalRoll! +
          BonusDice.sum(_bonusDice) +
          toHitResult.totalModifier;
      final margin = modifiedRoll - toHitResult.targetNumber;
      totalDamage.mos = BonusDice.isMiracle(naturalRoll, _bonusDice)
          ? max(margin, 0)
          : margin;
    }

    totalDamage.fireMode = _fireMode.label;
    totalDamage.shotsFired = _fireMode == FireMode.single ? 1 : shots;

    final missed =
        naturalRoll != null &&
        (naturalRoll == 2 || (totalDamage.mos ?? 0) < 0);
    final isBlast = (totalDamage.damageEffect ?? '').contains('A');
    // A missed indirect shot lands MoF meters away (p. 174).
    final int? scatter = missed && losMode.startsWith('indirect')
        ? (totalDamage.mos ?? 0).abs()
        : null;
    final int blastDistance = isBlast ? _blastDistance ?? scatter ?? 0 : 0;

    final Damage modDam = modifyDamageForMoSandEffect(
      totalDamage,
      blastDistance,
    );
    if (weapon != null) {
      modDam.armorPiercing = CombatCalculator.effectiveArmorPiercing(
        armorPiercing: modDam.armorPiercing,
        range: totalDamage.range ?? 0,
        weaponRangeLong: WeaponRules.rangesFor(attacker, weapon)?.long,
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
        RangedWeaponCard(
          attacker: attacker,
          weaponIndex: _weaponIndex,
          onWeaponSelected: (index) => _selectWeapon(attacker, index),
          onWeaponAdded: (added) => ref
              .read(personsNotifierProvider.notifier)
              .addWeapon(attackerIndex!, added),
          damage: totalDamage,
          onDamageChanged: (damage) => setState(() => totalDamage = damage),
          fireMode: _fireMode,
          onFireModeChanged: (mode) => _setFireMode(weapon!, mode),
          shots: shots,
          onShotsChanged: (value) => setState(() => shots = value),
          shotsPerMeter: shotsPerMeter,
          onShotsPerMeterChanged: (value) =>
              setState(() => shotsPerMeter = value),
        ),
        _buildAttackerDataCard(attacker),
        _buildToHitCard(
          attacker: attacker,
          weapon: weapon,
          toHitResult: toHitResult,
          modDam: modDam,
          activeBarrier: activeBarrier,
          scatter: scatter,
          isBlast: isBlast,
          blastDistance: blastDistance,
        ),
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
          IconButton(
            tooltip: 'To Melee Combat',
            icon: const Icon(Icons.sports_martial_arts),
            onPressed: () => Navigator.of(context).pushReplacementNamed(
              MeleeSheet.routeName,
              arguments: CombatPair(attackerIndex!, defenderIndex),
            ),
          ),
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
                _clearWeapon();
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
        _fireMode != FireMode.burst &&
        _fireMode != FireMode.suppression;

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
              StepperBox(
                label: 'Careful Aim (Max $carefulMax)',
                value: carefulaim,
                min: 0,
                max: canAim ? carefulMax : 0,
                onChanged: (val) => setState(() => carefulaim = val),
              ),
              EncumbranceDropdown(personIndex: attackerIndex!),
              StepperBox(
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

  Widget _buildToHitCard({
    required Person attacker,
    required Weapon? weapon,
    required RangedToHitResult toHitResult,
    required Damage modDam,
    required Armor? activeBarrier,
    required int? scatter,
    required bool isBlast,
    required int blastDistance,
  }) {
    final notifier = ref.read(personsNotifierProvider.notifier);
    final stunned = attacker.condition.stunned;
    final turn = ref.watch(combatTurnProvider);
    final weaponKey = '${attacker.id}|${weapon?.weaponName}';
    // A reroll with Edge is still the same shot.
    final recharging = naturalRoll == null && !_edge.isUsed
        ? turn.rechargeLeft(weaponKey)
        : 0;
    final evading = moveAttacker == 'Evade';
    final minimumRange = toHitResult.minimumRange;
    final String? blocked = weapon == null
        ? 'Choose a weapon'
        : stunned
        ? 'Stunned: no attack'
        : evading
        ? 'Evading: no attack'
        : minimumRange != null
        ? 'Too close'
        : toHitResult.isOutOfRange
        ? 'Out of range'
        : null;
    final minimumRoll = max(
      toHitResult.targetNumber - toHitResult.totalModifier,
      3,
    );
    final roll = blocked == null ? naturalRoll : null;
    final rollResult = roll == null
        ? null
        : CombatCalculator.evaluateRangedRoll(
            result: toHitResult,
            naturalRoll: roll + BonusDice.sum(_bonusDice),
          );
    final fumble = roll == 2 && weapon != null
        ? WeaponRules.fumbleEffect(weapon)
        : null;
    final isHit = roll != null && roll != 2 && (totalDamage.mos ?? 0) >= 0;
    final shotsUsed = WeaponRules.shotsUsed(
      _fireMode,
      shots: shots,
      burstRating: weapon?.burst ?? 1,
    );
    final ammo = weapon?.shots;

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  blocked ??
                      (minimumRoll > 12
                          ? 'Need 12 + Bonus!'
                          : 'Need $minimumRoll+ on 2D6'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: blocked == null ? null : Colors.red.shade800,
                  ),
                  key: const Key('ranged_need_roll'),
                ),
              ),
              if (weapon != null)
                Chip(
                  label: Text(
                    'TN ${toHitResult.targetNumber} | Net '
                    '${toHitResult.totalModifier >= 0 ? '+' : ''}${toHitResult.totalModifier}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          if (stunned) ...[
            const Text(
              'Shaking off Stun takes a Simple Action, without a roll (p. 184).',
            ),
            const SizedBox(height: 4),
            FilledButton.tonal(
              onPressed: () => notifier.toggleStun(attackerIndex!),
              child: const Text('Shake off Stun'),
            ),
          ] else if (evading)
            const Text(
              'Evading takes the whole turn: no attack is possible (p. 168).',
            )
          else if (minimumRange != null)
            Text(
              'This weapon cannot hit anything closer than $minimumRange m '
              '(p. 274).',
            )
          else if (toHitResult.isOutOfRange)
            Text(
              'The target is beyond Extreme range. No attack is allowed '
              '(p. 171).',
            )
          else if (weapon != null && (totalDamage.range ?? 0) == 0)
            const Text('No range set yet: no range modifier.'),
          if (recharging > 0)
            Text(
              'Recharging: $recharging more '
              '${recharging == 1 ? 'turn' : 'turns'} before it can fire.',
              style: TextStyle(
                color: Colors.red.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (weapon != null)
            EdgePanel(
              key: ValueKey('edge_${attackerIndex}_$defenderIndex'),
              rollerIndex: attackerIndex!,
              targetIndex: defenderIndex,
              edge: _edge,
              hasRoll: roll != null,
              onBurned: (edge) => setState(() => _edge = edge),
              onReroll: (edge) => setState(() {
                _clearRoll();
                _edge = edge;
              }),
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
              for (int value = 2; value <= 12; value++)
                SizedBox(
                  width: 40,
                  height: 34,
                  child: OutlinedButton(
                    key: Key('ranged_roll_$value'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: Colors.black87,
                      backgroundColor: roll == value ? Colors.amber : null,
                      side: BorderSide(
                        color: roll == value ? Colors.black87 : Colors.black26,
                        width: roll == value ? 1.5 : 1,
                      ),
                    ),
                    onPressed: blocked != null
                        ? null
                        : () => setState(() {
                            _clearRoll();
                            naturalRoll = value;
                            final turns = WeaponRules.rechargeTurns(weapon!);
                            if (turns > 0) {
                              ref
                                  .read(combatTurnProvider.notifier)
                                  .recharge(weaponKey, turns);
                            }
                          }),
                    child: Text(
                      '$value',
                      style: TextStyle(
                        fontWeight: roll == value
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (roll == 12)
            BonusDiceRow(
              keyPrefix: 'ranged_bonus',
              dice: _bonusDice,
              onChanged: (dice) => setState(() => _bonusDice = dice),
            ),
          if (rollResult != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                roll == 2
                    ? 'FUMBLE!'
                    : rollResult.isCoverHit
                    ? 'COVER HIT! (Missed target due to cover — apply damage to barrier)'
                    : isHit
                    ? 'SUCCESS (MoS +${totalDamage.mos ?? 0})'
                    : 'FAILURE (MoF ${totalDamage.mos ?? 0})',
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
          if (fumble != null) Text(fumble),
          if (scatter != null) ..._buildScatter(scatter),
          if (isBlast)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: StepperBox(
                label: 'Target to impact (m)',
                value: blastDistance,
                min: 0,
                max: 50,
                onChanged: (value) => setState(() => _blastDistance = value),
              ),
            ),
          const SizedBox(height: 4),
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
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (ammo != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.remove_circle_outline, size: 18),
                  onPressed: blocked != null || ammo == 0
                      ? null
                      : () => notifier.consumeWeaponAmmo(
                          attackerIndex!,
                          _weaponIndex!,
                          shotsUsed,
                        ),
                  label: Text('Deduct Ammo ($shotsUsed of $ammo)'),
                ),
              if (ammo != null && ammo < shotsUsed)
                Text(
                  ammo == 0
                      ? 'Empty: reload first.'
                      : 'Only $ammo left for $shotsUsed shots.',
                  style: TextStyle(color: Colors.red.shade800),
                ),
              if (roll != null || _edge.isUsed)
                TextButton.icon(
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('New attack'),
                  onPressed: () => setState(_clearAttack),
                ),
              if ((weapon != null && WeaponRules.rechargeTurns(weapon) > 0) ||
                  recharging > 0)
                OutlinedButton.icon(
                  icon: const Icon(Icons.skip_next, size: 18),
                  label: Text('Next turn (now ${turn.number})'),
                  onPressed: () {
                    ref.read(combatTurnProvider.notifier).nextTurn();
                    setState(_clearAttack);
                  },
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
                        .read(environmentNotifierProvider.notifier)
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

  /// A missed indirect shot lands elsewhere; the player rolls the direction.
  List<Widget> _buildScatter(int meters) => [
    Text(
      'Scatters $meters m (p. 174). Roll 1D6 for the direction:',
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 4),
    Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (int value = 1; value <= 6; value++)
          ChoiceChip(
            key: Key('scatter_$value'),
            label: Text('$value'),
            selected: _scatterRoll == value,
            selectedColor: Colors.amber,
            onSelected: (_) => setState(() => _scatterRoll = value),
          ),
      ],
    ),
    if (_scatterRoll case final direction?)
      Text('$meters m ${WeaponRules.scatterDirection(direction)}.'),
  ];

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
                _clearDefender();
                _edge = const EdgeOnRoll();
                _resetProtection(persons[defenderIndex]);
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
    final Weapon? weapon = _weaponIndex == null
        ? null
        : attacker.weapons[_weaponIndex!];
    final ranges = weapon == null
        ? null
        : WeaponRules.rangesFor(attacker, weapon);

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StepperBox(
                label: 'Range (m)',
                value: totalDamage.range ?? 0,
                min: 0,
                max: 2500,
                step: 5,
                onChanged: (val) => setState(() => totalDamage.range = val),
              ),
              if (ranges != null)
                for (final (label, meters) in [
                  ('PB', 1),
                  ('Short', ranges.short),
                  ('Med', ranges.medium),
                  ('Long', ranges.long),
                  ('Ext', ranges.extreme),
                ])
                  _rangePresetChip('$label (${meters}m)', meters),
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
              StepperBox(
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
                  key: ValueKey('defender_size_${_sizeOf(defender)}'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Defender Size',
                  ),
                  initialValue: _sizeOf(defender),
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
                    setState(() => _pickedSize = newValue);
                  },
                ),
              ),
              _compactSwitch(
                'Stunned',
                defender.condition.stunned,
                (_) => ref
                    .read(personsNotifierProvider.notifier)
                    .toggleStun(defenderIndex),
                activeColor: Colors.red,
              ),
              _compactSwitch(
                'Surprised',
                defenderSurprised,
                (v) => defenderSurprised = v,
                activeColor: Colors.red,
              ),
              _compactSwitch(
                'Hit from behind',
                fromBehind,
                (v) => fromBehind = v,
              ),
            ],
          ),
          const Divider(height: 18),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            children: [
              Text(
                'Cover Level: ${defender.coverLevel.toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Defender Mod: ${_defenderModifier(defender) >= 0 ? '+' : ''}${_defenderModifier(defender)}',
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
                      .read(environmentNotifierProvider.notifier)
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
        _fireMode != FireMode.burst &&
        _fireMode != FireMode.suppression;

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
              HitLocationDropdown(
                value: dropDownValue,
                onChanged: (location) {
                  setState(() {
                    dropDownValue = location;
                    protection = protectionForLocation(
                      defender,
                      dropDownValue,
                      battleArmor: useBattleArmor,
                    );
                  });
                },
              ),
            ],
          ),
          const Text(
            HitLocationDropdown.help,
            style: TextStyle(fontSize: 12, color: Colors.black87),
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
                      .read(environmentNotifierProvider.notifier)
                      .setBarrierIntegrity(activeBarrier.id, newIntegrity);
                }
                setState(() {
                  // Keep the weapon and fire mode, so the next attack only
                  // needs a roll and a location.
                  _clearAttack();
                  dropDownValue = 'Location';
                });
              },
              dropDownValue: dropDownValue,
              protection: protection,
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
