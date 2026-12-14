import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/invoice_models.dart';
import '../../domain/repositories/invoice_repository.dart';

export '../../data/models/invoice_models.dart';

/// Provider for InvoiceRepository singleton instance.
final invoiceRepositoryProvider = Provider((ref) => InvoiceRepository());

class InvoicesNotifier extends StateNotifier<List<InvoiceModel>> {
  InvoicesNotifier()
      : super(
          const [
            InvoiceModel(
              slNo: 1,
              invoiceNo: 'INV-2026-001',
              date: '24/10/2026',
              customerName: 'GE T&D INDIA LIMITED',
              gstin: '05AAACG2115R1ZN',
              ewbNo: 'N/A',
              taxableAmount: '₹ 1,22,881.35',
              totalTax: '₹ 22,118.65',
              invoiceAmount: '₹ 1,45,000.00',
              status: 'Unpaid',
              dueDate: '07/11/2026',
              statusColor: Colors.orange,
            ),
            InvoiceModel(
              slNo: 2,
              invoiceNo: 'INV-2026-002',
              date: '20/10/2026',
              customerName: 'Sharma Enterprises',
              gstin: '07AABCS1429B1Z8',
              ewbNo: 'N/A',
              taxableAmount: '₹ 41,101.69',
              totalTax: '₹ 7,398.31',
              invoiceAmount: '₹ 48,500.00',
              status: 'Paid',
              dueDate: '04/11/2026',
              statusColor: ColorManager.dashboardGreen,
            ),
            InvoiceModel(
              slNo: 3,
              invoiceNo: 'INV-2026-003',
              date: '15/10/2026',
              customerName: 'Bengal Tech Solutions',
              gstin: '19AABCB2231C1ZS',
              ewbNo: 'N/A',
              taxableAmount: '₹ 2,37,288.14',
              totalTax: '₹ 42,711.86',
              invoiceAmount: '₹ 2,80,000.00',
              status: 'Overdue',
              dueDate: '29/10/2026',
              statusColor: Colors.redAccent,
            ),
          ],
        );

  Color _colorForStatus(String status) {
    switch (status) {
      case 'Paid':
      case 'Active':
        return ColorManager.dashboardGreen;
      case 'Cancelled':
        return const Color(0xFFEA580C);
      case 'Deleted':
        return Colors.redAccent;
      case 'Overdue':
        return Colors.redAccent;
      default:
        return Colors.orange;
    }
  }

  void setStatus(String invoiceNo, String newStatus) {
    state = [
      for (final inv in state)
        if (inv.invoiceNo == invoiceNo)
          inv.copyWith(status: newStatus, statusColor: _colorForStatus(newStatus))
        else
          inv,
    ];
  }

  void setBulkStatus(Set<String> invoiceNos, String newStatus) {
    state = [
      for (final inv in state)
        if (invoiceNos.contains(inv.invoiceNo))
          inv.copyWith(status: newStatus, statusColor: _colorForStatus(newStatus))
        else
          inv,
    ];
  }

  Future<void> refresh() async {
    await Future.delayed(const Duration(milliseconds: 450));
  }
}

final invoicesProvider =
    StateNotifierProvider<InvoicesNotifier, List<InvoiceModel>>((ref) {
  return InvoicesNotifier();
});

final invoiceSelectedIdsProvider = StateProvider<Set<String>>((ref) => {});

// Search & Filter Providers for Invoices
final invoiceEntriesPerPageProvider = StateProvider<int>((ref) => 50);
final invoiceStartDateProvider = StateProvider<String>((ref) => '');
final invoiceEndDateProvider = StateProvider<String>((ref) => '');
final invoiceSearchByProvider = StateProvider<String>((ref) => 'Invoice No.');
final invoiceSearchQueryProvider = StateProvider<String>((ref) => '');
final invoiceStatusFilterProvider = StateProvider<String>((ref) => 'All');

final filteredInvoicesProvider = Provider<List<InvoiceModel>>((ref) {
  final invoices = ref.watch(invoicesProvider);
  final query = ref.watch(invoiceSearchQueryProvider).trim().toLowerCase();
  final searchBy = ref.watch(invoiceSearchByProvider);
  final status = ref.watch(invoiceStatusFilterProvider);

  var list = invoices;
  if (status != 'All') {
    list = list.where((i) => i.status == status).toList();
  }

  if (query.isEmpty) return list;

  return list.where((i) {
    if (searchBy == 'Customer Name') {
      return i.customerName.toLowerCase().contains(query);
    } else if (searchBy == 'GSTIN') {
      return i.gstin.toLowerCase().contains(query);
    } else {
      return i.invoiceNo.toLowerCase().contains(query);
    }
  }).toList();
});

