import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/app_constants.dart';
import 'screens/add_item_screen.dart';
import 'screens/edit_item_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/login_success_screen.dart';
import 'screens/meal_planner_screen.dart';
import 'screens/notification_settings_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/plan_add_screen.dart';
import 'screens/plan_edit_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/recipe_all_screen.dart';
import 'screens/register_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'screens/recipe_home_screen.dart';
import 'screens/recipe_picker_screen.dart';
import 'screens/splash_screen.dart';
import 'state/inventory_controller.dart';
import 'state/meal_plan_controller.dart';
import 'state/settings_controller.dart';

void main() {
  runApp(const KitaviApp());
}

class KitaviApp extends StatefulWidget {
  const KitaviApp({super.key});

  @override
  State<KitaviApp> createState() => _KitaviAppState();
}

class _KitaviAppState extends State<KitaviApp> {
  // ตัวเก็บข้อมูลชุดเดียวใช้ร่วมกันทุกหน้า: คลังวัตถุดิบ → เมนูแนะนำ → แผนมื้ออาหาร → โปรไฟล์
  final InventoryController _inventory = InventoryController();
  final MealPlanController _mealPlan = MealPlanController();
  final SettingsController _settings = SettingsController();

  @override
  void initState() {
    super.initState();
    _settings.addListener(_syncSettings);
    _syncSettings();
  }

  /// ส่งค่าตั้งค่าที่เกี่ยวกับวัตถุดิบ (เกณฑ์ใกล้หมดอายุ/การแจ้งเตือน) ไปที่คลังวัตถุดิบ
  void _syncSettings() {
    _inventory.applyAlertSettings(
      soonDays: _settings.soonDays,
      alertExpired: _settings.alertExpired,
      alertSoon: _settings.alertSoon,
    );
  }

  @override
  void dispose() {
    _settings.removeListener(_syncSettings);
    _inventory.dispose();
    _mealPlan.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InventoryScope(
      controller: _inventory,
      child: MealPlanScope(
        controller: _mealPlan,
        child: SettingsScope(
          controller: _settings,
          child: MaterialApp(
            title: 'Kitavi',
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(),
            initialRoute: AppRoutes.splash,
            onGenerateRoute: _onGenerateRoute,
          ),
        ),
      ),
    );
  }
}

/// ตัวจัดการ route ทุกหน้าของแอพ — เพิ่มหน้าใหม่ที่นี่
Route<dynamic> _onGenerateRoute(RouteSettings settings) {
  final Widget page;
  switch (settings.name) {
    case AppRoutes.splash:
      page = const SplashScreen();
      break;
    case AppRoutes.login:
      page = const LoginScreen();
      break;
    case AppRoutes.register:
      page = const RegisterScreen();
      break;
    case AppRoutes.loginSuccess:
      page = const LoginSuccessScreen();
      break;

    // แท็บหลัก 4 หน้า
    case AppRoutes.home:
      page = const HomeScreen();
      break;
    case AppRoutes.recipes:
      page = const RecipeHomeScreen();
      break;
    case AppRoutes.planner:
      page = const MealPlannerScreen();
      break;
    case AppRoutes.profile:
      page = const ProfileScreen();
      break;

    // คลังวัตถุดิบ
    case AppRoutes.addItem:
      page = const AddItemScreen();
      break;
    case AppRoutes.editItem:
      page = EditItemScreen(itemId: settings.arguments as String);
      break;
    case AppRoutes.notifications:
      page = const NotificationsScreen();
      break;

    // สูตรอาหาร
    case AppRoutes.recipeAll:
      page = const RecipeAllScreen();
      break;
    case AppRoutes.recipeDetail:
      page = RecipeDetailScreen(recipeId: settings.arguments as String);
      break;

    // แผนมื้ออาหาร
    case AppRoutes.planAdd:
      page = PlanAddScreen(args: settings.arguments as PlanAddArgs);
      break;
    case AppRoutes.planPick:
      page = RecipePickerScreen(initialIds: settings.arguments as List<String>);
      break;
    case AppRoutes.planEdit:
      page = PlanEditScreen(entryId: settings.arguments as String);
      break;

    // โปรไฟล์
    case AppRoutes.notificationSettings:
      page = const NotificationSettingsScreen();
      break;

    default:
      page = const SplashScreen();
  }

  // เปลี่ยนหน้าแบบ fade นุ่มๆ
  return PageRouteBuilder<dynamic>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

ThemeData _buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.background,
    ),
  );

  // Nunito สำหรับตัวอักษรอังกฤษ + Noto Sans Thai สำหรับภาษาไทย
  final textTheme = GoogleFonts.nunitoTextTheme(base.textTheme).apply(
    fontFamilyFallback: [GoogleFonts.notoSansThai().fontFamily!],
    bodyColor: AppColors.textDark,
    displayColor: AppColors.textDark,
  );

  return base.copyWith(textTheme: textTheme);
}
