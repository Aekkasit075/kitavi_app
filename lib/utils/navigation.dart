import 'package:flutter/material.dart';

import '../core/app_constants.dart';

/// เส้นทางของแต่ละแท็บในแถบเมนูล่าง: คลังวัตถุดิบ / สูตรอาหาร / แผนมื้ออาหาร / โปรไฟล์
const List<String> kTabRoutes = [
  AppRoutes.home,
  AppRoutes.recipes,
  AppRoutes.planner,
  AppRoutes.profile,
];

/// เปิดแท็บเป็นหน้าหลัก (ล้างหน้าที่ซ้อนอยู่ทั้งหมด) — ข้อมูลทุกหน้าใช้ตัวเก็บข้อมูลชุดเดียวกัน
void openTab(BuildContext context, int index) {
  Navigator.of(context).pushNamedAndRemoveUntil(kTabRoutes[index], (route) => false);
}
