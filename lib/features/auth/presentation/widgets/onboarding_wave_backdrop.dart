import 'package:flutter/material.dart';
import '../../../../core/res/color_manager.dart';

/// Decorative organic pastel-mint wave backdrop matching the Figma Onboarding frames:
/// - Top-right curved mint wave behind the Skip action
/// - Bottom-left curved mint wave behind the paginator indicators
class OnboardingWaveBackdrop extends StatelessWidget {
  final bool isDark;

  const OnboardingWaveBackdrop({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _OnboardingWavePainter(
              primaryAlpha: isDark ? 0.16 : 0.15,
              secondaryAlpha: isDark ? 0.09 : 0.08,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingWavePainter extends CustomPainter {
  final double primaryAlpha;
  final double secondaryAlpha;

  const _OnboardingWavePainter({
    required this.primaryAlpha,
    required this.secondaryAlpha,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final primaryPaint = Paint()
      ..color = ColorManager.dashboardGreen.withValues(alpha: primaryAlpha)
      ..style = PaintingStyle.fill;

    final secondaryPaint = Paint()
      ..color = ColorManager.dashboardGreen.withValues(alpha: secondaryAlpha)
      ..style = PaintingStyle.fill;

    // Top-right organic wave
    final topRightSecondary = Path()
      ..moveTo(size.width * 0.44, 0)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.10,
        size.width * 0.66,
        size.height * 0.11,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.12,
        size.width,
        size.height * 0.19,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(topRightSecondary, secondaryPaint);

    final topRightPrimary = Path()
      ..moveTo(size.width * 0.54, 0)
      ..quadraticBezierTo(
        size.width * 0.58,
        size.height * 0.08,
        size.width * 0.74,
        size.height * 0.09,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.10,
        size.width,
        size.height * 0.16,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(topRightPrimary, primaryPaint);

    // Subtle top-right floating dot
    canvas.drawCircle(
      Offset(size.width * 0.86, size.height * 0.155),
      3.5,
      primaryPaint,
    );

    // Bottom-left organic wave
    final bottomLeftSecondary = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.80,
        size.width * 0.28,
        size.height * 0.89,
      )
      ..quadraticBezierTo(
        size.width * 0.37,
        size.height * 0.96,
        size.width * 0.52,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomLeftSecondary, secondaryPaint);

    final bottomLeftPrimary = Path()
      ..moveTo(0, size.height * 0.83)
      ..quadraticBezierTo(
        size.width * 0.14,
        size.height * 0.85,
        size.width * 0.24,
        size.height * 0.92,
      )
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.975,
        size.width * 0.44,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomLeftPrimary, primaryPaint);

    // Subtle bottom-left floating dots
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.805),
      3.5,
      primaryPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.20, size.height * 0.835),
      2.2,
      primaryPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _OnboardingWavePainter oldDelegate) {
    return oldDelegate.primaryAlpha != primaryAlpha ||
        oldDelegate.secondaryAlpha != secondaryAlpha;
  }
}
