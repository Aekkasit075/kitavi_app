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
  static const fieldBorder = Color(0xFFCBBE98); // เข้มขึ้นเล็กน้อยให้ไม่กลืนกับพื้นหลัง // ขอบช่องกรอก/ค้นหา
  static const expiringSoon = Color(0xFFF2B84B); // ป้ายใกล้หมดอายุ
  static const expired = Color(0xFFB3342B); // ป้ายหมดอายุแล้ว / error

  static const textDark = Color(0xFF2F3E31);
  static const textMuted = Color(0xFF5F6F5C);
  static const errorBackground = Color(0xFFFBE9E7);
  static const progressTrack = Color(0xFFD5DFBC);

  // สีตามสถานะวัตถุดิบ
  static const expiredTint = Color(0xFFFBE4E0);
  static const soonTint = Color(0xFFFCEFD0);
  static const freshTint = Color(0xFFD3E6CC); // พื้นรูปสถานะสดใหม่ (เข้มกว่าพื้นหลังแอพ)
  static const soonBadgeText = Color(0xFF3A2A00);
  static const soonText = Color(0xFF8A5A00);
  static const freshText = Color(0xFF3E5A3A);
  static const bannerSoon = Color(0xFFFBEBC8);
  static const bannerSoonText = Color(0xFF5A3F00);
  static const deleteBorder = Color(0xFFE8B8B3);
  static const navBackground = Color(0xFFFBF7EC);
  static const scrim = Color(0x802F3E31);
  static const lowTag = Color(0xFF7A6A4F); // ป้ายขาดมาก/ไม่แนะนำ
  static const lowTagBackground = Color(0xFFE4D7B5);
  static const plannedBorder = Color(0xFF526B4D);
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

/// ไอคอนวัตถุดิบโหลดจาก CDN (Twemoji PNG ผ่าน jsDelivr) และเก็บแคชในเครื่อง (cached_network_image)
/// ระบบแปลงอีโมจิของวัตถุดิบเป็นชื่อไฟล์ให้อัตโนมัติ
/// ลองลิงก์หลักก่อน ถ้าไม่มีไฟล์ใช้ลิงก์สำรอง และถ้าโหลดไม่ได้เลยจะแสดงอีโมจิแทน
const bool kUseIngredientCdnIcons = true;
const String kIconCdnPrimary =
    'https://cdn.jsdelivr.net/gh/jdecked/twemoji@15.1.0/assets/72x72/';
const String kIconCdnFallback =
    'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72/';

/// ชื่อ route ทุกหน้า (ตารางการเปลี่ยนหน้าอยู่ใน main.dart)
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const loginSuccess = '/login-success';
  static const home = '/home';
  static const addItem = '/inventory/add';
  static const editItem = '/inventory/edit'; // arguments: String (id ของ InventoryItem)
  static const notifications = '/notifications';
  static const recipes = '/recipes';
  static const recipeAll = '/recipes/all';
  static const recipeDetail = '/recipes/detail'; // arguments: String (id ของ Recipe)
  static const planner = '/planner';
  static const planAdd = '/planner/add'; // arguments: PlanAddArgs
  static const planPick = '/planner/pick'; // arguments: List<String> (id ที่เลือกไว้)
  static const planEdit = '/planner/edit'; // arguments: String (id ของ MealPlanEntry)
  static const profile = '/profile';
  static const notificationSettings = '/profile/notifications';
}

/// บัญชีทดสอบ (frontend เท่านั้น) — เปลี่ยนเป็นเรียก API/ฐานข้อมูลภายหลัง
class DemoAccount {
  DemoAccount._();

  static const email = 'demo@kitavi.com';
  static const password = '123456';
}
