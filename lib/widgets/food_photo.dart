import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/recipe.dart';
import '../services/recipe_photo_service.dart';

/// รูปอาหารจริงจาก CDN — ลองลิงก์ตามลำดับ (Wikipedia → imageUrl) และแคชลงเครื่อง
/// ระหว่างโหลดหรือโหลดไม่ได้ จะแสดงพื้นสีอ่อนพร้อมอีโมจิของเมนูแทน
class FoodPhoto extends StatefulWidget {
  const FoodPhoto({
    super.key,
    required this.recipe,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
  });

  final Recipe recipe;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  @override
  State<FoodPhoto> createState() => _FoodPhotoState();
}

class _FoodPhotoState extends State<FoodPhoto> {
  late Future<List<String>> _urls = RecipePhotoService.urlsFor(widget.recipe);

  @override
  void didUpdateWidget(covariant FoodPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipe.id != widget.recipe.id) {
      _urls = RecipePhotoService.urlsFor(widget.recipe);
    }
  }

  Widget _placeholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8DCBB), Color(0xFFD3E6CC)],
        ),
      ),
      child: Text(
        widget.recipe.emoji,
        style: TextStyle(fontSize: (widget.height ?? 80) * 0.38),
      ),
    );
  }

  Widget _image(List<String> urls, int index) {
    return CachedNetworkImage(
      imageUrl: urls[index],
      fit: BoxFit.cover,
      memCacheWidth: 800,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, __) => _placeholder(),
      errorWidget: (_, __, ___) =>
          index + 1 < urls.length ? _image(urls, index + 1) : _placeholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: FutureBuilder<List<String>>(
          future: _urls,
          builder: (context, snapshot) {
            final urls = snapshot.data;
            if (urls == null || urls.isEmpty) return _placeholder();
            return _image(urls, 0);
          },
        ),
      ),
    );
  }
}

/// กรอบรูปเมนูสี่เหลี่ยมมุมโค้งขนาดคงที่ (ใช้ในรายการแนวนอน)
class FoodThumb extends StatelessWidget {
  const FoodThumb({super.key, required this.recipe, this.size = 74, this.radius = 16});

  final Recipe recipe;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return FoodPhoto(
      recipe: recipe,
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(radius),
    );
  }
}

/// ป้ายเล็กสีทึบ (สถานะเมนู ฯลฯ)
class MiniTag extends StatelessWidget {
  const MiniTag({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.fontSize = 12,
  });

  final String label;
  final Color background;
  final Color foreground;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: foreground,
        ),
      ),
    );
  }
}

const Color kPlainWhite = AppColors.card;
