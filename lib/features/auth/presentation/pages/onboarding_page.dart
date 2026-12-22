import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/res/color_manager.dart';
import '../../../../core/res/font_manager.dart';
import '../../../../core/res/styles_manager.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/onboarding_slide_view.dart';
import '../widgets/onboarding_wave_backdrop.dart';

/// Full-screen Figma-parity Onboarding paginator showcased after Splash.
/// Features organic mint wave backdrop, full GSTSOF header logo, `01 / 04` step pill,
/// illustrated slides in Figma order, animated dot paginator, and rounded CTA pill.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<OnboardingSlideData> _pages = [
    OnboardingSlideData(
      stepBadge: '01 / 04',
      title: 'Masters & Inventory Hub',
      subtitle:
          'Manage Item Groups, Categories, Item Lists, and Transporters in one centralized master database with lightning-fast search and complete customization.',
      imageAsset: 'assets/png_images/onboarding_masters.png',
      fallbackIcon: Icons.folder_rounded,
    ),
    OnboardingSlideData(
      stepBadge: '02 / 04',
      title: 'Purchase & Expense Tracking',
      subtitle:
          'Track Vendors, Purchase Invoices, Incoming Bills, Debit Notes, and monitor your day-to-day business Expenses & Income effortlessly.',
      imageAsset: 'assets/png_images/onboarding_purchase.png',
      fallbackIcon: Icons.shopping_cart_rounded,
    ),
    OnboardingSlideData(
      stepBadge: '03 / 04',
      title: 'Sales & E-Way Invoicing',
      subtitle:
          'Create Tax Invoices, manage Customers, generate Credit Notes/Sales Returns & Delivery Challans instantly with full GST compliance.',
      imageAsset: 'assets/png_images/onboarding_sales.png',
      fallbackIcon: Icons.sell_rounded,
    ),
    OnboardingSlideData(
      stepBadge: '04 / 04',
      title: 'GST Reports & Compliance',
      subtitle:
          'Generate accurate GSTR-1, GSTR-3B returns, Profit & Loss statements, and Balance Sheet financial reports at your fingertips.',
      imageAsset: 'assets/png_images/onboarding_reports.png',
      fallbackIcon: Icons.bar_chart_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: isDark ? ColorManager.darkSurface : Colors.white,
      body: Stack(
        children: [
          OnboardingWaveBackdrop(isDark: isDark),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Brand Wordmark & Skip Action
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/png_images/gstsof_logo_full.png',
                        height: 30,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Row(
                          children: [
                            Image.asset(
                              'assets/png_images/logo_icon.png',
                              width: 26,
                              height: 26,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'GSTSOF',
                              style: getBoldStyle(
                                fontSize: FontManager.s18,
                                color: isDark
                                    ? ColorManager.darkTextPrimary
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRouter.login),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'Skip',
                          style: getSemiBoldStyle(
                            fontSize: FontManager.s14,
                            color: isDark
                                ? ColorManager.darkTextPrimary
                                : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Paginated Onboarding Slides
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (context, index) => OnboardingSlideView(
                      item: _pages[index],
                      isDark: isDark,
                    ),
                  ),
                ),

                // Bottom Paginator Bar & Rounded Gradient CTA Pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 22, 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          _pages.length,
                          (index) => GestureDetector(
                            onTap: () => _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.only(right: 6),
                              width: _currentPage == index ? 26 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _currentPage == index
                                    ? ColorManager.dashboardGreen
                                    : ColorManager.dashboardGreen
                                        .withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            colors: [
                              ColorManager.dashboardGreenDark,
                              ColorManager.dashboardGreen,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: ColorManager.dashboardGreen
                                  .withValues(alpha: 0.32),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(28),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _onNext,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 13,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    child: Text(
                                      isLastPage ? 'Get Started' : 'Next',
                                      key: ValueKey(isLastPage),
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
