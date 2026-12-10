import 'package:flutter/material.dart';

import '../../core/app_constants.dart';
import '../../core/app_decorations.dart';
import '../../core/app_text.dart';
import '../../models/ingredient.dart';
import '../../models/inventory_item.dart';
import '../../state/inventory_controller.dart';
import '../../widgets/app_button.dart';
import '../../widgets/expiry_date_field.dart';
import '../../widgets/form_section.dart';
import '../../widgets/ingredient_name_field.dart';
import '../../widgets/item_summary_tile.dart';
import '../../widgets/quantity_stepper.dart';
import '../../widgets/success_dialog.dart';

/// โหมดเพิ่มทีละรายการ: พิมพ์ชื่อ → เลือกจากฐานข้อมูล → ระบบกำหนดหน่วย/วันหมดอายุให้ → บันทึก
class AddSingleForm extends StatefulWidget {
  const AddSingleForm({super.key});

  @override
  State<AddSingleForm> createState() => _AddSingleFormState();
}

class _AddSingleFormState extends State<AddSingleForm> {
  final TextEditingController _noteController = TextEditingController();
  int _resetKey = 0;
  CatalogIngredient? _selected;
  double _quantity = 0;
  DateTime? _expiry;

  bool get _canSave => _selected != null && _quantity > 0 && _expiry != null;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _onSelected(CatalogIngredient ingredient) {
    setState(() {
      _selected = ingredient;
      _quantity = ingredient.defaultQuantity;
      _expiry = dateOnly(
        DateTime.now().add(Duration(days: ingredient.shelfLifeDays)),
      );
    });
  }

  void _onNameChanged(String text) {
    final selected = _selected;
    if (selected != null && selected.name != text) {
      setState(() => _selected = null);
    }
  }

  void _reset() {
    setState(() {
      _resetKey++;
      _selected = null;
      _quantity = 0;
      _expiry = null;
      _noteController.clear();
    });
  }

  Future<void> _save() async {
    if (!_canSave) return;
    FocusScope.of(context).unfocus();
    final inv = InventoryScope.read(context);
    final item = InventoryItem(
      id: inv.newId(),
      ingredient: _selected!,
      quantity: _quantity,
      expiryDate: _expiry!,
      addedAt: DateTime.now(),
      note: _noteController.text.trim(),
    );
    inv.addItem(item);

    final goHome = await showSuccessDialog(
      context,
      title: 'เพิ่มวัตถุดิบสำเร็จ',
      subtitle: 'บันทึกลงคลังวัตถุดิบเรียบร้อยแล้ว',
      primaryLabel: 'ดูในคลังวัตถุดิบ',
      secondaryLabel: 'เพิ่มอีกรายการ',
      children: [ItemSummaryTile(item: item)],
    );
    if (!mounted) return;
    if (goHome == true) {
      Navigator.of(context).pop();
    } else {
      _reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final helper = selected == null
        ? 'เลือกจากรายการ เพื่อให้ระบบกำหนดหน่วยให้อัตโนมัติ'
        : 'ประเภท: ${selected.type.label} • ใช้หน่วย ${selected.unit} อัตโนมัติ';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormSection(
                  label: 'ชื่อวัตถุดิบ',
                  helper: helper,
                  child: IngredientNameField(
                    key: ValueKey('name_$_resetKey'),
                    selected: selected,
                    onSelected: _onSelected,
                    onTextChanged: _onNameChanged,
                  ),
                ),
                const SizedBox(height: 24),
                FormSection(
                  label: 'จำนวน',
                  helper: selected == null
                      ? null
                      : (convertedHint(_quantity, selected.unit) == null
                          ? null
                          : 'แสดงในคลังเป็น ${convertedHint(_quantity, selected.unit)}'),
                  child: QuantityStepper(
                    value: _quantity,
                    step: selected?.step ?? 1,
                    unit: selected?.unit ?? 'หน่วย',
                    enabled: selected != null,
                    onChanged: (v) => setState(() => _quantity = v),
                  ),
                ),
                const SizedBox(height: 24),
                FormSection(
                  label: 'วันหมดอายุ',
                  child: ExpiryDateField(
                    date: _expiry,
                    enabled: selected != null,
                    onChanged: (d) => setState(() => _expiry = d),
                  ),
                ),
                const SizedBox(height: 24),
                FormSection(
                  label: 'บันทึกเพิ่มเติม (ไม่บังคับ)',
                  child: TextField(
                    controller: _noteController,
                    style: AppText.field,
                    textInputAction: TextInputAction.done,
                    decoration: appFieldDecoration(hint: 'เช่น ซื้อจากตลาด'),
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
                label: 'ยกเลิก',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              AppPrimaryButton(
                label: 'บันทึกวัตถุดิบ',
                onPressed: _canSave ? _save : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
