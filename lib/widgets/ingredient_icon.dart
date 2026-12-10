import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/ingredient.dart';

/// แปลงอีโมจิเป็น URL ไฟล์ PNG บน CDN เช่น 🍗 → .../1f357.png
String twemojiUrl(String emoji) {
  final codes = emoji.runes
      .where((r) => r != 0xFE0F) // ตัวเลือกรูปแบบอีโมจิ ไม่อยู่ในชื่อไฟล์
      .map((r) => r.toRadixString(16))
      .join('-');
  return '$kIngredientIconCdn$codes.png';
}

/// ไอคอนวัตถุดิบ — โหลดรูปจาก CDN อัตโนมัติตามอีโมจิของวัตถุดิบ
/// ระหว่างโหลดหรือโหลดไม่ได้ จะแสดงอีโมจิของระบบแทน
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

    return Image.network(
      twemojiUrl(ingredient.emoji),
      width: size,
      height: size,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
