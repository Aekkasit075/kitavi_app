import 'package:flutter_test/flutter_test.dart';
import 'package:kitavi_app/models/inventory_item.dart';
import 'package:kitavi_app/widgets/ingredient_icon.dart';

void main() {
  test('สถานะวัตถุดิบตามวันหมดอายุ', () {
    final today = DateTime.now();
    expect(
      statusForExpiry(today.subtract(const Duration(days: 1))),
      ExpiryStatus.expired,
    );
    expect(
      statusForExpiry(today.add(const Duration(days: 3))),
      ExpiryStatus.soon,
    );
    expect(
      statusForExpiry(today.add(const Duration(days: 20))),
      ExpiryStatus.fresh,
    );
  });

  test('แปลงอีโมจิเป็น URL ไอคอนบน CDN', () {
    expect(twemojiUrl('🍗'), endsWith('/1f357.png'));
    expect(twemojiUrl('🌶️'), endsWith('/1f336.png')); // ตัด fe0f ออก
  });
}
