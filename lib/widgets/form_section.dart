import 'package:flutter/material.dart';

import '../core/app_text.dart';

/// ป้ายชื่อช่อง + ช่องกรอก + ข้อความช่วย/ข้อความ error ใต้ช่อง
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.label,
    required this.child,
    this.helper,
    this.error,
  });

  final String label;
  final Widget child;
  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(label, style: AppText.label),
        ),
        child,
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 8),
            child: Text(error!, style: AppText.error),
          )
        else if (helper != null)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 8),
            child: Text(helper!, style: AppText.small),
          ),
      ],
    );
  }
}
