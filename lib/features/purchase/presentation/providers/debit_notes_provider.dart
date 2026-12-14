import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/purchase_models.dart';

/// Sample Debit Notes matching every column & realistic dataset from gstsof.com/user/debit-notes/list.
const List<DebitNoteModel> _initialDebitNotes = [
  DebitNoteModel(
    slNo: 1,
    status: 'Active',
    statusColor: ColorManager.dashboardGreen,
    billRef: 'URP/2026-27/3',
    invoiceDate: '26/10/2026',
    invoiceAmount: '₹ 26,600.00',
    date: '20/11/2026',
    debitNoteNo: 'GE /2026-27/1',
    ewbNo: 'N/A',
    vendor: 'DEBNATH COMPANY',
    vendorGstin: 'URP',
    taxableAmount: '₹ 26,600.00',
    amount: '₹ 26,600.00',
    reason: '01 - Purchase Return / Rejection',
  ),
  DebitNoteModel(
    slNo: 2,
    status: 'Active',
    statusColor: ColorManager.dashboardGreen,
    billRef: 'URP/2026-27/4',
    invoiceDate: '10/11/2026',
    invoiceAmount: '₹ 20,400.00',
    date: '13/11/2026',
    debitNoteNo: 'GE /2026-27/4',
    ewbNo: 'N/A',
    vendor: 'MR SARKAR',
    vendorGstin: 'URP',
    taxableAmount: '₹ 13,300.00',
    amount: '₹ 20,400.00',
    reason: '02 - Rate Difference / Price Reduction',
  ),
  DebitNoteModel(
    slNo: 3,
    status: 'Active',
    statusColor: ColorManager.dashboardGreen,
    billRef: 'URP/2026-27/2',
    invoiceDate: '03/11/2026',
    invoiceAmount: '₹ 24,026.40',
    date: '06/11/2026',
    debitNoteNo: 'GE /2026-27/2',
    ewbNo: 'N/A',
    vendor: 'DEBNATH COMPANY',
    vendorGstin: 'URP',
    taxableAmount: '₹ 14,000.00',
    amount: '₹ 24,026.40',
    reason: '03 - Short Supply / Damaged Material',
  ),
  DebitNoteModel(
    slNo: 4,
    status: 'Active',
    statusColor: ColorManager.dashboardGreen,
    billRef: 'VINV/2026/0109',
    invoiceDate: '03/06/2026',
    invoiceAmount: '₹ 2,81,668.80',
    date: '06/06/2026',
    debitNoteNo: 'GE /2026-27/9',
    ewbNo: 'N/A',
    vendor: 'MUMBAI COMPONENTS',
    vendorGstin: '27ZZVTS1333J1ZV',
    taxableAmount: '₹ 7,182.00',
    amount: '₹ 2,81,668.80',
    reason: '01 - Purchase Return / Rejection',
  ),
  DebitNoteModel(
    slNo: 5,
    status: 'Active',
    statusColor: ColorManager.dashboardGreen,
    billRef: 'URP/2026-27/6',
    invoiceDate: '28/05/2026',
    invoiceAmount: '₹ 7,680.00',
    date: '31/05/2026',
    debitNoteNo: 'GE /2026-27/8',
    ewbNo: 'N/A',
    vendor: 'LOCAL SUPPLIER TWO',
    vendorGstin: 'URP',
    taxableAmount: '₹ 8,400.00',
    amount: '₹ 7,680.00',
    reason: '04 - Other Adjustment',
  ),
];

/// StateNotifier managing Debit Notes CRUD, status transitions (Active/Cancelled/Deleted), and bulk ops.
class DebitNotesNotifier extends StateNotifier<List<DebitNoteModel>> {
  DebitNotesNotifier() : super(_initialDebitNotes);

  List<DebitNoteModel> _reIndex(List<DebitNoteModel> list) {
    return [
      for (int i = 0; i < list.length; i++) list[i].copyWith(slNo: i + 1),
    ];
  }

