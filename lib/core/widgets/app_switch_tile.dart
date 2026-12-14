import 'package:flutter/material.dart';
import '../res/color_manager.dart';
import '../res/font_manager.dart';

/// Compact reusable toggle switch matching the GSTSOF design system.
/// Replaces oversized default Material switches across Settings & Master forms.
class AppCompactSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AppCompactSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Transform.scale(
      scale: 0.82,
      alignment: Alignment.centerRight,
      child: Switch(
        value: value,
        onChanged: onChanged,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        activeThumbColor: Colors.white,
        activeTrackColor: ColorManager.dashboardGreen,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor:
            isDark ? ColorManager.darkBorder : const Color(0xFFCBD5E1),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}

/// Consistent row switch tile with optional subtitle and compact aligned switch.
class AppSwitchTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final EdgeInsetsGeometry padding;

  const AppSwitchTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: FontManager.s13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? ColorManager.darkTextPrimary
                          : const Color(0xFF1E293B),
                      fontFamily: 'Inter',
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? ColorManager.darkTextSecondary
                            : const Color(0xFF64748B),
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            AppCompactSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
