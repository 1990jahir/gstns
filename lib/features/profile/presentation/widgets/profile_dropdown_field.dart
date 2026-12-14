import 'package:flutter/material.dart';
import '../../../../core/widgets/global_select_field.dart';

/// Clean decoupled Selector Field widget for profile settings forms.
class ProfileDropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final bool isDark;

  const ProfileDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GlobalSelectField(
      label: label,
      value: value,
      items: items,
      onChanged: (val) => onChanged(val),
    );
  }
}
