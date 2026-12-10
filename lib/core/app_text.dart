import 'package:flutter/material.dart';

import 'app_constants.dart';

/// สไตล์ตัวอักษรของหน้าคลังวัตถุดิบ
/// (ไม่กำหนด fontFamily เพื่อให้ใช้ฟอนต์จาก Theme: Nunito + Noto Sans Thai)
class AppText {
  AppText._();

  static const pageTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: AppColors.textDark,
  );
  static const screenTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: AppColors.textDark,
  );
  static const sectionTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.3,
    color: AppColors.textDark,
  );
  static const body = TextStyle(
    fontSize: 16,
    height: 1.4,
    color: AppColors.textDark,
  );
  static const bodyMuted = TextStyle(
    fontSize: 14,
    height: 1.4,
    color: AppColors.textMuted,
  );
  static const small = TextStyle(
    fontSize: 13,
    height: 1.4,
    color: AppColors.textMuted,
  );
  static const label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );
  static const field = TextStyle(fontSize: 16, color: AppColors.textDark);
  static const hint = TextStyle(fontSize: 16, color: AppColors.textMuted);
  static const chip = TextStyle(fontSize: 14, fontWeight: FontWeight.w800);
  static const cardName = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1.3,
    color: AppColors.textDark,
  );
  static const cardQty = TextStyle(
    fontSize: 13,
    height: 1.3,
    color: AppColors.textMuted,
  );
  static const cardFoot = TextStyle(fontSize: 12, color: AppColors.textMuted);
  static const cardFootStrong = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w800,
  );
  static const button = TextStyle(fontSize: 17, fontWeight: FontWeight.w800);
  static const error = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.expired,
  );
}
