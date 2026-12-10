import 'package:flutter/material.dart';

import '../core/app_constants.dart';

/// พื้นหลังที่ใช้ร่วมกัน: ก้อนเขียวมุมซ้ายบน + เนินเขาด้านล่าง
/// ใส่เนื้อหาของหน้าไว้ใน [child]
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          left: 0,
          child: IgnorePointer(
            child: Image.asset(AppAssets.bgTop, width: width * 0.55),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Image.asset(AppAssets.bgBottom, fit: BoxFit.fitWidth),
          ),
        ),
        child,
      ],
    );
  }
}
