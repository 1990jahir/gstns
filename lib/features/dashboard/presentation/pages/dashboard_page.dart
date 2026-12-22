import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../profile/presentation/providers/profile_settings_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard_notifications_sheet.dart';
import '../widgets/dashboard_search_sheet.dart';
import '../widgets/flow_chart_card.dart';
import '../widgets/income_expense_summary_card.dart';
import '../widgets/overview_metrics_grid.dart';
import '../widgets/quick_actions_card.dart';
import '../widgets/recent_activity_list.dart';

/// Home Dashboard with web-style pinned action bar (Hamburger menu, Search,
/// Notification bell with green badge, Profile avatar) and dynamic business overview.
class DashboardPage extends ConsumerWidget {
  final VoidCallback? onMenuTap;

  const DashboardPage({super.key, this.onMenuTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardNotifierProvider);
    final unreadNotifications = ref.watch(
      dashboardNotificationsProvider.select(
        (items) => items.where((n) => !n.isRead).length,
      ),
    );
    final profilePhoto = ref.watch(
      profileSettingsNotifierProvider.select((s) => s.photoBytes),
    );
    final profileInitials = ref.watch(
      profileSettingsNotifierProvider.select((s) => s.initials),
    );
    final isDark = context.theme.brightness == Brightness.dark;
    const fyOptions = ['FY 2026-27', 'FY 2025-26', 'FY 2024-25'];

    return Scaffold(
      backgroundColor:
          isDark ? ColorManager.darkBackgroundApp : const Color(0xFFF4F6F8),
      body: Column(
        children: [
          // Pinned Web-Style Action Bar (Hamburger left; Search, Notifications, Profile right)
          Container(
            decoration: BoxDecoration(
              color: isDark ? ColorManager.darkCard : const Color(0xFFF2FAF5),
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? ColorManager.darkBorder
                      : const Color(0xFFDCEEE3),
                ),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 14, 10),
                child: Row(
                  children: [
                    // Hamburger Menu Trigger
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onMenuTap ??
                            () => Scaffold.maybeOf(context)?.openDrawer(),
                        borderRadius: BorderRadius.circular(11),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDark
                                ? ColorManager.darkCardSurface
                                : Colors.white,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: isDark
                                  ? ColorManager.darkBorder
                                  : const Color(0xFFD5EBD9),
                            ),
                          ),
                          child: Icon(
                            Icons.menu_rounded,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Company Name & GSTIN
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kumar Electricals',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: getBoldStyle(
                              fontSize: FontManager.s15,
                              color: isDark
                                  ? ColorManager.darkTextPrimary
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'GSTIN 19ABCDE1234F1Z5',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? ColorManager.darkTextSecondary
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Web Action Bar Right Icons: Search, Notifications Badge, Avatar
                    IconButton(
                      onPressed: () => DashboardSearchSheet.show(context),
                      icon: Icon(
                        Icons.search_rounded,
                        color: isDark ? Colors.white : const Color(0xFF334155),
                        size: 23,
                      ),
                      tooltip: 'Search',
                    ),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          onPressed: () =>
                              DashboardNotificationsSheet.show(context),
                          icon: Icon(
                            Icons.notifications_none_rounded,
                            color:
                                isDark ? Colors.white : const Color(0xFF334155),
                            size: 23,
                          ),
                          tooltip: 'Notifications',
                        ),
                        if (unreadNotifications > 0)
                          Positioned(
                            top: 7,
                            right: 7,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4.5,
                                  vertical: 2,
                                ),
                                decoration: const BoxDecoration(
                                  color: ColorManager.dashboardGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$unreadNotifications',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => context.push(AppRouter.profile),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              ColorManager.dashboardGreen,
                              ColorManager.dashboardGreenDark,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                          image: profilePhoto != null
                              ? DecorationImage(
                                  image: MemoryImage(profilePhoto),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: profilePhoto == null
                            ? Text(
                                profileInitials,
                                style: getBoldStyle(
                                  fontSize: FontManager.s12,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Scrollable & Refreshable Dashboard Content Body
          Expanded(
            child: RefreshIndicator(
              color: ColorManager.dashboardGreen,
              onRefresh: () async {
                await ref.read(dashboardNotifierProvider.notifier).refreshAll();
                if (!context.mounted) return;
                final msg = ref.read(dashboardNotifierProvider).statusMessage;
                context.showSnackBar(msg ?? 'Dashboard refreshed with latest data');
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Welcome Banner + Functional FY Switcher
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              ColorManager.dashboardGreenDark,
                              ColorManager.dashboardGreen,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: ColorManager.dashboardGreen
                                  .withValues(alpha: 0.22),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back, Arpan',
                                    style: getBoldStyle(
                                      fontSize: FontManager.s18,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Here's what's happening with your business today.",
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color:
                                          Colors.white.withValues(alpha: 0.88),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            PopupMenuButton<String>(
                              onSelected: (fy) {
                                ref
                                    .read(dashboardNotifierProvider.notifier)
                                    .setFY(fy);
                                context.showSnackBar('Switched to $fy');
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              color:
                                  isDark ? ColorManager.darkCard : Colors.white,
                              elevation: 8,
                              offset: const Offset(0, 36),
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              itemBuilder: (context) => fyOptions.map((fy) {
                                final isSelected =
                                    fy == dashboardState.selectedFY;
                                return PopupMenuItem<String>(
                                  value: fy,
                                  height: 36,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Row(
                                    children: [
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_rounded,
                                          color: ColorManager.dashboardGreen,
                                          size: 15,
                                        )
                                      else
                                        const SizedBox(width: 15),
                                      const SizedBox(width: 6),
                                      Text(
                                        fy,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: isSelected
                                              ? ColorManager.dashboardGreen
                                              : (isDark
                                                  ? Colors.white
                                                  : const Color(0xFF0F172A)),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      dashboardState.selectedFY,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (dashboardState.isSyncing)
                        const DashboardSkeletonSections()
                      else ...[
                        // Income vs Expense Summary Card
                        IncomeExpenseSummaryCard(isDark: isDark),
                        const SizedBox(height: 14),

                        // Overview Metrics Grid
                        OverviewMetricsGrid(isDark: isDark),
                        const SizedBox(height: 14),

                        // Quick Actions & Import Banner
                        const QuickActionsCard(),
                        const SizedBox(height: 14),

                        // Sale, Purchase & Credit Note Flow Card
                        FlowChartCard(
                          selectedFilter: dashboardState.selectedFlowRange,
                        ),
                        const SizedBox(height: 14),

                        // Recent Activity
                        const RecentActivityList(),
                      ],
                      const SizedBox(height: 92), // Clearance for Support FAB
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
