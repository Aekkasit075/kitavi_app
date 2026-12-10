import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../widgets/app_background.dart';

/// หน้าแรกตอนเปิดแอพ: แสดงโลโก้พร้อมแถบโหลด แล้วไปหน้า Login อัตโนมัติ
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _duration = Duration(milliseconds: 3000);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_duration, () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              Image.asset(AppAssets.logo, width: 150),
              const SizedBox(height: 12),
              Image.asset(AppAssets.wordmark, width: 190),
              const SizedBox(height: 12),
              Text(
                'ครัวของคุณ ฉลาดขึ้น',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(flex: 1),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: _duration,
                builder: (context, value, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: SizedBox(
                    width: 160,
                    height: 6,
                    child: LinearProgressIndicator(
                      value: value,
                      backgroundColor: AppColors.progressTrack,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'กำลังเตรียมครัวของคุณ…',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
