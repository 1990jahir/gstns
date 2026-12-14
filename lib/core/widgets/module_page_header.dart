import 'package:flutter/material.dart';
import '../res/color_manager.dart';
import '../res/font_manager.dart';
import '../res/styles_manager.dart';
import 'app_back_button.dart';

/// Dashboard-inspired Forest Green (#0F6E3E) header for all feature screens.
/// Features clean back navigation, subtitle, active-filter dot indicator on Search,
/// and an animated spinning Refresh action.
class ModulePageHeader extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onSearchTap;
  final VoidCallback? onRefreshTap;
  final VoidCallback? onSecondaryActionTap;
  final IconData? secondaryActionIcon;
  final String? secondaryActionTooltip;
  final bool hasActiveFilters;
  final double bottomPadding;

  const ModulePageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onSearchTap,
    this.onRefreshTap,
    this.onSecondaryActionTap,
    this.secondaryActionIcon,
    this.secondaryActionTooltip,
    this.hasActiveFilters = false,
    this.bottomPadding = 26,
  });

  @override
  State<ModulePageHeader> createState() => _ModulePageHeaderState();
}

class _ModulePageHeaderState extends State<ModulePageHeader> {
  double _turns = 0.0;

  void _handleRefresh() {
    setState(() => _turns += 1.0);
    widget.onRefreshTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Container(
      decoration: const BoxDecoration(
        color: ColorManager.primaryGreen,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, widget.bottomPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (canPop) ...[
                    AppBackButton(
                      onPrimarySurface: true,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: getBoldStyle(
                            fontSize: FontManager.s18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            widget.subtitle,
                            key: ValueKey(widget.subtitle),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.85),
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Action Icons Row
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onSearchTap != null)
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _HeaderIconButton(
                              icon: Icons.search_rounded,
                              onTap: widget.onSearchTap!,
                              tooltip: 'Search & Filter',
                            ),
                            if (widget.hasActiveFilters)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: ColorManager.authSun,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: ColorManager.primaryGreen, width: 1.5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      if (widget.onSecondaryActionTap != null && widget.secondaryActionIcon != null) ...[
                        const SizedBox(width: 8),
                        _HeaderIconButton(
                          icon: widget.secondaryActionIcon!,
                          onTap: widget.onSecondaryActionTap!,
                          tooltip: widget.secondaryActionTooltip ?? 'Action',
                        ),
                      ],
                      if (widget.onRefreshTap != null) ...[
                        const SizedBox(width: 8),
                        _HeaderIconButton(
                          icon: Icons.refresh_rounded,
                          onTap: _handleRefresh,
                          tooltip: 'Refresh',
                          turns: _turns,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double? turns;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.turns,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: Colors.white, size: 19);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          alignment: Alignment.center,
          child: turns != null
              ? AnimatedRotation(
                  turns: turns!,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  child: iconWidget,
                )
              : iconWidget,
        ),
      ),
    );
  }
}
