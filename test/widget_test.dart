import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_code/app.dart';

void main() {
  testWidgets('Splash to Onboarding Figma paginator smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Verify splash page shows
    expect(find.text('GSTSOF'), findsOneWidget);

    // Advance time past splash to onboarding
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Slide 1 (01 / 04)
    expect(find.text('01 / 04'), findsOneWidget);
    expect(find.text('Masters & Inventory Hub'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Slide 2 (02 / 04)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('02 / 04'), findsOneWidget);
    expect(find.text('Purchase & Expense Tracking'), findsOneWidget);

    // Slide 3 (03 / 04)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('03 / 04'), findsOneWidget);
    expect(find.text('Sales & E-Way Invoicing'), findsOneWidget);

    // Slide 4 (04 / 04)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('04 / 04'), findsOneWidget);
    expect(find.text('GST Reports & Compliance'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
