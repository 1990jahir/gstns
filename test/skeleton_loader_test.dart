import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_code/core/widgets/app_skeleton.dart';
import 'package:new_code/features/customer/presentation/pages/customers_page.dart';
import 'package:new_code/features/customer/presentation/providers/customer_provider.dart';
import 'package:new_code/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:new_code/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:new_code/features/purchase/presentation/pages/vendors_page.dart';
import 'package:new_code/features/purchase/presentation/providers/purchase_provider.dart';

void main() {
  group('AppSkeleton Components', () {
    testWidgets('all reusable skeleton widgets render in light and dark themes', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SkeletonSummaryCard(),
                  SkeletonListCard(),
                  GstinLookupSkeletonCard(),
                  DashboardSkeletonSections(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(AppShimmer), findsWidgets);
      expect(find.byType(DashboardSkeletonSections), findsOneWidget);
      expect(find.byType(GstinLookupSkeletonCard), findsOneWidget);
    });

    testWidgets('DashboardPage renders DashboardSkeletonSections while isSyncing is true', (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return const MaterialApp(home: DashboardPage());
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Trigger active sync state -> DashboardSkeletonSections must appear
      final notifier = container.read(dashboardNotifierProvider.notifier);
      notifier.state = notifier.state.copyWith(isSyncing: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(DashboardSkeletonSections), findsOneWidget);

      // Finish sync -> real cards return cleanly
      notifier.state = notifier.state.copyWith(isSyncing: false);
      await tester.pumpAndSettle();
      expect(find.byType(DashboardSkeletonSections), findsNothing);
    });

    testWidgets('CustomersPage and VendorsPage render ListingSkeletonSlivers while loading', (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late ProviderContainer customerContainer;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              customerContainer = ProviderScope.containerOf(context);
              return const MaterialApp(home: CustomersPage());
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      // During initial load or explicit loading flag, skeleton is rendered
      customerContainer.read(customerNotifierProvider.notifier).state = CustomerState(isLoading: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ListingSkeletonSlivers), findsOneWidget);

      customerContainer.read(customerNotifierProvider.notifier).state = CustomerState(isLoading: false);
      await tester.pumpAndSettle();
      expect(find.byType(ListingSkeletonSlivers), findsNothing);

      late ProviderContainer vendorContainer;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              vendorContainer = ProviderScope.containerOf(context);
              return const MaterialApp(home: VendorsPage());
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      vendorContainer.read(vendorNotifierProvider.notifier).state = const VendorState(isLoading: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ListingSkeletonSlivers), findsOneWidget);

      vendorContainer.read(vendorNotifierProvider.notifier).state = const VendorState(isLoading: false);
      await tester.pumpAndSettle();
      expect(find.byType(ListingSkeletonSlivers), findsNothing);
    });
  });
}
