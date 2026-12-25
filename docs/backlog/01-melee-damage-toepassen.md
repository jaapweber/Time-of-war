# Melee damage direct toepassen via TakeFire

Labels: enhancement, ready-for-agent

## Context

`MeleeExchangeResult` levert `damageToDefender` en `damageToAttacker`, maar `lib/screens/melee.dart` past die niet toe op het karakter. Los eerst het ticket over dubbele MoS-schade in `absorbTopArmorLayer` op: melee zou dezelfde route gebruiken.

## Acceptatiecriteria

- [ ] Bij `attackerHits` kan de schade op een hit location van de defender worden toegepast, inclusief barrier en armor
- [ ] Bij `defenderCounterstrike` gaat de schade naar de attacker, bij `mutualHit` naar beiden
- [ ] Standard damage geeft Stun, +1 Fatigue en een Consciousness Check; subduing (`D`) gaat volledig naar Fatigue zonder extra +1
- [ ] Een geslaagde grapple doet geen schade en geeft geen Stun
- [ ] Widget-test voor hit, mutual hit en counterstrike
- [ ] `flutter analyze --no-fatal-infos` en `flutter test` slagen

## Bron

`docs/specs/combat-and-damage.md` §2–3, pp. 175–176, 180, 182, 184
