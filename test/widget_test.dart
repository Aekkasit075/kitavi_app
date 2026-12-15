import 'package:flutter_test/flutter_test.dart';
import 'package:kitavi_app/data/recipe_catalog.dart';
import 'package:kitavi_app/models/inventory_item.dart';
import 'package:kitavi_app/models/recipe_analysis.dart';
import 'package:kitavi_app/state/inventory_controller.dart';
import 'package:kitavi_app/state/recommendation_service.dart';
import 'package:kitavi_app/state/settings_controller.dart';
import 'package:kitavi_app/widgets/ingredient_icon.dart';

void main() {
  test('สถานะวัตถุดิบตามวันหมดอายุ', () {
    final today = DateTime.now();
    expect(statusForExpiry(today.subtract(const Duration(days: 1))), ExpiryStatus.expired);
    expect(statusForExpiry(today.add(const Duration(days: 3))), ExpiryStatus.soon);
    expect(statusForExpiry(today.add(const Duration(days: 20))), ExpiryStatus.fresh);
  });

  test('แปลงอีโมจิเป็น URL ไอคอนบน CDN', () {
    expect(twemojiUrl('🍗'), endsWith('/1f357.png'));
    expect(twemojiUrl('🌶️'), endsWith('/1f336.png')); // ตัด fe0f ออก
  });

  test('สูตรอาหาร 30 เมนู ใช้วัตถุดิบที่มีในฐานข้อมูลทุกชนิด', () {
    final inv = InventoryController();
    expect(kRecipes.length, 30);
    for (final r in kRecipes) {
      for (final i in r.ingredients) {
        expect(inv.ingredientById(i.ingredientId), isNotNull, reason: '${r.id}: ${i.ingredientId}');
      }
    }
  });

  test('เพิ่มวัตถุดิบแล้วเมนูแนะนำเปลี่ยน และหักวัตถุดิบแบบ FEFO', () {
    final inv = InventoryController();
    final settings = SettingsController();
    final recipe = kRecipes.firstWhere((r) => r.id == 'pad_kra_pao_chicken');

    // คลังว่าง → ยังทำไม่ได้
    expect(RecommendationService.analyze(recipe, inv, settings).canCook, isFalse);

    // เพิ่มวัตถุดิบครบตามสูตร
    final expiry = DateTime.now().add(const Duration(days: 10));
    for (final ri in recipe.ingredients) {
      final ing = inv.ingredientById(ri.ingredientId)!;
      inv.addItem(InventoryItem(
        id: inv.newId(),
        ingredient: ing,
        quantity: ri.quantity * 2,
        expiryDate: expiry,
        addedAt: DateTime.now(),
      ));
    }
    final a = RecommendationService.analyze(recipe, inv, settings);
    expect(a.canCook, isTrue);
    expect(a.fit, RecipeFit.complete);

    // หักวัตถุดิบ
    inv.consume('chicken_breast', 150);
    expect(inv.availableQuantity('chicken_breast'), 150);
  });
}
