import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../customer/presentation/providers/customer_provider.dart';
import '../../../purchase/presentation/providers/purchase_provider.dart';

/// Unified Party model for Customer (Outward) or Vendor (Inward) selection.
class InvoicePartyOption {
  final String name;
  final String subTitle;
  final String gstin;
  final String state;
  final String badge;
  final String balanceLabel;

  const InvoicePartyOption({
    required this.name,
    required this.subTitle,
    required this.gstin,
    required this.state,
    required this.badge,
    required this.balanceLabel,
  });
}

/// Searchable Customer / Vendor selector bottom sheet matching web party lookup.
class InvoiceCustomerSheet extends StatefulWidget {
  final bool isInward;
  final List<InvoicePartyOption> parties;
  final String selectedName;
  final ValueChanged<InvoicePartyOption> onSelectParty;
  final VoidCallback onUseWalkIn;

  const InvoiceCustomerSheet({
    super.key,
    required this.isInward,
    required this.parties,
    required this.selectedName,
    required this.onSelectParty,
    required this.onUseWalkIn,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isInward,
    required List<CustomerModel> customers,
    required List<VendorModel> vendors,
    required String selectedName,
    required ValueChanged<InvoicePartyOption> onSelectParty,
    required VoidCallback onUseWalkIn,
  }) {
    final options = isInward
        ? vendors
            .map(
              (v) => InvoicePartyOption(
                name: v.vendorName,
                subTitle: v.tradeName,
                gstin: v.gstin,
                state: v.state,
                badge: 'Vendor',
                balanceLabel: 'Payable: ${v.totalPayable}',
              ),
            )
            .toList()
        : customers
            .map(
              (c) => InvoicePartyOption(
                name: c.customerName,
                subTitle: c.companyName,
                gstin: c.gstin,
                state: c.state,
                badge: c.type,
                balanceLabel: 'Outstanding: ${c.outstandingBalance}',
              ),
            )
            .toList();

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => InvoiceCustomerSheet(
        isInward: isInward,
        parties: options,
        selectedName: selectedName,
        onSelectParty: onSelectParty,
        onUseWalkIn: onUseWalkIn,
      ),
    );
  }

  @override
  State<InvoiceCustomerSheet> createState() => _InvoiceCustomerSheetState();
}

class _InvoiceCustomerSheetState extends State<InvoiceCustomerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final filtered = widget.parties.where((p) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.subTitle.toLowerCase().contains(q) ||
          p.gstin.toLowerCase().contains(q) ||
          p.state.toLowerCase().contains(q);
    }).toList();

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.78),
      padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + bottomInset),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? ColorManager.darkBorder : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    widget.isInward ? Icons.storefront_rounded : Icons.people_alt_rounded,
                    color: ColorManager.dashboardGreen,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.isInward ? 'Select Vendor' : 'Select Customer / Party',
                    style: getBoldStyle(
                      fontSize: FontManager.s16,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onUseWalkIn();
                  },
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 16, color: ColorManager.dashboardGreen),
                  label: const Text(
                    'Custom / URP',
                    style: TextStyle(color: ColorManager.dashboardGreen, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: widget.isInward
                    ? 'Search vendor by name, GSTIN or state...'
                    : 'Search customer by name, GSTIN or state...',
                prefixIcon: const Icon(Icons.search_rounded, color: ColorManager.dashboardGreen),
                filled: true,
                fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide(color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(color: ColorManager.dashboardGreen, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final party = filtered[index];
                  final isSelected = party.name == widget.selectedName;

                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      widget.onSelectParty(party);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? ColorManager.dashboardGreen.withValues(alpha: 0.08)
                            : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? ColorManager.dashboardGreen
                              : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: ColorManager.dashboardGreen.withValues(alpha: 0.14),
                            child: Text(
                              party.name.isNotEmpty ? party.name[0].toUpperCase() : 'P',
                              style: const TextStyle(
                                color: ColorManager.dashboardGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        party.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: getBoldStyle(
                                          fontSize: FontManager.s14,
                                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        party.badge,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: ColorManager.dashboardGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'GSTIN: ${party.gstin} • ${party.state}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isDark ? ColorManager.darkTextSecondary : const Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  party.balanceLabel,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: ColorManager.dashboardGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
