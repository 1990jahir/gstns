import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/widgets/global_select_field.dart';
import '../providers/gst_provider.dart';

/// Top Company/GSTIN and Period of Return selectors matching web Manage GSTR-1.
class Gstr1ContextSelectors extends StatelessWidget {
  final String selectedCompany;
  final String selectedPeriod;
  final ValueChanged<String> onCompanyChanged;
  final ValueChanged<String> onPeriodChanged;

  const Gstr1ContextSelectors({
    super.key,
    required this.selectedCompany,
    required this.selectedPeriod,
    required this.onCompanyChanged,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: GlobalSelectField(
            label: 'GSTIN / Company',
            hintText: 'Select Company GSTIN',
            sheetTitle: 'Select Company / GSTIN',
            value: selectedCompany,
            items: kGstr1Companies,
            prefixIcon: Icons.business_outlined,
            onChanged: onCompanyChanged,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 4,
          child: GlobalSelectField(
            label: 'Period of Return',
            hintText: 'Select Period',
            sheetTitle: 'Select Return Period',
            value: selectedPeriod,
            items: kGstr1Periods,
            prefixIcon: Icons.calendar_month_outlined,
            onChanged: onPeriodChanged,
          ),
        ),
      ],
    );
  }
}

/// Carousel-style 4-step workflow bar matching web Manage GSTR-1:
/// 1 Prepare Data -> 2 View My Invoices -> 3 Upload to GSTIN -> 4 File GSTR-1.
class Gstr1StepsCarousel extends StatelessWidget {
  final int activeStep;
  final bool isUploadedToGstin;
  final bool isFiled;
  final ValueChanged<int> onStepSelected;

  const Gstr1StepsCarousel({
    super.key,
    required this.activeStep,
    required this.isUploadedToGstin,
    required this.isFiled,
    required this.onStepSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = [
      (
        step: 1,
        label: 'Prepare Data',
        icon: Icons.description_outlined,
        locked: false,
      ),
      (
        step: 2,
        label: 'View My Invoices',
        icon: Icons.receipt_long_outlined,
        locked: false,
      ),
      (
        step: 3,
        label: 'Upload to GSTIN',
        icon: Icons.cloud_upload_outlined,
        locked: false,
      ),
      (
        step: 4,
        label: isFiled ? 'GSTR-1 Filed' : 'File GSTR-1',
        icon: isFiled ? Icons.verified_rounded : Icons.send_rounded,
        locked: !isUploadedToGstin && !isFiled,
      ),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: steps.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = steps[index];
          final selected = activeStep == index;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onStepSelected(index),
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
                          ? ColorManager.dashboardGreen.withValues(alpha: 0.26)
                          : Colors.black
                              .withValues(alpha: isDark ? 0.16 : 0.04),
                      blurRadius: selected ? 10 : 6,
                      offset: Offset(0, selected ? 4 : 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.22)
                            : (item.locked
                                ? (isDark
                                    ? Colors.white10
                                    : const Color(0xFFF1F5F9))
                                : ColorManager.dashboardGreen
                                    .withValues(alpha: 0.12)),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${item.step}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: selected
                              ? Colors.white
                              : (item.locked
                                  ? const Color(0xFF94A3B8)
                                  : ColorManager.dashboardGreenDark),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Icon(
                      item.icon,
                      size: 16,
                      color: selected
                          ? Colors.white
                          : (item.locked
                              ? const Color(0xFF94A3B8)
                              : (isDark
                                  ? ColorManager.darkTextSecondary
                                  : const Color(0xFF475569))),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : (item.locked
                                ? const Color(0xFF94A3B8)
                                : (isDark
                                    ? ColorManager.darkTextPrimary
                                    : const Color(0xFF334155))),
                        fontFamily: 'Inter',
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

/// Outlined red action bar matching web "Delete all GSTR1 data from GSTSOF".
class Gstr1DeleteDataButton extends StatelessWidget {
  final VoidCallback onPressed;

  const Gstr1DeleteDataButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFEF4444),
        backgroundColor: isDark
            ? const Color(0xFFEF4444).withValues(alpha: 0.08)
            : const Color(0xFFFFF5F5),
        side: const BorderSide(color: Color(0xFFFCA5A5)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.delete_outline_rounded, size: 18),
      label: Text(
        'Delete all GSTR1 data from GSTSOF',
        style: getSemiBoldStyle(
          color: const Color(0xFFEF4444),
          fontSize: FontManager.s12,
        ),
      ),
    );
  }
}
