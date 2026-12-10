import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_decorations.dart';
import '../core/app_text.dart';
import '../models/ingredient.dart';
import '../state/inventory_controller.dart';
import 'app_button.dart';
import 'ingredient_icon.dart';

/// ตัวเลือกใน dropdown: วัตถุดิบที่มีในฐานข้อมูล หรือ "เพิ่มเป็นวัตถุดิบใหม่"
class NameOption {
  const NameOption.existing(CatalogIngredient i)
      : ingredient = i,
        newName = null;
  const NameOption.create(String n)
      : ingredient = null,
        newName = n;

  final CatalogIngredient? ingredient;
  final String? newName;

  String get label => ingredient?.name ?? newName!;
}

/// ช่องพิมพ์ชื่อวัตถุดิบ + dropdown เลือกจากฐานข้อมูล
/// - เลือกจากรายการ → เรียก onSelected(วัตถุดิบ)
/// - พิมพ์ชื่อที่ไม่มี → แถวสุดท้าย "เพิ่ม “...” เป็นวัตถุดิบใหม่" ให้เลือกประเภทแล้วเพิ่มเข้าฐานข้อมูล
/// - พิมพ์แก้หลังเลือกแล้ว → เรียก onTextChanged เพื่อให้หน้าที่ใช้ล้างค่าที่เลือก
class IngredientNameField extends StatefulWidget {
  const IngredientNameField({
    super.key,
    required this.onSelected,
    required this.onTextChanged,
    this.initialText = '',
    this.selected,
    this.hasError = false,
    this.enabled = true,
    this.hint = 'ค้นหาหรือพิมพ์ชื่อวัตถุดิบ',
  });

  final ValueChanged<CatalogIngredient> onSelected;
  final ValueChanged<String> onTextChanged;
  final String initialText;
  final CatalogIngredient? selected;
  final bool hasError;
  final bool enabled;
  final String hint;

  @override
  State<IngredientNameField> createState() => _IngredientNameFieldState();
}

class _IngredientNameFieldState extends State<IngredientNameField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<NameOption> _options(TextEditingValue value) {
    final q = value.text.trim();
    if (q.isEmpty) return const <NameOption>[];
    final catalog = InventoryScope.read(context).catalog;
    final list = <NameOption>[
      for (final c in catalog)
        if (c.name.contains(q)) NameOption.existing(c),
    ];
    final hasExact = catalog.any((c) => c.name == q);
    if (!hasExact) list.add(NameOption.create(q));
    return list;
  }

  void _handleSelected(NameOption option) {
    final ingredient = option.ingredient;
    if (ingredient != null) {
      widget.onSelected(ingredient);
      _focus.unfocus();
    } else {
      _createNew(option.newName!);
    }
  }

  Future<void> _createNew(String name) async {
    final type = await showDialog<UnitType>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('“$name” เป็นวัตถุดิบประเภทไหน?', style: AppText.sectionTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in UnitType.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppOutlineButton(
                  label: '${t.label} (${t.defaultUnit})',
                  onPressed: () => Navigator.of(ctx).pop(t),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ยกเลิก', style: TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
    if (type == null || !mounted) return;
    final created = InventoryScope.read(context).createIngredient(name, type);
    _controller.text = created.name;
    widget.onSelected(created);
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.enabled ? 1 : 0.55,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return RawAutocomplete<NameOption>(
            textEditingController: _controller,
            focusNode: _focus,
            displayStringForOption: (o) => o.label,
            optionsBuilder: _options,
            onSelected: _handleSelected,
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
              return TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: widget.enabled,
                style: AppText.field,
                onChanged: widget.onTextChanged,
                decoration: appFieldDecoration(
                  hint: widget.hint,
                  hasError: widget.hasError,
                  prefixIcon: widget.selected != null
                      ? Padding(
                          padding: const EdgeInsets.all(10),
                          child: IngredientIcon(
                            ingredient: widget.selected!,
                            size: 28,
                          ),
                        )
                      : const Icon(
                          Icons.search_rounded,
                          size: 24,
                          color: AppColors.textMuted,
                        ),
                  suffixIcon: widget.selected != null
                      ? const Icon(
                          Icons.check_circle_rounded,
                          size: 24,
                          color: AppColors.primary,
                        )
                      : null,
                ),
              );
            },
            optionsViewBuilder: (context, onSelected, options) {
              final list = options.toList();
              return Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Material(
                    elevation: 8,
                    shadowColor: const Color(0x40526B4D),
                    color: Colors.white,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: const BorderSide(color: AppColors.cardBorder),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: width,
                        maxWidth: width,
                        maxHeight: 300,
                      ),
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                          color: Color(0xFFF0E8D2),
                        ),
                        itemBuilder: (context, i) {
                          final option = list[i];
                          return InkWell(
                            onTap: () => onSelected(option),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: option.ingredient != null
                                  ? _ExistingRow(ingredient: option.ingredient!)
                                  : _CreateRow(name: option.newName!),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ExistingRow extends StatelessWidget {
  const _ExistingRow({required this.ingredient});

  final CatalogIngredient ingredient;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IngredientIcon(ingredient: ingredient, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            ingredient.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.chipInactive,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            ingredient.type.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.chipText,
            ),
          ),
        ),
      ],
    );
  }
}

class _CreateRow extends StatelessWidget {
  const _CreateRow({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 28,
          height: 28,
          child: Icon(Icons.add_rounded, size: 24, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'เพิ่ม “$name” เป็นวัตถุดิบใหม่',
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
