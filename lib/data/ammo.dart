class Ammo {
late String ammoName;
late int armorPiercing;
late  String? damageType; // Ballistic, Energy, Melee, Special, Explosive
late  int damage;
late  String?
      damageEffect; // Area-Effect, Burst-Fire, Continuous Damage, Subduing/Disabling daamge, Splash Damage
late  String? notes;

Ammo ({required this.ammoName, required this.armorPiercing, this.damageType, required this.damage, this.damageEffect, this.notes});

Map toJson() => {
        'ammoName': ammoName,
        'armorPiercing': armorPiercing,
        'damageType': damageType,
        'damage': damage,
        'damageEffect': damageEffect,
        'notes': notes,
      };

Ammo.fromJson(Map<String, dynamic> json) {
ammoName = json['ammoName'];
        armorPiercing = json['armorPiercing'];
        damageType = json['damageType'];
        damage = json['damage'];
        damageEffect = json['damageEffect'];
        notes = json['notes'];  
  }
}

List <Ammo> ammoLoads = 
[
Ammo(ammoName: 'AET', armorPiercing: 0,  damage: 0, notes: 'AP 50% (ROUND DOWN) VS. BARRIERS'),
Ammo(ammoName: 'AIR-BURST', armorPiercing: -1, damage: -1, damageEffect: 'S', damageType: 'X', notes: 'AVAILABLE TO RIFLES ONLY; REQUIRES GUIDED RIFLE MODULE; COMPLEX ACTION TO ATTACK, *On a Fumble, weapon explosively misfires and delivers half AP/BD damage to attacker. (The weapon is also destroyed.)',),
Ammo(ammoName: 'ARMOR-PIERCING', armorPiercing: 2, damage: -1, damageType: 'B'),
Ammo(ammoName: 'EXPLOSIVE', armorPiercing: -1, damage: 1, damageType: 'X', damageEffect: 'S', notes: 'On a Fumble, weapon explosively misfires and delivers half AP/BD damage to attacker. (The weapon is also destroyed.)'),
Ammo(ammoName: 'FLECHETTE', armorPiercing: -3, damage: 1, damageEffect: 'S', damageType: 'B', notes: 'UNAVAILABLE TO SHOTGUNS'),
Ammo(ammoName: 'FRANGIBLE', armorPiercing: -1, damage: 0, damageType: 'B', notes: '0 AP VS. BARRIERS'),
Ammo(ammoName: 'INCENDIARY', armorPiercing: -1, damage: -1, damageEffect: 'CS', damageType: 'B'),
Ammo(ammoName: 'RADIOACTIVE TRACKER', armorPiercing: 0, damage: 0, notes: 'TARGET “TAGGED” ON A SUCCESSFUL HIT (EVEN IF UNDAMAGED); SIGNATURE LASTS 1 MONTH; REQUIRES TRACKER SCANNER TO SPOT.'),
Ammo(ammoName: 'SUBSONIC', armorPiercing: -2, damage: -1, damageType: 'B', notes: 'HALF RANGE, –1 PERCEPTION TO HEAR THE SHOT'),
Ammo(ammoName: 'TRACER', armorPiercing: 0, damage: 0, notes: '+1 ATTACK ROLL MODIFIER FOR SUPPRESSION FIRE OR IN DARKNESS; +2 PERCEPTION TO SPOT ATTACKER USING TRACER AMMO'),
];