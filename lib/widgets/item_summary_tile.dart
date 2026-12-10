import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_text.dart';
import '../models/inventory_item.dart';
import 'ingredient_icon.dart';
import 'status_badge.dart';

/// แถวสรุปวัตถุดิบ ใช้ในกล่องแจ้งผลสำเร็จ
class ItemSummaryTile extends StatelessWidget {
  const ItemSummaryTile({super.key, required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          IngredientIcon(ingredient: item.ingredient, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardName,
                ),
                Text(
                  '${item.quantityLabel} • ${item.daysLeftLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.small,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: item.status, fontSize: 12),
        ],
      ),
    );
  }
}
