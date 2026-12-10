import 'package:flutter/material.dart';

import '../core/app_constants.dart';

class _NavItem {
  const _NavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// แถบเมนูล่าง 4 แท็บ — แท็บที่เลือกเป็นแคปซูลสีเขียวตัวอักษรขาว
class InventoryBottomNav extends StatelessWidget {
  const InventoryBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItem> _items = [
    _NavItem(Icons.kitchen_rounded, 'คลังวัตถุดิบ'),
    _NavItem(Icons.restaurant_rounded, 'สูตรอาหาร'),
    _NavItem(Icons.calendar_month_rounded, 'แผนมื้ออาหาร'),
    _NavItem(Icons.person_rounded, 'โปรไฟล์'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.navBackground,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: i == currentIndex
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _items[i].icon,
                            size: 26,
                            color: i == currentIndex
                                ? Colors.white
                                : AppColors.textMuted,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: i == currentIndex
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
