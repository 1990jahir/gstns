import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/widgets/global_select_field.dart';
import '../../data/models/gstr3b_models.dart';
import '../providers/gst_inward_provider.dart';

/// Multi-widget header panel for GSTR-3B Monthly Return covering:
/// 1) Company/GSTIN + `Period of Return` (`GlobalSelectField`) + `Fetch GSTR-3B`
/// 2) Return Overview Metadata Card (`GSTIN`, `Legal Name`, `Return Period`, `Status`, `Due Date`)
/// 3) System Generated Summary Status & Help Manual links
class Gstr3bContextHeaderCard extends StatelessWidget {
  final Gstr3bReturnModel returnData;
  final bool isFetching;
  final ValueChanged<String> onCompanyChanged;
  final ValueChanged<String> onPeriodChanged;
  final VoidCallback onFetchGstr3b;
  final VoidCallback onSystemSummaryTap;
  final VoidCallback onHelpManualTap;

  const Gstr3bContextHeaderCard({
    super.key,
    required this.returnData,
    required this.isFetching,
    required this.onCompanyChanged,
    required this.onPeriodChanged,
    required this.onFetchGstr3b,
    required this.onSystemSummaryTap,
    required this.onHelpManualTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusLower = returnData.status.toLowerCase();
    final Color statusColor;
    if (statusLower == 'filed') {
      statusColor = ColorManager.primaryGreen;
    } else if (statusLower == 'saved') {
      statusColor = const Color(0xFF0284C7);
    } else {
      statusColor = const Color(0xFFD97706);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Fetch Bar: Company / GSTIN + Period of Return + Fetch GSTR-3B CTA
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? ColorManager.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlobalSelectField(
                label: 'Company / GSTIN',
                value: returnData.gstin,
                items: kGstCompanies,
                onChanged: onCompanyChanged,
                itemLabelBuilder: (s) => s,
                hintText: 'Select Company / GSTIN',
                sheetTitle: 'Select Company / GSTIN',
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GlobalSelectField(
                      label: 'Period of Return',
                      value: returnData.returnPeriod,
                      items: kGstPeriods,
                      onChanged: onPeriodChanged,
                      itemLabelBuilder: (s) => s,
                      hintText: 'Select Return Period',
                      sheetTitle: 'Select Period of Return',
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: isFetching ? null : onFetchGstr3b,
                      icon: isFetching
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.cloud_download_outlined, size: 17),
                      label: Text(isFetching ? 'Fetching...' : 'Fetch GSTR-3B'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.dashboardGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Overview Metadata Card (GSTIN, Legal Name, Return Period, Status, Due Date)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? ColorManager.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _MetaItem(
                icon: Icons.home_outlined,
                label: 'GSTIN',
                value: returnData.gstin,
              ),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _MetaItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Legal Name',
                      value: returnData.legalName,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetaItem(
                      icon: Icons.calendar_today_outlined,
                      label: 'Return Period',
                      value: returnData.returnPeriod,
                    ),
                  ),
                ],
              ),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: ColorManager.dashboardGreenDark,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF64748B),
                                  fontFamily: 'Inter',
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  returnData.status,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetaItem(
                      icon: Icons.event_available_outlined,
                      label: 'Due Date',
                      value: returnData.dueDate,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Info & Help Manual Strip
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onSystemSummaryTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: ColorManager.dashboardGreenDark,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Click here',
                                style: TextStyle(
                                  color: ColorManager.dashboardGreenDark,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' for system generated summary status for GSTR-3B.',
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFCBD5E1)
                                      : const Color(0xFF334155),
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(fontSize: 11.5, fontFamily: 'Inter'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onHelpManualTap,
              icon: const Icon(Icons.menu_book_outlined, size: 16),
              label: const Text('Help Manual'),
              style: TextButton.styleFrom(
                foregroundColor: ColorManager.dashboardGreenDark,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: ColorManager.dashboardGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: ColorManager.dashboardGreenDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
