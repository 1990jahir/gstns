import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../../../invoice/data/models/invoice_draft_models.dart';
import '../../data/models/gstr3b_models.dart';
import '../providers/gstr3b_provider.dart';
import '../widgets/gstr3b_bottom_bar.dart';
import '../widgets/gstr3b_context_header_card.dart';
import '../widgets/gstr3b_important_message_card.dart';
import '../widgets/gstr3b_table_card.dart';
import '../widgets/gstr3b_table_detail_sheet.dart';

/// GSTR-3B Monthly Return Page structured with Clean Architecture (`Data / Domain / Presentation`)
/// and multi-widget modularity matching Invoice-page fintech design context and web GSTR-3B fields:
/// `Fetch GSTR-3B`, `Period of Return`, Overview Metadata Card, all 6 tables (`3.1`, `3.1.1`,
/// `3.2`, `4.`, `5.`, `5.1`), `Important Message`, `SAVE GSTR3B`, and `SYSTEM GENERATED GSTR-3B`.
class Gstr3bPage extends ConsumerWidget {
  const Gstr3bPage({super.key});

  void _openSystemSummarySheet(BuildContext context, Gstr3bReturnModel data) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? ColorManager.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'System Generated Summary Status (GSTR-3B)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Auto-populated figures compiled from GSTR-1, GSTR-2B, and IMS actions for ${data.returnPeriod}.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 14),
              _SheetMetricRow(
                'Table 3.1 + 3.1.1 Output Tax',
                formatInr(data.outputLiability),
                positive: true,
              ),
              _SheetMetricRow(
                'Table 4 Eligible ITC (GSTR-2B)',
                formatInr(data.eligibleItc),
                positive: true,
              ),
              _SheetMetricRow(
                'Table 5.1 Interest & Late Fee',
                formatInr(data.interestLateFee),
                positive: data.interestLateFee == 0,
              ),
              const Divider(height: 16),
              _SheetMetricRow(
                'Net Tax Payable in Cash',
                formatInr(data.netTaxPayableInCash),
                positive: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openHelpManualSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? ColorManager.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'GSTR-3B Help Manual',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 12),
              _HelpRow('1.', 'Click "Fetch GSTR-3B" or "SYSTEM GENERATED GSTR-3B" to auto-populate outward tax and GSTR-2B ITC.'),
              _HelpRow('2.', 'Tap "View Details ->" on any section (3.1, 3.1.1, 3.2, 4., 5., 5.1) to review or edit tax figures.'),
              _HelpRow('3.', 'Tap "SAVE GSTR3B" to validate and persist your draft figures on GSTN.'),
              _HelpRow('4.', 'Tap "Proceed to Payment & File GSTR-3B" to offset cash/credit ledger liabilities and file via DSC/EVC.'),
            ],
          ),
        ),
      ),
    );
  }

  void _openPaymentAndFileSheet(
    BuildContext context,
    Gstr3bNotifier notifier,
    Gstr3bReturnModel data,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? ColorManager.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Proceed to Payment & File GSTR-3B (${data.returnPeriod})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _SheetMetricRow('Output Tax Liability',
                  formatInr(data.outputLiability), positive: false),
              _SheetMetricRow('ITC Credit Utilized',
                  formatInr(data.eligibleItc), positive: true),
              _SheetMetricRow('Net Cash Payable (Challan)',
                  formatInr(data.netTaxPayableInCash), positive: false),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await notifier.fileGstr3b();
                  if (!context.mounted) return;
                  context.showSnackBar(
                    'GSTR-3B (${data.returnPeriod}) offset & filed via EVC/DSC!',
                  );
                },
                icon: const Icon(Icons.verified_outlined, size: 18),
                label: const Text('Offset Liability & File via EVC'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.dashboardGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(gstr3bNotifierProvider);
    final notifier = ref.read(gstr3bNotifierProvider.notifier);
    final data = state.returnData;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      bottomNavigationBar: Gstr3bBottomBar(
        isSaving: state.isSaving,
        isGeneratingSystem: state.isGeneratingSystem,
        isFiled: data.status.toLowerCase() == 'filed',
        onSaveGstr3b: () async {
          await notifier.saveGstr3b();
          if (!context.mounted) return;
          context.showSnackBar('GSTR-3B (${data.returnPeriod}) draft saved cleanly');
        },
        onSystemGeneratedGstr3b: () async {
          await notifier.generateSystemGstr3b();
          if (!context.mounted) return;
          context.showSnackBar(
            'Loaded system generated GSTR-3B for ${data.returnPeriod}',
          );
        },
        onProceedToPayment: () => _openPaymentAndFileSheet(context, notifier, data),
      ),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.gstr3bTitle,
            subtitle: '${data.returnPeriod} • Status: ${data.status}',
            bottomPadding: 14,
            onRefreshTap: () async {
              await notifier.fetchGstr3b();
              if (!context.mounted) return;
              context.showSnackBar('GSTR-3B refreshed for ${data.returnPeriod}');
            },
          ),
          Expanded(
            child: state.isFetching
                ? const ListingSkeletonView(itemCount: 4, includeSummary: true)
                : RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await notifier.fetchGstr3b();
                if (!context.mounted) return;
                context.showSnackBar('GSTR-3B liability recalculated');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  // Context Bar + Overview Metadata Card + Help/Summary Strip
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Gstr3bContextHeaderCard(
                        returnData: data,
                        isFetching: state.isFetching,
                        onCompanyChanged: notifier.setCompany,
                        onPeriodChanged: notifier.setPeriod,
                        onFetchGstr3b: () async {
                          await notifier.fetchGstr3b();
                          if (!context.mounted) return;
                          context.showSnackBar(
                            'Fetched latest GSTR-3B tables for ${data.returnPeriod}',
                          );
                        },
                        onSystemSummaryTap: () =>
                            _openSystemSummarySheet(context, data),
                        onHelpManualTap: () => _openHelpManualSheet(context),
                      ),
                    ),
                  ),
                  // Invoice-context KPI Summary Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: ModuleSummaryCard(
                        label: StringManager.netTaxPayableInCash,
                        heroValue: formatInr(data.netTaxPayableInCash),
                        heroSuffix: 'After ITC Set-off',
                        badgeText: data.status,
                        leftTitle: 'Output Tax Liability',
                        leftValue: formatInr(data.outputLiability),
                        leftColor: const Color(0xFFEA580C),
                        leftRatio: data.outputLiability > 0 ? 0.78 : 0.05,
                        rightTitle: 'Eligible ITC Claimed',
                        rightValue: formatInr(data.eligibleItc),
                        rightColor: ColorManager.dashboardGreen,
                        rightRatio: data.eligibleItc > 0 ? 0.63 : 0.05,
                      ),
                    ),
                  ),
                  // All 6 GSTR-3B Section Cards (`3.1`, `3.1.1`, `3.2`, `4.`, `5.`, `5.1`)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final table = data.tables[index];
                          return AnimatedListItem(
                            index: index,
                            child: Gstr3bTableCard(
                              table: table,
                              onViewDetails: () => Gstr3bTableDetailSheet.show(
                                context,
                                table: table,
                                onSave: (updatedRows) {
                                  notifier.updateTableDetails(table.id, updatedRows);
                                  context.showSnackBar(
                                    'Updated Table ${table.badgeNumber} totals',
                                  );
                                },
                              ),
                            ),
                          );
                        },
                        childCount: data.tables.length,
                      ),
                    ),
                  ),
                  // Important Message Checklist Card
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 28),
                      child: Gstr3bImportantMessageCard(),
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

class _SheetMetricRow extends StatelessWidget {
  final String label;
  final String value;
  final bool positive;

  const _SheetMetricRow(
    this.label,
    this.value, {
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: positive ? ColorManager.dashboardGreenDark : const Color(0xFFD97706),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpRow extends StatelessWidget {
  final String num;
  final String text;

  const _HelpRow(this.num, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ColorManager.dashboardGreen.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              num,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ColorManager.dashboardGreenDark,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
