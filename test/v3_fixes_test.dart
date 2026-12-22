import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_code/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:new_code/features/invoice/presentation/pages/create_invoice_page.dart';
import 'package:new_code/features/invoice/presentation/providers/create_invoice_provider.dart';
import 'package:new_code/features/profile/presentation/pages/profile_settings_page.dart';

void main() {
  testWidgets('CreateInvoicePage compact form and Transport Mode selection work', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(500, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return const MaterialApp(home: CreateInvoicePage());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Place of Supply (State & Code) *'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Place of Supply (State & Code) *'), findsOneWidget);
    expect(find.text('Billing Address'), findsOneWidget);
    expect(container.read(createInvoiceNotifierProvider).transportMode, 'Road');

    final railFinder = find.text('Rail');
    await tester.scrollUntilVisible(
      railFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    for (final mode in ['Rail', 'Air', 'Ship', 'Road']) {
      await tester.tap(find.text(mode));
      await tester.pumpAndSettle();
      expect(container.read(createInvoiceNotifierProvider).transportMode, mode);
    }
  });

  testWidgets('ProfileSettingsPage Upload Photo opens photo source sheet', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(500, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ProfileSettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload Photo'));
    await tester.pumpAndSettle();

    expect(find.text('Update Profile Photo'), findsOneWidget);
    expect(find.text('Choose from Gallery'), findsOneWidget);
    expect(find.text('Take a Photo'), findsOneWidget);
  });

  testWidgets('DashboardPage Search and Notifications panels open and update state', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(500, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: DashboardPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Test Search panel
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(
      find.text('Search invoices, modules, GSTIN, items...'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Balance');
    await tester.pumpAndSettle();
    expect(find.text('Balance Sheet'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Test Notifications panel
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('GSTR-1 Filing Reminder'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('3'), findsNothing);
  });
}
