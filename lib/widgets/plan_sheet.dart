import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import '../models/recipe_analysis.dart';
import '../state/meal_plan_controller.dart';
import '../utils/navigation.dart';
import '../utils/thai_date.dart';
import 'app_button.dart';
import 'food_photo.dart';
import 'form_section.dart';
import 'meal_type_selector.dart';
import 'plan_date_field.dart';
import 'recipe_widgets.dart';
import 'success_dialog.dart';

/// แถวสรุปแผนที่เพิ่มแล้ว (ใช้ในกล่องแจ้งผลสำเร็จ)
class PlanSummaryTile extends StatelessWidget {
  const PlanSummaryTile({
    super.key,
    required this.recipe,
    required this.date,
    required this.meal,
  });

  final Recipe recipe;
  final DateTime date;
  final MealType meal;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final when = isSameDay(date, today)
        ? 'วันนี้ ${thaiShortDate(date)}'
        : '${thaiWeekdayFull(date)} ${thaiShortDate(date)}';
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          FoodThumb(recipe: recipe, size: 52, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardName,
                ),
                Text('$when • ${meal.emoji} ${meal.fullLabel}', style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanResult {
  const _PlanResult(this.date, this.meal);

  final DateTime date;
  final MealType meal;
}

/// ขั้นตอน "เพิ่มลงแผนมื้ออาหาร" จากหน้าสูตร: แผ่นด้านล่าง → บันทึก → กล่องสำเร็จ
Future<void> showAddToPlanFlow(BuildContext context, RecipeAnalysis analysis) async {
  final result = await showModalBottomSheet<_PlanResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: AppColors.scrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _PlanSheet(analysis: analysis),
  );
  if (result == null || !context.mounted) return;

  MealPlanScope.read(context).add(
    recipeId: analysis.recipe.id,
    date: result.date,
    meal: result.meal,
  );
  MealPlanScope.read(context).focusDate = result.date;

  final goPlanner = await showSuccessDialog(
    context,
    title: 'เพิ่มลงแผนแล้ว',
    subtitle: 'บันทึกลงแผนมื้ออาหารเรียบร้อยแล้ว',
    primaryLabel: 'ดูแผนมื้ออาหาร',
    secondaryLabel: 'กลับไปสูตรอาหาร',
    children: [
      PlanSummaryTile(recipe: analysis.recipe, date: result.date, meal: result.meal),
    ],
  );
  if (goPlanner == true && context.mounted) openTab(context, 2);
}

class _PlanSheet extends StatefulWidget {
  const _PlanSheet({required this.analysis});

  final RecipeAnalysis analysis;

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  DateTime _date = dateOnly(DateTime.now());
  MealType _meal = MealType.dinner;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 14, 24, 20 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.fieldBorder,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('เพิ่มลงแผนมื้ออาหาร', style: AppText.sectionTitle),
            RecipeRowCard(analysis: widget.analysis, margin: const EdgeInsets.only(top: 10)),
            const SizedBox(height: 14),
            FormSection(
              label: 'วันที่',
              child: PlanDateField(
                date: _date,
                onChanged: (d) => setState(() => _date = d),
              ),
            ),
            const SizedBox(height: 14),
            FormSection(
              label: 'มื้ออาหาร',
              child: MealTypeSelector(
                value: _meal,
                onChanged: (m) => setState(() => _meal = m),
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'ℹ️ การวางแผนไม่หักวัตถุดิบออกจากคลัง จะหักเมื่อคุณกดยืนยันการใช้วัตถุดิบหลังทำอาหารเสร็จ',
                style: AppText.small,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppOutlineButton(
                    label: 'ยกเลิก',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: AppPrimaryButton(
                    label: 'บันทึกแผน',
                    onPressed: () => Navigator.of(context).pop(_PlanResult(_date, _meal)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
