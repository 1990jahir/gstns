import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/gst_models.dart';
import '../../domain/repositories/gst_repository.dart';

export '../../data/models/gst_models.dart';
export 'gstr1_provider.dart';

final gstRepositoryProvider = Provider((ref) => GstRepository());

final gstr3bSectionsProvider = Provider<List<Gstr3bSummarySectionModel>>((ref) {
  return const [
    Gstr3bSummarySectionModel(
      title: '3.1 Details of Outward Supplies & RCM',
      items: [
        {'label': 'Total Taxable Value', 'val': '₹ 5,14,601.69'},
        {'label': 'Integrated Tax (IGST)', 'val': '₹ 45,200.00'},
        {'label': 'Central Tax (CGST)', 'val': '₹ 23,714.15'},
        {'label': 'State Tax (SGST)', 'val': '₹ 23,714.15'},
      ],
    ),
    Gstr3bSummarySectionModel(
      title: '4. Eligible Input Tax Credit (ITC)',
      items: [
        {'label': 'ITC on Import of Goods', 'val': '₹ 0.00'},
        {'label': 'ITC from Registered Suppliers (2B)', 'val': '₹ 58,498.31'},
        {'label': 'Ineligible ITC (Sec 17(5))', 'val': '₹ 0.00'},
      ],
    ),
  ];
});

final gstr2bReconcileItemsProvider = Provider<List<Gstr2bReconcileItemModel>>((ref) {
  return [
    const Gstr2bReconcileItemModel(
      supplier: 'ABB India Limited',
      invoiceNo: 'ABB/2026/0491',
      date: '23 Oct 2026',
      booksTax: '₹ 28,067.00',
      portalTax: '₹ 28,067.00',
      status: 'Matched',
      statusColor: ColorManager.dashboardGreen,
      discrepancy: 'None - Perfect Match',
    ),
    Gstr2bReconcileItemModel(
      supplier: 'Schneider Electric India',
      invoiceNo: 'SE/99120',
      date: '17 Oct 2026',
      booksTax: '₹ 15,300.00',
      portalTax: '₹ 12,960.00',
      status: 'Mismatch',
      statusColor: Colors.redAccent,
      discrepancy: 'Tax rate difference in GSTR-1 by vendor (18% vs 12%)',
    ),
    Gstr2bReconcileItemModel(
      supplier: 'Siemens Healthcare Pvt Ltd',
      invoiceNo: 'SIEM/9941',
      date: '19 Oct 2026',
      booksTax: '₹ 14,033.00',
      portalTax: '₹ 0.00',
      status: 'Missing in 2B',
      statusColor: Colors.orange,
      discrepancy: 'Vendor has not filed GSTR-1 for October 2026',
    ),
  ];
});

final reconcileFilterProvider = StateProvider<String>((ref) => 'All');

final filteredGstr2bItemsProvider = Provider<List<Gstr2bReconcileItemModel>>((ref) {
  final filter = ref.watch(reconcileFilterProvider);
  final items = ref.watch(gstr2bReconcileItemsProvider);
  if (filter == 'All') return items;
  return items.where((it) => it.status == filter).toList();
});
