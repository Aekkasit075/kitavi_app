import 'package:flutter/material.dart';

import '../core/status_style.dart';
import '../models/inventory_item.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 12,
    this.label,
  });

  final ExpiryStatus status;
  final double fontSize;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: status.badgeBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label ?? status.badgeLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: status.badgeForeground,
        ),
      ),
    );
  }
}
