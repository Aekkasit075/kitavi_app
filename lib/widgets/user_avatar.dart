import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../state/settings_controller.dart';

/// รูปโปรไฟล์วงกลม: รูปจากคลังภาพในเครื่อง → รูปจากบัญชี Google → อีโมจิ
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.settings, this.size = 72});

  final SettingsController settings;
  final double size;

  @override
  Widget build(BuildContext context) {
    final emoji = Center(
      child: Text(settings.avatarEmoji, style: TextStyle(fontSize: size * 0.52)),
    );

    Widget child = emoji;
    final path = settings.avatarPath;
    final url = settings.avatarUrl;
    if (path != null) {
      child = Image.file(
        File(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => emoji,
      );
    } else if (url != null) {
      child = CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => emoji,
        errorWidget: (_, __, ___) => emoji,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.freshTint, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
