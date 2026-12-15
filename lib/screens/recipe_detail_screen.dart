import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../models/recipe.dart';
import '../models/recipe_analysis.dart';
import '../state/inventory_controller.dart';
import '../state/recommendation_service.dart';
import '../state/settings_controller.dart';
import '../utils/navigation.dart';
import '../widgets/app_button.dart';
import '../widgets/food_photo.dart';
import '../widgets/ingredient_icon.dart';
import '../widgets/page_header.dart';
import '../widgets/plan_sheet.dart';
import '../widgets/recipe_widgets.dart';
import '../widgets/section_header.dart';
import '../widgets/success_dialog.dart';

/// รายละเอียดสูตร: รูป วัตถุดิบ (ต้องใช้/มี/ขาด) วิธีทำ และปุ่มยืนยันการใช้วัตถุดิบ
class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  Future<void> _confirmUsage(BuildContext context, RecipeAnalysis a) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ยืนยันการใช้วัตถุดิบ?', style: AppText.sectionTitle),
              const SizedBox(height: 4),
              const Text(
                'ระบบจะหักตามปริมาณในสูตร โดยใช้ของที่หมดอายุก่อน (FEFO)',
                style: AppText.bodyMuted,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.field,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    children: [
                      for (final c in a.checks)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              IngredientIcon(ingredient: c.ingredient, size: 28),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.ingredient.name,
                                      style: AppText.body.copyWith(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'จาก ${formatQuantityWithUnit(c.have, c.ingredient.unit)}',
                                      style: AppText.small,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '−${formatQuantityWithUnit(c.need, c.ingredient.unit)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.expired,
                                    ),
                                  ),
                                  Text(
                                    'เหลือ ${formatQuantityWithUnit(c.have - c.need, c.ingredient.unit)}',
                                    style: AppText.small,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppOutlineButton(
                      label: 'ยกเลิก',
                      onPressed: () => Navigator.of(ctx).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AppPrimaryButton(
                      label: 'ยืนยันการใช้',
                      onPressed: () => Navigator.of(ctx).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !context.mounted) return;

    final inv = InventoryScope.read(context);
    for (final c in a.checks) {
      inv.consume(c.ingredient.id, c.need);
    }
    inv.markCooked();

    final remaining = [
      for (final c in a.checks)
        MapEntry(c.ingredient, inv.availableQuantity(c.ingredient.id)),
    ];
    final goInventory = await showSuccessDialog(
      context,
      title: 'ใช้วัตถุดิบเรียบร้อย',
      subtitle: 'อัปเดตปริมาณคงเหลือในคลังแล้ว',
      primaryLabel: 'ดูคลังวัตถุดิบ',
      secondaryLabel: 'กลับไปสูตรอาหาร',
      children: [
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          constraints: const BoxConstraints(maxHeight: 220),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final r in remaining)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      IngredientIcon(ingredient: r.key, size: 24),
                      const SizedBox(width: 10),
                      Expanded(child: Text(r.key.name, style: AppText.body.copyWith(fontSize: 15))),
                      Text(
                        'เหลือ ${formatQuantityWithUnit(r.value, r.key.unit)}',
                        style: AppText.body.copyWith(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    if (!context.mounted) return;
    if (goInventory == true) {
      openTab(context, 0);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final settings = SettingsScope.of(context);
    final recipe = RecommendationService.recipeById(recipeId);
    if (recipe == null) {
      return const Scaffold(backgroundColor: AppColors.background);
    }
    final a = RecommendationService.analyze(recipe, inv, settings);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'รายละเอียดสูตร'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: FoodPhoto(
                      recipe: recipe,
                      height: 210,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(recipe.name, style: AppText.pageTitle.copyWith(fontSize: 24)),
                        Text(recipe.sourceName, style: AppText.bodyMuted),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        InfoChip(label: '⏱ ${recipe.minutes} นาที'),
                        InfoChip(label: '🍽 ${settings.servings} ที่'),
                        RecipeFitTag(analysis: a),
                      ],
                    ),
                  ),
                  if (!a.canCook)
                    Container(
                      margin: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.errorBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, size: 22, color: AppColors.expired),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${a.shortageText ?? 'วัตถุดิบไม่ครบ'} จึงยังยืนยันการใช้วัตถุดิบไม่ได้',
                              style: AppText.error.copyWith(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SectionHeader(
                    title: 'วัตถุดิบ',
                    count: '${a.total} ชนิด • สำหรับ ${settings.servings} ที่',
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < a.checks.length; i++)
                          _CheckRow(check: a.checks[i], last: i == a.checks.length - 1),
                      ],
                    ),
                  ),
                  SectionHeader(title: 'วิธีทำ', count: '${recipe.steps.length} ขั้นตอน'),
                  Container(
                    margin: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < recipe.steps.length; i++)
                          _StepRow(
                            number: i + 1,
                            step: recipe.steps[i],
                            last: i == recipe.steps.length - 1,
                          ),
                      ],
                    ),
                  ),
                  if (recipe.tip.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.bannerSoon,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '💡 เคล็ดลับ: ${recipe.tip}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: AppColors.bannerSoonText,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                    child: Text(
                      'ที่มาสูตร: ${recipe.sourceName} • สูตรต้นฉบับ ${recipe.servings} ที่ ปรับปริมาณตามจำนวนที่ในโปรไฟล์',
                      style: AppText.small,
                    ),
                  ),
                ],
              ),
            ),
            // แถบล่าง: ปุ่มยืนยันการใช้วัตถุดิบปุ่มเดียว + ไอคอนเพิ่มลงแผนมื้ออาหาร
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppPrimaryButton(
                      label: 'ยืนยันการใช้วัตถุดิบ',
                      onPressed: a.canCook ? () => _confirmUsage(context, a) : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Tooltip(
                    message: 'เพิ่มลงแผนมื้ออาหาร',
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(
                        side: BorderSide(color: AppColors.fieldBorder, width: 1.5),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => showAddToPlanFlow(context, a),
                        child: const SizedBox(
                          width: 54,
                          height: 54,
                          child: Icon(
                            Icons.edit_calendar_outlined,
                            size: 26,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.check, required this.last});

  final IngredientCheck check;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final ing = check.ingredient;
    return Container(
      margin: check.enough ? null : const EdgeInsets.symmetric(vertical: 3),
      padding: check.enough
          ? const EdgeInsets.symmetric(vertical: 9)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: check.enough ? null : AppColors.errorBackground,
        borderRadius: check.enough ? null : BorderRadius.circular(14),
        border: (last || !check.enough)
            ? null
            : const Border(bottom: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        children: [
          IngredientIcon(ingredient: ing, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ing.name, style: AppText.body.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
                Text(
                  'ต้องใช้ ${formatQuantityWithUnit(check.need, ing.unit)}',
                  style: AppText.small.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              check.enough
                  ? const MiniTag(
                      label: '✓ เพียงพอ',
                      background: AppColors.freshTint,
                      foreground: AppColors.freshText,
                    )
                  : MiniTag(
                      label: 'ขาด ${formatQuantityWithUnit(check.shortage, ing.unit)}',
                      background: AppColors.expired,
                      foreground: Colors.white,
                    ),
              const SizedBox(height: 2),
              Text(
                'มี ${formatQuantityWithUnit(check.have, ing.unit)}',
                style: AppText.small.copyWith(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.step, required this.last});

  final int number;
  final RecipeStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: Text(
              '$number',
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title, style: AppText.body.copyWith(fontSize: 14.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 1),
                Text(step.detail, style: AppText.body.copyWith(fontSize: 14.5, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
