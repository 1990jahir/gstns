import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';

/// Invoice Level Details, Other Details (Summary Level), and Autocompute info note
/// matching web Manage GSTR-1 Image 2.
class Gstr1DetailsHubCard extends StatelessWidget {
  final VoidCallback onViewInvoiceLevel;
  final VoidCallback onViewSummaryLevel;

  const Gstr1DetailsHubCard({
    super.key,
    required this.onViewInvoiceLevel,
    required this.onViewSummaryLevel,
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DetailSectionBlock(
            title: 'Invoice Level Details',
            description:
                'We have grouped the invoices uploaded/created by you in GSTR-1 government-defined non-aggregate categories like B2B, B2C(large), Credit/Debit Notes (Registered), Credit/Debit Notes (Unregistered), Export.',
            onViewDetails: onViewInvoiceLevel,
            isDark: isDark,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              height: 1,
              color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
            ),
          ),
          _DetailSectionBlock(
            title: 'Other Details (Summary Level)',
            description:
                'View government-defined aggregate summary categories including B2C Others (7), Nil Rated/Exempted/Non-GST (8), Advances Received (11A), HSN Summary (12), and Document Issued (13).',
            onViewDetails: onViewSummaryLevel,
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF4F46E5).withValues(alpha: 0.14)
                  : const Color(0xFFF3F1FE),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF6366F1).withValues(alpha: 0.35)
                    : const Color(0xFFDDD6FE),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: Color(0xFF5B4BDB),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: isDark
                            ? const Color(0xFFC7D2FE)
                            : const Color(0xFF4338CA),
                        fontFamily: 'Inter',
                      ),
                      children: const [
                        TextSpan(
                          text: 'Note: ',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(
                          text:
                              'If you have imported invoices and still don\'t see the values, click on "View/Edit" and then click on "Autocompute".\nPlease do not use "Autocompute" if you have imported data using Tally/Busy/Government Excel as it will reset these values to 0.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSectionBlock extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onViewDetails;
  final bool isDark;

  const _DetailSectionBlock({
    required this.title,
    required this.description,
    required this.onViewDetails,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: getBoldStyle(
            fontSize: FontManager.s15,
            color:
                isDark ? ColorManager.darkTextPrimary : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: TextStyle(
            fontSize: 12,
            height: 1.45,
            color: isDark
                ? ColorManager.darkTextSecondary
                : const Color(0xFF475569),
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onViewDetails,
          style: OutlinedButton.styleFrom(
            foregroundColor: ColorManager.dashboardGreen,
            side: const BorderSide(color: ColorManager.dashboardGreen),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.list_alt_rounded, size: 17),
          label: const Text(
            'View Details',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    );
  }
}
