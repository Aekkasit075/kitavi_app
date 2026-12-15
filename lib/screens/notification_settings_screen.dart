import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../state/settings_controller.dart';
import '../widgets/page_header.dart';

/// ตั้งค่าการแจ้งเตือน: สิทธิ์รับการแจ้งเตือน ประเภทที่ต้องการ เวลา และจำนวนวันก่อนหมดอายุ
/// หมายเหตุ: ตอนนี้เป็นการตั้งค่าในแอพ (ปรับเมนูแจ้งเตือนในหน้ากระดิ่งทันที)
/// การเด้งแจ้งเตือนจริงที่หน้าจอเครื่องให้ต่อ flutter_local_notifications ภายหลัง
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  static const List<int> _dayOptions = [1, 2, 3, 5, 7];

  @override
  Widget build(BuildContext context) {
    final s = SettingsScope.of(context);
    final enabled = s.notificationsEnabled;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'การแจ้งเตือน'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  _Card(
                    child: _SwitchRow(
                      title: 'อนุญาตการแจ้งเตือนจาก Kitavi',
                      subtitle:
                          'หากปิดสิทธิ์ในการตั้งค่าของเครื่อง จะไม่ได้รับการแจ้งเตือนแม้เปิดที่นี่',
                      value: enabled,
                      onChanged: (v) => s.update((x) => x.notificationsEnabled = v),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Opacity(
                    opacity: enabled ? 1 : 0.5,
                    child: IgnorePointer(
                      ignoring: !enabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Card(
                            child: Column(
                              children: [
                                _SwitchRow(
                                  title: 'วัตถุดิบใกล้หมดอายุ',
                                  subtitle: 'เตือนเมื่อเหลือเวลาไม่เกินที่ตั้งไว้',
                                  value: s.notifySoon,
                                  onChanged: (v) => s.update((x) => x.notifySoon = v),
                                ),
                                const Divider(height: 1, color: AppColors.cardBorder),
                                _SwitchRow(
                                  title: 'วัตถุดิบหมดอายุแล้ว',
                                  subtitle: 'เตือนให้นำออกจากตู้เย็น',
                                  value: s.notifyExpired,
                                  onChanged: (v) => s.update((x) => x.notifyExpired = v),
                                ),
                                const Divider(height: 1, color: AppColors.cardBorder),
                                _SwitchRow(
                                  title: 'แผนมื้ออาหาร',
                                  subtitle: 'เตือนเมนูที่วางแผนไว้ในแต่ละวัน',
                                  value: s.notifyMealPlan,
                                  onChanged: (v) => s.update((x) => x.notifyMealPlan = v),
                                ),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.fromLTRB(4, 20, 0, 8),
                            child: Text('เตือนก่อนหมดอายุ', style: AppText.label),
                          ),
                          Row(
                            children: [
                              for (final d in _dayOptions) ...[
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => s.update((x) => x.soonDays = d),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(vertical: 11),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: s.soonDays == d ? AppColors.primary : AppColors.chipInactive,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '$d วัน',
                                        style: AppText.chip.copyWith(
                                          fontSize: 13,
                                          color: s.soonDays == d ? Colors.white : AppColors.chipText,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (d != _dayOptions.last) const SizedBox(width: 6),
                              ],
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.fromLTRB(4, 8, 0, 0),
                            child: Text(
                              'ใช้กับสถานะ "ใกล้หมดอายุ" ในหน้าคลังวัตถุดิบด้วย',
                              style: AppText.small,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22),
                              onTap: () async {
                                final t = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay(hour: s.reminderHour, minute: 0),
                                  helpText: 'เวลาแจ้งเตือนรายวัน',
                                );
                                if (t != null) s.update((x) => x.reminderHour = t.hour);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                child: Row(
                                  children: [
                                    const Icon(Icons.schedule_rounded, color: AppColors.primary),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Text('เวลาแจ้งเตือนรายวัน', style: AppText.body),
                                    ),
                                    Text(
                                      '${s.reminderHour.toString().padLeft(2, '0')}:00 น.',
                                      style: AppText.body.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: child,
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
                Text(subtitle, style: AppText.small),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeColor: AppColors.primary),
        ],
      ),
    );
  }
}
