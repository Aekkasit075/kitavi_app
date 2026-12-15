import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../models/meal_plan.dart';
import '../models/recipe_analysis.dart';
import '../state/inventory_controller.dart';
import '../state/meal_plan_controller.dart';
import '../state/recommendation_service.dart';
import '../state/settings_controller.dart';
import '../utils/navigation.dart';
import '../widgets/app_header.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/empty_state.dart';
import '../widgets/plan_sheet.dart';
import '../widgets/recipe_widgets.dart';
import '../widgets/section_header.dart';

/// แท็บ "สูตรอาหาร" — เมนูแนะนำจากวัตถุดิบที่มีในคลังจริง
/// 1) วางแผนไว้วันนี้ (แยกชัดเจน แม้วัตถุดิบไม่ครบ) 2) วัตถุดิบครบ 3) ขาดเล็กน้อย
class RecipeHomeScreen extends StatefulWidget {
  const RecipeHomeScreen({super.key});

  @override
  State<RecipeHomeScreen> createState() => _RecipeHomeScreenState();
}

class _RecipeHomeScreenState extends State<RecipeHomeScreen> {
  static const int _previewCount = 4;

  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openDetail(RecipeAnalysis a) =>
      Navigator.pushNamed(context, AppRoutes.recipeDetail, arguments: a.recipe.id);

  void _openAll() => Navigator.pushNamed(context, AppRoutes.recipeAll);

  Widget _header(String title, String count, {String? link, VoidCallback? onLink}) {
    return SliverToBoxAdapter(
      child: SectionHeader(title: title, count: count, linkLabel: link, onLink: onLink),
    );
  }

  SliverPadding _grid(List<RecipeAnalysis> list, {Map<String, String>? badges}) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: kRecipeGridCardHeight,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) {
            final a = list[i];
            return RecipeGridCard(
              analysis: a,
              badge: badges?[a.recipe.id],
              onTap: () => _openDetail(a),
              onAddToPlan: () => showAddToPlanFlow(context, a),
            );
          },
          childCount: list.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final plan = MealPlanScope.of(context);
    final settings = SettingsScope.of(context);

    final analyses = RecommendationService.analyzeAll(inv, settings);
    final byId = {for (final a in analyses) a.recipe.id: a};
    final today = dateOnly(DateTime.now());

    // เมนูที่วางแผนไว้วันนี้ (แสดงแยกก่อน แม้วัตถุดิบไม่ครบ)
    final plannedEntries = plan.plannedOn(today);
    final planned = [
      for (final e in plannedEntries)
        if (byId[e.recipeId] != null) byId[e.recipeId]!,
    ];
    final badges = {
      for (final e in plannedEntries) e.recipeId: 'วางแผนไว้ • ${e.meal.label}',
    };
    final plannedIds = planned.map((a) => a.recipe.id).toSet();

    final complete = analyses
        .where((a) => a.fit == RecipeFit.complete && !plannedIds.contains(a.recipe.id))
        .toList();
    final almost = analyses
        .where((a) => a.fit == RecipeFit.almost && !plannedIds.contains(a.recipe.id))
        .toList();

    final searching = _query.isNotEmpty;
    final results = searching
        ? analyses.where((a) => a.recipe.name.contains(_query)).toList()
        : const <RecipeAnalysis>[];
    final nothing = planned.isEmpty && complete.isEmpty && almost.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: InventoryBottomNav(
        currentIndex: 1,
        onTap: (i) {
          if (i != 1) openTab(context, i);
        },
      ),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: AppHeader(
                title: 'สูตรอาหาร',
                subtitle: 'แนะนำจากวัตถุดิบในคลังของคุณ',
                unread: inv.unreadCount,
                onBell: () => Navigator.pushNamed(context, AppRoutes.notifications),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                child: TextField(
                  controller: _search,
                  style: AppText.field,
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: appFieldDecoration(
                    hint: 'ค้นหาเมนู',
                    prefixIcon: const Icon(Icons.search_rounded, size: 24, color: AppColors.textDark),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 22),
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
              ),
            ),
            if (searching) ...[
              _header('ผลการค้นหา', '${results.length} เมนู'),
              if (results.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'ไม่พบเมนู',
                    message: 'ลองเปลี่ยนคำค้นหาดูนะ',
                  ),
                )
              else
                _grid(results),
            ] else if (nothing)
              SliverFillRemaining(
                hasScrollBody: false,
                child: inv.items.isEmpty
                    ? EmptyState(
                        icon: Icons.restaurant_menu_rounded,
                        title: 'ยังไม่มีเมนูแนะนำ',
                        message: 'เพิ่มวัตถุดิบในคลังก่อน\nเพื่อให้ระบบแนะนำเมนูที่ทำได้จากของที่คุณมี',
                        actionLabel: 'ไปที่คลังวัตถุดิบ',
                        onAction: () => openTab(context, 0),
                      )
                    : EmptyState(
                        icon: Icons.restaurant_menu_rounded,
                        title: 'ยังไม่มีเมนูที่ใกล้เคียง',
                        message: 'วัตถุดิบตอนนี้ยังไม่พอทำเมนูไหนเลย\nลองเพิ่มวัตถุดิบ หรือดูเมนูทั้งหมด',
                        actionLabel: 'ดูเมนูทั้งหมด',
                        onAction: _openAll,
                      ),
              )
            else ...[
              if (planned.isNotEmpty) ...[
                _header('วางแผนไว้วันนี้', '${planned.length} เมนู'),
                _grid(planned, badges: badges),
              ],
              if (complete.isNotEmpty) ...[
                _header(
                  'วัตถุดิบครบ',
                  '${complete.length} เมนู',
                  link: complete.length > _previewCount ? 'ดูเมนูอื่น ›' : null,
                  onLink: _openAll,
                ),
                _grid(complete.take(_previewCount).toList()),
              ],
              if (almost.isNotEmpty) ...[
                _header(
                  'ขาดเล็กน้อย',
                  '${almost.length} เมนู',
                  link: almost.length > _previewCount ? 'ดูเมนูอื่น ›' : null,
                  onLink: _openAll,
                ),
                _grid(almost.take(_previewCount).toList()),
              ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: OutlinedButton(
                    onPressed: _openAll,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                    child: const Text('ดูเมนูทั้งหมด ›'),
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
