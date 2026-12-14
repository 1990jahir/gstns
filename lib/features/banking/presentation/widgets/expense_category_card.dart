import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/banking_provider.dart';

/// Dashboard-aligned Expense Category card preserving 100% of web fields:
/// SL. No, Category Name, Description, Status, Action
class ExpenseCategoryCard extends StatelessWidget {
  final ExpenseCategoryModel category;

  const ExpenseCategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: category.slNo,
      primaryCode: 'Category #${category.slNo}',
      statusText: category.status,
      statusColor: ColorManager.primaryGreen,
      title: category.name,
      subtitle: category.description,
      amountLabel: 'Status',
      amountValue: category.isActive ? 'Enabled' : 'Disabled',
      amountColor: ColorManager.primaryGreen,
      expandedFields: [
        CardMetaField(label: 'Category Name', value: category.name, isBold: true),
        CardMetaField(label: 'Status', value: category.status, valueColor: ColorManager.primaryGreen),
        CardMetaField(label: 'Description', value: category.description),
      ],
    );
  }
}
