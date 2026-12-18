import 'package:flutter/widgets.dart';

import '../core/app_constants.dart';

/// ข้อมูลผู้ใช้และการตั้งค่าแอพ (ยังเก็บในหน่วยความจำ — เชื่อมฐานข้อมูล/SharedPreferences ภายหลัง)
class SettingsController extends ChangeNotifier {
  // โปรไฟล์
  String displayName = 'ผู้ใช้ Kitavi';
  String email = DemoAccount.email;
  String avatarEmoji = '🧑‍🍳';
  String? avatarPath; // รูปที่เลือกจากคลังภาพในเครื่อง
  String? avatarUrl; // รูปโปรไฟล์จากบัญชี Google

  // จำนวนที่ที่ต้องการทำต่อมื้อ — ใช้ปรับปริมาณวัตถุดิบในสูตรทุกเมนู
  int servings = 1;

  // การแจ้งเตือน
  bool notificationsEnabled = true; // สิทธิ์รับการแจ้งเตือนของแอพ (สวิตช์หลัก)
  bool notifyExpired = true;
  bool notifySoon = true;
  bool notifyMealPlan = true;
  int reminderHour = 8; // เวลาแจ้งเตือนรายวัน (ชั่วโมง)
  int soonDays = 5; // เตือนก่อนหมดอายุกี่วัน

  // การแนะนำเมนู: "ขาดเล็กน้อย" = ขาดไม่เกินกี่ชนิด
  int maxMissing = 2;

  bool get alertExpired => notificationsEnabled && notifyExpired;
  bool get alertSoon => notificationsEnabled && notifySoon;

  void update(void Function(SettingsController s) change) {
    change(this);
    notifyListeners();
  }
}

class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope({
    super.key,
    required SettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static SettingsController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'ไม่พบ SettingsScope ครอบ MaterialApp');
    return scope!.notifier!;
  }

  static SettingsController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'ไม่พบ SettingsScope ครอบ MaterialApp');
    return scope!.notifier!;
  }
}