  Color _colorForStatus(String status) {
    switch (status) {
      case 'Cancelled':
        return const Color(0xFFEA580C);
      case 'Deleted':
        return Colors.redAccent;
      default:
        return ColorManager.dashboardGreen;
    }
  }

  void addDebitNote(DebitNoteModel note) {
    state = _reIndex([note.copyWith(statusColor: _colorForStatus(note.status)), ...state]);
  }

  void updateDebitNote(String originalDebitNoteNo, DebitNoteModel updated) {
    state = [
      for (final n in state)
        if (n.debitNoteNo == originalDebitNoteNo)
          updated.copyWith(slNo: n.slNo, statusColor: _colorForStatus(updated.status))
        else
          n,
    ];
  }

  void setStatus(String debitNoteNo, String newStatus) {
    state = [
      for (final n in state)
        if (n.debitNoteNo == debitNoteNo)
          n.copyWith(status: newStatus, statusColor: _colorForStatus(newStatus))
        else
          n,
    ];
  }

  void setBulkStatus(Set<String> debitNoteNos, String newStatus) {
    state = [
      for (final n in state)
        if (debitNoteNos.contains(n.debitNoteNo))
          n.copyWith(status: newStatus, statusColor: _colorForStatus(newStatus))
        else
          n,
    ];
  }

  Future<void> refresh() async {
    await Future.delayed(const Duration(milliseconds: 450));
  }
}

final debitNotesNotifierProvider =
    StateNotifierProvider<DebitNotesNotifier, List<DebitNoteModel>>((ref) {
  return DebitNotesNotifier();
});

// Filter, Search, Sort & Selection Providers matching web Manage Debit Note toolbar
final debitNoteStatusFilterProvider = StateProvider<String>((ref) => 'All');
final debitNoteEntriesPerPageProvider = StateProvider<int>((ref) => 50);
final debitNoteStartDateProvider = StateProvider<String>((ref) => '');
final debitNoteEndDateProvider = StateProvider<String>((ref) => '');
final debitNoteSearchByProvider = StateProvider<String>((ref) => 'Invoice No.');
final debitNoteSearchQueryProvider = StateProvider<String>((ref) => '');
final debitNoteSortFieldProvider = StateProvider<String>((ref) => 'Sl No');
final debitNoteSortAscendingProvider = StateProvider<bool>((ref) => true);
final debitNoteSelectedIdsProvider = StateProvider<Set<String>>((ref) => {});

/// Status tab counts (`All`, `Active`, `Cancelled`, `Deleted`).
class DebitNoteCounts {
  final int all;
  final int active;
  final int cancelled;
  final int deleted;

  const DebitNoteCounts({
    required this.all,
    required this.active,
    required this.cancelled,
    required this.deleted,
  });
}

final debitNoteCountsProvider = Provider<DebitNoteCounts>((ref) {
  final notes = ref.watch(debitNotesNotifierProvider);
  int active = 0;
  int cancelled = 0;
  int deleted = 0;
  for (final n in notes) {
    if (n.status == 'Active') active++;
    if (n.status == 'Cancelled') cancelled++;
    if (n.status == 'Deleted') deleted++;
  }
  return DebitNoteCounts(
    all: notes.length,
    active: active,
    cancelled: cancelled,
    deleted: deleted,
  );
});

/// Live KPI summary calculated directly from Debit Notes list.
class DebitNotesSummary {
  final String totalFormatted;
  final String activeFormatted;
  final String inactiveFormatted;
  final double activeRatio;
  final double inactiveRatio;

  const DebitNotesSummary({
    required this.totalFormatted,
    required this.activeFormatted,
    required this.inactiveFormatted,
    required this.activeRatio,
    required this.inactiveRatio,
  });
}

