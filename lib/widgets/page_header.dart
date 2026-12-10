import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import 'app_button.dart';

/// แถบหัวหน้า: ปุ่มย้อนกลับ + ชื่อหน้า (+ ปุ่มขวา)
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
      child: Row(
        children: [
          RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            iconSize: 20,
            size: 44,
            tooltip: 'ย้อนกลับ',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.screenTitle,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// ลิงก์ข้อความสีเขียว (เช่น "อ่านทั้งหมด")
class LinkText extends StatelessWidget {
  const LinkText({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
