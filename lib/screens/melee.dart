import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../models/person.dart';
import '../provider/combat_turn_provider.dart';
import '../provider/environment_provider.dart';
import '../provider/house_rules_provider.dart';
import '../provider/persons_provider.dart';
import '../services/combat_calculator.dart';
import '../services/melee_rules.dart';
import '../services/roll_rules.dart';
import '../services/weapon_rules.dart';
import '../widgets/bonus_dice_row.dart';
import '../widgets/combatDataWidget.dart';
import '../widgets/edge_panel.dart';
import '../widgets/encumbrance_dropdown.dart';
import '../widgets/melee_hit_card.dart';
import '../widgets/grapple_card.dart';
import '../widgets/myCard.dart';
import '../widgets/stepper_box.dart';
import '../widgets/weapon_picker.dart';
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
  List<int> _attackerBonus = const [];
  EdgeOnRoll _attackerEdge = const EdgeOnRoll();
  bool _attackerBlind = false;
  bool _attackerPicked = false;

  /// The fighters strike at each other through the defender's linked barrier.
  bool _throughBarrier = false;

  // Defender state
  bool _defenderBlind = false;
  bool _defenderPicked = false;
  String _defenderWeapon = 'Unarmed';
  String _defenderMove = 'Stand';
  bool _defenderImmobile = false;
  bool _defenderSurprised = false;
  bool _defenderOffhand = false;
  int _defenderCustomMod = 0;
  int? _defenderRoll;
  List<int> _defenderBonus = const [];
  EdgeOnRoll _defenderEdge = const EdgeOnRoll();
  bool _defenderAimed = false;
  String _defenderHitLocation = 'Location';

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
    _attackerBonus = const [];
    _attackerEdge = const EdgeOnRoll();
    _defenderRoll = null;
    _defenderBonus = const [];
    _defenderEdge = const EdgeOnRoll();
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
    'Evade',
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
        blind: _attackerBlind,
        picked: _attackerPicked,
      );
      attackerIndex = defenderIndex;
      _attackerWeapon = _defenderWeapon;
      _attackerMove = _defenderMove;
      _attackerSurprised = _defenderSurprised;
      _attackerOffhand = _defenderOffhand;
      _attackerCustomMod = _defenderCustomMod;
      _attackerBlind = _defenderBlind;
      _attackerPicked = _defenderPicked;
      defenderIndex = attacker.index;
      _defenderWeapon = attacker.weapon;
      _defenderMove = attacker.move;
      _defenderSurprised = attacker.surprised;
      _defenderOffhand = attacker.offhand;
      _defenderCustomMod = attacker.customMod;
      _defenderBlind = attacker.blind;
      _defenderPicked = attacker.picked;
      _throughBarrier = false;

      // These describe the previous attack, so the new one starts clean.
      _attackType = 'Standard';
      _fromBehind = false;
      _friendlyInMelee = false;
      _aimed = false;
      _hitLocation = 'Location';
      _defenderAimed = false;
      _defenderHitLocation = 'Location';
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

    if (_attackType == 'Subdue' &&
        !MeleeRules.canSubdue(attacker, _attackerWeapon)) {
      _attackType = 'Standard';
    }

    final turn = ref.watch(combatTurnProvider);
    final grapple = turn.between(attacker.id, defender.id);
    final barrier = ref
        .watch(environmentNotifierProvider)
        .where(
          (b) => b.id == defender.activeBarrierId && (b.integrity ?? 0) > 0,
        )
        .firstOrNull;
    final striking = _throughBarrier ? barrier : null;

    final applied = _appliedExchange;
    final defenderAims =
        _defenderAimed && !_defenderBlind && _attackType != 'Grapple';
    final evading = _attackerMove == 'Evade';

    final attEval = applied?.attacker ??
        CombatCalculator.evaluateMeleeSide(
      actor: attacker,
      opponent: defender,
      selectedWeaponName: _attackerWeapon,
      actorMove: _attackerMove,
      opponentMove: _defenderImmobile ? 'Immobile' : _defenderMove,
      opponentSize: CombatCalculator.sizeOf(defender),
      opponentDistanceMoved: 0,
      isDefending: false,
      actorStunned: attacker.condition.stunned,
      actorSurprised: _attackerSurprised,
      opponentStunned: defender.condition.stunned,
      opponentSurprised: _defenderSurprised,
      offhand: _attackerOffhand,
      fromBehind: _fromBehind,
      friendlyInMelee: _friendlyInMelee,
      aimed: _aimed && !_attackerBlind && _attackType != 'Grapple',
      hitLocation: _hitLocation,
      isGrappleAttempt: _attackType == 'Grapple',
      isGrappler: grapple?.grappler == attacker.id,
      isGrappled: grapple?.grappled == attacker.id,
      blind: _attackerBlind,
      customModifier: _attackerCustomMod,
      naturalRoll: _attackerRoll,
      bonusDice: _attackerBonus,
      edge: _attackerEdge.modifier,
    );

    final defEval = applied?.defender ??
        CombatCalculator.evaluateMeleeSide(
      actor: defender,
      opponent: attacker,
      selectedWeaponName: _defenderWeapon,
      opponentWeaponName: _attackerWeapon,
      actorMove: _defenderMove,
      opponentMove: _attackerMove,
      opponentSize: CombatCalculator.sizeOf(attacker),
      opponentDistanceMoved: 0,
      isDefending: true,
      actorStunned: defender.condition.stunned,
      actorSurprised: _defenderSurprised,
      opponentStunned: attacker.condition.stunned,
      opponentSurprised: _attackerSurprised,
      offhand: _defenderOffhand,
      fromBehind: false,
      friendlyInMelee: false,
      aimed: defenderAims,
      hitLocation: _defenderHitLocation,
      isGrappleAttempt: false,
      isGrappler: grapple?.grappler == defender.id,
      isGrappled: grapple?.grappled == defender.id,
      blind: _defenderBlind,
      customModifier: _defenderCustomMod,
      naturalRoll: _defenderRoll,
      bonusDice: _defenderBonus,
      edge: _defenderEdge.modifier,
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
    Widget? hitCard(int index, Damage? raw, String role, String location) {
      if (!hitsAreFinal || raw == null) return null;
      final id = persons[index].id;
      final strikerIsAttacker = index == defenderIndex;
      var damage = raw;
      int? barrierLeft;
      if (striking != null) {
        if (MeleeRules.stoppedByBarrier(
          strikerIsAttacker ? attacker : defender,
          strikerIsAttacker ? _attackerWeapon : _defenderWeapon,
          striking,
        )) {
          return myCard(
            Text(
              'An attack with AP 0 cannot get through ${striking.name} '
              '(BAR ${striking.ballistic}, p. 176).',
            ),
            'Stopped by the barrier',
          );
        }
        final result = CombatCalculator.resolveArmorLayers([striking], raw);
        damage = result.finalDamage;
        barrierLeft = result.updatedLayers.first.integrity ?? 0;
      }
      return MeleeHitCard(
        key: ValueKey(
          'melee_hit_${id}_${damage.armorPiercing}_${damage.damage}_$location',
        ),
        personIndex: index,
        role: role,
        damage: damage,
        initialLocation: location,
        applied: applied?.appliedTo.contains(id) ?? false,
        knockdown:
            ref.watch(houseRulesProvider).meleeKnockdown &&
            (raw.mos ?? 0) >= 3,
        onApplied: () => setState(() {
          if (striking != null && barrierLeft != null) {
            ref
                .read(environmentNotifierProvider.notifier)
                .setBarrierIntegrity(striking.id, barrierLeft);
          }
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
      defenderAims ? _defenderHitLocation : 'Location',
    );
    final defenderHit = hitCard(
      defenderIndex,
      exchangeResult?.damageToDefender,
      'defender',
      _aimed && !_attackerBlind ? _hitLocation : 'Location',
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
            _attackerPicked = false;
            _startNewExchange();
          }),
        ),
        _buildWeaponCard(
          attacker,
          selected: _attackerWeapon,
          picked: _attackerPicked,
          keyPrefix: 'att_wep',
          onSelected: (name) => setState(() {
            _attackerWeapon = name;
            _attackerPicked = true;
          }),
        ),
        _buildAttackerOptionsCard(attacker, barrier),
        if (turn.isOverLimit(attacker.id, defender.id))
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              '${defender.name} already has four attackers this turn. A fifth '
              'is not allowed (p. 175).',
              style: TextStyle(
                color: Colors.red.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        if (evading)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Evading takes the whole turn: no attack is possible (p. 168).',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        _buildRollCard(
          title: 'Attacker Roll (2D6)',
          enabled: !evading,
          rollerIndex: attackerIndex,
          targetIndex: defenderIndex,
          bonusDice: _attackerBonus,
          onBonus: (dice) => setState(() => _attackerBonus = dice),
          edge: _attackerEdge,
          onEdge: applied != null
              ? null
              : (edge, {required bool reroll}) => setState(() {
                  _attackerEdge = edge;
                  _defenderChoice = null;
                  if (reroll) {
                    _attackerRoll = null;
                    _attackerBonus = const [];
                  }
                }),
          eval: attEval,
          encumbranceModifier: CombatCalculator.encumbranceModifier(attacker),
          selectedRoll: _attackerRoll,
          onRoll: (r) => setState(() {
            if (applied != null) _startNewExchange();
            _attackerRoll = r;
            _attackerBonus = const [];
            _defenderChoice = null;
            ref
                .read(combatTurnProvider.notifier)
                .registerAttack(attacker.id, defender.id);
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
            _defenderPicked = false;
            _throughBarrier = false;
            _startNewExchange();
          }),
        ),
        _buildWeaponCard(
          defender,
          selected: _defenderWeapon,
          picked: _defenderPicked,
          keyPrefix: 'def_wep',
          onSelected: (name) => setState(() {
            _defenderWeapon = name;
            _defenderPicked = true;
          }),
        ),
        _buildDefenderOptionsCard(defender),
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
                rollerIndex: defenderIndex,
                targetIndex: attackerIndex,
                bonusDice: _defenderBonus,
                onBonus: (dice) => setState(() => _defenderBonus = dice),
                edge: _defenderEdge,
                onEdge: applied != null
                    ? null
                    : (edge, {required bool reroll}) => setState(() {
                        _defenderEdge = edge;
                        _defenderChoice = null;
                        if (reroll) {
                          _defenderRoll = null;
                          _defenderBonus = const [];
                        }
                      }),
                eval: defEval,
                encumbranceModifier: CombatCalculator.encumbranceModifier(defender),
                selectedRoll: _defenderRoll,
                onRoll: (r) => setState(() {
                  if (applied != null) _startNewExchange();
                  _defenderRoll = r;
                  _defenderBonus = const [];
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
            _buildTurnBar(turn),
            if (grapple != null)
              GrappleCard(
                key: ValueKey('grapple_${grapple.grappler}_${grapple.grappled}'),
                grappler: persons.firstWhere((p) => p.id == grapple.grappler),
                grappled: persons.firstWhere((p) => p.id == grapple.grappled),
              ),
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
            if (exchangeResult != null)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ?_powerButton(attackerIndex, attacker, _attackerWeapon),
                  if (!_defenderImmobile)
                    ?_powerButton(defenderIndex, defender, _defenderWeapon),
                  if (_grappleFrom(exchangeResult, attacker, defender)
                      case final hold?
                      when hold != grapple)
                    FilledButton.icon(
                      icon: const Icon(Icons.sports_kabaddi, size: 18),
                      label: Text(
                        'Start grapple: '
                        '${hold.grappler == attacker.id ? attacker.name : defender.name}'
                        ' holds',
                      ),
                      onPressed: () {
                        ref
                            .read(combatTurnProvider.notifier)
                            .startGrapple(hold.grappler, hold.grappled);
                        setState(() {
                          _startNewExchange();
                          _attackType = 'Standard';
                        });
                      },
                    ),
                ],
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
            if (applied != null ||
                _attackerRoll != null ||
                _attackerEdge.isUsed ||
                _defenderEdge.isUsed)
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

  Widget _buildAttackerOptionsCard(Person attacker, Armor? barrier) {
    final canSubdue = MeleeRules.canSubdue(attacker, _attackerWeapon);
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
                  items: [
                    const DropdownMenuItem(
                      value: 'Standard',
                      child: Text('Standard'),
                    ),
                    DropdownMenuItem(
                      value: 'Subdue',
                      enabled: canSubdue,
                      child: Text(
                        'Subdue',
                        style: TextStyle(
                          color: canSubdue ? null : Colors.black38,
                        ),
                      ),
                    ),
                    const DropdownMenuItem(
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
              StepperBox(
                label: 'GM Mod',
                value: _attackerCustomMod,
                min: -10,
                max: 10,
                showSign: true,
                onChanged: (v) => setState(() => _attackerCustomMod = v),
              ),
            ],
          ),
          if (!canSubdue)
            const Text(
              'Subdue with this weapon takes Melee Weapons 2 (p. 177).',
              style: TextStyle(fontSize: 12),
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
              _compactSwitch(
                'Fighting blind (-4)',
                _attackerBlind,
                (v) => _attackerBlind = v,
              ),
              if (barrier != null)
                _compactSwitch(
                  'Through ${barrier.name} (BAR ${barrier.ballistic})',
                  _throughBarrier,
                  (v) => _throughBarrier = v,
                ),
              if (_attackType != 'Grapple' && !_attackerBlind)
                _compactSwitch('Aimed Shot', _aimed, (v) => _aimed = v),
              if (_aimed && _attackType != 'Grapple' && !_attackerBlind)
                _locationPicker(
                  _hitLocation,
                  (location) => _hitLocation = location,
                ),
            ],
          ),
        ],
      ),
      'Attacker Modifiers',
    );
  }

  Widget _buildDefenderOptionsCard(Person defender) {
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
              StepperBox(
                label: 'GM Mod',
                value: _defenderCustomMod,
                min: -10,
                max: 10,
                showSign: true,
                onChanged: (v) => setState(() => _defenderCustomMod = v),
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
              _compactSwitch(
                'Fighting blind (-4)',
                _defenderBlind,
                (v) => _defenderBlind = v,
              ),
              if (_attackType != 'Grapple' && !_defenderBlind)
                _compactSwitch(
                  'Aimed counterstrike',
                  _defenderAimed,
                  (v) => _defenderAimed = v,
                ),
              if (_defenderAimed &&
                  _attackType != 'Grapple' &&
                  !_defenderBlind)
                _locationPicker(
                  _defenderHitLocation,
                  (location) => _defenderHitLocation = location,
                ),
            ],
          ),
        ],
      ),
      'Defender Modifiers (-1 Defending)',
    );
  }

  /// What the fighter can strike with. Unarmed is the default, so nobody has
  /// to choose first.
  Widget _buildWeaponCard(
    Person person, {
    required String selected,
    required bool picked,
    required String keyPrefix,
    required ValueChanged<String> onSelected,
  }) {
    final names = _weaponOptionsFor(person);
    return myCard(
      WeaponPicker(
        key: ValueKey('${keyPrefix}_${person.id}'),
        keyPrefix: keyPrefix,
        selected: names.indexOf(selected),
        chosen: picked,
        onSelected: (index) => onSelected(names[index]),
        options: [
          for (final name in names)
            WeaponOption(
              id: '${person.id}_$name',
              name: name,
              roll: CombatCalculator.meleeSkillRollForSelection(
                person: person,
                selectedWeaponName: name,
              ),
              damage: _damageText(
                CombatCalculator.buildMeleeDamage(
                  actor: person,
                  selectedWeaponName: name,
                  netMoS: 0,
                  forceSubdue: false,
                ),
              ),
              details: Text(
                _weaponTraits(person, name).join(' • '),
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
      'Weapon / Skill',
    );
  }

  static String _damageText(Damage damage) =>
      '${damage.armorPiercing}${damage.damageType}/${damage.damage}'
      '${(damage.damageEffect ?? '').trim()}';

  /// What makes this weapon different in melee; the damage includes STR.
  List<String> _weaponTraits(Person person, String name) {
    final weapon = MeleeRules.weaponNamed(person, name);
    if (weapon == null) return const ['Martial Arts', 'Subduing'];
    final notes = (weapon.notes ?? '').trim();
    final isRanged =
        weapon.weaponSkill != 'Melee Weapons' &&
        weapon.weaponSkill != 'Martial Arts';
    final power = WeaponRules.shotsLeft(weapon);
    return [
      weapon.weaponSkill,
      if (isRanged) 'Ranged in melee: -2 (PB +1)',
      if (weapon.armorPiercing > 0 &&
          (!isRanged || (weapon.damageEffect ?? '').contains('S')))
        'Hit locations: -1 AP',
      if (notes.toUpperCase().contains('DO NOT ADD STR')) 'No STR bonus',
      if (power != null) '${isRanged ? 'Shots' : 'Power'}: $power left',
      if (notes.isNotEmpty) notes,
    ];
  }

  /// Ammo or power for this exchange. Melee weapons draw power once a turn,
  /// whether they hit, miss or counterstrike (p. 264).
  Widget? _powerButton(int personIndex, Person person, String weaponName) {
    final index = person.weapons.indexWhere((w) => w.weaponName == weaponName);
    if (index == -1) return null;
    final weapon = person.weapons[index];
    final left = WeaponRules.shotsLeft(weapon);
    if (left == null) return null;

    final perTurn =
        weapon.weaponSkill == 'Melee Weapons' ||
        weapon.weaponSkill == 'Martial Arts';
    final key = '${person.id}|$weaponName';
    final used =
        perTurn && ref.watch(combatTurnProvider).poweredWeapons.contains(key);
    return OutlinedButton.icon(
      icon: const Icon(Icons.bolt, size: 18),
      label: Text(
        left == 0
            ? '${person.name}: $weaponName is empty'
            : used
            ? '${person.name}: power used this turn ($left left)'
            : '${person.name}: use 1 ${perTurn ? 'power' : 'shot'} '
                  '($left left)',
      ),
      onPressed: left == 0 || used
          ? null
          : () {
              ref
                  .read(personsNotifierProvider.notifier)
                  .consumeWeaponAmmo(personIndex, index, 1);
              if (perTurn) ref.read(combatTurnProvider.notifier).usePower(key);
            },
    );
  }

  Widget _locationPicker(String value, ValueChanged<String> onChanged) =>
      SizedBox(
        width: 155,
        child: DropdownButton<String>(
          isExpanded: true,
          underline: Container(),
          value: value,
          items: [
            for (final location in _hitLocationOptions)
              DropdownMenuItem(value: location, child: Text(location)),
          ],
          onChanged: (v) => setState(() => onChanged(v ?? 'Location')),
        ),
      );

  Widget _buildRollCard({
    required String title,
    required int rollerIndex,
    required int targetIndex,
    required List<int> bonusDice,
    required ValueChanged<List<int>> onBonus,
    required EdgeOnRoll edge,
    required void Function(EdgeOnRoll edge, {required bool reroll})? onEdge,
    bool enabled = true,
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
          if (onEdge != null)
            EdgePanel(
              key: ValueKey('${keyPrefix}_edge_${rollerIndex}_$targetIndex'),
              rollerIndex: rollerIndex,
              targetIndex: targetIndex,
              edge: edge,
              hasRoll: selectedRoll != null,
              onBurned: (edge) => onEdge(edge, reroll: false),
              onReroll: (edge) => onEdge(edge, reroll: true),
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
                    onPressed: enabled ? () => onRoll(roll) : null,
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
          if (selectedRoll == 12 && onEdge != null) ...[
            const SizedBox(height: 6),
            BonusDiceRow(
              keyPrefix: '${keyPrefix}_bonus',
              dice: bonusDice,
              onChanged: onBonus,
            ),
          ],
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

  /// Who ends up holding whom after a grapple attempt (p. 176).
  Grapple? _grappleFrom(
    MeleeExchangeResult result,
    Person attacker,
    Person defender,
  ) {
    if (_attackType != 'Grapple') return null;
    return switch (result.outcome) {
      MeleeExchangeOutcome.attackerHits => (
        grappler: attacker.id,
        grappled: defender.id,
      ),
      MeleeExchangeOutcome.defenderCounterstrike => (
        grappler: defender.id,
        grappled: attacker.id,
      ),
      _ => null,
    };
  }

  Widget _buildTurnBar(CombatTurn turn) {
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Turn ${turn.number}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.skip_next, size: 18),
          label: const Text('Next turn'),
          onPressed: () {
            ref.read(combatTurnProvider.notifier).nextTurn();
            setState(_startNewExchange);
          },
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              child: Text(
                'Optional: Net MoS 3+ knocks down (p. 180)',
                style: TextStyle(fontSize: 13),
              ),
            ),
            Switch(
              key: const Key('rule_knockdown'),
              value: ref.watch(houseRulesProvider).meleeKnockdown,
              activeThumbColor: Colors.green,
              inactiveThumbColor: Colors.grey,
              onChanged: ref
                  .read(houseRulesProvider.notifier)
                  .setMeleeKnockdown,
            ),
          ],
        ),
      ],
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