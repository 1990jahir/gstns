import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';

/// Dashboard-inspired Party Statement & Ledger Page with Forest Green header,
/// overlapping balance KPI card, and animated expandable ledger vouchers.
class PartyLedgerPage extends StatelessWidget {
  const PartyLedgerPage({super.key});

  static const List<Map<String, dynamic>> _ledgerEntries = [
    {
      'date': '01 Oct 2026',
      'particulars': 'Opening Balance b/f',
      'refNo': 'OB/2026-27',
      'debit': '₹ 0.00',
      'credit': '₹ 0.00',
      'balance': '₹ 0.00 Dr',
    },
    {
      'date': '04 Oct 2026',
      'particulars': 'Sales Tax Invoice (Circuit Breakers)',
      'refNo': 'INV-2026-001',
      'debit': '₹ 1,45,000.00',
      'credit': '₹ 0.00',
      'balance': '₹ 1,45,000.00 Dr',
    },
    {
      'date': '15 Oct 2026',
      'particulars': 'Credit Note (Transit Damage)',
      'refNo': 'CN-2026-001',
      'debit': '₹ 0.00',
      'credit': '₹ 12,500.00',
      'balance': '₹ 1,32,500.00 Dr',
    },
    {
      'date': '24 Oct 2026',
      'particulars': 'Bank Inward Receipt (HDFC RTGS)',
      'refNo': 'UTR-HDFC9912',
      'debit': '₹ 0.00',
      'credit': '₹ 1,20,000.00',
      'balance': '₹ 12,500.00 Dr',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_party_ledger',
        onPressed: () => context.showSnackBar('Downloading Ledger PDF...'),
        backgroundColor: ColorManager.primaryGreen,
        icon: const Icon(Icons.download_rounded, color: Colors.white),
        label: const Text(
          'Download PDF',
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontFamily: 'Inter'),
        ),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: 'Party Statement & Ledger',
            subtitle: 'GE T&D INDIA LIMITED • 05AAACG2115R1ZN',
            bottomPadding: 14,
            secondaryActionIcon: Icons.share_rounded,
            secondaryActionTooltip: 'Share via WhatsApp',
            onSecondaryActionTap: () => context.showSnackBar('Sharing Ledger PDF via WhatsApp...'),
            onRefreshTap: () => context.showSnackBar('Refreshing Party Ledger...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Party statement synced');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: 'Closing Net Receivable',
                        heroValue: '₹ 12,500.00 Dr',
                        heroSuffix: '01 Oct – 31 Oct 2026',
                        badgeText: '4 Entries',
                        leftTitle: 'Total Billed (Dr)',
                        leftValue: '₹ 1,45,000.00',
                        leftColor: Colors.blue,
                        leftRatio: 1.0,
                        rightTitle: 'Total Settled (Cr)',
                        rightValue: '₹ 1,32,500.00',
                        rightColor: ColorManager.primaryGreen,
                        rightRatio: 0.91,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final entry = _ledgerEntries[index];
                          final isCredit = entry['credit'] != '₹ 0.00';
                          final isDebit = entry['debit'] != '₹ 0.00';
                          return AnimatedListItem(
                            index: index,
                            child: ExpandableFintechCard(
                              slNo: index + 1,
                              primaryCode: entry['refNo'] as String,
                              dateText: entry['date'] as String,
                              statusText: isCredit ? 'Credit' : (isDebit ? 'Debit' : 'Opening'),
                              statusColor: isCredit
                                  ? ColorManager.primaryGreen
                                  : (isDebit ? Colors.blue : Colors.grey),
                              title: entry['particulars'] as String,
                              subtitle: 'Running Balance: ${entry['balance']}',
                              amountLabel: isCredit ? 'Credit (Cr)' : (isDebit ? 'Debit (Dr)' : 'Opening'),
                              amountValue: isCredit
                                  ? entry['credit'] as String
                                  : (isDebit ? entry['debit'] as String : entry['balance'] as String),
                              amountColor: isCredit ? ColorManager.primaryGreen : Colors.blue,
                              showQuickActions: false,
                              expandedFields: [
                                CardMetaField(label: 'Date', value: entry['date'] as String),
                                CardMetaField(label: 'Ref No.', value: entry['refNo'] as String, isBold: true),
                                CardMetaField(label: 'Debit (Billed)', value: entry['debit'] as String, valueColor: Colors.blue),
                                CardMetaField(label: 'Credit (Received)', value: entry['credit'] as String, valueColor: ColorManager.primaryGreen),
                                CardMetaField(label: 'Running Balance', value: entry['balance'] as String, isBold: true),
                              ],
                            ),
                          );
                        },
                        childCount: _ledgerEntries.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
