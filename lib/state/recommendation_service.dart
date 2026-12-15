import '../data/recipe_catalog.dart';
import '../models/recipe.dart';
import '../models/recipe_analysis.dart';
import 'inventory_controller.dart';
import 'settings_controller.dart';

/// ตรวจวัตถุดิบในคลังเทียบกับสูตร แล้วคัดกรอง/จัดอันดับเมนูแนะนำ
/// 1) รวมปริมาณวัตถุดิบชนิดเดียวกันที่ยังไม่หมดอายุ (ด้วย ingredient id)
/// 2) เทียบกับปริมาณที่สูตรต้องการ (ปรับตามจำนวนที่ของผู้ใช้)
/// 3) ครบ 100% = วัตถุดิบครบ · ขาดไม่เกิน N ชนิดและมีเพียงพอ ≥ 60% = ขาดเล็กน้อย · นอกนั้นไม่แนะนำ
/// 4) เรียง: ขาดน้อยที่สุด → มีเพียงพอมากกว่า → ชื่อเมนู
class RecommendationService {
  RecommendationService._();

  static double _round(double v) => (v * 100).round() / 100;

  static RecipeAnalysis analyze(
    Recipe recipe,
    InventoryController inventory,
    SettingsController settings,
  ) {
    final scale = settings.servings / recipe.servings;
    final checks = <IngredientCheck>[];
    for (final ri in recipe.ingredients) {
      final ingredient = inventory.ingredientById(ri.ingredientId);
      if (ingredient == null) continue;
      checks.add(IngredientCheck(
        ingredient: ingredient,
        need: _round(ri.quantity * scale),
        have: inventory.availableQuantity(ri.ingredientId),
      ));
    }

    final missing = checks.where((c) => !c.enough).length;
    final sufficient = checks.length - missing;
    final ratio = checks.isEmpty ? 0.0 : sufficient / checks.length;

    final RecipeFit fit;
    if (missing == 0) {
      fit = RecipeFit.complete;
    } else if (missing <= settings.maxMissing && ratio >= kMinSufficientRatio) {
      fit = RecipeFit.almost;
    } else {
      fit = RecipeFit.low;
    }
    return RecipeAnalysis(recipe: recipe, checks: checks, fit: fit);
  }

  static int compare(RecipeAnalysis a, RecipeAnalysis b) {
    final byMissing = a.missingCount.compareTo(b.missingCount);
    if (byMissing != 0) return byMissing;
    final bySufficient = b.sufficientCount.compareTo(a.sufficientCount);
    if (bySufficient != 0) return bySufficient;
    return a.recipe.name.compareTo(b.recipe.name);
  }

  /// วิเคราะห์ทุกสูตร เรียงตามหลักข้างต้น
  static List<RecipeAnalysis> analyzeAll(
    InventoryController inventory,
    SettingsController settings,
  ) {
    return kRecipes.map((r) => analyze(r, inventory, settings)).toList()
      ..sort(compare);
  }

  static Recipe? recipeById(String id) {
    for (final r in kRecipes) {
      if (r.id == id) return r;
    }
    return null;
  }
}
