import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/damage.dart';
import '../models/person.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/encumbrance_dropdown.dart';
import '../widgets/melee_hit_card.dart';
import '../widgets/myCard.dart';
import '../utils/combat_pair.dart';
import 'home_screen.dart';
import 'ranged.dart';

class MeleeSheet extends ConsumerStatefulWidget {
  final int args;

  /// The opponent from the Ranged screen, when coming from there.
  final int? defenderIndex;

  const MeleeSheet(this.args, {this.defenderIndex, super.key});

  static const routeName = '/MeleeSheet';
  @override
  ConsumerState<MeleeSheet> createState() => MeleeSheetState();
}

class MeleeSheetState extends ConsumerState<MeleeSheet> {
  int attackerIndex = 0;
  int defenderIndex = 0;

  // Attacker state
  String _attackerWeapon = 'Unarmed';
  String _attackerMove = 'Stand';
  String _attackType = 'Standard'; // 'Standard', 'Subdue', 'Grapple'
  bool _attackerSurprised = false;
  bool _attackerOffhand = false;
  bool _fromBehind = false;
  bool _friendlyInMelee = false;
  bool _aimed = false;
  String _hitLocation = 'Location';
  int _attackerCustomMod = 0;
  int? _attackerRoll;

  // Defender state
  String _defenderWeapon = 'Unarmed';
  String _defenderMove = 'Stand';
  bool _defenderImmobile = false;
  bool _defenderSurprised = false;
  bool _defenderOffhand = false;
  int _defenderCustomMod = 0;
  int? _defenderRoll;

  // Defender's choice after a higher MoS (errata v4.0 for p. 175), kept with
  // the exchange it was made for so that it never carries over to another one.
  ({String exchange, bool negate})? _defenderChoice;

  // The exchange as it stood when the first hit was applied. Stun, Fatigue and
  // wounds from that hit must not change the rolls that caused it.
  ({
    MeleeSideEvaluation attacker,
    MeleeSideEvaluation defender,
    MeleeExchangeResult result,
    Set<String> appliedTo,
  })? _appliedExchange;

  void _startNewExchange() {
    _attackerRoll = null;
    _defenderRoll = null;
    _defenderChoice = null;
    _appliedExchange = null;
  }

  static const List<String> _moveModes = [
    'Stand',
    'Walk',
    'Treading water',
    'Run',
    'Crawl',
    'Swim',
    'Jump',
    'Glide',
    'Fly',
    'Prone',
  ];

  static const List<String> _hitLocationOptions = [
    'Location',
    'Head',
    'Chest',
    'Abdomen',
    'Left arm',
    'Right arm',
    'Left hand',
    'Right hand',
    'Left leg',
    'Right leg',
    'Left foot',
    'Right foot',
  ];

  @override
  void initState() {
    attackerIndex = widget.args;
    defenderIndex = widget.defenderIndex ?? 0;
    super.initState();
  }

