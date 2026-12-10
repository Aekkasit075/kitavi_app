import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../core/status_style.dart';
import '../models/inventory_item.dart';
import '../utils/thai_date.dart';
import 'ingredient_icon.dart';
import 'status_badge.dart';

/// ความสูงการ์ด ใช้กับ SliverGrid (mainAxisExtent)
const double kInventoryCardHeight = 232;

/// การ์ดวัตถุดิบในหน้า Home
/// ท้ายการ์ดแยกเป็น 2 บรรทัด: วันที่หมดอายุ / จำนวนวันที่เหลือ (สีตามสถานะ)
class InventoryCard extends StatelessWidget {
  const InventoryCard({super.key, required this.item, required this.onTap});

  final InventoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = item.status;

    return Material(
      color: AppColors.card,
      elevation: 1.5,
      shadowColor: const Color(0x33526B4D),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // พื้นรูปสีตามสถานะ + ป้ายสถานะมุมซ้ายบน + ไอคอนในวงกลมขาวโปร่ง
              Container(
                height: 88,
                decoration: BoxDecoration(
                  color: status.tint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                          color: AppColors.iconCircle,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: IngredientIcon(
                            ingredient: item.ingredient,
                            size: 34,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: StatusBadge(status: status, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardName,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  item.quantityLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardQty,
                ),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: _DashedLine(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 7, 6, 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // บรรทัดที่ 1: วันหมดอายุ
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          size: 15,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'หมดอายุ ${thaiShortDate(item.expiryDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.cardFoot,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    // บรรทัดที่ 2: เหลืออีกกี่วัน
                    Row(
                      children: [
                        Icon(
                          status == ExpiryStatus.expired
                              ? Icons.error_outline_rounded
                              : Icons.schedule_rounded,
                          size: 16,
                          color: status.accentText,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.daysLeftLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.cardFootStrong.copyWith(
                              color: status.accentText,
                            ),
                          ),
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
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter()),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cardBorder
      ..strokeWidth = 1.5;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
      x += 9;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
