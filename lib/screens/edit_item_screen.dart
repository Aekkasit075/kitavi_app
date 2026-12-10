import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../core/status_style.dart';
import '../models/ingredient.dart';
import '../models/inventory_item.dart';
import '../state/inventory_controller.dart';
import '../utils/thai_date.dart';
import '../widgets/app_button.dart';
import '../widgets/expiry_date_field.dart';
import '../widgets/form_section.dart';
import '../widgets/ingredient_icon.dart';
import '../widgets/ingredient_name_field.dart';
import '../widgets/item_summary_tile.dart';
import '../widgets/page_header.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/status_badge.dart';
import '../widgets/success_dialog.dart';

/// หน้าแก้ไขวัตถุดิบ (เปิดจากการแตะการ์ดในหน้า Home หรือจากหน้าแจ้งเตือน)
class EditItemScreen extends StatefulWidget {
  const EditItemScreen({super.key, required this.itemId});

  final String itemId;

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final TextEditingController _noteController = TextEditingController();
  InventoryItem? _original;
  CatalogIngredient? _ingredient;
  bool _nameValid = true;
  double _quantity = 0;
  DateTime? _expiry;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final item = InventoryScope.read(context).byId(widget.itemId);
    if (item == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
      return;
    }
    _original = item;
    _ingredient = item.ingredient;
    _quantity = item.quantity;
    _expiry = item.expiryDate;
    _noteController.text = item.note;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _canSave => _nameValid && _quantity > 0 && _expiry != null;

  void _onNameSelected(CatalogIngredient i) {
    setState(() {
      final unitChanged = _ingredient?.unit != i.unit;
      _ingredient = i;
      _nameValid = true;
      if (unitChanged) _quantity = i.defaultQuantity;
    });
  }

  void _onNameChanged(String text) {
    if (_nameValid && _ingredient != null && _ingredient!.name != text) {
      setState(() => _nameValid = false);
    }
  }

  String? _quantityHint() {
    final original = _original;
    final ingredient = _ingredient;
    if (original == null || ingredient == null) return null;
    final converted = convertedHint(_quantity, ingredient.unit);
    final shown = converted == null ? '' : 'แสดงเป็น $converted';
    if (ingredient.unit != original.ingredient.unit) return converted == null ? null : shown;
    final before = formatQuantityWithUnit(original.quantity, ingredient.unit);
    final diff = original.quantity - _quantity;
    String text;
    if (diff > 0) {
      text = 'เดิม $before • ใช้ไปแล้ว ${formatQuantityWithUnit(diff, ingredient.unit)}';
    } else if (diff < 0) {
      text = 'เดิม $before • เพิ่มอีก ${formatQuantityWithUnit(-diff, ingredient.unit)}';
    } else {
      text = 'ยังไม่เปลี่ยนจากเดิม ($before)';
    }
    return converted == null ? text : '$text • $shown';
  }

  Future<void> _save() async {
    if (!_canSave) return;
    FocusScope.of(context).unfocus();
    final inv = InventoryScope.read(context);
    final updated = _original!.copyWith(
      ingredient: _ingredient,
      quantity: _quantity,
      expiryDate: _expiry,
      note: _noteController.text.trim(),
    );
    inv.updateItem(updated);
    setState(() => _original = updated);

    final goBack = await showSuccessDialog(
      context,
      title: 'แก้ไขข้อมูลสำเร็จ',
      subtitle: 'อัปเดตข้อมูลวัตถุดิบเรียบร้อยแล้ว',
      primaryLabel: 'กลับไปคลังวัตถุดิบ',
      secondaryLabel: 'แก้ไขอีกครั้ง',
      children: [ItemSummaryTile(item: updated)],
    );
    if (!mounted) return;
    if (goBack == true) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final original = _original;
    if (original == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('ลบวัตถุดิบนี้?', style: AppText.sectionTitle),
        content: Text(
          '“${original.name}” จะถูกลบออกจากคลังวัตถุดิบ',
          style: AppText.bodyMuted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ยกเลิก', style: TextStyle(fontSize: 16)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'ลบ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.expired,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    InventoryScope.read(context).removeItem(original.id);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('ลบ “${original.name}” แล้ว')));
  }

  @override
  Widget build(BuildContext context) {
    final original = _original;
    final ingredient = _ingredient;
    if (original == null || ingredient == null) {
      return const Scaffold(backgroundColor: AppColors.background);
    }
    final expiry = _expiry;
    final status = expiry == null ? original.status : statusForExpiry(expiry);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'แก้ไขวัตถุดิบ'),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // การ์ดสรุป
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: status.tint,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: IngredientIcon(ingredient: ingredient, size: 32),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ingredient.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.cardName.copyWith(fontSize: 19),
                                ),
                                Text(
                                  'เพิ่มเมื่อ ${thaiDateWithYear(original.addedAt)}',
                                  style: AppText.small,
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(status: status, fontSize: 12),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    FormSection(
                      label: 'ชื่อวัตถุดิบ',
                      helper: 'พิมพ์เพื่อเปลี่ยนชื่อ แล้วเลือกจากรายการ',
                      child: IngredientNameField(
                        initialText: ingredient.name,
                        selected: _nameValid ? ingredient : null,
                        hasError: !_nameValid,
                        onSelected: _onNameSelected,
                        onTextChanged: _onNameChanged,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FormSection(
                      label: 'จำนวน',
                      helper: _quantityHint(),
                      child: QuantityStepper(
                        value: _quantity,
                        step: ingredient.step,
                        unit: ingredient.unit,
                        onChanged: (v) => setState(() => _quantity = v),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FormSection(
                      label: 'วันหมดอายุ',
                      child: ExpiryDateField(
                        date: expiry,
                        onChanged: (d) => setState(() => _expiry = d),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FormSection(
                      label: 'บันทึกเพิ่มเติม (ไม่บังคับ)',
                      child: TextField(
                        controller: _noteController,
                        style: AppText.field,
                        decoration: appFieldDecoration(hint: 'เช่น ซื้อจากตลาดเช้า'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppOutlineButton(
                    label: 'ลบวัตถุดิบนี้',
                    icon: Icons.delete_outline_rounded,
                    foreground: AppColors.expired,
                    borderColor: AppColors.deleteBorder,
                    onPressed: _delete,
                  ),
                  const SizedBox(height: 12),
                  AppPrimaryButton(
                    label: 'บันทึกการแก้ไข',
                    onPressed: _canSave ? _save : null,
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
