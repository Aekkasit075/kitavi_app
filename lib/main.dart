import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/app_constants.dart';
import 'screens/add_item_screen.dart';
import 'screens/edit_item_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/login_success_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/splash_screen.dart';
import 'state/inventory_controller.dart';

void main() {
  runApp(const KitaviApp());
}

class KitaviApp extends StatefulWidget {
  const KitaviApp({super.key});

  @override
  State<KitaviApp> createState() => _KitaviAppState();
}

class _KitaviAppState extends State<KitaviApp> {
  // ที่เก็บข้อมูลคลังวัตถุดิบ (ในหน่วยความจำ) ใช้ร่วมกันทุกหน้า
  final InventoryController _inventory = InventoryController();

  @override
  void dispose() {
    _inventory.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InventoryScope(
      controller: _inventory,
      child: MaterialApp(
        title: 'Kitavi',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: _onGenerateRoute,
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
    case AppRoutes.loginSuccess:
      page = const LoginSuccessScreen();
      break;
    case AppRoutes.home:
      page = const HomeScreen();
      break;
    case AppRoutes.addItem:
      page = const AddItemScreen();
      break;
    case AppRoutes.editItem:
      page = EditItemScreen(itemId: settings.arguments as String);
      break;
    case AppRoutes.notifications:
      page = const NotificationsScreen();
      break;
    default:
      page = const SplashScreen();
  }

  // เปลี่ยนหน้าแบบ fade นุ่มๆ
  return PageRouteBuilder<void>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 300),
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
