import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/utils/extensions.dart';

/// Modern Profile Field Tile with compact icon badge, label, value, and optional 1-tap copy.
class ProfileFieldTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool copyable;

  const ProfileFieldTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: getRegularStyle(
                    fontSize: 11.5,
                    color: isDark
                        ? ColorManager.darkTextSecondary
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: getBoldStyle(
                    fontSize: FontManager.s13,
                    color: isDark
                        ? ColorManager.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          if (copyable && value != 'N/A' && value.trim().isNotEmpty)
            IconButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                context.showSnackBar('$label copied');
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              color: isDark
                  ? ColorManager.darkTextSecondary
                  : const Color(0xFF64748B),
              visualDensity: VisualDensity.compact,
              tooltip: 'Copy $label',
            ),
        ],
      ),
    );
  }
}
