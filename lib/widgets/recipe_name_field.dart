import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../models/recipe_analysis.dart';
import 'food_photo.dart';
import 'recipe_widgets.dart';

/// ตัวเลือกใน dropdown: เมนูหนึ่งเมนู หรือ "ดูเมนูทั้งหมด ›"
class RecipeOption {
  const RecipeOption.recipe(RecipeAnalysis a) : analysis = a;
  const RecipeOption.showAll() : analysis = null;

  final RecipeAnalysis? analysis;
}

/// ช่องค้นหา/เลือกเมนูแบบ dropdown (เหมือนช่องเลือกวัตถุดิบ)
/// เลือกแล้วเรียก [onPicked] และล้างช่องให้พร้อมเลือกเมนูถัดไป
class RecipeNameField extends StatefulWidget {
  const RecipeNameField({
    super.key,
    required this.analyses,
    required this.onPicked,
    required this.onShowAll,
    this.excludeIds = const <String>{},
  });

  final List<RecipeAnalysis> analyses;
  final ValueChanged<String> onPicked;
  final VoidCallback onShowAll;
  final Set<String> excludeIds;

  @override
  State<RecipeNameField> createState() => _RecipeNameFieldState();
}

class _RecipeNameFieldState extends State<RecipeNameField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<RecipeOption> _options(TextEditingValue value) {
    final q = value.text.trim();
    if (q.isEmpty) return const <RecipeOption>[];
    final matches = widget.analyses
        .where((a) => !widget.excludeIds.contains(a.recipe.id) && a.recipe.name.contains(q))
        .take(5)
        .map(RecipeOption.recipe)
        .toList();
    return [...matches, const RecipeOption.showAll()];
  }

  void _handleSelected(RecipeOption option) {
    final a = option.analysis;
    if (a == null) {
      widget.onShowAll();
    } else {
      widget.onPicked(a.recipe.id);
    }
    _controller.clear();
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return RawAutocomplete<RecipeOption>(
          textEditingController: _controller,
          focusNode: _focus,
          displayStringForOption: (o) => o.analysis?.recipe.name ?? '',
          optionsBuilder: _options,
          onSelected: _handleSelected,
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              style: AppText.field,
              decoration: appFieldDecoration(
                hint: 'ค้นหาหรือเลือกเมนู',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 24,
                  color: AppColors.textMuted,
                ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            final list = options.toList();
            return Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Material(
                  elevation: 8,
                  shadowColor: const Color(0x40526B4D),
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: const BorderSide(color: AppColors.cardBorder),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: width,
                      maxWidth: width,
                      maxHeight: 340,
                    ),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: list.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, color: Color(0xFFF0E8D2)),
                      itemBuilder: (context, i) {
                        final option = list[i];
                        final a = option.analysis;
                        return InkWell(
                          onTap: () => onSelected(option),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            child: a == null
                                ? Text(
                                    'ดูเมนูทั้งหมด ›',
                                    style: AppText.body.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : Row(
                                    children: [
                                      FoodThumb(recipe: a.recipe, size: 42, radius: 12),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              a.recipe.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppText.body.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              '⏱ ${a.recipe.minutes} นาที',
                                              style: AppText.small,
                                            ),
                                          ],
                                        ),
                                      ),
                                      RecipeFitTag(analysis: a),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
