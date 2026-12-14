import 'package:flutter/material.dart';
import '../res/color_manager.dart';

/// Unified back button matching the Manage Debit Note ([ModulePageHeader]) style:
/// 36x36 rounded square (`borderRadius: 11`) with [Icons.arrow_back_ios_new_rounded].
class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String tooltip;
  final bool onPrimarySurface;

  const AppBackButton({
    super.key,
    this.onTap,
    this.tooltip = 'Back',
    this.onPrimarySurface = false,
  });

  /// Helper to render a consistently aligned [AppBar.leading] widget matching
  /// [ModulePageHeader] horizontal spacing (`left: 16`, `right: 10`, total `62px`).
  static Widget? appBarLeading(
    BuildContext context, {
    bool onPrimarySurface = false,
    VoidCallback? onTap,
  }) {
    if (onTap == null && !Navigator.of(context).canPop()) return null;
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 10),
      child: Center(
        child: AppBackButton(
          onPrimarySurface: onPrimarySurface,
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor;
    final Color borderColor;
    final Color iconColor;

    if (onPrimarySurface) {
      bgColor = Colors.white.withValues(alpha: 0.14);
      borderColor = Colors.white.withValues(alpha: 0.18);
      iconColor = Colors.white;
    } else if (isDark) {
      bgColor = Colors.white.withValues(alpha: 0.08);
      borderColor = Colors.white.withValues(alpha: 0.14);
      iconColor = ColorManager.darkTextPrimary;
    } else {
      bgColor = const Color(0xFFF1F5F9);
      borderColor = const Color(0xFFE2E8F0);
      iconColor = ColorManager.lightTextPrimary;
    }

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: iconColor,
            size: 19,
          ),
        ),
      ),
    );
  }
}
