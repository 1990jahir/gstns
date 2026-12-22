import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../customer/presentation/providers/customer_provider.dart';
import '../../../invoice/presentation/providers/invoice_provider.dart';
import '../../../masters/presentation/providers/masters_provider.dart';
import '../../../purchase/presentation/providers/purchase_provider.dart';

class _SearchEntry {
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final String route;

  const _SearchEntry({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.route,
  });
}

/// Global quick-search modal launched from the Dashboard header Search button.
/// Searches across modules, invoices, customers, vendors, and inventory items.
class DashboardSearchSheet extends ConsumerStatefulWidget {
  const DashboardSearchSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DashboardSearchSheet(),
    );
  }

  @override
  ConsumerState<DashboardSearchSheet> createState() =>
      _DashboardSearchSheetState();
}

class _DashboardSearchSheetState extends ConsumerState<DashboardSearchSheet> {
  final TextEditingController _queryController = TextEditingController();
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Modules',
    'Invoices',
    'Parties',
    'Items',
  ];

  static const List<_SearchEntry> _moduleEntries = [
    _SearchEntry(
      title: 'Create Tax Invoice',
      subtitle: 'Sales • New B2B / B2C tax invoice',
      category: 'Modules',
      icon: Icons.add_circle_outline_rounded,
      route: AppRouter.createInvoice,
    ),
    _SearchEntry(
      title: 'Manage Invoices',
      subtitle: 'Sales • View & export all tax invoices',
      category: 'Modules',
      icon: Icons.receipt_long_outlined,
      route: AppRouter.invoices,
    ),
    _SearchEntry(
      title: 'Purchase Invoices',
      subtitle: 'Purchase • Inward bills & ITC tracking',
      category: 'Modules',
      icon: Icons.shopping_bag_outlined,
      route: AppRouter.purchaseInvoices,
    ),
    _SearchEntry(
      title: 'Manage Debit Notes',
      subtitle: 'Purchase • Debit note register',
      category: 'Modules',
      icon: Icons.assignment_return_outlined,
      route: AppRouter.debitNotes,
    ),
    _SearchEntry(
      title: 'Credit Notes / Return',
      subtitle: 'Sales • Credit note register',
      category: 'Modules',
      icon: Icons.note_alt_outlined,
      route: AppRouter.creditNotes,
    ),
    _SearchEntry(
      title: 'Manage E-Way Bills',
      subtitle: 'Logistics • Outward & inward EWB',
      category: 'Modules',
      icon: Icons.local_shipping_outlined,
      route: AppRouter.ewayBills,
    ),
    _SearchEntry(
      title: 'GSTR-1 Filing',
      subtitle: 'GST Filing • Prepare & file outward return',
      category: 'Modules',
      icon: Icons.assignment_turned_in_outlined,
      route: AppRouter.gstr1,
    ),
    _SearchEntry(
      title: 'GSTR-2A / 2B Reconciliation',
      subtitle: 'GST Filing • Supplier ITC reconciliation',
      category: 'Modules',
      icon: Icons.fact_check_outlined,
      route: AppRouter.gstr2bReconcile,
    ),
    _SearchEntry(
      title: 'GSTR-3B Monthly Return',
      subtitle: 'GST Filing • Summary tax liability & ITC',
      category: 'Modules',
      icon: Icons.calculate_outlined,
      route: AppRouter.gstr3b,
    ),
    _SearchEntry(
      title: 'Trading, Profit & Loss Report',
      subtitle: 'Reports • P&L statement & drilldowns',
      category: 'Modules',
      icon: Icons.analytics_outlined,
      route: AppRouter.profitLoss,
    ),
    _SearchEntry(
      title: 'Balance Sheet',
      subtitle: 'Reports • Capital, Liabilities & Assets',
      category: 'Modules',
      icon: Icons.account_balance_outlined,
      route: AppRouter.balanceSheet,
    ),
    _SearchEntry(
      title: 'TDS Reports (Payable & Receivable)',
      subtitle: 'Reports • Vendor & customer TDS register',
      category: 'Modules',
      icon: Icons.percent_rounded,
      route: AppRouter.tdsReport,
    ),
    _SearchEntry(
      title: 'Customers Directory',
      subtitle: 'Sales • Parties & GSTIN directory',
      category: 'Modules',
      icon: Icons.people_outline_rounded,
      route: AppRouter.customers,
    ),
    _SearchEntry(
      title: 'Vendors Directory',
      subtitle: 'Purchase • Suppliers & payables',
      category: 'Modules',
      icon: Icons.storefront_outlined,
      route: AppRouter.vendors,
    ),
    _SearchEntry(
      title: 'Items / Products',
      subtitle: 'Masters • Inventory SKUs & HSN/SAC',
      category: 'Modules',
      icon: Icons.inventory_2_outlined,
      route: AppRouter.items,
    ),
    _SearchEntry(
      title: 'Bank Accounts & Transactions',
      subtitle: 'Cash & Bank • Balances & entries',
      category: 'Modules',
      icon: Icons.account_balance_wallet_outlined,
      route: AppRouter.bankAccounts,
    ),
    _SearchEntry(
      title: 'Profile & Settings',
      subtitle: 'Settings • Account, company & invoice setup',
      category: 'Modules',
      icon: Icons.settings_outlined,
      route: AppRouter.profileSettings,
    ),
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  List<_SearchEntry> _buildResults() {
    final invoices = ref.watch(invoicesProvider);
    final customers = ref.watch(customerListProvider);
    final vendors = ref.watch(vendorsListProvider);
    final items = ref.watch(goodsListProvider);

    final allEntries = <_SearchEntry>[
      ..._moduleEntries,
      ...invoices.map(
        (inv) => _SearchEntry(
          title: '${inv.invoiceNo} • ${inv.customerName}',
          subtitle: '${inv.invoiceAmount} • ${inv.status} • GSTIN ${inv.gstin}',
          category: 'Invoices',
          icon: Icons.description_outlined,
          route: AppRouter.invoices,
        ),
      ),
      ...customers.map(
        (c) => _SearchEntry(
          title: c.customerName,
          subtitle: 'Customer • GSTIN ${c.gstin} • ${c.outstandingBalance}',
          category: 'Parties',
          icon: Icons.person_outline_rounded,
          route: AppRouter.customers,
        ),
      ),
      ...vendors.map(
        (v) => _SearchEntry(
          title: v.vendorName,
          subtitle: 'Vendor • GSTIN ${v.gstin} • ${v.totalPayable}',
          category: 'Parties',
          icon: Icons.business_outlined,
          route: AppRouter.vendors,
        ),
      ),
      ...items.map(
        (it) => _SearchEntry(
          title: it.name,
          subtitle: 'HSN ${it.hsn} • ${it.salePrice} • Stock ${it.stock}',
          category: 'Items',
          icon: Icons.qr_code_2_rounded,
          route: AppRouter.items,
        ),
      ),
    ];

    final query = _queryController.text.trim().toLowerCase();
    return allEntries.where((entry) {
      if (_selectedCategory != 'All' && entry.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return entry.title.toLowerCase().contains(query) ||
          entry.subtitle.toLowerCase().contains(query) ||
          entry.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final results = _buildResults();
    final sheetHeight = MediaQuery.of(context).size.height * 0.82;

    return Container(
      height: sheetHeight,
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark
                    ? ColorManager.darkBorder
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        fontFamily: 'Inter',
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search invoices, modules, GSTIN, items...',
                        hintStyle: TextStyle(
                          fontSize: 13.5,
                          color: isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF94A3B8),
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: ColorManager.dashboardGreen,
                        ),
                        suffixIcon: _queryController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _queryController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded, size: 19),
                              )
                            : null,
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: ColorManager.dashboardGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Category Pills
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = cat == _selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? ColorManager.dashboardGreen
                            : (isDark
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? Colors.white
                              : (isDark
                                  ? ColorManager.darkTextSecondary
                                  : const Color(0xFF475569)),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Divider(
              height: 1,
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),

            // Results List
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 42,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : const Color(0xFF94A3B8),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No matching results found',
                            style: getSemiBoldStyle(
                              fontSize: FontManager.s14,
                              color: isDark
                                  ? ColorManager.darkTextPrimary
                                  : const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try another keyword or clear filters.',
                            style: getRegularStyle(
                              fontSize: FontManager.s12,
                              color: isDark
                                  ? ColorManager.darkTextSecondary
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        return Material(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.pop(context);
                              context.push(item.route);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: ColorManager.dashboardGreen
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      size: 18,
                                      color: ColorManager.dashboardGreen,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: getBoldStyle(
                                            fontSize: FontManager.s13,
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: getRegularStyle(
                                            fontSize: 11.5,
                                            color: isDark
                                                ? ColorManager.darkTextSecondary
                                                : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ColorManager.dashboardGreen
                                          .withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.category,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: ColorManager.dashboardGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
