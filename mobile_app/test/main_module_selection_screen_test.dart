import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/home/presentation/screens/main_module_selection_screen.dart';
import 'package:darra_app/shared/navigation/darra_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MOB-07 displays authoritative English-only module content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeSummaryProvider.overrideWith((Ref ref) async {
            return const HomeSummary(
              displayName: 'Rana Khalil',
              activeJam3eteCycles: 2,
              rentalPaymentsDueSoon: 1,
              unreadNotifications: 3,
            );
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: MainModuleSelectionScreen()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Jam3ete'), findsOneWidget);
    expect(find.text('Rentals'), findsOneWidget);

    expect(find.text('2 ACTIVE CYCLES'), findsOneWidget);

    expect(find.text('1 PAYMENT DUE'), findsOneWidget);

    expect(find.textContaining('Rana Khalil'), findsOneWidget);

    expect(find.textContaining('Demo User'), findsNothing);

    expect(find.text("Jam'iya"), findsNothing);
    expect(find.text('Associations'), findsNothing);

    expect(find.textContaining('Darra Intelligence'), findsNothing);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets('MOB-07 keeps both modules usable when summary fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeSummaryProvider.overrideWith((Ref ref) async {
            throw Exception('Synthetic summary failure');
          }),
        ],
        child: const MaterialApp(
          home: Scaffold(body: MainModuleSelectionScreen()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_jam3ete_card')), findsOneWidget);

    expect(find.byKey(const Key('home_rentals_card')), findsOneWidget);

    expect(find.text('SUMMARY UNAVAILABLE'), findsNWidgets(2));

    expect(
      find.textContaining('Summary information is unavailable.'),
      findsOneWidget,
    );

    expect(find.textContaining('Demo User'), findsNothing);
  });

  testWidgets('Main navigation contains four approved destinations', (
    WidgetTester tester,
  ) async {
    int? selectedDestination;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: DarraBottomNavigation(
            selectedIndex: 0,
            unreadNotifications: 3,
            onDestinationSelected: (int index) {
              selectedDestination = index;
            },
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Wallet'));
    await tester.pump();

    expect(selectedDestination, 1);
  });
}
