import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../providers/gst_provider.dart';

/// 2x2 Quick Summary KPI grid matching web Manage GSTR-1:
/// Total Invoices, Taxable Amount, Total Tax, Total Invoice Value.
class Gstr1QuickSummaryCard extends StatelessWidget {
  final Gstr1State state;

  const Gstr1QuickSummaryCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Quick Summary',
                style: getBoldStyle(
                  fontSize: FontManager.s16,
                  color: isDark
                      ? ColorManager.darkTextPrimary
                      : const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (state.isFiled
                          ? ColorManager.dashboardGreen
                          : state.isCleared
                              ? const Color(0xFFEF4444)
                              : ColorManager.dashboardGreen)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  state.isFiled
                      ? 'Filed'
                      : state.isCleared
                          ? 'Data Cleared'
                          : (state.isUploadedToGstin
                              ? 'Uploaded to GSTIN'
                              : 'Ready to File'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: state.isCleared
                        ? const Color(0xFFDC2626)
                        : ColorManager.dashboardGreen,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _QuickKpiTile(
                  icon: Icons.upload_file_outlined,
                  iconColor: ColorManager.dashboardGreen,
                  bgTint: const Color(0xFFF0FDF4),
                  label: 'Total Invoices',
                  value: '${state.totalInvoices}',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickKpiTile(
                  icon: Icons.adjust_rounded,
                  iconColor: const Color(0xFF2563EB),
                  bgTint: const Color(0xFFEFF6FF),
                  label: 'Taxable Amount',
                  value: state.totalTaxableFormatted,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickKpiTile(
                  icon: Icons.currency_rupee_rounded,
                  iconColor: const Color(0xFFEA580C),
                  bgTint: const Color(0xFFFFF7ED),
                  label: 'Total Tax',
                  value: state.totalTaxFormatted,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickKpiTile(
                  icon: Icons.receipt_long_outlined,
                  iconColor: const Color(0xFF7C3AED),
                  bgTint: const Color(0xFFF5F3FF),
                  label: 'Total Invoice Value',
                  value: state.totalInvoiceValueFormatted,
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickKpiTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgTint;
  final String label;
  final String value;
  final bool isDark;

  const _QuickKpiTile({
    required this.icon,
    required this.iconColor,
    required this.bgTint,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCardSurface : bgTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? ColorManager.darkBorder
              : iconColor.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? ColorManager.darkTextSecondary
                  : const Color(0xFF475569),
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              value,
              key: ValueKey(value),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: getBoldStyle(
                fontSize: FontManager.s15,
                color: isDark
                    ? ColorManager.darkTextPrimary
                    : const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tasks & Actions card matching web Manage GSTR-1 Image 2:
/// Import Your Data, Create Invoices, Download JSON.
class Gstr1TasksActionsCard extends StatelessWidget {
  final VoidCallback onImportTap;
  final VoidCallback onCreateInvoiceTap;
  final VoidCallback onDownloadJsonTap;

  const Gstr1TasksActionsCard({
    super.key,
    required this.onImportTap,
    required this.onCreateInvoiceTap,
    required this.onDownloadJsonTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tasks & Actions',
            style: getBoldStyle(
              fontSize: FontManager.s16,
              color: isDark
                  ? ColorManager.darkTextPrimary
                  : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          _ActionTile(
            icon: Icons.upload_file_outlined,
            iconColor: ColorManager.dashboardGreen,
            title: 'Import Your Data',
            subtitle: 'Import invoices from system or Excel',
            isDark: isDark,
            onTap: onImportTap,
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.note_add_outlined,
            iconColor: ColorManager.dashboardGreen,
            title: 'Create Invoices',
            subtitle: 'Create new invoices for GSTR-1',
            isDark: isDark,
            onTap: onCreateInvoiceTap,
          ),
          const SizedBox(height: 10),
          _ActionTile(
            icon: Icons.data_object_rounded,
            iconColor: const Color(0xFF7C3AED),
            title: 'Download JSON',
            subtitle: 'Download GSTR-1 JSON file',
            isDark: isDark,
            onTap: onDownloadJsonTap,
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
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
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: iconColor),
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
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : const Color(0xFF64748B),
                        fontFamily: 'Inter',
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
