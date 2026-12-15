import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/meal_plan.dart';

/// ตัวเลือกมื้ออาหาร: 🌅 เช้า / ☀️ กลางวัน / 🌙 เย็น
class MealTypeSelector extends StatelessWidget {
  const MealTypeSelector({super.key, required this.value, required this.onChanged});

  final MealType value;
  final ValueChanged<MealType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final m in MealType.values) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: m == value ? AppColors.primary : AppColors.field,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: m == value ? AppColors.primary : AppColors.fieldBorder,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '${m.emoji} ${m.label}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: m == value ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            ),
          ),
          if (m != MealType.dinner) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
