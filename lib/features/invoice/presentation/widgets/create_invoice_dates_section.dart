import 'package:flutter/material.dart';
import '../../../../core/widgets/global_input_field.dart';
import '../../data/models/invoice_draft_models.dart';
import 'invoice_form_widgets.dart';

/// Invoice No., Invoice Date, Due Date & Tax Type (Exclude/Include Tax) section matching web Row 3.
class CreateInvoiceDatesSection extends StatelessWidget {
  final TextEditingController invoiceNoController;
  final TextEditingController invoiceDateController;
  final TextEditingController dueDateController;
  final TextEditingController poNumberController;
  final InvoiceTaxType taxType;
  final String paymentTerms;
  final ValueChanged<InvoiceTaxType> onTaxTypeChanged;
  final ValueChanged<String> onPaymentTermsChanged;
  final VoidCallback onInvoiceNoChanged;
  final VoidCallback onInvoiceDatePicked;
  final VoidCallback onDatePicked;

  static const List<String> _termsList = [
    'Due on Receipt',
    'Net 7 Days',
    'Net 15 Days',
    'Net 30 Days',
    'Net 45 Days',
  ];

  const CreateInvoiceDatesSection({
    super.key,
    required this.invoiceNoController,
    required this.invoiceDateController,
    required this.dueDateController,
    required this.poNumberController,
    required this.taxType,
    required this.paymentTerms,
    required this.onTaxTypeChanged,
    required this.onPaymentTermsChanged,
    required this.onInvoiceNoChanged,
    required this.onInvoiceDatePicked,
    required this.onDatePicked,
  });

  @override
  Widget build(BuildContext context) {
    return InvoiceSectionCard(
      title: 'Invoice No., Dates & Tax Type',
      subtitle: 'Series number, dates & Exclude/Include Tax mode',
      icon: Icons.event_note_rounded,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GlobalInputField(
                controller: invoiceNoController,
                label: 'Invoice No. *',
                hintText: 'URP/2026-27/7',
                prefixIcon: Icons.tag_rounded,
                onChanged: (_) => onInvoiceNoChanged(),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InvoiceDropdownField(
                label: 'Tax Type *',
                value: taxType.label,
                items: const ['Exclude Tax', 'Include Tax'],
                prefixIcon: Icons.receipt_long_outlined,
                onChanged: (v) {
                  if (v != null) onTaxTypeChanged(InvoiceTaxTypeX.fromLabel(v));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InvoiceDateField(
                label: 'Invoice Date *',
                controller: invoiceDateController,
                onDatePicked: (_) => onInvoiceDatePicked(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InvoiceDateField(
                label: 'Due Date *',
                controller: dueDateController,
                onDatePicked: (_) => onDatePicked(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InvoiceDropdownField(
                label: 'Payment Terms',
                value: paymentTerms,
                items: _termsList,
                prefixIcon: Icons.schedule_rounded,
                onChanged: (v) {
                  if (v != null) onPaymentTermsChanged(v);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GlobalInputField(
                controller: poNumberController,
                label: 'Buyer PO / Ref No.',
                hintText: 'Optional PO #',
                prefixIcon: Icons.assignment_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
