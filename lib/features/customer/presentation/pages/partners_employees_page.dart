import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/expandable_fintech_card.dart';
import '../../../../core/widgets/module_page_header.dart';
import '../../../../core/widgets/module_summary_card.dart';

/// Shared directory page for the `Partners & Employee` web menu section:
/// `- Partners` and `- Users/Employee`.
class PartnersEmployeesPage extends StatelessWidget {
  final bool showEmployees;

  const PartnersEmployeesPage({super.key, this.showEmployees = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = showEmployees
        ? const [
            (
              slNo: 1,
              code: 'EMP-001',
              date: 'Joined 04 Apr 2025',
              status: 'Active',
              name: 'SOUMYADEEP PAUL',
              roleOrType: 'Admin • GST & Accounts',
              contact: '+91 98301 22410',
              metric: 'Full Access',
            ),
            (
              slNo: 2,
              code: 'EMP-002',
              date: 'Joined 18 Aug 2025',
              status: 'Active',
              name: 'ANANYA SEN',
              roleOrType: 'Accountant • Billing & EWB',
              contact: '+91 97482 11092',
              metric: 'Sales & EWB',
            ),
          ]
        : const [
            (
              slNo: 1,
              code: 'PRT-101',
              date: 'Active since FY 24-25',
              status: 'Active',
              name: 'APEX TAX ADVISORS LLP',
              roleOrType: 'CA / GST Practitioner Partner',
              contact: '27AABCA9921L1Z8',
              metric: '4 Companies',
            ),
            (
              slNo: 2,
              code: 'PRT-102',
              date: 'Active since FY 25-26',
              status: 'Active',
              name: 'R. K. VERMA & ASSOCIATES',
              roleOrType: 'Audit & Reconciliation Partner',
              contact: '07AAACR4120B1Z5',
              metric: '2 Companies',
            ),
          ];

    return Scaffold(
      backgroundColor:
          isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          ModulePageHeader(
            title: showEmployees ? 'Users / Employee' : 'Partners',
            subtitle: showEmployees
                ? '${items.length} Team Members • Role Permissions'
                : '${items.length} Active Business & CA Partners',
            bottomPadding: 14,
            onRefreshTap: () => context.showSnackBar(showEmployees
                ? 'Synced team members'
                : 'Synced partner directory'),
          ),
          Expanded(
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: ModuleSummaryCard(
                      label: showEmployees ? 'Active Staff Accounts' : 'Linked Partners',
                      heroValue: '${items.length}',
                      heroSuffix: 'All verified',
                      badgeText: 'Access Control',
                      leftTitle: 'Active',
                      leftValue: '${items.length}',
                      leftColor: ColorManager.dashboardGreen,
                      leftRatio: 1.0,
                      rightTitle: 'Inactive',
                      rightValue: '0',
                      rightColor: const Color(0xFFEA580C),
                      rightRatio: 0.0,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 30),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, idx) {
                        final row = items[idx];
                        return AnimatedListItem(
                          index: idx,
                          child: ExpandableFintechCard(
                            slNo: row.slNo,
                            primaryCode: row.code,
                            dateText: row.date,
                            statusText: row.status,
                            statusColor: ColorManager.dashboardGreen,
                            title: row.name,
                            subtitle: row.roleOrType,
                            amountLabel: showEmployees ? 'Role Scope' : 'Linked Scope',
                            amountValue: row.metric,
                            amountColor: ColorManager.dashboardGreenDark,
                            showQuickActions: true,
                            onShareTap: () => context
                                .showSnackBar('Shared access card for ${row.name}'),
                            expandedFields: [
                              CardMetaField(label: 'Code', value: row.code),
                              CardMetaField(label: 'Role / Type', value: row.roleOrType),
                              CardMetaField(label: 'Contact / GSTIN', value: row.contact),
                              CardMetaField(label: 'Scope', value: row.metric, isBold: true),
                            ],
                          ),
                        );
                      },
                      childCount: items.length,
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
