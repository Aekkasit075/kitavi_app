import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import '../state/inventory_controller.dart';
import '../utils/thai_date.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/empty_state.dart';
import '../widgets/inventory_card.dart';

enum _Filter { all, soon, expired }

/// หน้า Home = คลังวัตถุดิบ (Inventory management)
/// เริ่มต้นว่างเปล่า — กดปุ่ม + เพื่อเพิ่มวัตถุดิบจริงได้
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  _Filter _filter = _Filter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAdd() => Navigator.pushNamed(context, AppRoutes.addItem);

  void _openEdit(InventoryItem item) =>
      Navigator.pushNamed(context, AppRoutes.editItem, arguments: item.id);

  void _openNotifications() =>
      Navigator.pushNamed(context, AppRoutes.notifications);

  void _onNavTap(int index) {
    if (index == 0) return;
    if (index == 3) {
      _showProfileSheet();
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('หน้านี้กำลังพัฒนา')));
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  size: 26,
                  color: AppColors.expired,
                ),
                title: const Text(
                  'ออกจากระบบ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.expired,
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = InventoryScope.of(context);
    final all = inv.items;
    final soonCount = inv.countOf(ExpiryStatus.soon);
    final expiredCount = inv.countOf(ExpiryStatus.expired);

    final visible = all.where((item) {
      if (_filter == _Filter.soon && item.status != ExpiryStatus.soon) {
        return false;
      }
      if (_filter == _Filter.expired && item.status != ExpiryStatus.expired) {
        return false;
      }
      if (_query.isNotEmpty && !item.name.contains(_query)) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: InventoryBottomNav(currentIndex: 0, onTap: _onNavTap),
      floatingActionButton: _AddButton(onPressed: _openAdd),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                unread: inv.unreadCount,
                onBell: _openNotifications,
              ),
            ),
            SliverToBoxAdapter(child: _buildSearch()),
            SliverToBoxAdapter(
              child: _FilterRow(
                filter: _filter,
                total: all.length,
                soon: soonCount,
                expired: expiredCount,
                onChanged: (f) => setState(() => _filter = f),
              ),
            ),
            if (_filter == _Filter.soon && soonCount > 0)
              SliverToBoxAdapter(
                child: _Banner(
                  background: AppColors.bannerSoon,
                  foreground: AppColors.bannerSoonText,
                  icon: Icons.schedule_rounded,
                  text:
                      '$soonCount รายการจะหมดอายุภายใน $kSoonThresholdDays วัน ใช้ให้หมดก่อนนะ',
                ),
              ),
            if (_filter == _Filter.expired && expiredCount > 0)
              SliverToBoxAdapter(
                child: _Banner(
                  background: AppColors.errorBackground,
                  foreground: AppColors.expired,
                  icon: Icons.error_outline_rounded,
                  text: 'มี $expiredCount รายการหมดอายุแล้ว ควรนำออกจากตู้เย็น',
                ),
              ),
            if (all.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.kitchen_rounded,
                  title: 'ยังไม่มีวัตถุดิบในคลัง',
                  message: 'เริ่มเพิ่มวัตถุดิบชิ้นแรก\nเพื่อติดตามวันหมดอายุได้ง่ายขึ้น',
                  actionLabel: 'เพิ่มวัตถุดิบ',
                  onAction: _openAdd,
                ),
              )
            else if (visible.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'ไม่พบวัตถุดิบ',
                  message: 'ลองเปลี่ยนคำค้นหาหรือตัวกรองดูนะ',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    mainAxisExtent: kInventoryCardHeight,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => InventoryCard(
                      item: visible[i],
                      onTap: () => _openEdit(visible[i]),
                    ),
                    childCount: visible.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: TextField(
        controller: _searchController,
        style: AppText.field,
        onChanged: (v) => setState(() => _query = v.trim()),
        decoration: appFieldDecoration(
          hint: 'ค้นหาวัตถุดิบ',
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 24,
            color: AppColors.textDark,
          ),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 22),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.unread, required this.onBell});

  final int unread;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AppAssets.wordmark, height: 34),
              const Spacer(),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Material(
                    color: AppColors.chipInactive,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onBell,
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(
                          Icons.notifications_none_rounded,
                          size: 26,
                          color: AppColors.chipText,
                        ),
                      ),
                    ),
                  ),
                  if (unread > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 22, minHeight: 22),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.expired,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('คลังวัตถุดิบ', style: AppText.pageTitle),
          Text('วันนี้ ${thaiFullDate(DateTime.now())}', style: AppText.bodyMuted),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.filter,
    required this.total,
    required this.soon,
    required this.expired,
    required this.onChanged,
  });

  final _Filter filter;
  final int total;
  final int soon;
  final int expired;
  final ValueChanged<_Filter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Row(
        children: [
          _Chip(
            label: 'ทั้งหมด $total',
            selected: filter == _Filter.all,
            onTap: () => onChanged(_Filter.all),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: 'ใกล้หมดอายุ $soon',
            selected: filter == _Filter.soon,
            onTap: () => onChanged(_Filter.soon),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: 'หมดอายุ $expired',
            selected: filter == _Filter.expired,
            onTap: () => onChanged(_Filter.expired),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.chipInactive,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          label,
          style: AppText.chip.copyWith(
            color: selected ? Colors.white : AppColors.chipText,
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.text,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 12, 24, 100),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      elevation: 6,
      shadowColor: const Color(0x66526B4D),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox(
          width: 62,
          height: 62,
          child: Icon(Icons.add_rounded, size: 36, color: Colors.white),
        ),
      ),
    );
  }
}
