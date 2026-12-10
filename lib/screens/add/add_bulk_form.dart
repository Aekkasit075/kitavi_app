import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_constants.dart';
import '../../core/app_decorations.dart';
import '../../core/app_text.dart';
import '../../models/ingredient.dart';
import '../../models/inventory_item.dart';
import '../../state/inventory_controller.dart';
import '../../widgets/app_button.dart';
import '../../widgets/expiry_date_field.dart';
import '../../widgets/ingredient_name_field.dart';
import '../../widgets/item_summary_tile.dart';
import '../../widgets/success_dialog.dart';

/// ข้อมูลหนึ่งแถวในโหมดหลายรายการ
class _BulkRow {
  _BulkRow() : key = UniqueKey();

  final Key key;
  final TextEditingController qtyController = TextEditingController();
  CatalogIngredient? ingredient;
  String nameText = '';
  double? quantity;
  DateTime? expiry;

  bool get isEmpty =>
      nameText.trim().isEmpty &&
      ingredient == null &&
      (quantity == null || quantity == 0) &&
      expiry == null;

  bool get isComplete =>
      ingredient != null && (quantity ?? 0) > 0 && expiry != null;

  void dispose() => qtyController.dispose();
}

/// โหมดเพิ่มหลายรายการพร้อมกัน: เริ่มด้วยแถวว่าง 3 แถว กรอกครบแล้วบันทึกทั้งหมดครั้งเดียว
class AddBulkForm extends StatefulWidget {
  const AddBulkForm({super.key});

  @override
  State<AddBulkForm> createState() => _AddBulkFormState();
}

class _AddBulkFormState extends State<AddBulkForm> {
  List<_BulkRow> _rows = [_BulkRow(), _BulkRow(), _BulkRow()];
  bool _submitted = false;

