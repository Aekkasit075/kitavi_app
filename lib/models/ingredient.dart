/// ประเภทหน่วยของวัตถุดิบ
enum UnitType { mass, volume, count }

extension UnitTypeX on UnitType {
  String get label {
    switch (this) {
      case UnitType.mass:
        return 'น้ำหนัก';
      case UnitType.volume:
        return 'ปริมาตร';
      case UnitType.count:
        return 'นับชิ้น';
    }
  }

  String get defaultUnit {
    switch (this) {
      case UnitType.mass:
        return 'กรัม';
      case UnitType.volume:
        return 'มล.';
      case UnitType.count:
        return 'ชิ้น';
    }
  }
}

/// วัตถุดิบในฐานข้อมูลกลาง (ตอนนี้เป็นข้อมูลจำลองใน data/ingredient_catalog.dart)
class CatalogIngredient {
  const CatalogIngredient.mass({
    required this.id,
    required this.name,
    required this.emoji,
    this.shelfLifeDays = 5,
    this.defaultQuantity = 500,
  })  : type = UnitType.mass,
        unit = 'กรัม',
        step = 50;

  const CatalogIngredient.volume({
    required this.id,
    required this.name,
    required this.emoji,
    this.unit = 'มล.',
    this.step = 100,
    this.shelfLifeDays = 7,
    this.defaultQuantity = 500,
  }) : type = UnitType.volume;

  const CatalogIngredient.count({
    required this.id,
    required this.name,
    required this.emoji,
    this.unit = 'ชิ้น',
    this.step = 1,
    this.shelfLifeDays = 7,
    this.defaultQuantity = 1,
  }) : type = UnitType.count;

  final String id;
  final String name;
  final String emoji;
  final UnitType type;
  final String unit; // หน่วยที่ระบบกำหนดให้อัตโนมัติ
  final double step; // ค่าที่เพิ่ม/ลดเมื่อกดปุ่ม − / +
  final int shelfLifeDays; // อายุเก็บโดยประมาณ ใช้แนะนำวันหมดอายุ
  final double defaultQuantity;
}
