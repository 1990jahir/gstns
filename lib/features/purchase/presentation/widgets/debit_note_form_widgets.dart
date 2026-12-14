import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';

/// Shared fintech section card container for Debit Note creation/editing.
class DebitNoteSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget child;

  const DebitNoteSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorManager.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAECEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: ColorManager.dashboardGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: getSemiBoldStyle(
                        color: ColorManager.lightTextPrimary,
                        fontSize: FontManager.s15,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: getRegularStyle(
                          color: const Color(0xFF64748B),
                          fontSize: FontManager.s11,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// Interactive DD/MM/YYYY date selector styled for the Debit Note form.
class DebitNoteDateField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const DebitNoteDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: getMediumStyle(
            color: const Color(0xFF64748B),
            fontSize: FontManager.s12,
          ),
          suffixIcon: const Icon(
            Icons.calendar_today_rounded,
            size: 16,
            color: ColorManager.dashboardGreen,
          ),
          filled: true,
          fillColor: const Color(0xFFF1F5F9),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        child: Text(
          value.isEmpty ? 'DD/MM/YYYY' : value,
          style: getMediumStyle(
            color: value.isEmpty
                ? const Color(0xFF94A3B8)
                : ColorManager.lightTextPrimary,
            fontSize: FontManager.s13,
          ),
        ),
      ),
    );
  }
}

/// GST compliance banner highlighting ITC reversal impact.
class DebitNoteItcSwitchCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const DebitNoteItcSwitchCard({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: value
            ? ColorManager.dashboardGreen.withValues(alpha: 0.08)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: value
              ? ColorManager.dashboardGreen.withValues(alpha: 0.3)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        activeThumbColor: ColorManager.dashboardGreen,
        activeTrackColor: ColorManager.dashboardGreen.withValues(alpha: 0.35),
        title: Text(
          'Reverse Input Tax Credit (ITC)',
          style: getSemiBoldStyle(
            color: ColorManager.lightTextPrimary,
            fontSize: FontManager.s13,
          ),
        ),
        subtitle: Text(
          'Automatically adjusts eligible ITC under Section 34 for GSTR-3B',
          style: getRegularStyle(
            color: const Color(0xFF64748B),
            fontSize: FontManager.s11,
          ),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

/// Live fintech summary card with Debit Note tax breakdown and totals.
class DebitNoteTaxSummaryCard extends StatelessWidget {
  final String taxableFormatted;
  final String gstFormatted;
  final String totalFormatted;
  final String invoiceAmountFormatted;
  final double taxRate;
  final bool reverseItc;

  const DebitNoteTaxSummaryCard({
    super.key,
    required this.taxableFormatted,
    required this.gstFormatted,
    required this.totalFormatted,
    required this.invoiceAmountFormatted,
    required this.taxRate,
    required this.reverseItc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            ColorManager.dashboardGreen,
            ColorManager.dashboardGreenDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ColorManager.dashboardGreen.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'DEBIT NOTE SUMMARY',
                style: getBoldStyle(
                  color: ColorManager.white.withValues(alpha: 0.85),
                  fontSize: FontManager.s11,
                ).copyWith(letterSpacing: 0.8),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ColorManager.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  reverseItc ? 'ITC Reversal On' : 'ITC Reversal Off',
                  style: getSemiBoldStyle(
                    color: ColorManager.white,
                    fontSize: FontManager.s11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SummaryRow(label: 'Taxable Amount', value: taxableFormatted),
          const SizedBox(height: 6),
          _SummaryRow(
            label: 'GST (${taxRate.toStringAsFixed(0)}%)',
            value: gstFormatted,
          ),
          const SizedBox(height: 6),
          _SummaryRow(
            label: 'Orig. Invoice Amount',
            value: invoiceAmountFormatted,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Colors.white24, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Debit Value',
                style: getSemiBoldStyle(
                  color: ColorManager.white,
                  fontSize: FontManager.s14,
                ),
              ),
              Text(
                totalFormatted,
                style: getBoldStyle(
                  color: ColorManager.white,
                  fontSize: FontManager.s20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: getRegularStyle(
            color: ColorManager.white.withValues(alpha: 0.85),
            fontSize: FontManager.s13,
          ),
        ),
        Text(
          value,
          style: getSemiBoldStyle(
            color: ColorManager.white,
            fontSize: FontManager.s13,
          ),
        ),
      ],
    );
  }
}
