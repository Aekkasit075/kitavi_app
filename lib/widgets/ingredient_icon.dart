import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/ingredient.dart';

/// แปลงอีโมจิเป็น URL ไฟล์ PNG บน CDN เช่น 🍗 → .../1f357.png
/// primary = ชุดไอคอนใหม่ (มีอีโมจิใหม่ ๆ เช่น ขิง ถั่วฝักยาว) · false = ชุดสำรอง
String twemojiUrl(String emoji, {bool primary = true}) {
  final codes = emoji.runes
      .where((r) => r != 0xFE0F) // ตัวเลือกรูปแบบอีโมจิ ไม่อยู่ในชื่อไฟล์
      .map((r) => r.toRadixString(16))
      .join('-');
  return '${primary ? kIconCdnPrimary : kIconCdnFallback}$codes.png';
}

/// ไอคอนวัตถุดิบ — โหลดจาก CDN และแคชลงเครื่อง (ไม่โหลดซ้ำ)
/// ลองลิงก์หลัก → ลิงก์สำรอง → อีโมจิของระบบ
class IngredientIcon extends StatelessWidget {
  const IngredientIcon({super.key, required this.ingredient, this.size = 44});

  final CatalogIngredient ingredient;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Text(
          ingredient.emoji,
          style: TextStyle(fontSize: size * 0.82, height: 1.0),
        ),
      ),
    );
    if (!kUseIngredientCdnIcons) return fallback;

    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();

    Widget image(String url, Widget Function(BuildContext, String, Object) onError) {
      return CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.contain,
        memCacheWidth: px,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (_, __) => fallback,
        errorWidget: onError,
      );
    }

    return image(
      twemojiUrl(ingredient.emoji),
      (_, __, ___) => image(
        twemojiUrl(ingredient.emoji, primary: false),
        (_, __, ___) => fallback,
      ),
    );
  }
}
