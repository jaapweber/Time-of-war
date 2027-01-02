import '../models/traits.dart';

List <Trait> traitList = [
Trait(traitName: 'Alternate ID', traitValue: 2), // see trait for rules on how to pierce ID
Trait(traitName: 'Ambidextrous', traitValue: 2), // no offhand penalty
Trait(traitName: 'Exceptional Attribute', traitValue: 2), // +1 max attribute level
Trait(traitName: 'Natural Aptitude'), // roll 3D6 best 2D6
Trait(traitName: 'G-Tolerance', traitValue: 1), // for aerospace pilots
Trait(traitName: 'Illiterate', traitValue: -1), // all INT skills as untrained, Untrained skills 3d6, worst 2d6, Advanced skills +10%xp, 
Trait(traitName: 'TDS', traitValue: -1), // -1 na jump op action checks
Trait(traitName: 'Citizenship/Trueborn', traitValue: 2),
Trait(traitName: 'Phenotype', traitValue: 0), // provides Field apptitude ==> TN -1 for field skills
Trait(traitName: 'Custom Vehicle'), // non random vehicle based on vehicle trait
Trait(traitName: 'Sixth Sense', traitValue: 4), // +3 mod perception
Trait(traitName: 'Implant/Prosthetic'), // 1-6 p314-316
Trait(traitName: 'In For Life', traitValue: -3), //  linked to connection or enemy, may order char to do something if not can turn in to enemy or bloodmark

// Ranked
Trait(traitName: 'Bloodmark'), // Bounty hunter marks
Trait(traitName: 'Title/Bloodname'), 
Trait(traitName: 'Extra Income'), // -10- +10 less/more money each month
Trait(traitName: 'Wealth'), // starting cash
Trait(traitName: 'Compulsion'), // 1: -1 all rolls when failed WIL check, 2: -3 mod all rolls when failed WIL -2 Check, ... p110
Trait(traitName: 'Rank'), // mostly in military service
Trait(traitName: 'Dependent'), // -2 to -1 child, adult under the protection of player when protected up to -3 penalty on all rolls
Trait(traitName: 'Dark Secret'), // -5 to -1 see Alternate ID rules with +3 difficulty for the investigator p112
Trait(traitName: 'Design Quirk'), // -5 - +5 specials on Vehicle 
Trait(traitName: 'Connections'), //1-10 p112
Trait(traitName: 'Enemy'), // -10 to -1 p116 check TN7 2d6 +3rank -Enemy TP
Trait(traitName: 'Property'), // p123 for details
Trait(traitName: 'Equipped'),
Trait(traitName: 'Reputation'), // -5 to +5 +1/-1 on Negotiation, Protocol, Streetwise +2 for investigations trying to break an Alternate ID
Trait(traitName: 'Vehicle Level'), // +1 - +10 for random vehicle from class +2 TP to own vehicle --> custom vehicle to select the specified vehicle
Trait(traitName: 'Unlucky'), // -10 to -2 'reverse edge'
Trait(traitName: 'Lost Limb'), // -5 to -1 p120 for effects

// opposed
Trait(traitName: 'Animal Antipathy', traitValue: -1), // +2 animal handling skill /2 modifier for fight or flight p.238
Trait(traitName: 'Animal Empathy', traitValue: 1), //-2 animal skill *2 mod p.238

Trait(traitName: 'Attractive', traitValue: 2), // +2 skill & attribute CHA checks when attracted else +1
Trait(traitName: 'Unattractive', traitValue: -1), // -2 on skill & attribute CHA checks

Trait(traitName: 'Combat Sense', traitValue: 4), // 3d6 initiative best 2d6
Trait(traitName: 'Combat Paralysis', traitValue: -4), // 3d6 initiative worst 2d6

Trait(traitName: 'Fit', traitValue: 2), // +1 STR or BOD attribute checks & faster fatigue recovery
Trait(traitName: 'Handicap'), // 1-5, p118 multiple physical or mental impairment

Trait(traitName: 'Good Hearing', traitValue: 1), // +1 hearing perception
Trait(traitName: 'Poor Hearing'), // 1-5 initiative modifier TP/2.round, -TP Perception hearing check 

Trait(traitName: 'Gregarious', traitValue: 1), // +1 social skill checks 
Trait(traitName: 'Introvert', traitValue: -1), // -1 social skill checks

Trait(traitName: 'Patient', traitValue: 1), // +1 for skills that take time or focus (complex actions), max +4 careful aim, doulbe modifier for extra time
Trait(traitName: 'Impatient', traitValue: -1), // -1 skills that take time or focus (complex actions), max +2 for careful aim, no modifiers for extra time

Trait(traitName: 'Pain Resistance', traitValue: 3), // +1 on Injury modifiers, ignores Stun while damage + fatigue < BOD (p. 121)
Trait(traitName: 'Poison Resistance', traitValue: 2), //+2 attribute checks for poisons, alcohol, drugs

Trait(traitName: 'Tech Empathy', traitValue: 3), // -10%xp for tech skills (na char creatie) +1 tech skill out of combat
Trait(traitName: 'Gremlins', traitValue: -3), // Tech B+ break on 2 , Jam on 3 - 10% skill penalty voor tech skills na char creation

Trait(traitName: 'Glass Jaw', traitValue: -3), // damage *1.5.Ceil(), fatigue *2
Trait(traitName: 'Toughness', traitValue: 3), // damage *0.75.Ceil(), fatigue *0.5

Trait(traitName: 'Fast Learner', traitValue: 3), // xp mod for learning skills
Trait(traitName: 'Slow Learner', traitValue: -3), // xp mod for learning skills

Trait(traitName: 'Good Vision', traitValue: 1), // +1 perception vision skill
Trait(traitName: 'Poor Vision'), // -2 to -9 initiative modifier TP/2.round & vision based action checks, -TP Perception hearing check

Trait(traitName: 'Thin-Skinned', traitValue: -1), // fatigue effects of weather
Trait(traitName: 'Thick-Skinned', traitValue: 1), // fatigue effects of weather
];

Trait findTraitFromData(String name) {
  return traitList.firstWhere((element) => element.traitName == name);
}




