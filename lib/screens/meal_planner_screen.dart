import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../models/meal_plan.dart';
import '../state/inventory_controller.dart';
import '../state/meal_plan_controller.dart';
import '../state/recommendation_service.dart';
import '../state/settings_controller.dart';
import '../utils/navigation.dart';
import '../utils/thai_date.dart';
import '../widgets/app_button.dart';
import '../widgets/app_header.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/empty_state.dart';
import '../widgets/recipe_widgets.dart';
import 'plan_add_screen.dart';

/// แท็บ "แผนมื้ออาหาร": แถบสัปดาห์ + 3 มื้อของวันที่เลือก
/// การวางแผนไม่หักวัตถุดิบ — หักเมื่อกด "ยืนยันการใช้วัตถุดิบ" ในหน้ารายละเอียดสูตร
class MealPlannerScreen extends StatelessWidget {
  const MealPlannerScreen({super.key});

  void _add(BuildContext context, DateTime date, MealType meal) {
    Navigator.pushNamed(
      context,
      AppRoutes.planAdd,
      arguments: PlanAddArgs(date: date, meal: meal),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final plan = MealPlanScope.of(context);
    final settings = SettingsScope.of(context);

    final focus = dateOnly(plan.focusDate);
    final monday = focus.subtract(Duration(days: focus.weekday - 1));
    final days = [for (var i = 0; i < 7; i++) dateOnly(monday.add(Duration(days: i)))];
    final today = dateOnly(DateTime.now());

    final analyses = RecommendationService.analyzeAll(inv, settings);
    final byId = {for (final a in analyses) a.recipe.id: a};
    final dayEmpty = !plan.hasPlanOn(focus);

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: InventoryBottomNav(
        currentIndex: 2,
        onTap: (i) {
          if (i != 2) openTab(context, i);
        },
      ),
      floatingActionButton: CircleFab(onPressed: () => _add(context, focus, MealType.dinner)),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: AppHeader(
                title: 'แผนมื้ออาหาร',
                subtitle: thaiMonthYear(focus),
                unread: inv.unreadCount,
                onBell: () => Navigator.pushNamed(context, AppRoutes.notifications),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RoundIconButton(
                      icon: Icons.chevron_left_rounded,
                      size: 40,
                      iconSize: 26,
                      tooltip: 'สัปดาห์ก่อน',
                      onPressed: () => plan.focusDate = focus.subtract(const Duration(days: 7)),
                    ),
                    const SizedBox(width: 8),
                    RoundIconButton(
                      icon: Icons.chevron_right_rounded,
                      size: 40,
                      iconSize: 26,
                      tooltip: 'สัปดาห์ถัดไป',
                      onPressed: () => plan.focusDate = focus.add(const Duration(days: 7)),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  children: [
                    for (var i = 0; i < days.length; i++) ...[
                      Expanded(
                        child: _DayCell(
                          date: days[i],
                          selected: days[i] == focus,
                          isToday: days[i] == today,
                          hasPlan: plan.hasPlanOn(days[i]),
                          onTap: () => plan.focusDate = days[i],
                        ),
                      ),
                      if (i != days.length - 1) const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            ),
            if (dayEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.edit_calendar_outlined,
                  title: focus == today ? 'ยังไม่มีแผนสำหรับวันนี้' : 'ยังไม่มีแผนสำหรับวันที่นี้',
                  message: 'เลือกเมนูจากหน้าสูตรอาหาร\nหรือกดเพิ่มเมนูลงแผนได้เลย',
                  actionLabel: 'เพิ่มเมนูลงแผน',
                  onAction: () => _add(context, focus, MealType.dinner),
                ),
              )
            else ...[
              for (final meal in MealType.values) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                    child: Row(
                      children: [
                        Text(
                          '${meal.emoji} ${meal.fullLabel}',
                          style: AppText.body.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _add(context, focus, meal),
                          child: const Text(
                            '＋ เพิ่ม',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Builder(
                      builder: (context) {
                        final entries = plan.entriesFor(focus, meal);
                        if (entries.isEmpty) {
                          return Container(
                            margin: const EdgeInsets.only(top: 10),
                            padding: const EdgeInsets.all(14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.fieldBorder, width: 1.5),
                            ),
                            child: const Text(
                              'ยังไม่มีเมนู',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (final e in entries)
                              if (byId[e.recipeId] != null)
                                RecipeRowCard(
                                  analysis: byId[e.recipeId]!,
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.planEdit,
                                    arguments: e.id,
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(28, 16, 28, 100),
                  child: Text(
                    'ℹ️ แผนมื้ออาหารไม่หักวัตถุดิบ จนกว่าจะกดยืนยันการใช้วัตถุดิบ',
                    style: AppText.small,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.hasPlan,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final bool hasPlan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.chipText;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.chipInactive,
          borderRadius: BorderRadius.circular(18),
          border: isToday && !selected
              ? Border.all(color: AppColors.primary, width: 1.5)
              : null,
        ),
        child: Column(
          children: [
            Text(
              thaiWeekdayShort(date),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
            ),
            Text(
              '${date.day}',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg),
            ),
            const SizedBox(height: 3),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: hasPlan
                    ? (selected ? Colors.white : AppColors.expiringSoon)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