  int get _completeCount => _rows.where((r) => r.isComplete).length;
  int get _partialCount =>
      _rows.where((r) => !r.isEmpty && !r.isComplete).length;

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _disposeLater(List<_BulkRow> rows) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final r in rows) {
        r.dispose();
      }
    });
  }

  void _select(_BulkRow row, CatalogIngredient ingredient) {
    setState(() {
      row.ingredient = ingredient;
      row.nameText = ingredient.name;
      row.quantity = ingredient.defaultQuantity;
      row.qtyController.text = formatQuantity(ingredient.defaultQuantity);
      row.expiry = dateOnly(
        DateTime.now().add(Duration(days: ingredient.shelfLifeDays)),
      );
    });
  }

  void _nameChanged(_BulkRow row, String text) {
    setState(() {
      row.nameText = text;
      if (row.ingredient != null && row.ingredient!.name != text) {
        row.ingredient = null;
      }
    });
  }

  void _removeRow(_BulkRow row) {
    setState(() {
      _rows.remove(row);
      if (_rows.isEmpty) _rows.add(_BulkRow());
    });
    _disposeLater([row]);
  }

  void _reset() {
    final old = _rows;
    setState(() {
      _rows = [_BulkRow(), _BulkRow(), _BulkRow()];
      _submitted = false;
    });
    _disposeLater(old);
  }

  Future<void> _save() async {
    if (_partialCount > 0) {
      setState(() => _submitted = true);
      return;
    }
    final ready = _rows.where((r) => r.isComplete).toList();
    if (ready.isEmpty) return;

    FocusScope.of(context).unfocus();
    final inv = InventoryScope.read(context);
    final items = [
      for (final r in ready)
        InventoryItem(
          id: inv.newId(),
          ingredient: r.ingredient!,
          quantity: r.quantity!,
          expiryDate: r.expiry!,
          addedAt: DateTime.now(),
        ),
    ];
    inv.addItems(items);

    final goHome = await showSuccessDialog(
      context,
      title: 'เพิ่มวัตถุดิบสำเร็จ ${items.length} รายการ',
      subtitle: 'บันทึกลงคลังวัตถุดิบเรียบร้อยแล้ว',
      primaryLabel: 'ดูในคลังวัตถุดิบ',
      secondaryLabel: 'เพิ่มอีกรายการ',
      children: [for (final i in items) ItemSummaryTile(item: i)],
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
    final complete = _completeCount;
    final partial = _partialCount;
    final allEmpty = _rows.every((r) => r.isEmpty);
    final showErrors = _submitted;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showErrors && partial > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.errorBackground,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 22,
                          color: AppColors.expired,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'กรอกข้อมูลไม่ครบ $partial รายการ กรุณาตรวจสอบก่อนบันทึก',
                            style: AppText.error.copyWith(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (allEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.field,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 22,
                          color: AppColors.expiringSoon,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'เพิ่มได้ทีละหลายรายการ แล้วบันทึกพร้อมกัน',
                            style: AppText.small,
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final row in _rows)
                  _BulkRowCard(
                    key: row.key,
                    row: row,
                    showErrors: showErrors,
                    onSelected: (i) => _select(row, i),
                    onNameChanged: (t) => _nameChanged(row, t),
                    onQuantityChanged: (t) =>
                        setState(() => row.quantity = double.tryParse(t)),
                    onExpiryChanged: (d) => setState(() => row.expiry = d),
                    onRemove: () => _removeRow(row),
                  ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => setState(() => _rows.add(_BulkRow())),
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.fieldBorder, width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_rounded, size: 24, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'เพิ่มแถวใหม่',
                          style: AppText.body.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          decoration: const BoxDecoration(
            color: AppColors.navBackground,
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showErrors && partial > 0)
                Text(
                  'ต้องแก้ไข $partial รายการ',
                  style: AppText.error.copyWith(fontSize: 14, fontWeight: FontWeight.w800),
                )
              else
                Text.rich(
                  TextSpan(
                    text: 'พร้อมบันทึก ',
                    style: AppText.bodyMuted,
                    children: [
                      TextSpan(
                        text: '$complete รายการ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              AppPrimaryButton(
                label: 'บันทึกทั้งหมด ($complete)',
                onPressed: (complete > 0 || partial > 0) ? _save : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BulkRowCard extends StatelessWidget {
  const _BulkRowCard({
    super.key,
    required this.row,
    required this.showErrors,
    required this.onSelected,
    required this.onNameChanged,
    required this.onQuantityChanged,
    required this.onExpiryChanged,
    required this.onRemove,
  });

  final _BulkRow row;
  final bool showErrors;
  final ValueChanged<CatalogIngredient> onSelected;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onQuantityChanged;
  final ValueChanged<DateTime> onExpiryChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ingredient = row.ingredient;
    final checking = showErrors && !row.isEmpty;
    final nameError = checking && ingredient == null;
    final qtyError = checking && ingredient != null && (row.quantity ?? 0) <= 0;
    final dateError = checking && ingredient != null && row.expiry == null;

    String? message;
    if (nameError) {
      message = 'กรุณาเลือกวัตถุดิบจากรายการ';
    } else if (qtyError) {
      message = 'กรุณาใส่จำนวน';
    } else if (dateError) {
      message = 'กรุณาเลือกวันหมดอายุ';
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: IngredientNameField(
                  selected: ingredient,
                  hasError: nameError,
                  onSelected: onSelected,
                  onTextChanged: onNameChanged,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'ลบแถวนี้',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 22,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Opacity(
                  opacity: ingredient == null ? 0.55 : 1,
                  child: TextField(
                    controller: row.qtyController,
                    enabled: ingredient != null,
                    textAlign: TextAlign.center,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    style: AppText.field.copyWith(fontWeight: FontWeight.w800),
                    onChanged: onQuantityChanged,
                    decoration: appFieldDecoration(
                      hint: 'จำนวน',
                      hasError: qtyError,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ingredient == null
                        ? AppColors.chipInactive
                        : AppColors.freshTint,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Text(
                    ingredient?.unit ?? 'หน่วย',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: ingredient == null
                          ? AppColors.textMuted
                          : AppColors.freshText,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: ExpiryDateField(
                  compact: true,
                  enabled: ingredient != null,
                  hasError: dateError,
                  date: row.expiry,
                  onChanged: onExpiryChanged,
                ),
              ),
            ],
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(left: 6, top: 8),
              child: Text(message, style: AppText.error),
            ),
        ],
      ),
    );
  }
}
