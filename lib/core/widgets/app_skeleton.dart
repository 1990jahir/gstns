import 'package:flutter/material.dart';
import '../res/color_manager.dart';

/// Smooth animated shimmer wrapper used across all GSTSOF skeleton loaders.
class AppShimmer extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const AppShimmer({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1200),
  });

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE6ECE8);
    final highlightColor = isDark ? const Color(0xFF334155) : const Color(0xFFF4F8F5);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = (_controller.value * 2.4) - 1.2;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 + slide, -0.2),
              end: Alignment(0.2 + slide, 0.2),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.1, 0.5, 0.9],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Basic rounded rectangular or circular placeholder block.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 8,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF283548) : const Color(0xFFE2EAE5),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Skeleton matching [ModuleSummaryCard].
class SkeletonSummaryCard extends StatelessWidget {
  const SkeletonSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppShimmer(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? ColorManager.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 130, height: 13),
                SkeletonBox(width: 82, height: 22, borderRadius: 12),
              ],
            ),
            SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SkeletonBox(width: 150, height: 26),
                SizedBox(width: 10),
                SkeletonBox(width: 80, height: 12),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 90, height: 11),
                      SizedBox(height: 6),
                      SkeletonBox(width: 72, height: 15),
                      SizedBox(height: 6),
                      SkeletonBox(height: 5, borderRadius: 4),
                    ],
                  ),
                ),
                SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 90, height: 11),
                      SizedBox(height: 6),
                      SkeletonBox(width: 72, height: 15),
                      SizedBox(height: 6),
                      SkeletonBox(height: 5, borderRadius: 4),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton matching [ExpandableFintechCard] rows used in Customers, Vendors, Invoices, Bills, etc.
class SkeletonListCard extends StatelessWidget {
  const SkeletonListCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppShimmer(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isDark ? ColorManager.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0),
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonBox(width: 30, height: 22, borderRadius: 8),
                SizedBox(width: 8),
                SkeletonBox(width: 126, height: 22, borderRadius: 8),
                Spacer(),
                SkeletonBox(width: 58, height: 22, borderRadius: 12),
              ],
            ),
            SizedBox(height: 12),
            SkeletonBox(width: 210, height: 16),
            SizedBox(height: 7),
            SkeletonBox(width: 160, height: 12),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 95, height: 12),
                SkeletonBox(width: 88, height: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Full page skeleton for listing screens (Summary card + staggered record cards).
class ListingSkeletonView extends StatelessWidget {
  final int itemCount;
  final bool includeSummary;

  const ListingSkeletonView({
    super.key,
    this.itemCount = 5,
    this.includeSummary = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        if (includeSummary) ...[
          const SkeletonSummaryCard(),
          const SizedBox(height: 12),
        ],
        for (var i = 0; i < itemCount; i++) const SkeletonListCard(),
      ],
    );
  }
}

/// Sliver variant for pages wrapped in [CustomScrollView] so pull-to-refresh remains functional.
class ListingSkeletonSlivers extends StatelessWidget {
  final int itemCount;
  final bool includeSummary;

  const ListingSkeletonSlivers({
    super.key,
    this.itemCount = 5,
    this.includeSummary = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      slivers: [
        if (includeSummary)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: SkeletonSummaryCard(),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, _) => const SkeletonListCard(),
              childCount: itemCount,
            ),
          ),
        ),
      ],
    );
  }
}

/// Full Dashboard skeleton covering Income vs Expense, 2x2 KPI metrics, Flow Chart, and Recent Activity.
class DashboardSkeletonSections extends StatelessWidget {
  const DashboardSkeletonSections({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? ColorManager.darkCard : Colors.white;
    final borderColor = isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0);

    Widget kpiCard() => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SkeletonBox(width: 78, height: 12),
                  SkeletonBox(width: 28, height: 28, isCircle: true),
                ],
              ),
              SizedBox(height: 12),
              SkeletonBox(width: 96, height: 20),
              SizedBox(height: 8),
              SkeletonBox(width: 72, height: 11),
              SizedBox(height: 10),
              SkeletonBox(height: 22, borderRadius: 6),
            ],
          ),
        );

    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonSummaryCard(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: kpiCard()),
              const SizedBox(width: 12),
              Expanded(child: kpiCard()),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: kpiCard()),
              const SizedBox(width: 12),
              Expanded(child: kpiCard()),
            ],
          ),
          const SizedBox(height: 14),
          // Chart Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SkeletonBox(width: 150, height: 15),
                    SkeletonBox(width: 95, height: 24, borderRadius: 12),
                  ],
                ),
                SizedBox(height: 16),
                SkeletonBox(height: 135, borderRadius: 12),
                SizedBox(height: 14),
                SkeletonBox(height: 52, borderRadius: 12),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Recent Activity Skeleton
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: const Row(
                  children: [
                    SkeletonBox(width: 38, height: 38, borderRadius: 10),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 190, height: 14),
                          SizedBox(height: 6),
                          SkeletonBox(width: 110, height: 11),
                        ],
                      ),
                    ),
                    SkeletonBox(width: 55, height: 18, borderRadius: 8),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Skeleton tailored for Financial Reports (Profit & Loss, Balance Sheet, TDS).
class StatementSkeletonView extends StatelessWidget {
  const StatementSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? ColorManager.darkCard : Colors.white;
    final borderColor = isDark ? ColorManager.darkBorder : const Color(0xFFE2E8F0);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        const SkeletonSummaryCard(),
        const SizedBox(height: 14),
        AppShimmer(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 160, height: 16),
                const SizedBox(height: 14),
                for (var i = 0; i < 6; i++)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SkeletonBox(width: 165, height: 13),
                        SkeletonBox(width: 78, height: 13),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact inline shimmer strip for GSTIN autofill on Add Customer / Add Vendor forms.
class GstinLookupSkeletonCard extends StatelessWidget {
  const GstinLookupSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppShimmer(
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ColorManager.primaryGreen.withValues(alpha: 0.25),
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 140, height: 12),
            SizedBox(height: 8),
            SkeletonBox(width: 220, height: 14),
            SizedBox(height: 6),
            SkeletonBox(width: 170, height: 11),
          ],
        ),
      ),
    );
  }
}
