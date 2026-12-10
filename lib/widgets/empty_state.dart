import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import 'app_button.dart';

/// หน้าว่าง: วงกลมไอคอนใหญ่ + ข้อความ + ปุ่ม (ไม่บังคับ)
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: AppColors.freshTint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 60, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text(title, textAlign: TextAlign.center, style: AppText.sectionTitle),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: AppText.bodyMuted),
            if (actionLabel != null) ...[
              const SizedBox(height: 28),
              AppPrimaryButton(
                label: actionLabel!,
                icon: Icons.add_rounded,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
