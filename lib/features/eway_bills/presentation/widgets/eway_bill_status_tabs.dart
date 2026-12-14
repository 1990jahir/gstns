import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../data/models/eway_bill_models.dart';

/// Carousel-style horizontal status pill tabs matching Debit Notes / Invoices:
/// `All (N)`, `Active (N)`, `Cancelled (N)`, and optionally `Discarded (N)` for EWB By Others.
class EwayBillStatusTabs extends StatelessWidget {
  final String selectedStatus;
  final EwayBillCounts counts;
  final bool includeDiscarded;
  final ValueChanged<String> onSelected;

  const EwayBillStatusTabs({
    super.key,
    required this.selectedStatus,
    required this.counts,
    this.includeDiscarded = false,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = [
      (label: 'All', count: counts.all, icon: Icons.receipt_long_outlined),
      (label: 'Active', count: counts.active, icon: Icons.check_circle_outline_rounded),
      (label: 'Cancelled', count: counts.cancelled, icon: Icons.cancel_outlined),
      if (includeDiscarded)
        (label: 'Discarded', count: counts.discarded, icon: Icons.block_rounded),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (context, idx) => const SizedBox(width: 10),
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                        : (isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0)),
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: ColorManager.dashboardGreen.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 16,
                      color: selected
                          ? Colors.white
                          : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : (isDark ? Colors.white : const Color(0xFF0F172A)),
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.22)
                            : (isDark
                                ? ColorManager.darkSurface
                                : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${tab.count}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: selected
                              ? Colors.white
                              : (isDark
                                  ? const Color(0xFFCBD5E1)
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
