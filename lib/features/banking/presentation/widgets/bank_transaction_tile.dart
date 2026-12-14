import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/banking_provider.dart';

/// Dashboard-aligned Bank Transaction card preserving 100% of web fields:
/// SL. No, Action, Date, Account Name, Type, Ref / Cheque No., Party, Debit/Credit Amount, Balance, Status
class BankTransactionTile extends StatelessWidget {
  final BankTransactionModel transaction;

  const BankTransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final amountColor = transaction.isCredit ? ColorManager.primaryGreen : Colors.redAccent;

    return ExpandableFintechCard(
      slNo: transaction.slNo,
      primaryCode: transaction.ref,
      dateText: transaction.date,
      statusText: transaction.status,
      statusColor: ColorManager.primaryGreen,
      extraBadgeText: transaction.mode,
      extraBadgeColor: Colors.blue,
      title: transaction.title,
      subtitle: '${transaction.accountName} • ${transaction.party}',
      amountLabel: transaction.isCredit ? 'Credit (Cr)' : 'Debit (Dr)',
      amountValue: transaction.amount,
      amountColor: amountColor,
      expandedFields: [
        CardMetaField(label: 'Party', value: transaction.party, isBold: true),
        CardMetaField(label: 'Account Name', value: transaction.accountName),
        CardMetaField(label: 'Payment Mode', value: transaction.mode),
        CardMetaField(label: 'Ref / UTR', value: transaction.ref),
        CardMetaField(label: 'Transaction Date', value: transaction.date),
        CardMetaField(label: 'Closing Balance', value: transaction.balance, isBold: true),
      ],
    );
  }
}
