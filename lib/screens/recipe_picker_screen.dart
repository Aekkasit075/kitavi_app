import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../models/recipe_analysis.dart';
import '../state/inventory_controller.dart';
import '../state/recommendation_service.dart';
import '../state/settings_controller.dart';
import '../widgets/app_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/recipe_widgets.dart';

/// เลือกเมนูจากเมนูทั้งหมด (เลือกได้หลายเมนู) แล้วส่งรายการ id กลับด้วย Navigator.pop
class RecipePickerScreen extends StatefulWidget {
  const RecipePickerScreen({super.key, required this.initialIds});

  final List<String> initialIds;

  @override
  State<RecipePickerScreen> createState() => _RecipePickerScreenState();
}

class _RecipePickerScreenState extends State<RecipePickerScreen> {
  static const int _pageSize = 10;

  late final List<String> _selected = List<String>.of(widget.initialIds);
  String _query = '';
  int _filter = 0;
  int _shown = _pageSize;

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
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
    final names = [
      for (final id in _selected)
        for (final a in all)
          if (a.recipe.id == id) a.recipe.name,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'เลือกเมนู'),
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  TextField(
                    style: AppText.field,
                    onChanged: (v) => setState(() {
                      _query = v.trim();
                      _shown = _pageSize;
                    }),
                    decoration: appFieldDecoration(
                      hint: 'ค้นหาเมนูทั้งหมด',
                      prefixIcon: const Icon(Icons.search_rounded, size: 24, color: AppColors.textDark),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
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
                  const SizedBox(height: 12),
                  Row(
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
                      const Text('เลือกได้หลายเมนู', style: AppText.small),
                    ],
                  ),
                  if (filtered.isEmpty)
                    const SizedBox(
                      height: 320,
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'ไม่พบเมนู',
                        message: 'ลองเปลี่ยนคำค้นหาหรือตัวกรองดูนะ',
                      ),
                    )
                  else
                    for (final a in visible)
                      RecipeRowCard(
                        analysis: a,
                        thumbSize: 64,
                        selected: _selected.contains(a.recipe.id),
                        onTap: () => _toggle(a.recipe.id),
                        trailing: _CheckBox(checked: _selected.contains(a.recipe.id)),
                      ),
                  if (visible.length < filtered.length)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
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
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selected.isEmpty
                        ? 'ยังไม่ได้เลือกเมนู'
                        : 'เลือกแล้ว ${_selected.length} เมนู: ${names.join(', ')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.small,
                  ),
                  const SizedBox(height: 8),
                  AppPrimaryButton(
                    label: _selected.length > 1 ? 'ใช้ ${_selected.length} เมนูนี้' : 'ใช้เมนูนี้',
                    onPressed: _selected.isEmpty
                        ? null
                        : () => Navigator.of(context).pop(List<String>.of(_selected)),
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

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: checked ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: checked ? AppColors.primary : AppColors.fieldBorder,
          width: 2,
        ),
      ),
      child: checked
          ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
          : null,
    );
  }
}
