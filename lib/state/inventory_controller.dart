import 'dart:collection';

import 'package:flutter/widgets.dart';

import '../data/ingredient_catalog.dart';
import '../models/ingredient.dart';
import '../models/inventory_item.dart';

/// การแจ้งเตือนที่สร้างจากสถานะของวัตถุดิบ (หมดอายุแล้ว / ใกล้หมดอายุ)
class AppNotification {
  const AppNotification({
    required this.key,
    required this.item,
    required this.status,
    required this.read,
  });

  final String key;
  final InventoryItem item;
  final ExpiryStatus status;
  final bool read;
}

/// ที่เก็บข้อมูลคลังวัตถุดิบในหน่วยความจำ (ยังไม่เชื่อมฐานข้อมูล)
/// เมื่อมีฐานข้อมูลจริง ให้แก้เฉพาะเมธอดในคลาสนี้ หน้าจอไม่ต้องแก้
class InventoryController extends ChangeNotifier {
  final List<InventoryItem> _items = [];
  final List<CatalogIngredient> _catalog =
      List<CatalogIngredient>.of(kIngredientCatalog);
  final Set<String> _readKeys = <String>{};
  int _seq = 0;

  List<InventoryItem> get items => UnmodifiableListView(_items);
  List<CatalogIngredient> get catalog => UnmodifiableListView(_catalog);

  String newId() => 'item_${DateTime.now().microsecondsSinceEpoch}_${_seq++}';

  InventoryItem? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  int countOf(ExpiryStatus status) =>
      _items.where((i) => i.status == status).length;

  void addItem(InventoryItem item) {
    _items.add(item);
    notifyListeners();
  }

  void addItems(List<InventoryItem> items) {
    _items.addAll(items);
    notifyListeners();
  }

  void updateItem(InventoryItem updated) {
    final index = _items.indexWhere((i) => i.id == updated.id);
    if (index < 0) return;
    _items[index] = updated;
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  /// เพิ่มวัตถุดิบใหม่ที่ไม่มีในฐานข้อมูลกลาง
  CatalogIngredient createIngredient(String name, UnitType type) {
    final trimmed = name.trim();
    for (final c in _catalog) {
      if (c.name == trimmed) return c;
    }
    final id = 'custom_${DateTime.now().microsecondsSinceEpoch}';
    final CatalogIngredient created;
    switch (type) {
      case UnitType.mass:
        created = CatalogIngredient.mass(id: id, name: trimmed, emoji: '🥣');
        break;
      case UnitType.volume:
        created = CatalogIngredient.volume(id: id, name: trimmed, emoji: '🥣');
        break;
      case UnitType.count:
        created = CatalogIngredient.count(id: id, name: trimmed, emoji: '🥣');
        break;
    }
    _catalog.add(created);
    notifyListeners();
    return created;
  }

  // ---------- การแจ้งเตือน ----------

  List<AppNotification> get notifications {
    final list = <AppNotification>[];
    for (final item in _items) {
      final status = item.status;
      if (status == ExpiryStatus.fresh) continue;
      final key = '${item.id}:${status.name}';
      list.add(AppNotification(
        key: key,
        item: item,
        status: status,
        read: _readKeys.contains(key),
      ));
    }
    list.sort((a, b) => a.item.expiryDate.compareTo(b.item.expiryDate));
    return list;
  }

  int get unreadCount => notifications.where((n) => !n.read).length;

  void markRead(String key) {
    if (_readKeys.add(key)) notifyListeners();
  }

  void markAllRead() {
    for (final n in notifications) {
      _readKeys.add(n.key);
    }
    notifyListeners();
  }
}

/// ให้ทุกหน้าเข้าถึง InventoryController ได้ด้วย InventoryScope.of(context)
class InventoryScope extends InheritedNotifier<InventoryController> {
  const InventoryScope({
    super.key,
    required InventoryController controller,
    required super.child,
  }) : super(notifier: controller);

  /// ใช้ใน build() — หน้าจะ rebuild เมื่อข้อมูลเปลี่ยน
  static InventoryController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<InventoryScope>();
    assert(scope != null, 'ไม่พบ InventoryScope ครอบ MaterialApp');
    return scope!.notifier!;
  }

  /// ใช้ใน callback (ปุ่มกด ฯลฯ) — ไม่ทำให้ rebuild
  static InventoryController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<InventoryScope>();
    assert(scope != null, 'ไม่พบ InventoryScope ครอบ MaterialApp');
    return scope!.notifier!;
  }
}
