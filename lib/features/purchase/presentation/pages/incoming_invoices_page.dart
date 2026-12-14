import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';
import '../providers/purchase_provider.dart';
import '../widgets/incoming_invoice_card.dart';

/// Dashboard-inspired Incoming Invoices (GSTR-2B Sync) Page with Forest Green header
/// and overlapping ITC reconciliation summary.
class IncomingInvoicesPage extends ConsumerWidget {
  const IncomingInvoicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final incomingInvoices = ref.watch(incomingInvoicesListProvider);

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: StringManager.incomingInvoices,
            subtitle: '${incomingInvoices.length} Portal Invoices • IMS / 2B Sync',
            bottomPadding: 14,
            onRefreshTap: () => context.showSnackBar('Syncing GSTR-2B from GST Portal...'),
          ),
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.primaryGreen,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                if (!context.mounted) return;
                context.showSnackBar('Synced GSTR-2B from GST Portal');
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: ModuleSummaryCard(
                        label: '2B Portal Sync Summary',
                        heroValue: '₹ 42,100.00',
                        heroSuffix: 'Total Eligible ITC',
                        badgeText: 'Live IMS',
                        leftTitle: 'Matched in 2B',
                        leftValue: '₹ 28,067.00',
                        leftColor: ColorManager.primaryGreen,
                        leftRatio: 0.67,
                        rightTitle: 'Missing in Books',
                        rightValue: '₹ 14,033.00',
                        rightColor: Colors.orange,
                        rightRatio: 0.33,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => AnimatedListItem(
                          index: index,
                          child: IncomingInvoiceCard(
                            invoice: incomingInvoices[index],
                            slNo: index + 1,
                          ),
                        ),
                        childCount: incomingInvoices.length,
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
