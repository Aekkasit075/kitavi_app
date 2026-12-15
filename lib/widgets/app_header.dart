import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';

/// หัวหน้าของแท็บหลัก: wordmark kitavi + กระดิ่งแจ้งเตือน + ชื่อหน้า + คำอธิบาย
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.unread,
    required this.onBell,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final int unread;
  final VoidCallback onBell;
  final Widget? trailing; // ปุ่มเสริมทางขวาของชื่อหน้า (เช่น ลูกศรเลื่อนสัปดาห์)

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AppAssets.wordmark, height: 34),
              const Spacer(),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Material(
                    color: AppColors.chipInactive,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onBell,
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(
                          Icons.notifications_none_rounded,
                          size: 26,
                          color: AppColors.chipText,
                        ),
                      ),
                    ),
                  ),
                  if (unread > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.expired,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.pageTitle),
                    Text(subtitle, style: AppText.bodyMuted),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ],
      ),
    );
  }
}

/// ปุ่มวงกลมสีเขียว "+" (ลอยมุมขวาล่าง)
class CircleFab extends StatelessWidget {
  const CircleFab({super.key, required this.onPressed, this.icon = Icons.add_rounded});

  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      elevation: 6,
      shadowColor: const Color(0x66526B4D),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 62,
          height: 62,
          child: Icon(icon, size: 36, color: Colors.white),
        ),
      ),
    );
  }
}
