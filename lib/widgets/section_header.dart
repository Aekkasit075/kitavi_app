import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';

/// หัวข้อส่วน เช่น "วัตถุดิบครบ 5 เมนู" พร้อมลิงก์ "ดูเมนูอื่น ›"
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.count,
    this.linkLabel,
    this.onLink,
    this.padding = const EdgeInsets.fromLTRB(24, 18, 24, 0),
  });

  final String title;
  final String? count;
  final String? linkLabel;
  final VoidCallback? onLink;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Text(title, style: AppText.body.copyWith(fontSize: 17, fontWeight: FontWeight.w800)),
          if (count != null) ...[
            const SizedBox(width: 6),
            Text(count!, style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
          ],
          const Spacer(),
          if (linkLabel != null)
            GestureDetector(
              onTap: onLink,
              child: Text(
                linkLabel!,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// ป้ายข้อมูลสั้น ๆ เป็นแถว (เช่น วันที่ / มื้อ)
class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.label, this.highlight = false});

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primary : AppColors.chipInactive,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: highlight ? Colors.white : AppColors.chipText,
        ),
      ),
    );
  }
}