  void _handleBackNavigation() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(Home.routeName);
    }
  }

  void _swapCombatants(List<Person> persons) {
    if (persons.length < 2) return;
    setState(() {
      // These belong to the character and move along to the other side.
      final attacker = (
        index: attackerIndex,
        weapon: _attackerWeapon,
        move: _attackerMove,
        surprised: _attackerSurprised,
        offhand: _attackerOffhand,
        customMod: _attackerCustomMod,
      );
      attackerIndex = defenderIndex;
      _attackerWeapon = _defenderWeapon;
      _attackerMove = _defenderMove;
      _attackerSurprised = _defenderSurprised;
      _attackerOffhand = _defenderOffhand;
      _attackerCustomMod = _defenderCustomMod;
      defenderIndex = attacker.index;
      _defenderWeapon = attacker.weapon;
      _defenderMove = attacker.move;
      _defenderSurprised = attacker.surprised;
      _defenderOffhand = attacker.offhand;
      _defenderCustomMod = attacker.customMod;

      // These describe the previous attack, so the new one starts clean.
      _attackType = 'Standard';
      _fromBehind = false;
      _friendlyInMelee = false;
      _aimed = false;
      _hitLocation = 'Location';
      _defenderImmobile = false;
      _startNewExchange();
    });
  }

  List<String> _weaponOptionsFor(Person person) {
    final options = <String>['Unarmed'];
    for (final w in person.weapons) {
      if (!options.contains(w.weaponName)) {
        options.add(w.weaponName);
      }
    }
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final List<Person> persons = ref.watch(personsNotifierProvider);

    if (persons.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBackNavigation,
          ),
          title: const Text('Melee Combat'),
        ),
        body: const Center(child: Text('No characters available.')),
      );
    }

    if (attackerIndex >= persons.length) attackerIndex = 0;
    if (defenderIndex >= persons.length) defenderIndex = 0;
    if (defenderIndex == attackerIndex && persons.length > 1) {
      defenderIndex = attackerIndex == 0 ? 1 : 0;
    }

    final Person attacker = persons[attackerIndex];
    final Person defender = persons[defenderIndex];

    final attOptions = _weaponOptionsFor(attacker);
    if (!attOptions.contains(_attackerWeapon)) _attackerWeapon = 'Unarmed';
    final defOptions = _weaponOptionsFor(defender);
    if (!defOptions.contains(_defenderWeapon)) _defenderWeapon = 'Unarmed';

    final applied = _appliedExchange;

    final attEval = applied?.attacker ??
        CombatCalculator.evaluateMeleeSide(
      actor: attacker,
      opponent: defender,
      selectedWeaponName: _attackerWeapon,
      actorMove: _attackerMove,
      opponentMove: _defenderImmobile ? 'Immobile' : _defenderMove,
      opponentSize: 'Medium',
      opponentDistanceMoved: 0,
      isDefending: false,
      actorStunned: attacker.condition.stunned,
      actorSurprised: _attackerSurprised,
      opponentStunned: defender.condition.stunned,
      opponentSurprised: _defenderSurprised,
      offhand: _attackerOffhand,
      fromBehind: _fromBehind,
      friendlyInMelee: _friendlyInMelee,
      aimed: _aimed && _attackType != 'Grapple',
      hitLocation: _hitLocation,
      isGrappleAttempt: _attackType == 'Grapple',
      isGrappler: false,
      isGrappled: false,
      customModifier: _attackerCustomMod,
      naturalRoll: _attackerRoll,
    );

    final defEval = applied?.defender ??
        CombatCalculator.evaluateMeleeSide(
      actor: defender,
      opponent: attacker,
      selectedWeaponName: _defenderWeapon,
      opponentWeaponName: _attackerWeapon,
      actorMove: _defenderMove,
      opponentMove: _attackerMove,
      opponentSize: 'Medium',
      opponentDistanceMoved: 0,
      isDefending: true,
      actorStunned: defender.condition.stunned,
      actorSurprised: _defenderSurprised,
      opponentStunned: attacker.condition.stunned,
      opponentSurprised: _attackerSurprised,
      offhand: _defenderOffhand,
      fromBehind: false,
      friendlyInMelee: false,
      aimed: false,
      hitLocation: 'Location',
      isGrappleAttempt: false,
      isGrappler: false,
      isGrappled: false,
      customModifier: _defenderCustomMod,
      naturalRoll: _defenderRoll,
    );

    final exchange = [
      attacker.id,
      defender.id,
      _attackerWeapon,
      _defenderWeapon,
      _attackType,
      attEval.mos,
      defEval.mos,
    ].join('|');
    final bool? defenderNegates = _defenderChoice?.exchange == exchange
        ? _defenderChoice!.negate
        : null;

    final MeleeExchangeResult? exchangeResult = applied != null
        ? applied.result
        : (_attackerRoll != null && (_defenderImmobile || _defenderRoll != null))
            ? CombatCalculator.resolveMeleeExchange(
                attacker: attacker,
                defender: defender,
                attackerWeaponName: _attackerWeapon,
                defenderWeaponName: _defenderWeapon,
                attackerMoS: attEval.mos!,
                defenderMoS: _defenderImmobile ? -3 : defEval.mos!,
                attackerFumbled: attEval.isFumble,
                defenderFumbled: !_defenderImmobile && defEval.isFumble,
                isGrapple: _attackType == 'Grapple',
                forceSubdue: _attackType == 'Subdue',
                useHitLocations: true,
                defenderNegates: defenderNegates ?? false,
              )
            : null;

    // A mutual hit waits for the defender's choice.
    final bool hitsAreFinal =
        exchangeResult?.outcome != MeleeExchangeOutcome.mutualHit ||
        applied != null ||
        defenderNegates == false;
    Widget? hitCard(int index, Damage? damage, String role, String location) {
      if (!hitsAreFinal || damage == null) return null;
      final id = persons[index].id;
      return MeleeHitCard(
        key: ValueKey(
          'melee_hit_${id}_${damage.armorPiercing}_${damage.damage}_$location',
        ),
        personIndex: index,
        role: role,
        damage: damage,
        initialLocation: location,
        applied: applied?.appliedTo.contains(id) ?? false,
        onApplied: () => setState(() {
          _appliedExchange = (
            attacker: attEval,
            defender: defEval,
            result: exchangeResult!,
            appliedTo: {...?_appliedExchange?.appliedTo, id},
          );
        }),
      );
    }

    final attackerHit = hitCard(
      attackerIndex,
      exchangeResult?.damageToAttacker,
      'attacker',
      'Location',
    );
    final defenderHit = hitCard(
      defenderIndex,
      exchangeResult?.damageToDefender,
      'defender',
      _aimed ? _hitLocation : 'Location',
    );

    final bool isWide = MediaQuery.of(context).size.width >= 960;

    final Widget attackerCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSideBanner(
          title: 'ATTACKER',
          subtitle: attacker.name ?? 'Attacker',
          color: Colors.amber.shade700,
          icon: Icons.sports_martial_arts,
        ),
        const SizedBox(height: 8),
        _buildPersonPickerCard(
          label: 'Select Attacker',
          cardTitle: 'Attacker Status',
          persons: persons,
          selected: attacker,
          index: attackerIndex,
          onChanged: (newIdx) => setState(() {
            attackerIndex = newIdx;
            _startNewExchange();
          }),
        ),
        _buildAttackerOptionsCard(attacker, attOptions),
        _buildRollCard(
          title: 'Attacker Roll (2D6)',
          eval: attEval,
          encumbranceModifier: CombatCalculator.encumbranceModifier(attacker),
          selectedRoll: _attackerRoll,
          onRoll: (r) => setState(() {
            if (applied != null) _startNewExchange();
            _attackerRoll = r;
            _defenderChoice = null;
          }),
          keyPrefix: 'melee_att_roll',
        ),
      ],
    );

    final Widget defenderCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSideBanner(
          title: 'DEFENDER',
          subtitle: defender.name ?? 'Defender',
          color: Colors.blueGrey.shade700,
          icon: Icons.shield,
        ),
        const SizedBox(height: 8),
        _buildPersonPickerCard(
          label: 'Select Defender',
          cardTitle: 'Defender Status',
          persons: persons,
          selected: defender,
          index: defenderIndex,
          onChanged: (newIdx) => setState(() {
            defenderIndex = newIdx;
            _startNewExchange();
          }),
        ),
        _buildDefenderOptionsCard(defender, defOptions),
        _defenderImmobile
            ? myCard(
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'Immobile / Inanimate target: automatically fails defense with MoF -3.',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                ),
                'Defender Roll (Auto-Fail)',
              )
            : _buildRollCard(
                title: 'Defender Roll (2D6)',
                eval: defEval,
                encumbranceModifier: CombatCalculator.encumbranceModifier(defender),
                selectedRoll: _defenderRoll,
                onRoll: (r) => setState(() {
                  if (applied != null) _startNewExchange();
                  _defenderRoll = r;
                  _defenderChoice = null;
                }),
                keyPrefix: 'melee_def_roll',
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
        title: Text('Melee Combat: ${attacker.name} vs ${defender.name}'),
        actions: [
          IconButton(
            tooltip: 'To Ranged Combat',
            icon: const Icon(Icons.gps_fixed),
            onPressed: () => Navigator.of(context).pushReplacementNamed(
              RangedCombatFire.routeName,
              arguments: CombatPair(attackerIndex, defenderIndex),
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
              label: const Text('Swap sides'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: attackerCol),
                  const SizedBox(width: 14),
                  Expanded(child: defenderCol),
                ],
              )
            else ...[
              attackerCol,
              const Divider(height: 28, thickness: 2),
              defenderCol,
            ],
            const SizedBox(height: 12),
            _buildResolutionCard(
              exchangeResult,
              defenderName: defender.name ?? 'Defender',
              defenderNegates: defenderNegates,
              onDefenderChoice: applied != null
                  ? null
                  : (negate) => setState(
                      () => _defenderChoice = (
                        exchange: exchange,
                        negate: negate,
                      ),
                    ),
            ),
            if (isWide && (attackerHit != null || defenderHit != null))
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: attackerHit ?? const SizedBox.shrink()),
                  const SizedBox(width: 14),
                  Expanded(child: defenderHit ?? const SizedBox.shrink()),
                ],
              )
            else ...[
              ?attackerHit,
              ?defenderHit,
            ],
            if (applied != null)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('New exchange'),
                  onPressed: () => setState(_startNewExchange),
                ),
              ),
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

  Widget _buildPersonPickerCard({
    required String label,
    required String cardTitle,
    required List<Person> persons,
    required Person selected,
    required int index,
    required ValueChanged<int> onChanged,
  }) {
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey('${label}_${selected.id}'),
            isExpanded: true,
            dropdownColor: const Color.fromARGB(250, 255, 214, 64),
            decoration: InputDecoration(isDense: true, labelText: label),
            initialValue: selected.id,
            items: persons
                .map(
                  (p) => DropdownMenuItem(
                    value: p.id,
                    child: Text(p.name ?? 'Unnamed'),
                  ),
                )
                .toList(),
            onChanged: (newId) {
              if (newId == null) return;
              final idx = persons.indexWhere((p) => p.id == newId);
              if (idx != -1) onChanged(idx);
            },
          ),
          const SizedBox(height: 8),
          CombatDataWidget(personIndex: index),
        ],
      ),
      cardTitle,
    );
  }

  Widget _buildAttackerOptionsCard(
    Person attacker,
    List<String> weaponOptions,
  ) {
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
                width: 190,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('att_wep_${attacker.id}_$_attackerWeapon'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Weapon / Skill',
                  ),
                  initialValue: _attackerWeapon,
                  items: weaponOptions
                      .map(
                        (w) => DropdownMenuItem(
                          value: w,
                          child: Text(w, style: const TextStyle(fontSize: 13)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _attackerWeapon = v);
                  },
                ),
              ),
              SizedBox(
                width: 145,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('att_move_$_attackerMove'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Movement',
                  ),
                  initialValue: _attackerMove,
                  items: _moveModes
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(m, style: const TextStyle(fontSize: 13)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _attackerMove = v);
                  },
                ),
              ),
              SizedBox(
                width: 135,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('att_type_$_attackType'),
                  isExpanded: true,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Attack Type',
                  ),
                  initialValue: _attackType,
                  items: const [
                    DropdownMenuItem(
                      value: 'Standard',
                      child: Text('Standard'),
                    ),
                    DropdownMenuItem(value: 'Subdue', child: Text('Subdue')),
                    DropdownMenuItem(
                      value: 'Grapple',
                      child: Text('Grapple (-1)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _attackType = v);
                  },
                ),
              ),
              EncumbranceDropdown(personIndex: attackerIndex),
              _stepperBox(
                label: 'GM Mod',
                value: _attackerCustomMod,
                min: -10,
                max: 10,
                showSign: true,
                onChanged: (v) => setState(() => _attackerCustomMod = v),
              ),
            ],
          ),
          _buildSelectedWeaponSummary(
            person: attacker,
            weaponName: _attackerWeapon,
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
                (_) => ref
                    .read(personsNotifierProvider.notifier)
                    .toggleStun(attackerIndex),
                activeColor: Colors.red,
              ),
              _compactSwitch(
                'Surprised',
                _attackerSurprised,
                (v) => _attackerSurprised = v,
                activeColor: Colors.red,
              ),
              _compactSwitch(
                'Off-hand',
                _attackerOffhand,
                (v) => _attackerOffhand = v,
              ),
              _compactSwitch(
                'From Behind (+1)',
                _fromBehind,
                (v) => _fromBehind = v,
              ),
              _compactSwitch(
                'Friendly in Melee (+2)',
                _friendlyInMelee,
                (v) => _friendlyInMelee = v,
              ),
              if (_attackType != 'Grapple')
                _compactSwitch('Aimed Shot', _aimed, (v) => _aimed = v),
              if (_aimed && _attackType != 'Grapple')
                SizedBox(
                  width: 155,
                  child: DropdownButton<String>(
                    isExpanded: true,
                    underline: Container(),
                    value: _hitLocation,
                    items: _hitLocationOptions
                        .map(
                          (loc) =>
                              DropdownMenuItem(value: loc, child: Text(loc)),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _hitLocation = v ?? 'Location'),
                  ),
                ),
            ],
          ),
        ],
      ),
      'Attacker Weapon & Modifiers',
    );
  }

  Widget _buildDefenderOptionsCard(
    Person defender,
    List<String> weaponOptions,
  ) {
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
                width: 190,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('def_wep_${defender.id}_$_defenderWeapon'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Defense Weapon / Skill',
                  ),
                  initialValue: _defenderWeapon,
                  items: weaponOptions
                      .map(
                        (w) => DropdownMenuItem(
                          value: w,
                          child: Text(w, style: const TextStyle(fontSize: 13)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _defenderWeapon = v);
                  },
                ),
              ),
              SizedBox(
                width: 145,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('def_move_$_defenderMove'),
                  isExpanded: true,
                  dropdownColor: const Color.fromARGB(250, 255, 214, 64),
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Movement',
                  ),
                  initialValue: _defenderMove,
                  items: _moveModes
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(m, style: const TextStyle(fontSize: 13)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _defenderMove = v);
                  },
                ),
              ),
              EncumbranceDropdown(personIndex: defenderIndex),
              _stepperBox(
                label: 'GM Mod',
                value: _defenderCustomMod,
                min: -10,
                max: 10,
                showSign: true,
                onChanged: (v) => setState(() => _defenderCustomMod = v),
              ),
            ],
          ),
          _buildSelectedWeaponSummary(
            person: defender,
            weaponName: _defenderWeapon,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _compactSwitch(
                'Immobile (Auto -3)',
                _defenderImmobile,
                (v) => _defenderImmobile = v,
                activeColor: Colors.deepOrange,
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
                _defenderSurprised,
                (v) => _defenderSurprised = v,
                activeColor: Colors.red,
              ),
              _compactSwitch(
                'Off-hand',
                _defenderOffhand,
                (v) => _defenderOffhand = v,
              ),
            ],
          ),
        ],
      ),
      'Defender Skill & Modifiers (-1 Defending)',
    );
  }

  Widget _buildSelectedWeaponSummary({
    required Person person,
    required String weaponName,
  }) {
    if (weaponName == 'Unarmed') {
      final strBonus =
          (CombatCalculator.attributeScore(person, 'STR') / 4).ceil();
      return _weaponInfoBanner(
        title: 'Unarmed / Martial Arts',
        damage: 'AP/BD: 0M/$strBonus D (Subduing, STR included)',
        notes: 'Uses Martial Arts skill.',
      );
    }

    final idx = person.weapons.indexWhere((w) => w.weaponName == weaponName);
    if (idx == -1) return const SizedBox.shrink();

    final w = person.weapons[idx];
    final notes = (w.notes ?? '').trim();
    final noStr = notes.toUpperCase().contains('DO NOT ADD STR');
    final strBonus =
        (CombatCalculator.attributeScore(person, 'STR') / 4).ceil();
    final baseBd = w.damage + (noStr ? 0 : strBonus);
    final effect = (w.damageEffect ?? '').trim();
    final isRanged =
        w.weaponSkill != 'Melee Weapons' && w.weaponSkill != 'Martial Arts';

    final badges = <String>[
      if (isRanged) 'Ranged in melee: -2 (PB +1)',
      if (w.armorPiercing > 0 && (!isRanged || effect.contains('S')))
        'Hit locations: -1 AP',
      if (noStr) 'No STR bonus',
      if (notes.isNotEmpty) notes,
    ];

    return _weaponInfoBanner(
      title: '${w.weaponName} (${w.weaponSkill})',
      damage:
          'AP/BD: ${w.armorPiercing}${w.damageType}/$baseBd$effect'
          '${noStr ? '' : ' (${w.damage} + $strBonus STR)'}',
      notes: badges.isEmpty ? null : badges.join(' • '),
    );
  }

  Widget _weaponInfoBanner({
    required String title,
    required String damage,
    String? notes,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            damage,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          if (notes != null) ...[
            const SizedBox(height: 2),
            Text(
              notes,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRollCard({
    required String title,
    required MeleeSideEvaluation eval,
    required int encumbranceModifier,
    required int? selectedRoll,
    required ValueChanged<int> onRoll,
    required String keyPrefix,
  }) {
    final need = eval.minimumDiceNeeded;
    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                need > 12 ? 'Need 12 + Bonus!' : 'Need $need+ on 2D6',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Chip(
                label: Text(
                  'TN ${eval.targetNumber} | Net '
                  '${eval.totalModifier >= 0 ? '+' : ''}${eval.totalModifier}'
                  '${eval.isUntrained ? ' (Untrained)' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          Text(
            'Encumbrance mod: $encumbranceModifier',
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (int roll = 2; roll <= 12; roll++)
                SizedBox(
                  width: 40,
                  height: 34,
                  child: OutlinedButton(
                    key: Key('${keyPrefix}_$roll'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor:
                          selectedRoll == roll ? Colors.amber : null,
                      side: BorderSide(
                        color: selectedRoll == roll
                            ? Colors.black87
                            : Colors.black26,
                        width: selectedRoll == roll ? 1.5 : 1,
                      ),
                    ),
                    onPressed: () => onRoll(roll),
                    child: Text(
                      '$roll',
                      style: TextStyle(
                        color: Colors.black87,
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
            const SizedBox(height: 6),
            Text(
              eval.isFumble
                  ? 'Rolled $selectedRoll — FUMBLE!'
                  : eval.isSuccess
                      ? 'Rolled $selectedRoll — SUCCESS (MoS +${eval.mos})'
                      : 'Rolled $selectedRoll — FAILURE (MoF ${eval.mos})',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: eval.isSuccess
                    ? Colors.green.shade800
                    : Colors.red.shade800,
              ),
            ),
          ],
        ],
      ),
      title,
    );
  }

  Widget _buildResolutionCard(
    MeleeExchangeResult? result, {
    required String defenderName,
    required bool? defenderNegates,
    required ValueChanged<bool>? onDefenderChoice,
  }) {
    if (result == null) {
      return myCard(
        const Text(
          'Select a 2D6 roll for both Attacker and Defender to resolve the melee exchange.',
        ),
        'Exchange Resolution',
      );
    }

    final bool defenderMayChoose =
        onDefenderChoice != null &&
        (result.outcome == MeleeExchangeOutcome.mutualHit ||
            result.outcome == MeleeExchangeOutcome.attackNegated);

    final Color accent = switch (result.outcome) {
      MeleeExchangeOutcome.attackerHits => Colors.green.shade800,
      MeleeExchangeOutcome.mutualHit => Colors.deepOrange.shade800,
      MeleeExchangeOutcome.defenderCounterstrike => Colors.red.shade800,
      MeleeExchangeOutcome.attackNegated ||
      MeleeExchangeOutcome.bothMiss => Colors.blueGrey.shade700,
    };

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (defenderMayChoose) ...[
            Text(
              defenderNegates == null
                  ? '$defenderName has the higher MoS: choose the outcome.'
                  : "$defenderName's choice:",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final (label, negate) in const [
                  ('Negate attack', true),
                  ('Both take damage', false),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: defenderNegates == negate,
                    selectedColor: Colors.amber,
                    onSelected: (_) => onDefenderChoice(negate),
                  ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Text(
            defenderMayChoose && defenderNegates == null
                ? 'If both take damage:'
                : result.title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: accent),
          ),
          const SizedBox(height: 6),
          Text(result.summary, style: const TextStyle(fontSize: 14)),
        ],
      ),
      'Exchange Resolution',
    );
  }

  Widget _stepperBox({
    required String label,
    required int value,
    required int min,
    required int max,
    bool showSign = false,
    required ValueChanged<int> onChanged,
  }) {
    final display = showSign && value > 0 ? '+$value' : '$value';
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
            onPressed: value > min ? () => onChanged(value - 1) : null,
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
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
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