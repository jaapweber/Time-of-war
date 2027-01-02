import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/armor.dart';
import '../models/damage.dart';
import '../provider/persons_provider.dart';
import '../utils/armorLocation.dart';
import 'hit_location_dropdown.dart';
import 'myCard.dart';
import 'takeFire.dart';

/// Applies one side's melee damage to the character who was hit.
class MeleeHitCard extends ConsumerStatefulWidget {
  final int personIndex;
  final Damage damage;

  /// `attacker` or `defender`, shown in the title.
  final String role;

  /// The Aimed Shot location, or `Location` when the player still has to roll.
  final String initialLocation;
  final bool applied;
  final VoidCallback onApplied;
  final bool knockdown;

  const MeleeHitCard({
    required this.personIndex,
    required this.damage,
    required this.role,
    required this.applied,
    required this.onApplied,
    this.knockdown = false,
    this.initialLocation = 'Location',
    super.key,
  });

  @override
  ConsumerState<MeleeHitCard> createState() => _MeleeHitCardState();
}

class _MeleeHitCardState extends ConsumerState<MeleeHitCard> {
  late String _location = widget.initialLocation;
  late bool _useBattleArmor =
      ref.read(personsNotifierProvider)[widget.personIndex].battleArmor != null;
  late List<Armor> _protection = _protectionFor(_location);

  List<Armor> _protectionFor(String location) => protectionForLocation(
    ref.read(personsNotifierProvider)[widget.personIndex],
    location,
    battleArmor: _useBattleArmor,
  );

  @override
  Widget build(BuildContext context) {
    final person = ref.watch(personsNotifierProvider)[widget.personIndex];
    final damage = widget.damage;

    return myCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${damage.armorPiercing}${damage.damageType}/${damage.damage}'
            '${damage.damageEffect?.trim() ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (widget.applied)
            Text(
              'Applied to ${person.name}.',
              style: TextStyle(color: Colors.green.shade800),
            )
          else ...[
            HitLocationDropdown(
              value: _location,
              onChanged: (location) => setState(() {
                _location = location;
                _protection = _protectionFor(location);
              }),
            ),
            const Text(
              HitLocationDropdown.help,
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
            if (person.battleArmor != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Personal Armor'),
                  Switch(
                    value: _useBattleArmor,
                    activeThumbColor: Colors.blue,
                    inactiveThumbColor: Colors.amber,
                    onChanged: (value) => setState(() {
                      _useBattleArmor = value;
                      _protection = _protectionFor(_location);
                    }),
                  ),
                  const Text('Battle Armor'),
                ],
              ),
            if (_location != 'Location') ...[
              const SizedBox(height: 8),
              TakeFire(
                personIndex: widget.personIndex,
                totalDamage: damage,
                function: (_) => widget.onApplied(),
                dropDownValue: _location,
                protection: _protection,
                knockdown: widget.knockdown,
              ),
            ],
          ],
        ],
      ),
      'Damage to ${widget.role}: ${person.name}',
    );
  }
}
