import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../models/meal_plan.dart';
import '../state/inventory_controller.dart';
import '../state/meal_plan_controller.dart';
import '../state/recommendation_service.dart';
import '../state/settings_controller.dart';
import '../utils/thai_date.dart';
import '../widgets/app_button.dart';
import '../widgets/form_section.dart';
import '../widgets/meal_type_selector.dart';
import '../widgets/page_header.dart';
import '../widgets/plan_date_field.dart';
import '../widgets/recipe_widgets.dart';

/// แก้ไขแผนมื้ออาหาร: เปลี่ยนวันที่/มื้อ หรือลบแผน
class PlanEditScreen extends StatefulWidget {
  const PlanEditScreen({super.key, required this.entryId});

  final String entryId;

  @override
  State<PlanEditScreen> createState() => _PlanEditScreenState();
}

class _PlanEditScreenState extends State<PlanEditScreen> {
  DateTime? _date;
  MealType? _meal;

  Future<void> _delete(MealPlanEntry entry, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: AppColors.errorBackground,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline_rounded, size: 38, color: AppColors.expired),
              ),
              const SizedBox(height: 12),
              const Text('ลบแผนนี้?', style: AppText.sectionTitle),
              const SizedBox(height: 4),
              Text(
                '“$name” ${entry.meal.fullLabel} ${isSameDay(entry.date, dateOnly(DateTime.now())) ? 'วันนี้' : thaiDateWithYear(entry.date)} จะถูกลบออกจากแผน\n(ไม่กระทบวัตถุดิบในคลัง)',
                textAlign: TextAlign.center,
                style: AppText.bodyMuted,
              ),
              const SizedBox(height: 18),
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
                    child: SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.expired,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          textStyle: AppText.button,
                        ),
                        child: const Text('ลบแผน'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    MealPlanScope.read(context).remove(entry.id);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('ลบ “$name” ออกจากแผนแล้ว')));
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final plan = MealPlanScope.of(context);
    final settings = SettingsScope.of(context);
    final entry = plan.byId(widget.entryId);
    final recipe = entry == null ? null : RecommendationService.recipeById(entry.recipeId);
    if (entry == null || recipe == null) {
      return const Scaffold(backgroundColor: AppColors.background);
    }
    final analysis = RecommendationService.analyze(recipe, inv, settings);
    final date = _date ?? entry.date;
    final meal = _meal ?? entry.meal;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'แก้ไขแผนมื้ออาหาร'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RecipeRowCard(
                      analysis: analysis,
                      margin: EdgeInsets.zero,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.recipeDetail,
                        arguments: recipe.id,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 20),
                    FormSection(
                      label: 'วันที่',
                      helper: date == entry.date
                          ? null
                          : 'เดิม ${thaiDateWithYear(entry.date)}',
                      child: PlanDateField(
                        date: date,
                        onChanged: (d) => setState(() => _date = d),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FormSection(
                      label: 'มื้ออาหาร',
                      child: MealTypeSelector(
                        value: meal,
                        onChanged: (m) => setState(() => _meal = m),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppOutlineButton(
                    label: 'ลบแผนนี้',
                    icon: Icons.delete_outline_rounded,
                    foreground: AppColors.expired,
                    borderColor: AppColors.deleteBorder,
                    onPressed: () => _delete(entry, recipe.name),
                  ),
                  const SizedBox(height: 10),
                  AppPrimaryButton(
                    label: 'บันทึกการแก้ไข',
                    onPressed: () {
                      final messenger = ScaffoldMessenger.of(context);
                      plan.update(entry.copyWith(date: date, meal: meal));
                      plan.focusDate = date;
                      Navigator.of(context).pop();
                      messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(const SnackBar(content: Text('บันทึกการแก้ไขแล้ว')));
                    },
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
