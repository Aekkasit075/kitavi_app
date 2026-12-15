import 'package:flutter/widgets.dart';

import '../models/inventory_item.dart';
import '../models/meal_plan.dart';

/// ที่เก็บแผนมื้ออาหารในหน่วยความจำ (ยังไม่เชื่อมฐานข้อมูล — ตรงกับตาราง Meal_Plans)
/// การวางแผนไม่หักวัตถุดิบออกจากคลัง
class MealPlanController extends ChangeNotifier {
  final List<MealPlanEntry> _entries = [];
  int _seq = 0;
  DateTime _focusDate = dateOnly(DateTime.now());

  List<MealPlanEntry> get entries => List.unmodifiable(_entries);

  /// วันที่ที่หน้าแผนมื้ออาหารกำลังแสดงอยู่
  DateTime get focusDate => _focusDate;
  set focusDate(DateTime value) {
    _focusDate = dateOnly(value);
    notifyListeners();
  }

  String newId() => 'plan_${DateTime.now().microsecondsSinceEpoch}_${_seq++}';

  MealPlanEntry? byId(String id) {
    for (final e in _entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<MealPlanEntry> entriesOn(DateTime date) =>
      _entries.where((e) => e.date == dateOnly(date)).toList();

  List<MealPlanEntry> entriesFor(DateTime date, MealType meal) =>
      _entries.where((e) => e.date == dateOnly(date) && e.meal == meal).toList();

  bool hasPlanOn(DateTime date) => _entries.any((e) => e.date == dateOnly(date));

  /// เมนูที่วางแผนไว้ในวันนั้น (ไม่ซ้ำ) เรียงตามมื้อ
  List<MealPlanEntry> plannedOn(DateTime date) {
    final list = entriesOn(date)..sort((a, b) => a.meal.index.compareTo(b.meal.index));
    final seen = <String>{};
    return list.where((e) => seen.add(e.recipeId)).toList();
  }

  void add({required String recipeId, required DateTime date, required MealType meal}) {
    _entries.add(MealPlanEntry(
      id: newId(),
      recipeId: recipeId,
      date: dateOnly(date),
      meal: meal,
    ));
    notifyListeners();
  }

  void update(MealPlanEntry updated) {
    final i = _entries.indexWhere((e) => e.id == updated.id);
    if (i < 0) return;
    _entries[i] = updated;
    notifyListeners();
  }

  void remove(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void clear() {
    _entries.clear();
    notifyListeners();
  }
}

class MealPlanScope extends InheritedNotifier<MealPlanController> {
  const MealPlanScope({
    super.key,
    required MealPlanController controller,
    required super.child,
  }) : super(notifier: controller);

  static MealPlanController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MealPlanScope>();
    assert(scope != null, 'ไม่พบ MealPlanScope ครอบ MaterialApp');
    return scope!.notifier!;
  }

  static MealPlanController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<MealPlanScope>();
    assert(scope != null, 'ไม่พบ MealPlanScope ครอบ MaterialApp');
    return scope!.notifier!;
  }
}
