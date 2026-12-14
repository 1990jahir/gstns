import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/string_manager.dart';
import '../../../../core/widgets/animated_segmented_tabs.dart';

/// Smooth sliding segmented switch for Client (Business) vs Partner (CA / Tax Pro) mode.
class AuthRoleSegmentedSwitch extends StatelessWidget {
  final String selectedRole; // 'client' or 'partner'
  final ValueChanged<String> onRoleChanged;

  const AuthRoleSegmentedSwitch({
    super.key,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIndex = selectedRole == 'client' ? 0 : 1;

    return AnimatedSegmentedTabs(
      height: 48,
      borderRadius: 16,
      selectedIndex: selectedIndex,
      activeFillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      activeTextColor: isDark ? Colors.white : const Color(0xFF0F172A),
      activeIconColor: ColorManager.dashboardGreen,
      onChanged: (idx) => onRoleChanged(idx == 0 ? 'client' : 'partner'),
      tabs: const [
        SegmentedTabItem(
          label: StringManager.clientTab,
          icon: Icons.business_center_rounded,
        ),
        SegmentedTabItem(
          label: StringManager.partnerTab,
          icon: Icons.verified_user_rounded,
        ),
      ],
    );
  }
}
