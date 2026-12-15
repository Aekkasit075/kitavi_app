import 'ingredient.dart';
import 'inventory_item.dart';
import 'recipe.dart';

/// สัดส่วนวัตถุดิบที่มีเพียงพออย่างน้อยเท่าไรจึงนับว่า "ขาดเล็กน้อย"
const double kMinSufficientRatio = 0.6;

enum RecipeFit { complete, almost, low }

/// ผลเปรียบเทียบวัตถุดิบหนึ่งชนิด: สูตรต้องใช้เท่าไร / ในคลังมีเท่าไร
class IngredientCheck {
  const IngredientCheck({
    required this.ingredient,
    required this.need,
    required this.have,
  });

  final CatalogIngredient ingredient;
  final double need;
  final double have; // รวมจากทุกรายการที่ยังไม่หมดอายุ

  bool get enough => have + 0.000001 >= need;
  double get shortage => enough ? 0 : need - have;
}

/// ผลวิเคราะห์สูตรหนึ่งเมนูเทียบกับคลังวัตถุดิบ
class RecipeAnalysis {
  const RecipeAnalysis({
    required this.recipe,
    required this.checks,
    required this.fit,
  });

  final Recipe recipe;
  final List<IngredientCheck> checks;
  final RecipeFit fit;

  int get total => checks.length;
  int get sufficientCount => checks.where((c) => c.enough).length;
  int get missingCount => total - sufficientCount;
  double get ratio => total == 0 ? 0 : sufficientCount / total;
  bool get canCook => total > 0 && missingCount == 0;
  List<IngredientCheck> get missing => checks.where((c) => !c.enough).toList();

  /// ข้อความสั้นสำหรับการ์ด เช่น "ขาด น้ำปลา 5 มล." หรือ "ขาด ตะไคร้ ข่า"
  String? get shortageText {
    final m = missing;
    if (m.isEmpty) return null;
    if (m.length == 1) {
      final c = m.first;
      return 'ขาด ${c.ingredient.name} ${formatQuantityWithUnit(c.shortage, c.ingredient.unit)}';
    }
    final names = m.take(2).map((c) => c.ingredient.name).join(' ');
    return m.length > 2 ? 'ขาด $names +${m.length - 2}' : 'ขาด $names';
  }
}
