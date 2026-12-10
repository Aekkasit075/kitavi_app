import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import 'app_button.dart';

/// กล่องแจ้งผลสำเร็จ (เพิ่ม/แก้ไข) — คืนค่า true = ปุ่มหลัก, false = ปุ่มรอง
Future<bool?> showSuccessDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String primaryLabel,
  required String secondaryLabel,
  List<Widget> children = const [],
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.scrim,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, size: 48, color: Colors.white),
              ),
            ),
            const SizedBox(height: 18),
            Text(title, textAlign: TextAlign.center, style: AppText.sectionTitle),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center, style: AppText.bodyMuted),
            const SizedBox(height: 10),
            ...children,
            const SizedBox(height: 20),
            AppPrimaryButton(
              label: primaryLabel,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
            const SizedBox(height: 12),
            AppOutlineButton(
              label: secondaryLabel,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
}
