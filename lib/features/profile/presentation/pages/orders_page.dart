import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';

/// Orders & Subscription Billing Orders screen for the `Orders` web menu item.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const orders = [
      (
        slNo: 1,
        orderId: 'ORD-2026-0912',
        date: '01 Nov 2026',
        plan: 'GSTSOF Enterprise Annual',
        status: 'Completed',
        amount: '₹ 5,999.00',
        paymentMode: 'UPI / Razorpay',
      ),
      (
        slNo: 2,
        orderId: 'ORD-2026-0418',
        date: '15 May 2026',
        plan: 'E-Invoice & EWB API Add-on',
        status: 'Completed',
        amount: '₹ 1,499.00',
        paymentMode: 'NetBanking',
      ),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: 'Manage Orders',
            subtitle: '${orders.length} Subscription & Service Orders',
            bottomPadding: 14,
            onRefreshTap: () => context.showSnackBar('Orders synced with billing server'),
          ),
          Expanded(
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              slivers: [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: ModuleSummaryCard(
                      label: 'Total Order Spend',
                      heroValue: '₹ 7,498.00',
                      heroSuffix: '2 orders',
                      badgeText: 'Active Plan',
                      leftTitle: 'Completed',
                      leftValue: '2',
                      leftColor: ColorManager.dashboardGreen,
                      leftRatio: 1.0,
                      rightTitle: 'Pending',
                      rightValue: '0',
                      rightColor: Color(0xFFEA580C),
                      rightRatio: 0.0,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 30),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, idx) {
                        final ord = orders[idx];
                        return AnimatedListItem(
                          index: idx,
                          child: ExpandableFintechCard(
                            slNo: ord.slNo,
                            primaryCode: ord.orderId,
                            dateText: ord.date,
                            statusText: ord.status,
                            statusColor: ColorManager.dashboardGreen,
                            title: ord.plan,
                            subtitle: 'Paid via ${ord.paymentMode}',
                            amountLabel: 'Order Amount',
                            amountValue: ord.amount,
                            amountColor: ColorManager.dashboardGreenDark,
                            showQuickActions: true,
                            onShareTap: () => context
                                .showSnackBar('Downloaded receipt ${ord.orderId}'),
                            expandedFields: [
                              CardMetaField(label: 'Order ID', value: ord.orderId),
                              CardMetaField(label: 'Order Date', value: ord.date),
                              CardMetaField(label: 'Plan / Item', value: ord.plan),
                              CardMetaField(label: 'Payment Mode', value: ord.paymentMode),
                              CardMetaField(
                                label: 'Amount Paid',
                                value: ord.amount,
                                isBold: true,
                                valueColor: ColorManager.dashboardGreenDark,
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: orders.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
