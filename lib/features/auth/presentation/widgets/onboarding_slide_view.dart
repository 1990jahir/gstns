import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';

/// Immutable model representing a single Figma onboarding slide.
class OnboardingSlideData {
  final String stepBadge;
  final String title;
  final String subtitle;
  final String imageAsset;
  final IconData fallbackIcon;

  const OnboardingSlideData({
    required this.stepBadge,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.fallbackIcon,
  });
}

/// Individual slide view for the onboarding paginator featuring a clean
/// illustration showcase, step counter badge (`01 / 04`), bold title, and description.
class OnboardingSlideView extends StatelessWidget {
  final OnboardingSlideData item;
  final bool isDark;

  const OnboardingSlideView({
    super.key,
    required this.item,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            flex: 6,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300, maxWidth: 320),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  item.imageAsset,
                  fit: BoxFit.contain,
                  colorBlendMode: isDark ? null : BlendMode.multiply,
                  errorBuilder: (_, _, _) => Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.fallbackIcon,
                      size: 72,
                      color: ColorManager.dashboardGreen,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Mint Step Counter Pill ("01 / 04")
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: ColorManager.dashboardGreen.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item.stepBadge,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ColorManager.dashboardGreen,
                letterSpacing: 0.6,
                fontFamily: 'Inter',
              ),
            ),
          ),
          const SizedBox(height: 14),

          Text(
            item.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: getBoldStyle(
              fontSize: FontManager.s22,
              color: isDark
                  ? ColorManager.darkTextPrimary
                  : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            item.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontFamily: 'Inter',
              color: isDark
                  ? ColorManager.darkTextSecondary
                  : const Color(0xFF64748B),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
