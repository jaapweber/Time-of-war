import '../data/equipment.dart';
import '../models/person.dart';
import '../models/skills.dart';

class EquipmentRules {
  static bool isEmpty(EquipmentItem item) =>
      item.remainingUses != null && item.remainingUses! <= 0;

  /// Items that help with [skill] and are not used up. A target such as
  /// `Technician/Weapons` also needs the matching subskill.
  static List<EquipmentItem> bonusItems(Person person, Skill skill) {
    List<String> parts(String text) => [
      for (final part in text.toLowerCase().split('/')) part.trim(),
    ];
    final name = parts(skill.skillName);
    final subskill = {
      ...name.skip(1),
      if (skill.subSkill case final sub? when sub.trim().isNotEmpty)
        sub.trim().toLowerCase(),
      if (skill.specialisation case final spec? when spec.trim().isNotEmpty)
        spec.trim().toLowerCase(),
    };
    return [
      for (final item in person.equipment)
        if (item.targetSkill != null &&
            (item.skillBonus ?? 0) != 0 &&
            !isEmpty(item))
          if (parts(item.targetSkill!) case [final base, ...final sub]
              when base == name.first &&
                  (sub.isEmpty || sub.any(subskill.contains)))
            item,
    ];
  }
}
