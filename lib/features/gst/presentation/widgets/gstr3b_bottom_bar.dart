import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';

/// Sticky fintech bottom action bar matching [CreateInvoiceBottomBar] and exposing
/// the GSTR-3B web CTAs (`SAVE GSTR3B` and `SYSTEM GENERATED GSTR-3B`).
class Gstr3bBottomBar extends StatelessWidget {
  final bool isSaving;
  final bool isGeneratingSystem;
  final bool isFiled;
  final VoidCallback onSaveGstr3b;
  final VoidCallback onSystemGeneratedGstr3b;
  final VoidCallback onProceedToPayment;

  const Gstr3bBottomBar({
    super.key,
    required this.isSaving,
    required this.isGeneratingSystem,
    required this.isFiled,
    required this.onSaveGstr3b,
    required this.onSystemGeneratedGstr3b,
    required this.onProceedToPayment,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isSaving || isFiled ? null : onSaveGstr3b,
                    icon: isSaving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined, size: 16),
                    label: const Text(
                      'SAVE GSTR3B',
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.dashboardGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isGeneratingSystem ? null : onSystemGeneratedGstr3b,
                    icon: isGeneratingSystem
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.description_outlined, size: 16),
                    label: const Text(
                      'SYSTEM GENERATED',
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isFiled ? null : onProceedToPayment,
                icon: const Icon(Icons.account_balance_wallet_outlined, size: 16),
                label: Text(
                  isFiled
                      ? 'GSTR-3B Return Filed'
                      : 'Proceed to Payment & File GSTR-3B',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorManager.dashboardGreenDark,
                  side: BorderSide(
                    color: isFiled
                        ? const Color(0xFFCBD5E1)
                        : ColorManager.dashboardGreen,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
