import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../providers/dashboard_provider.dart';

/// Interactive Notifications Panel opened from the Dashboard bell icon.
class DashboardNotificationsSheet extends ConsumerWidget {
  const DashboardNotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DashboardNotificationsSheet(),
    );
  }

  IconData _iconForCategory(String category) {
    return switch (category) {
      'GST Filing' => Icons.assignment_turned_in_outlined,
      'Payments' => Icons.currency_rupee_rounded,
      'Compliance' => Icons.fact_check_outlined,
      'TDS Report' => Icons.percent_rounded,
      'E-Way Bill' => Icons.local_shipping_outlined,
      _ => Icons.notifications_outlined,
    };
  }

  Color _colorForCategory(String category) {
    return switch (category) {
      'GST Filing' => ColorManager.dashboardGreen,
      'Payments' => const Color(0xFF059669),
      'Compliance' => const Color(0xFF2563EB),
      'TDS Report' => const Color(0xFFD97706),
      'E-Way Bill' => const Color(0xFF7C3AED),
      _ => ColorManager.dashboardGreen,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = ref.watch(dashboardNotificationsProvider);
    final notifier = ref.read(dashboardNotificationsProvider.notifier);
    final unreadCount = items.where((n) => !n.isRead).length;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      size: 20,
                      color: ColorManager.dashboardGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Notifications',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: getBoldStyle(
                                  fontSize: FontManager.s15,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            if (unreadCount > 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorManager.dashboardGreen,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '$unreadCount new',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          'GST alerts, payments & filing updates',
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
                  if (unreadCount > 0)
                    InkWell(
                      onTap: notifier.markAllRead,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: ColorManager.dashboardGreen,
                          ),
                        ),
                      ),
                    ),
                  if (items.isNotEmpty)
                    IconButton(
                      onPressed: notifier.clearAll,
                      tooltip: 'Clear all',
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.delete_sweep_outlined,
                        size: 20,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : const Color(0xFF64748B),
                      ),
                    ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_paused_outlined,
                      size: 44,
                      color: isDark
                          ? ColorManager.darkTextSecondary
                          : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'You are all caught up!',
                      style: getBoldStyle(
                        fontSize: FontManager.s15,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'No unread notifications right now.',
                      style: getRegularStyle(
                        fontSize: FontManager.s12,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: notifier.restoreSample,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Load Recent Alerts'),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _NotificationTile(
                      item: item,
                      icon: _iconForCategory(item.category),
                      accentColor: _colorForCategory(item.category),
                      isDark: isDark,
                      onTap: () {
                        notifier.markAsRead(item.id);
                        Navigator.pop(context);
                        if (item.route != null) {
                          context.push(item.route!);
                        }
                      },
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

class _NotificationTile extends StatelessWidget {
  final DashboardNotificationItem item;
  final IconData icon;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.item,
    required this.icon,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unreadBg = isDark
        ? ColorManager.dashboardGreen.withValues(alpha: 0.12)
        : const Color(0xFFF0FDF4);
    final readBg =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);

    return Material(
      color: item.isRead ? readBg : unreadBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: item.isRead
              ? (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0))
              : ColorManager.dashboardGreen.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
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
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.timeAgo,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? ColorManager.darkTextSecondary
                                : const Color(0xFF64748B),
                          ),
                        ),
                        if (!item.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: ColorManager.dashboardGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: getRegularStyle(
                        fontSize: 12,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
