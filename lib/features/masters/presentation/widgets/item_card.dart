import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/masters_provider.dart';

/// Dashboard-aligned Inventory Item card preserving 100% of web fields:
/// SL. No, Action, Item Name, SKU/Code, HSN/SAC, Category, Unit, Sale Price, Purchase Price, Tax Rate, Stock Status
class ItemCard extends StatelessWidget {
  final ItemModel item;

  const ItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: item.slNo,
      primaryCode: item.sku,
      statusText: item.status,
      statusColor: item.statusColor,
      extraBadgeText: 'GST ${item.taxRate}',
      extraBadgeColor: ColorManager.primaryGreen,
      title: item.name,
      subtitle: 'HSN ${item.hsn} • ${item.category} • ${item.stock}',
      amountLabel: 'Sale Price / ${item.unit}',
      amountValue: item.salePrice,
      amountColor: ColorManager.primaryGreen,
      expandedFields: [
        CardMetaField(label: 'SKU / Code', value: item.sku, isBold: true),
        CardMetaField(label: 'HSN / SAC', value: item.hsn),
        CardMetaField(label: 'Category', value: item.category),
        CardMetaField(label: 'Current Stock', value: '${item.stock} (${item.unit})', isBold: true),
        CardMetaField(label: 'Purchase Price', value: item.purchasePrice),
        CardMetaField(label: 'Sale Price', value: item.salePrice, isBold: true, valueColor: ColorManager.primaryGreen),
        CardMetaField(label: 'Tax Rate', value: item.taxRate),
      ],
    );
  }
}