// Credit Notes Providers
final creditNotesProvider = Provider<List<CreditNoteModel>>((ref) {
  return const [
    CreditNoteModel(
      slNo: 1,
      creditNoteNo: 'CN-2026-01',
      originalInvoice: 'INV-2026-001',
      partyName: 'GE T&D INDIA LIMITED',
      date: '25/10/2026',
      reason: 'Goods Damaged in Transit',
      amount: '₹ 12,500.00',
      status: 'Issued',
      statusColor: ColorManager.primaryGreen,
    ),
    CreditNoteModel(
      slNo: 2,
      creditNoteNo: 'CN-2026-02',
      originalInvoice: 'INV-2026-003',
      partyName: 'Bengal Tech Solutions',
      date: '22/10/2026',
      reason: 'Rate Difference in Line Items',
      amount: '₹ 5,200.00',
      status: 'Pending',
      statusColor: Colors.orange,
    ),
  ];
});

final creditNoteEntriesPerPageProvider = StateProvider<int>((ref) => 50);
final creditNoteStartDateProvider = StateProvider<String>((ref) => '');
final creditNoteEndDateProvider = StateProvider<String>((ref) => '');
final creditNoteSearchByProvider = StateProvider<String>((ref) => 'Credit Note No.');
final creditNoteSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredCreditNotesProvider = Provider<List<CreditNoteModel>>((ref) {
  final notes = ref.watch(creditNotesProvider);
  final query = ref.watch(creditNoteSearchQueryProvider).trim().toLowerCase();
  final searchBy = ref.watch(creditNoteSearchByProvider);

  if (query.isEmpty) return notes;

  return notes.where((n) {
    if (searchBy == 'Customer Name') {
      return n.partyName.toLowerCase().contains(query);
    } else if (searchBy == 'Invoice No.') {
      return n.originalInvoice.toLowerCase().contains(query);
    } else {
      return n.creditNoteNo.toLowerCase().contains(query);
    }
  }).toList();
});

// Delivery Challans Providers
final deliveryChallansProvider = Provider<List<DeliveryChallanModel>>((ref) {
  return const [
    DeliveryChallanModel(
      slNo: 1,
      challanNo: 'DC-2026-088',
      receiverName: 'Apex Logistics Godown 4',
      date: '26/10/2026',
      vehicleNo: 'WB 26 B 8891',
      goodsType: 'Electrical Switchgears',
      approxValue: '₹ 3,45,000.00',
      status: 'In Transit',
      statusColor: Colors.blue,
    ),
    DeliveryChallanModel(
      slNo: 2,
      challanNo: 'DC-2026-089',
      receiverName: 'Kolkata Metro Project Site',
      date: '24/10/2026',
      vehicleNo: 'WB 19 C 1204',
      goodsType: 'Copper Armoured Cables',
      approxValue: '₹ 1,80,000.00',
      status: 'Delivered',
      statusColor: ColorManager.primaryGreen,
    ),
  ];
});

final challanEntriesPerPageProvider = StateProvider<int>((ref) => 50);
final challanStartDateProvider = StateProvider<String>((ref) => '');
final challanEndDateProvider = StateProvider<String>((ref) => '');
final challanSearchByProvider = StateProvider<String>((ref) => 'Challan No.');
final challanSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredDeliveryChallansProvider = Provider<List<DeliveryChallanModel>>((ref) {
  final challans = ref.watch(deliveryChallansProvider);
  final query = ref.watch(challanSearchQueryProvider).trim().toLowerCase();
  final searchBy = ref.watch(challanSearchByProvider);

  if (query.isEmpty) return challans;

  return challans.where((c) {
    if (searchBy == 'Consignee') {
      return c.receiverName.toLowerCase().contains(query);
    } else if (searchBy == 'Vehicle No.') {
      return c.vehicleNo.toLowerCase().contains(query);
    } else {
      return c.challanNo.toLowerCase().contains(query);
    }
  }).toList();
});
