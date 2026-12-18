import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../models/meal_plan.dart';
import '../models/recipe_analysis.dart';
import '../state/inventory_controller.dart';
import '../state/meal_plan_controller.dart';
import '../state/recommendation_service.dart';
import '../state/settings_controller.dart';
import '../utils/navigation.dart';
import '../utils/thai_date.dart';
import '../widgets/app_button.dart';
import '../widgets/form_section.dart';
import '../widgets/meal_type_selector.dart';
import '../widgets/page_header.dart';
import '../widgets/plan_date_field.dart';
import '../widgets/plan_sheet.dart';
import '../widgets/recipe_name_field.dart';
import '../widgets/recipe_widgets.dart';
import '../widgets/section_header.dart';
import '../widgets/success_dialog.dart';

/// ค่าเริ่มต้นที่ส่งมาเมื่อเปิดหน้าเพิ่มเมนูลงแผน (จากปุ่ม "＋ เพิ่ม" ของแต่ละมื้อ)
class PlanAddArgs {
  const PlanAddArgs({required this.date, required this.meal, this.recipeIds = const []});

  final DateTime date;
  final MealType meal;
  final List<String> recipeIds;
}

/// เพิ่มเมนูลงแผนมื้ออาหาร: ค้นหา/เลือกเมนู (เลือกได้หลายเมนู) → วันที่ → มื้อ → บันทึก
class PlanAddScreen extends StatefulWidget {
  const PlanAddScreen({super.key, required this.args});

  final PlanAddArgs args;

  @override
  State<PlanAddScreen> createState() => _PlanAddScreenState();
}

class _PlanAddScreenState extends State<PlanAddScreen> {
  late DateTime _date = dateOnly(widget.args.date);
  late MealType _meal = widget.args.meal;
  late List<String> _ids = List<String>.of(widget.args.recipeIds);
  int _fieldKey = 0;

  Future<void> _pickFromAll() async {
    final result = await Navigator.pushNamed<dynamic>(
      context,
      AppRoutes.planPick,
      arguments: List<String>.of(_ids),
    );

    if (result is List<String> && mounted) {
      setState(() {
        _ids = result;
        _fieldKey++;
      });
    }
  }

  Future<void> _save(Map<String, RecipeAnalysis> byId) async {
    final plan = MealPlanScope.read(context);
    for (final id in _ids) {
      plan.add(recipeId: id, date: _date, meal: _meal);
    }
    plan.focusDate = _date;

    final recipes = [for (final id in _ids) if (byId[id] != null) byId[id]!.recipe];
    final goPlanner = await showSuccessDialog(
      context,
      title: recipes.length > 1 ? 'เพิ่มลงแผนแล้ว ${recipes.length} เมนู' : 'เพิ่มลงแผนแล้ว',
      subtitle: 'บันทึกลงแผนมื้ออาหารเรียบร้อยแล้ว',
      primaryLabel: 'ดูแผนมื้ออาหาร',
      secondaryLabel: 'เพิ่มอีกเมนู',
      children: [
        for (final r in recipes) PlanSummaryTile(recipe: r, date: _date, meal: _meal),
      ],
    );
    if (!mounted) return;
    if (goPlanner == true) {
      openTab(context, 2);
    } else {
      setState(() {
        _ids = [];
        _fieldKey++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final settings = SettingsScope.of(context);
    final analyses = RecommendationService.analyzeAll(inv, settings);
    final byId = {for (final a in analyses) a.recipe.id: a};
    final selected = [for (final id in _ids) if (byId[id] != null) byId[id]!];
    final lacking = selected.where((a) => a.missingCount > 0).toList();
    final today = dateOnly(DateTime.now());
    final dateLabel = isSameDay(_date, today)
        ? 'วันนี้ ${thaiWeekdayFull(_date)} ${thaiDateWithYear(_date)}'
        : '${thaiWeekdayFull(_date)} ${thaiDateWithYear(_date)}';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'เพิ่มลงแผนมื้ออาหาร'),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        InfoChip(label: '📅 $dateLabel'),
                        InfoChip(label: '${_meal.emoji} ${_meal.fullLabel}', highlight: true),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FormSection(
                      label: 'เมนู',
                      helper: 'เลือกจากเมนูแนะนำ หรือพิมพ์ค้นหาเมนูทั้งหมด',
                      child: RecipeNameField(
                        key: ValueKey('menu_$_fieldKey'),
                        analyses: analyses,
                        excludeIds: _ids.toSet(),
                        onPicked: (id) => setState(() => _ids = [..._ids, id]),
                        onShowAll: _pickFromAll,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _pickFromAll,
                        child: const Text(
                          'เลือกจากเมนูทั้งหมด ›',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    if (selected.isNotEmpty) ...[
                      Text(
                        'เมนูที่เลือก (${selected.length} เมนู)',
                        style: AppText.label,
                      ),
                      for (final a in selected)
                        RecipeRowCard(
                          analysis: a,
                          thumbSize: 60,
                          trailing: Material(
                            color: AppColors.chipInactive,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => setState(
                                () => _ids = _ids.where((id) => id != a.recipe.id).toList(),
                              ),
                              child: const SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(Icons.close_rounded, size: 18, color: AppColors.chipText),
                              ),
                            ),
                          ),
                        ),
                    ],
                    if (lacking.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.bannerSoon,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '⚠️ ${lacking.map((a) => '${a.recipe.name}: ${a.shortageText ?? ''}').join(' • ')}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                height: 1.5,
                                color: AppColors.bannerSoonText,
                              ),
                            ),
                            const Text(
                              'วางแผนได้ แต่ควรเตรียมวัตถุดิบก่อนวันทำ',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: AppColors.bannerSoonText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    FormSection(
                      label: 'วันที่',
                      child: PlanDateField(
                        date: _date,
                        onChanged: (d) => setState(() => _date = d),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FormSection(
                      label: 'มื้ออาหาร',
                      child: MealTypeSelector(
                        value: _meal,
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
                    label: 'ยกเลิก',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 10),
                  AppPrimaryButton(
                    label: selected.length > 1
                        ? 'บันทึกแผน (${selected.length} เมนู)'
                        : 'บันทึกแผน',
                    onPressed: selected.isEmpty ? null : () => _save(byId),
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
