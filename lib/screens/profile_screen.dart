import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../services/auth_service.dart';
import '../state/inventory_controller.dart';
import '../state/meal_plan_controller.dart';
import '../state/settings_controller.dart';
import '../utils/navigation.dart';
import '../widgets/app_button.dart';
import '../widgets/app_header.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/user_avatar.dart';

/// แท็บ "โปรไฟล์": ข้อมูลผู้ใช้ สถิติ การตั้งค่าการทำอาหาร การแจ้งเตือน และข้อมูลในแอพ
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const List<String> _avatars = ['🧑‍🍳', '👩‍🍳', '👨‍🍳', '🥗', '🍳', '🍜', '🥑', '🍓'];

  Future<void> _editName(BuildContext context, SettingsController s) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initial: s.displayName),
    );
    if (name != null && name.isNotEmpty) {
      s.update((x) => x.displayName = name);
    }
  }

  static const String _actionGallery = '__gallery';
  static const String _actionRemove = '__remove';

  Future<void> _pickAvatar(BuildContext context, SettingsController s) async {
    final hasPhoto = s.avatarPath != null || s.avatarUrl != null;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('รูปประจำตัว', style: AppText.sectionTitle),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary, size: 28),
                title: const Text('เลือกรูปจากคลังภาพ', style: AppText.body),
                onTap: () => Navigator.of(ctx).pop(_actionGallery),
              ),
              if (hasPhoto)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.expired, size: 28),
                  title: const Text('ลบรูป แล้วใช้อีโมจิแทน', style: AppText.body),
                  onTap: () => Navigator.of(ctx).pop(_actionRemove),
                ),
              const Divider(height: 24, color: AppColors.cardBorder),
              const Text('หรือเลือกอีโมจิ', style: AppText.label),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final e in _avatars)
                    GestureDetector(
                      onTap: () => Navigator.of(ctx).pop(e),
                      child: Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.freshTint,
                          shape: BoxShape.circle,
                          border: (!hasPhoto && e == s.avatarEmoji)
                              ? Border.all(color: AppColors.primary, width: 2.5)
                              : null,
                        ),
                        child: Text(e, style: const TextStyle(fontSize: 30)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null) return;

    if (choice == _actionGallery) {
      try {
        final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (file != null) {
          s.update((x) {
            x.avatarPath = file.path;
            x.avatarUrl = null;
          });
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('ไม่สามารถเปิดคลังภาพได้ กรุณาลองอีกครั้ง')));
        }
      }
    } else if (choice == _actionRemove) {
      s.update((x) {
        x.avatarPath = null;
        x.avatarUrl = null;
      });
    } else {
      s.update((x) {
        x.avatarEmoji = choice;
        x.avatarPath = null;
        x.avatarUrl = null;
      });
    }
  }

  Future<bool> _confirm(BuildContext context, String title, String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(title, style: AppText.sectionTitle),
        content: Text(message, style: AppText.bodyMuted),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ยกเลิก', style: TextStyle(fontSize: 16)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'ยืนยัน',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.expired),
            ),
          ),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final plan = MealPlanScope.of(context);
    final s = SettingsScope.of(context);

    final soonCount = inv.countOf(ExpiryStatus.soon);
    final notifySummary = !s.notificationsEnabled
        ? 'ปิดอยู่'
        : 'เปิดอยู่ • เตือนก่อนหมดอายุ ${s.soonDays} วัน';

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: InventoryBottomNav(
        currentIndex: 3,
        onTap: (i) {
          if (i != 3) openTab(context, i);
        },
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            AppHeader(
              title: 'โปรไฟล์',
              subtitle: 'จัดการบัญชีและการตั้งค่าของคุณ',
              unread: inv.unreadCount,
              onBell: () => Navigator.pushNamed(context, AppRoutes.notifications),
            ),
            // ข้อมูลผู้ใช้
            Container(
              margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _pickAvatar(context, s),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        UserAvatar(settings: s, size: 72),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.screenTitle,
                        ),
                        Text(
                          s.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyMuted,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'แก้ไขชื่อ',
                    onPressed: () => _editName(context, s),
                    icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            // สถิติ
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Row(
                children: [
                  Expanded(child: _Stat(value: '${inv.items.length}', label: 'วัตถุดิบในคลัง')),
                  const SizedBox(width: 8),
                  Expanded(child: _Stat(value: '$soonCount', label: 'ใกล้หมดอายุ')),
                  const SizedBox(width: 8),
                  Expanded(child: _Stat(value: '${plan.entries.length}', label: 'แผนมื้ออาหาร')),
                  const SizedBox(width: 8),
                  Expanded(child: _Stat(value: '${inv.cookedCount}', label: 'ทำอาหารแล้ว')),
                ],
              ),
            ),
            const _SectionTitle('การทำอาหาร'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(16),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('จำนวนที่ต่อมื้อ', style: AppText.body),
                      ),
                      _MiniStepper(
                        value: s.servings,
                        min: 1,
                        max: 10,
                        onChanged: (v) => s.update((x) => x.servings = v),
                      ),
                    ],
                  ),
                  const Text(
                    'ใช้ปรับปริมาณวัตถุดิบในทุกสูตรให้ตรงกับจำนวนคนที่ทาน',
                    style: AppText.small,
                  ),
                  const Divider(height: 28, color: AppColors.cardBorder),
                  const Text('เมนู "ขาดเล็กน้อย" ขาดได้ไม่เกิน', style: AppText.body),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final n in [0, 1, 2, 3]) ...[
                        Expanded(
                          child: GestureDetector(
                            onTap: () => s.update((x) => x.maxMissing = n),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: s.maxMissing == n ? AppColors.primary : AppColors.chipInactive,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                n == 0 ? 'ไม่ขาด' : '$n ชนิด',
                                style: AppText.chip.copyWith(
                                  fontSize: 13,
                                  color: s.maxMissing == n ? Colors.white : AppColors.chipText,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (n != 3) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'และต้องมีวัตถุดิบเพียงพออย่างน้อย 60% ของทั้งสูตร',
                    style: AppText.small,
                  ),
                ],
              ),
            ),
            const _SectionTitle('การแจ้งเตือน'),
            _NavRow(
              icon: Icons.notifications_active_outlined,
              title: 'ตั้งค่าการแจ้งเตือน',
              subtitle: notifySummary,
              onTap: () => Navigator.pushNamed(context, AppRoutes.notificationSettings),
            ),
            const _SectionTitle('ข้อมูลในแอพ'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: _cardDecoration(),
              child: Column(
                children: [
                  _NavRow(
                    icon: Icons.event_busy_outlined,
                    title: 'ล้างแผนมื้ออาหารทั้งหมด',
                    subtitle: '${plan.entries.length} รายการ',
                    flat: true,
                    onTap: () async {
                      if (await _confirm(context, 'ล้างแผนมื้ออาหาร?', 'แผนมื้ออาหารทั้งหมดจะถูกลบ (ไม่กระทบวัตถุดิบ)')) {
                        plan.clear();
                      }
                    },
                  ),
                  const Divider(height: 1, color: AppColors.cardBorder),
                  _NavRow(
                    icon: Icons.delete_sweep_outlined,
                    title: 'ล้างวัตถุดิบในคลัง',
                    subtitle: '${inv.items.length} รายการ',
                    flat: true,
                    onTap: () async {
                      if (await _confirm(context, 'ล้างวัตถุดิบทั้งหมด?', 'วัตถุดิบทั้งหมดในคลังจะถูกลบ และเมนูแนะนำจะรีเซ็ต')) {
                        inv.clearAll();
                      }
                    },
                  ),
                ],
              ),
            ),
            const _SectionTitle('เกี่ยวกับ'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: _cardDecoration(),
              child: _NavRow(
                icon: Icons.info_outline_rounded,
                title: 'Kitavi',
                subtitle: 'เวอร์ชัน 1.0.0 • Your Kitchen, Smarter.',
                flat: true,
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'Kitavi',
                  applicationVersion: '1.0.0',
                  applicationLegalese: 'จัดการวัตถุดิบ แนะนำเมนู และวางแผนมื้ออาหาร',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: AppOutlineButton(
                label: 'ออกจากระบบ',
                icon: Icons.logout_rounded,
                foreground: AppColors.expired,
                borderColor: AppColors.deleteBorder,
                onPressed: () async {
                  await AuthService.instance.signOut();
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.cardBorder),
    );

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 22, 24, 8),
      child: Text(
        text,
        style: AppText.small.copyWith(fontWeight: FontWeight.w800, fontSize: 14),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Text(
            value,
            style: AppText.screenTitle.copyWith(color: AppColors.primary),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.flat = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final row = InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.freshTint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 22, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
                  Text(subtitle, style: AppText.small),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
    if (flat) return row;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: _cardDecoration(),
      child: row,
    );
  }
}

class _MiniStepper extends StatelessWidget {
  const _MiniStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RoundIconButton(
          icon: Icons.remove_rounded,
          size: 38,
          iconSize: 22,
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 52,
          child: Text(
            '$value ที่',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        RoundIconButton(
          icon: Icons.add_rounded,
          size: 38,
          iconSize: 22,
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}

/// กล่องแก้ไขชื่อ — ตัว dialog เป็นเจ้าของ TextEditingController และ dispose เมื่อปิดเสร็จ
/// (ไม่ dispose ทันทีหลังปิด เพราะแอนิเมชันปิดยังใช้ช่องกรอกอยู่)
class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initial});

  final String initial;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: const Text('ชื่อที่แสดง', style: AppText.sectionTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 30,
        style: AppText.field,
        decoration: appFieldDecoration(hint: 'ชื่อของคุณ'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก', style: TextStyle(fontSize: 16)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text(
            'บันทึก',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
