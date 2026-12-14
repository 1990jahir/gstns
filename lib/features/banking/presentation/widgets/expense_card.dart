import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/banking_provider.dart';

/// Dashboard-aligned Expense Item card preserving 100% of web fields:
/// SL. No, Action, Date, EXP No., Party, Payment, Amount, Due Date, Category, GST Claimable
class ExpenseCard extends StatelessWidget {
  final ExpenseModel expense;

  const ExpenseCard({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: expense.slNo,
      primaryCode: expense.expNo,
      dateText: expense.date,
      statusText: expense.category,
      statusColor: ColorManager.primaryGreen,
      extraBadgeText: expense.gstClaimable ? 'ITC Claimable' : null,
      extraBadgeColor: Colors.teal,
      title: expense.party,
      subtitle: 'Via ${expense.paymentMode} • Due ${expense.dueDate}',
      amountLabel: 'Amount',
      amountValue: expense.amount,
      amountColor: Colors.redAccent,
      expandedFields: [
        CardMetaField(label: 'Party', value: expense.party, isBold: true),
        CardMetaField(label: 'Category', value: expense.category),
        CardMetaField(label: 'Payment Mode', value: expense.paymentMode),
        CardMetaField(label: 'Date', value: expense.date),
        CardMetaField(label: 'Due Date', value: expense.dueDate, isBold: true),
        CardMetaField(
          label: 'GST ITC Status',
          value: expense.gstClaimable ? 'Eligible for ITC' : 'Non-GST / Exempt',
          valueColor: expense.gstClaimable ? ColorManager.primaryGreen : null,
        ),
      ],
    );
  }
}
