import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../providers/invoice_provider.dart';

/// Dashboard-aligned Credit Note card preserving 100% of web fields:
/// SL. No, Action, Date, Credit Note No., Original Invoice No., Customer Name, Reason, Credit Amount, Status
class CreditNoteCard extends StatelessWidget {
  final CreditNoteModel creditNote;

  const CreditNoteCard({super.key, required this.creditNote});

  @override
  Widget build(BuildContext context) {
    return ExpandableFintechCard(
      slNo: creditNote.slNo,
      primaryCode: creditNote.creditNoteNo,
      dateText: creditNote.date,
      statusText: creditNote.status,
      statusColor: creditNote.statusColor,
      title: creditNote.partyName,
      subtitle: 'Against ${creditNote.originalInvoice} • ${creditNote.reason}',
      amountLabel: 'Credit Value',
      amountValue: creditNote.amount,
      amountColor: ColorManager.primaryGreen,
      expandedFields: [
        CardMetaField(label: 'Customer Name', value: creditNote.partyName, isBold: true),
        CardMetaField(label: 'Original Invoice No.', value: creditNote.originalInvoice),
        CardMetaField(label: 'Date', value: creditNote.date),
        CardMetaField(label: 'Credit Amount', value: creditNote.amount, isBold: true, valueColor: ColorManager.primaryGreen),
        CardMetaField(label: 'Reason', value: creditNote.reason),
      ],
    );
  }
}
