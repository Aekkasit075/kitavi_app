import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/recipe_analysis.dart';
import 'food_photo.dart';

/// ป้ายสถานะของเมนู: วัตถุดิบครบ / ขาด N ชนิด / ขาดมาก (ไม่แนะนำ)
class RecipeFitTag extends StatelessWidget {
  const RecipeFitTag({super.key, required this.analysis});

  final RecipeAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    switch (analysis.fit) {
      case RecipeFit.complete:
        return const MiniTag(
          label: '✓ วัตถุดิบครบ',
          background: AppColors.primary,
          foreground: Colors.white,
        );
      case RecipeFit.almost:
        return MiniTag(
          label: 'ขาด ${analysis.missingCount} ชนิด',
          background: AppColors.expiringSoon,
          foreground: AppColors.soonBadgeText,
        );
      case RecipeFit.low:
        return MiniTag(
          label: 'ขาด ${analysis.missingCount} ชนิด',
          background: AppColors.lowTag,
          foreground: Colors.white,
        );
    }
  }
}

/// ข้อความใต้ป้าย: ขาดอะไรบ้าง / ไม่อยู่ในรายการแนะนำ
class RecipeShortageText extends StatelessWidget {
  const RecipeShortageText({super.key, required this.analysis});

  final RecipeAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final text = analysis.fit == RecipeFit.low
        ? 'ไม่อยู่ในรายการแนะนำ'
        : analysis.shortageText;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: analysis.fit == RecipeFit.low ? AppColors.textMuted : AppColors.expired,
        ),
      ),
    );
  }
}

/// ความสูงการ์ดเมนูแบบกริด 2 คอลัมน์ (ใช้กับ mainAxisExtent)
const double kRecipeGridCardHeight = 304;

/// การ์ดเมนูแบบกริด: รูปครึ่งบน รายละเอียดครึ่งล่าง และปุ่มเพิ่มลงแผนมื้ออาหาร
class RecipeGridCard extends StatelessWidget {
  const RecipeGridCard({
    super.key,
    required this.analysis,
    required this.onTap,
    required this.onAddToPlan,
    this.badge,
  });

  final RecipeAnalysis analysis;
  final VoidCallback onTap;
  final VoidCallback onAddToPlan;
  final String? badge; // เช่น "วางแผนไว้ • กลางวัน"

  @override
  Widget build(BuildContext context) {
    final recipe = analysis.recipe;
    return Material(
      color: AppColors.card,
      elevation: 1.5,
      shadowColor: const Color(0x33526B4D),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: badge != null
            ? const BorderSide(color: AppColors.plannedBorder, width: 2)
            : const BorderSide(color: AppColors.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                FoodPhoto(recipe: recipe, height: 118, width: double.infinity),
                if (badge != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: MiniTag(
                      label: badge!,
                      background: AppColors.primary,
                      foreground: Colors.white,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 40,
                      child: Text(
                        recipe.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.cardName.copyWith(fontSize: 15),
                      ),
                    ),
                    Text(recipe.meta, style: AppText.cardFoot),
                    const SizedBox(height: 6),
                    RecipeFitTag(analysis: analysis),
                    RecipeShortageText(analysis: analysis),
                    const Spacer(),
                    _AddToPlanButton(onPressed: onAddToPlan),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddToPlanButton extends StatelessWidget {
  const _AddToPlanButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.edit_calendar_outlined, size: 17),
        label: const Text('เพิ่มลงแผนมื้ออาหาร'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// การ์ดเมนูแนวนอน (รายการในแผนมื้ออาหาร และหน้าเลือกเมนู)
class RecipeRowCard extends StatelessWidget {
  const RecipeRowCard({
    super.key,
    required this.analysis,
    this.onTap,
    this.trailing,
    this.selected = false,
    this.thumbSize = 74,
    this.margin = const EdgeInsets.only(top: 10),
  });

  final RecipeAnalysis analysis;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool selected;
  final double thumbSize;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final recipe = analysis.recipe;
    return Container(
      margin: margin,
      child: Material(
        color: AppColors.card,
        elevation: 1.5,
        shadowColor: const Color(0x33526B4D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: selected
              ? const BorderSide(color: AppColors.primary, width: 2)
              : const BorderSide(color: AppColors.cardBorder),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                FoodThumb(recipe: recipe, size: thumbSize),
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
                      Text(recipe.meta, style: AppText.small),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: RecipeFitTag(analysis: analysis),
                      ),
                      RecipeShortageText(analysis: analysis),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
