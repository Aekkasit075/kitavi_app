import 'package:flutter/material.dart';

import '../models/inventory_item.dart';
import 'app_constants.dart';

/// สีและข้อความของแต่ละสถานะ (หมดอายุแล้ว / ใกล้หมดอายุ / สดใหม่)
extension ExpiryStatusStyle on ExpiryStatus {
  Color get tint {
    switch (this) {
      case ExpiryStatus.expired:
        return AppColors.expiredTint;
      case ExpiryStatus.soon:
        return AppColors.soonTint;
      case ExpiryStatus.fresh:
        return AppColors.freshTint;
    }
  }

  Color get badgeBackground {
    switch (this) {
      case ExpiryStatus.expired:
        return AppColors.expired;
      case ExpiryStatus.soon:
        return AppColors.expiringSoon;
      case ExpiryStatus.fresh:
        return AppColors.primary;
    }
  }

  Color get badgeForeground {
    switch (this) {
      case ExpiryStatus.expired:
        return Colors.white;
      case ExpiryStatus.soon:
        return AppColors.soonBadgeText;
      case ExpiryStatus.fresh:
        return Colors.white;
    }
  }

  Color get accentText {
    switch (this) {
      case ExpiryStatus.expired:
        return AppColors.expired;
      case ExpiryStatus.soon:
        return AppColors.soonText;
      case ExpiryStatus.fresh:
        return AppColors.primary;
    }
  }

  String get badgeLabel {
    switch (this) {
      case ExpiryStatus.expired:
        return '✕ หมดอายุแล้ว';
      case ExpiryStatus.soon:
        return 'ใกล้หมดอายุ';
      case ExpiryStatus.fresh:
        return 'สดใหม่';
    }
  }
}
