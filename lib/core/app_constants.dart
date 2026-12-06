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
  static const field = Color(0xFFFBF7EC); // พื้นช่องกรอก/ค้นหา
  static const fieldBorder = Color(0xFFD9CFB4); // ขอบช่องกรอก/ค้นหา
  static const expiringSoon = Color(0xFFF2B84B); // ป้ายใกล้หมดอายุ
  static const expired = Color(0xFFB3342B); // ป้ายหมดอายุแล้ว / error

  static const textDark = Color(0xFF2F3E31);
  static const textMuted = Color(0xFF5F6F5C);
  static const errorBackground = Color(0xFFFBE9E7);
  static const progressTrack = Color(0xFFD5DFBC);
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

/// ชื่อ route ทุกหน้า (ตารางการเปลี่ยนหน้าอยู่ใน main.dart)
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const loginSuccess = '/login-success';
  static const home = '/home';
}

/// บัญชีทดสอบ (frontend เท่านั้น) — เปลี่ยนเป็นเรียก API/ฐานข้อมูลภายหลัง
class DemoAccount {
  DemoAccount._();

  static const email = 'test@gmail.com';
  static const password = '123456';
}