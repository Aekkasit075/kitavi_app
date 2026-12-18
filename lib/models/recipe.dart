/// วัตถุดิบที่สูตรต้องใช้ (ปริมาณเป็นหน่วยเดียวกับวัตถุดิบในฐานข้อมูล เช่น กรัม มล. ฟอง)
class RecipeIngredient {
  const RecipeIngredient(this.ingredientId, this.quantity);

  final String ingredientId;
  final double quantity; // ปริมาณสำหรับ Recipe.servings ที่
}

class RecipeStep {
  const RecipeStep(this.title, this.detail);

  final String title;
  final String detail;
}

/// สูตรอาหารหนึ่งเมนู (ตอนนี้เป็นข้อมูลตัวอย่างใน data/recipe_catalog.dart)
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.emoji,
    required this.imageUrl,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.tip = '',
    this.sourceName = 'สูตรตัวอย่างของ Kitavi',
    this.sourceUrl,
    this.wikiTitles = const [],
  });

  final String id;
  final String name;
  final String emoji; // ใช้แสดงแทนเมื่อรูปโหลดไม่ได้
  final String imageUrl; // ลิงก์รูปอาหารจริงบน CDN
  final int minutes;
  final int servings; // จำนวนที่ของปริมาณวัตถุดิบในสูตร
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;
  final String tip;
  final String sourceName; // ตรงกับ Recipes.source_name ในฐานข้อมูล
  final String? sourceUrl; // ตรงกับ Recipes.source_url

  /// ชื่อบทความ Wikipedia (อังกฤษ) ของเมนูนี้ ใช้ดึงรูปถ่ายจริงจาก Wikimedia Commons (CDN)
  /// ลองทีละชื่อจนได้รูป ถ้าไม่ได้จะใช้ imageUrl
  final List<String> wikiTitles;

  String get meta => '⏱ $minutes นาที • $servings ที่';
}
