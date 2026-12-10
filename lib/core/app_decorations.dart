import 'package:flutter/material.dart';

import 'app_constants.dart';
import 'app_text.dart';

OutlineInputBorder appFieldBorder(Color color, {double width = 1.5}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(30),
    borderSide: BorderSide(color: color, width: width),
  );
}

/// สไตล์ช่องกรอกมาตรฐาน (พื้นครีมอ่อน ขอบเบจ มุมโค้งเต็ม)
InputDecoration appFieldDecoration({
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  bool hasError = false,
  EdgeInsetsGeometry? contentPadding,
}) {
  final border = appFieldBorder(
    hasError ? AppColors.expired : AppColors.fieldBorder,
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: AppText.hint,
    filled: true,
    fillColor: AppColors.field,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding:
        contentPadding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    border: border,
    enabledBorder: border,
    disabledBorder: border,
    focusedBorder: appFieldBorder(
      hasError ? AppColors.expired : AppColors.primary,
      width: 2,
    ),
  );
}
