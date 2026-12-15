enum MealType { breakfast, lunch, dinner }

extension MealTypeX on MealType {
  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'เช้า';
      case MealType.lunch:
        return 'กลางวัน';
      case MealType.dinner:
        return 'เย็น';
    }
  }

  String get fullLabel => 'มื้อ$label';

  String get emoji {
    switch (this) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '☀️';
      case MealType.dinner:
        return '🌙';
    }
  }
}

/// แผนมื้ออาหารหนึ่งรายการ (ตรงกับตาราง Meal_Plans)
class MealPlanEntry {
  const MealPlanEntry({
    required this.id,
    required this.recipeId,
    required this.date,
    required this.meal,
  });

  final String id;
  final String recipeId;
  final DateTime date; // เก็บเฉพาะวันที่ (ไม่มีเวลา)
  final MealType meal;

  MealPlanEntry copyWith({DateTime? date, MealType? meal}) => MealPlanEntry(
        id: id,
        recipeId: recipeId,
        date: date ?? this.date,
        meal: meal ?? this.meal,
      );
}
