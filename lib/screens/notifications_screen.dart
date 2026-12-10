import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../state/inventory_controller.dart';
import '../utils/thai_date.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/segmented_tabs.dart';

/// หน้าแจ้งเตือน: วัตถุดิบที่หมดอายุแล้วและใกล้หมดอายุ (สร้างจากข้อมูลในคลังอัตโนมัติ)
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final all = inv.notifications;
    final unread = all.where((n) => !n.read).toList();
    final list = _tab == 0 ? all : unread;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'แจ้งเตือน',
              trailing: LinkText(
                label: 'อ่านทั้งหมด',
                onPressed: unread.isEmpty ? null : inv.markAllRead,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: SegmentedTabs(
                labels: ['ทั้งหมด', 'ยังไม่อ่าน ${unread.length}'],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: _tab == 0 ? 'ยังไม่มีการแจ้งเตือน' : 'อ่านครบแล้ว',
                      message: _tab == 0
                          ? 'เมื่อมีวัตถุดิบใกล้หมดอายุ\nจะแจ้งเตือนที่นี่'
                          : 'ไม่มีการแจ้งเตือนที่ยังไม่ได้อ่าน',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 14, bottom: 4, left: 4),
                          child: Text(
                            'วันนี้',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        for (final n in list)
                          _NotificationTile(
                            notification: n,
                            onTap: () {
                              inv.markRead(n.key);
                              Navigator.pushNamed(
                                context,
                                AppRoutes.editItem,
                                arguments: n.item.id,
                              );
                            },
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = notification.item;
    final expired = notification.status == ExpiryStatus.expired;
    final title = expired ? '${item.name} หมดอายุแล้ว' : '${item.name} ใกล้หมดอายุ';
    final detail = expired
        ? '${item.daysLeftLabel} ควรนำออกจากตู้เย็น'
        : '${item.daysLeftLabel} (หมดอายุ ${thaiShortDate(item.expiryDate)})';

    return Opacity(
      opacity: notification.read ? 0.7 : 1,
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: expired
                        ? AppColors.errorBackground
                        : AppColors.bannerSoon,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    expired ? Icons.close_rounded : Icons.schedule_rounded,
                    size: 24,
                    color: expired ? AppColors.expired : AppColors.soonText,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.body.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(detail, style: AppText.small),
                    ],
                  ),
                ),
                if (!notification.read)
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: AppColors.expired,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
