import 'ingredient.dart';

enum ExpiryStatus { expired, soon, fresh }

/// ตั้งค่าจำนวนวันที่ถือว่า "ใกล้หมดอายุ" (ผู้ใช้ปรับได้ในหน้าโปรไฟล์)
class ExpiryConfig {
  ExpiryConfig._();

  static int soonDays = 5;
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysUntil(DateTime expiry) =>
    dateOnly(expiry).difference(dateOnly(DateTime.now())).inDays;

ExpiryStatus statusForExpiry(DateTime expiry) {
  final d = daysUntil(expiry);
  if (d < 0) return ExpiryStatus.expired;
  if (d <= ExpiryConfig.soonDays) return ExpiryStatus.soon;
  return ExpiryStatus.fresh;
}

String daysLeftText(DateTime expiry) {
  final d = daysUntil(expiry);
  if (d < -1) return 'หมดอายุแล้ว ${-d} วัน';
  if (d == -1) return 'หมดอายุเมื่อวาน';
  if (d == 0) return 'หมดอายุวันนี้';
  return 'เหลือ $d วัน';
}

String _trimmed(double v) {
  var s = v.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
  return s;
}

/// ตัวเลขจำนวน (ตัดศูนย์ท้ายทศนิยม) เช่น 1.50 → 1.5, 500.0 → 500
String formatQuantity(double value) => _trimmed(value);

/// แปลงหน่วยตอนแสดงผล: 1000 กรัม → 1 กก. · 1500 มล. → 1.5 ลิตร · 0.5 ลิตร → 500 มล.
String formatQuantityWithUnit(double q, String unit) {
  if (unit == 'กรัม' && q >= 1000) return '${_trimmed(q / 1000)} กก.';
  if (unit == 'มล.' && q >= 1000) return '${_trimmed(q / 1000)} ลิตร';
  if (unit == 'ลิตร' && q > 0 && q < 1) return '${_trimmed(q * 1000)} มล.';
  return '${formatQuantity(q)} $unit';
}

/// ข้อความ "= ..." สำหรับแสดงว่าค่านี้ถูกแปลงหน่วยแล้ว (null ถ้าไม่ต้องแปลง)
String? convertedHint(double q, String unit) {
  final converted = formatQuantityWithUnit(q, unit);
  final plain = '${formatQuantity(q)} $unit';
  return converted == plain ? null : converted;
}

/// วัตถุดิบหนึ่งรายการที่อยู่ในคลังของผู้ใช้
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.ingredient,
    required this.quantity,
    required this.expiryDate,
    required this.addedAt,
    this.note = '',
  });

  final String id;
  final CatalogIngredient ingredient;
  final double quantity;
  final DateTime expiryDate;
  final DateTime addedAt;
  final String note;

  String get name => ingredient.name;
  int get daysLeft => daysUntil(expiryDate);
  ExpiryStatus get status => statusForExpiry(expiryDate);
  String get daysLeftLabel => daysLeftText(expiryDate);
  String get quantityLabel => formatQuantityWithUnit(quantity, ingredient.unit);

  InventoryItem copyWith({
    CatalogIngredient? ingredient,
    double? quantity,
    DateTime? expiryDate,
    String? note,
  }) {
    return InventoryItem(
      id: id,
      ingredient: ingredient ?? this.ingredient,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      addedAt: addedAt,
      note: note ?? this.note,
    );
  }
}
