import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../providers/debit_notes_provider.dart';

/// Carousel-style status tab strip mirroring gstsof.com/user/debit-notes/list:
/// All (N), Active (N), Cancelled (N), Deleted (N).
class DebitNoteStatusTabs extends StatelessWidget {
  final String selectedStatus;
  final DebitNoteCounts counts;
  final ValueChanged<String> onSelected;

  const DebitNoteStatusTabs({
    super.key,
    required this.selectedStatus,
    required this.counts,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = [
      (label: 'All', count: counts.all, icon: Icons.receipt_long_outlined),
      (
        label: 'Active',
        count: counts.active,
        icon: Icons.check_circle_outline_rounded,
      ),
      (label: 'Cancelled', count: counts.cancelled, icon: Icons.cancel_outlined),
      (
        label: 'Deleted',
        count: counts.deleted,
        icon: Icons.delete_outline_rounded,
      ),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final selected = tab.label == selectedStatus;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onSelected(tab.label),
              borderRadius: BorderRadius.circular(24),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [
                            ColorManager.dashboardGreen,
                            ColorManager.dashboardGreenDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: selected
                      ? null
                      : (isDark ? ColorManager.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected
                        ? ColorManager.dashboardGreen
                        : (isDark
                            ? ColorManager.darkBorder
                            : const Color(0xFFE2E8F0)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: selected
                          ? ColorManager.dashboardGreen.withValues(alpha: 0.28)
                          : Colors.black
                              .withValues(alpha: isDark ? 0.18 : 0.04),
                      blurRadius: selected ? 10 : 6,
                      offset: Offset(0, selected ? 4 : 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 16,
                      color: selected
                          ? Colors.white
                          : (isDark
                              ? ColorManager.darkTextSecondary
                              : const Color(0xFF64748B)),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : (isDark
                                ? ColorManager.darkTextPrimary
                                : const Color(0xFF334155)),
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.22)
                            : (isDark
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${tab.count}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : (isDark
                                  ? ColorManager.darkTextSecondary
                                  : const Color(0xFF475569)),
                          fontFamily: 'Inter',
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
    );
  }
}
