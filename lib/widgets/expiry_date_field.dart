import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../utils/thai_date.dart';
import 'status_badge.dart';

/// ช่องเลือกวันหมดอายุ — แตะแล้วเปิดปฏิทิน
/// compact = true ใช้ในแถวของโหมดหลายรายการ (สูง 56 ไม่แสดงป้ายสถานะ)
class ExpiryDateField extends StatelessWidget {
  const ExpiryDateField({
    super.key,
    required this.date,
    required this.onChanged,
    this.hasError = false,
    this.enabled = true,
    this.compact = false,
  });

  final DateTime? date;
  final ValueChanged<DateTime> onChanged;
  final bool hasError;
  final bool enabled;
  final bool compact;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? today.add(const Duration(days: 7)),
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: DateTime(now.year + 5, now.month, now.day),
      helpText: 'เลือกวันหมดอายุ',
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final d = date;
    final borderColor = hasError ? AppColors.expired : AppColors.fieldBorder;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: enabled ? () => _pick(context) : null,
        child: Container(
          height: compact ? 48 : 52,
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: compact ? 20 : 22,
                color: d == null ? AppColors.textMuted : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  d == null
                      ? (compact ? 'วันหมดอายุ' : 'เลือกวันที่')
                      : (compact ? thaiShortDate(d) : thaiDateWithYear(d)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (compact ? AppText.body : AppText.field).copyWith(
                    color: d == null ? AppColors.textMuted : AppColors.textDark,
                    fontWeight: d == null ? FontWeight.w400 : FontWeight.w700,
                  ),
                ),
              ),
              if (d != null && !compact)
                StatusBadge(
                  status: statusForExpiry(d),
                  label: daysLeftText(d),
                  fontSize: 12,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
