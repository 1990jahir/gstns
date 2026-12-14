import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';
import '../widgets/dashboard_drawer.dart';
import 'dashboard_page.dart';

/// Root home shell using the web-style hamburger Drawer for navigation
/// and a Support FAB on the bottom-right (without bottom navbar).
class MainDashboardLayout extends ConsumerStatefulWidget {
  const MainDashboardLayout({super.key});

  @override
  ConsumerState<MainDashboardLayout> createState() =>
      _MainDashboardLayoutState();
}

class _MainDashboardLayoutState extends ConsumerState<MainDashboardLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openSupportSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                    color: isDark
                        ? ColorManager.darkBorder
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: ColorManager.dashboardGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GSTSOF Support Desk',
                          style: getBoldStyle(
                            fontSize: FontManager.s16,
                            color: isDark
                                ? ColorManager.darkTextPrimary
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Get instant help with GST filing & billing',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SupportActionTile(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Live Chat Assistant',
                subtitle: 'Typical reply under 2 minutes',
                color: ColorManager.dashboardGreen,
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  context.showSnackBar('Connecting to GSTSOF Live Chat...');
                },
              ),
              const SizedBox(height: 8),
              _SupportActionTile(
                icon: Icons.call_outlined,
                title: 'Call GST Helpdesk',
                subtitle: 'Mon–Sat, 9:30 AM – 7:00 PM IST',
                color: const Color(0xFF2563EB),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  context.showSnackBar('Opening helpdesk dialer...');
                },
              ),
              const SizedBox(height: 8),
              _SupportActionTile(
                icon: Icons.confirmation_number_outlined,
                title: 'Raise Support Ticket',
                subtitle: 'Track resolution with ticket ID',
                color: const Color(0xFF7C3AED),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  context.showSnackBar('Opening support ticket form...');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const DashboardDrawer(),
      drawerEnableOpenDragGesture: true,
      floatingActionButton: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ColorManager.dashboardGreen.withValues(alpha: 0.2),
        ),
        child: FloatingActionButton(
          heroTag: 'fab_home_support',
          onPressed: () => _openSupportSheet(context),
          backgroundColor: ColorManager.dashboardGreen,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: const CircleBorder(),
          tooltip: 'Support',
          child: const Icon(Icons.support_agent_rounded, size: 26),
        ),
      ),
      body: DashboardPage(
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
      ),
    );
  }
}

class _SupportActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _SupportActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? ColorManager.darkCardSurface : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: getSemiBoldStyle(
                        fontSize: FontManager.s14,
                        color: isDark
                            ? ColorManager.darkTextPrimary
                            : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark
                    ? ColorManager.darkTextSecondary
                    : const Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
