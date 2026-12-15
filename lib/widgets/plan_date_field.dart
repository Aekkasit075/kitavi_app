import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../utils/thai_date.dart';

/// ช่องเลือกวันที่ของแผนมื้ออาหาร (ค่าเริ่มต้นคือวันนี้ แตะเพื่อเปลี่ยน)
class PlanDateField extends StatelessWidget {
  const PlanDateField({super.key, required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: today.subtract(const Duration(days: 30)),
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'เลือกวันที่วางแผน',
    );
    if (picked != null) onChanged(dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final label = isSameDay(date, today)
        ? 'วันนี้ • ${thaiDateWithYear(date)}'
        : '${thaiDateWithYear(date)} (${thaiWeekdayFull(date)})';
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => _pick(context),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: AppColors.field,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.fieldBorder, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_rounded, size: 22, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.field.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Text(
              'เปลี่ยน ›',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
