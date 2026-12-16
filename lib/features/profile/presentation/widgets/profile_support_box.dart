import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';

/// Modern Support Code Box widget with 1-tap Clipboard copy.
class ProfileSupportBox extends StatelessWidget {
  const ProfileSupportBox({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? ColorManager.darkCard : ColorManager.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ColorManager.dashboardGreen.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: ColorManager.dashboardGreen.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ColorManager.dashboardGreen.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: ColorManager.dashboardGreenDark,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Priority Support PIN',
                  style: getRegularStyle(
                    fontSize: FontManager.s12,
                    color: isDark
                        ? ColorManager.darkTextSecondary
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  StringManager.profileSupportCode,
                  style: getBoldStyle(
                    fontSize: FontManager.s15,
                    color: ColorManager.dashboardGreenDark,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(
                const ClipboardData(text: StringManager.profileSupportCode),
              );
              context.showSnackBar(StringManager.supportCodeCopied);
            },
            icon: const Icon(Icons.copy_rounded, size: 14, color: Colors.white),
            label: Text(
              StringManager.copyText,
              style: getBoldStyle(fontSize: FontManager.s12, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.dashboardGreen,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
