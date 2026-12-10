import 'package:flutter/material.dart';

/// สีตามตารางสีของแอพ Kitavi
class AppColors {
  AppColors._();

  static const background = Color(0xFFF5EEDC); // พื้นหลังแอพ
  static const card = Color(0xFFFFFFFF); // พื้น card
  static const cardBorder = Color(0xFFE6DCC0); // เส้นขอบ card
  static const imagePlaceholder = Color(0xFFE5EFDF); // พื้นช่องรูป
  static const primary = Color(0xFF526B4D); // ปุ่มหลัก, nav active
  static const chipInactive = Color(0xFFEBE1C6); // ชิป inactive, ปุ่มตัวกรอง
  static const chipText = Color(0xFF5A4E2F);
  static const field = Color(0xFFFBF7EC); // พื้นช่องกรอก/ค้นหา
  static const fieldBorder = Color(0xFFD9CFB4); // ขอบช่องกรอก/ค้นหา
  static const expiringSoon = Color(0xFFF2B84B); // ป้ายใกล้หมดอายุ
  static const expired = Color(0xFFB3342B); // ป้ายหมดอายุแล้ว / error

  static const textDark = Color(0xFF2F3E31);
  static const textMuted = Color(0xFF5F6F5C);
  static const errorBackground = Color(0xFFFBE9E7);
  static const progressTrack = Color(0xFFD5DFBC);

  // สีตามสถานะวัตถุดิบ
  static const expiredTint = Color(0xFFFBE4E0);
  static const soonTint = Color(0xFFFCEFD0);
  static const freshTint = Color(0xFFE5EFDF);
  static const soonBadgeText = Color(0xFF3A2A00);
  static const soonText = Color(0xFF8A5A00);
  static const freshText = Color(0xFF3E5A3A);
  static const bannerSoon = Color(0xFFFBEBC8);
  static const bannerSoonText = Color(0xFF5A3F00);
  static const deleteBorder = Color(0xFFE8B8B3);
  static const navBackground = Color(0xFFFBF7EC);
  static const scrim = Color(0x802F3E31);
  static const iconCircle = Color(0xBFFFFFFF); // วงกลมขาวโปร่งหลังไอคอนวัตถุดิบ
}

/// ที่อยู่ไฟล์รูป (ต้องตรงกับชื่อไฟล์ใน assets/images/)
class AppAssets {
  AppAssets._();

  static const logo = 'assets/images/logo.png';
  static const wordmark = 'assets/images/kitavi_wordmark.png';
  static const bgTop = 'assets/images/bg_top.png';
  static const bgBottom = 'assets/images/bg_bottom.png';
  static const googleLogo = 'assets/images/google_logo.png';
}

/// ไอคอนวัตถุดิบโหลดจาก CDN (Twemoji PNG ผ่าน jsDelivr) ไม่ต้องอัปโหลดรูปเอง
/// ระบบแปลงอีโมจิของวัตถุดิบเป็นชื่อไฟล์ให้อัตโนมัติ
/// ถ้าโหลดไม่ได้ (ออฟไลน์) จะแสดงอีโมจิแทน
/// ปิดการใช้ CDN ได้โดยเปลี่ยนเป็น false (จะใช้อีโมจิของระบบอย่างเดียว)
const bool kUseIngredientCdnIcons = true;
const String kIngredientIconCdn =
    'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72/';

/// ชื่อ route ทุกหน้า (ตารางการเปลี่ยนหน้าอยู่ใน main.dart)
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const loginSuccess = '/login-success';
  static const home = '/home';
  static const addItem = '/inventory/add';
  static const editItem = '/inventory/edit'; // arguments: String (id ของ InventoryItem)
  static const notifications = '/notifications';
}

/// บัญชีทดสอบ (frontend เท่านั้น) — เปลี่ยนเป็นเรียก API/ฐานข้อมูลภายหลัง
class DemoAccount {
  DemoAccount._();

  static const email = 'test@gmail.com';
  static const password = '123456';
}
