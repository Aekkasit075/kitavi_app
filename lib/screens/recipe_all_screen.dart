import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../models/recipe_analysis.dart';
import '../state/inventory_controller.dart';
import '../state/recommendation_service.dart';
import '../state/settings_controller.dart';
import '../utils/navigation.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/plan_sheet.dart';
import '../widgets/recipe_widgets.dart';

/// เมนูทั้งหมด: ค้นหา กรองตามสถานะวัตถุดิบ เรียงตามที่ขาดน้อยที่สุด และโหลดเพิ่มทีละ 10 เมนู
class RecipeAllScreen extends StatefulWidget {
  const RecipeAllScreen({super.key});

  @override
  State<RecipeAllScreen> createState() => _RecipeAllScreenState();
}

class _RecipeAllScreenState extends State<RecipeAllScreen> {
  static const int _pageSize = 10;

  final TextEditingController _search = TextEditingController();
  String _query = '';
  int _filter = 0; // 0 ทั้งหมด · 1 ครบ · 2 ขาดเล็กน้อย · 3 ขาดมาก
  int _shown = _pageSize;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final settings = SettingsScope.of(context);
    final all = RecommendationService.analyzeAll(inv, settings);

    int count(RecipeFit f) => all.where((a) => a.fit == f).length;
    final labels = [
      'ทั้งหมด ${all.length}',
      'วัตถุดิบครบ ${count(RecipeFit.complete)}',
      'ขาดเล็กน้อย ${count(RecipeFit.almost)}',
      'ขาดมาก ${count(RecipeFit.low)}',
    ];
    const fits = [null, RecipeFit.complete, RecipeFit.almost, RecipeFit.low];

    final filtered = all.where((a) {
      final fit = fits[_filter];
      if (fit != null && a.fit != fit) return false;
      if (_query.isNotEmpty && !a.recipe.name.contains(_query)) return false;
      return true;
    }).toList();
    final visible = filtered.take(_shown).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: InventoryBottomNav(currentIndex: 1, onTap: (i) => openTab(context, i)),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            const SliverToBoxAdapter(child: PageHeader(title: 'เมนูทั้งหมด')),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: TextField(
                  controller: _search,
                  style: AppText.field,
                  onChanged: (v) => setState(() {
                    _query = v.trim();
                    _shown = _pageSize;
                  }),
                  decoration: appFieldDecoration(
                    hint: 'ค้นหาเมนู',
                    prefixIcon: const Icon(Icons.search_rounded, size: 24, color: AppColors.textDark),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  children: [
                    for (var i = 0; i < labels.length; i++) ...[
                      GestureDetector(
                        onTap: () => setState(() {
                          _filter = i;
                          _shown = _pageSize;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: i == _filter ? AppColors.primary : AppColors.chipInactive,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Text(
                            labels[i],
                            style: AppText.chip.copyWith(
                              color: i == _filter ? Colors.white : AppColors.chipText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  children: [
                    const Text('เรียงตาม ', style: AppText.small),
                    Text(
                      'วัตถุดิบที่ขาดน้อยที่สุด ▾',
                      style: AppText.small.copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text('${visible.length} จาก ${filtered.length} เมนู', style: AppText.small),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'ไม่พบเมนู',
                  message: 'ลองเปลี่ยนคำค้นหาหรือตัวกรองดูนะ',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: kRecipeGridCardHeight,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final a = visible[i];
                      return RecipeGridCard(
                        analysis: a,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.recipeDetail,
                          arguments: a.recipe.id,
                        ),
                        onAddToPlan: () => showAddToPlanFlow(context, a),
                      );
                    },
                    childCount: visible.length,
                  ),
                ),
              ),
            if (visible.length < filtered.length)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: OutlinedButton(
                    onPressed: () => setState(() => _shown += _pageSize),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                    child: const Text('โหลดเมนูเพิ่ม ⌄'),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}