double _parseAmount(String formatted) {
  return double.tryParse(formatted.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
}

DateTime? _parseDdMmYyyy(String text) {
  final parts = text.trim().split('/');
  if (parts.length != 3) return null;
  final d = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final y = int.tryParse(parts[2]);
  if (d == null || m == null || y == null) return null;
  return DateTime(y, m, d);
}

final debitNotesSummaryProvider = Provider<DebitNotesSummary>((ref) {
  final notes = ref.watch(debitNotesNotifierProvider);
  double activeSum = 0;
  double inactiveSum = 0;
  for (final n in notes) {
    final amt = _parseAmount(n.amount);
    if (n.status == 'Active') {
      activeSum += amt;
    } else {
      inactiveSum += amt;
    }
  }
  final total = activeSum + inactiveSum;
  return DebitNotesSummary(
    totalFormatted: formatInr(total),
    activeFormatted: formatInr(activeSum),
    inactiveFormatted: formatInr(inactiveSum),
    activeRatio: total > 0 ? (activeSum / total).clamp(0.05, 1.0) : 0.0,
    inactiveRatio: total > 0 ? (inactiveSum / total).clamp(0.0, 1.0) : 0.0,
  );
});

final filteredDebitNotesProvider = Provider<List<DebitNoteModel>>((ref) {
  final notes = ref.watch(debitNotesNotifierProvider);
  final status = ref.watch(debitNoteStatusFilterProvider);
  final query = ref.watch(debitNoteSearchQueryProvider).trim().toLowerCase();
  final searchBy = ref.watch(debitNoteSearchByProvider);
  final startDateStr = ref.watch(debitNoteStartDateProvider).trim();
  final endDateStr = ref.watch(debitNoteEndDateProvider).trim();
  final sortField = ref.watch(debitNoteSortFieldProvider);
  final sortAsc = ref.watch(debitNoteSortAscendingProvider);
  final limit = ref.watch(debitNoteEntriesPerPageProvider);

  final startDate = startDateStr.isNotEmpty ? _parseDdMmYyyy(startDateStr) : null;
  final endDate = endDateStr.isNotEmpty ? _parseDdMmYyyy(endDateStr) : null;

  var list = notes.where((n) {
    if (status != 'All' && n.status != status) return false;

    if (startDate != null || endDate != null) {
      final noteDate = _parseDdMmYyyy(n.date);
      if (noteDate != null) {
        if (startDate != null && noteDate.isBefore(startDate)) return false;
        if (endDate != null && noteDate.isAfter(endDate)) return false;
      }
    }

    if (query.isEmpty) return true;
    switch (searchBy) {
      case 'Debit Note No.':
        return n.debitNoteNo.toLowerCase().contains(query);
      case 'Company Name':
        return n.vendor.toLowerCase().contains(query);
      case 'Vendor GSTIN':
        return n.vendorGstin.toLowerCase().contains(query);
      case 'EWB No.':
        return n.ewbNo.toLowerCase().contains(query);
      default: // Invoice No.
        return n.billRef.toLowerCase().contains(query);
    }
  }).toList();

  list.sort((a, b) {
    int cmp;
    switch (sortField) {
      case 'Invoice No.':
        cmp = a.billRef.compareTo(b.billRef);
        break;
      case 'Invoice Date':
        cmp = (_parseDdMmYyyy(a.invoiceDate) ?? DateTime(2000))
            .compareTo(_parseDdMmYyyy(b.invoiceDate) ?? DateTime(2000));
        break;
      case 'Invoice Amount':
        cmp = _parseAmount(a.invoiceAmount).compareTo(_parseAmount(b.invoiceAmount));
        break;
      case 'Debit Note Date':
        cmp = (_parseDdMmYyyy(a.date) ?? DateTime(2000))
            .compareTo(_parseDdMmYyyy(b.date) ?? DateTime(2000));
        break;
      case 'Debit Note No.':
        cmp = a.debitNoteNo.compareTo(b.debitNoteNo);
        break;
      case 'Company Name':
        cmp = a.vendor.compareTo(b.vendor);
        break;
      case 'Taxable Amount':
        cmp = _parseAmount(a.taxableAmount).compareTo(_parseAmount(b.taxableAmount));
        break;
      default:
        cmp = a.slNo.compareTo(b.slNo);
    }
    return sortAsc ? cmp : -cmp;
  });

  if (list.length > limit) {
    list = list.sublist(0, limit);
  }
  return list;
});
