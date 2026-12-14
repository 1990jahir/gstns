import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';

/// Animated presentation widget showing 3-way reconciliation progress and status breakdown.
class ReconcileMatchMeter extends StatelessWidget {
  final int matchedPercent;
  final int mismatchPercent;
  final int missingPercent;
  final String claimableSummary;

  const ReconcileMatchMeter({
    super.key,
    this.matchedPercent = 70,
    this.mismatchPercent = 15,
    this.missingPercent = 15,
    this.claimableSummary = '84% ITC Claimable',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? ColorManager.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    StringManager.reconciliationHealth,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontFamily: 'Inter',
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColorManager.primaryGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      claimableSummary,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: ColorManager.primaryGreen,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final totalWidth = constraints.maxWidth * progress;
                  final total = (matchedPercent + mismatchPercent + missingPercent).clamp(1, 1000);
                  final matchedW = totalWidth * (matchedPercent / total);
                  final mismatchW = totalWidth * (mismatchPercent / total);
                  final missingW = totalWidth * (missingPercent / total);

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 10,
                      width: constraints.maxWidth,
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      child: Row(
                        children: [
                          Container(width: matchedW, height: 10, color: ColorManager.primaryGreen),
                          Container(width: mismatchW, height: 10, color: Colors.redAccent),
                          Container(width: missingW, height: 10, color: Colors.orange),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLegend(label: 'Matched ($matchedPercent%)', color: ColorManager.primaryGreen, isDark: isDark),
                  _buildLegend(label: 'Mismatch ($mismatchPercent%)', color: Colors.redAccent, isDark: isDark),
                  _buildLegend(label: 'Missing ($missingPercent%)', color: Colors.orange, isDark: isDark),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegend({required String label, required Color color, required bool isDark}) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}
