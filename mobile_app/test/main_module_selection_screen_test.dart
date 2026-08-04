import 'package:darra_app/features/home/presentation/screens/main_module_selection_screen.dart';
import 'package:darra_app/shared/navigation/darra_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'MOB-07 displays approved English-only module content',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MainModuleSelectionScreen(),
            ),
          ),
        ),
      );

      await tester.pump(
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jam3ete'), findsOneWidget);
      expect(find.text('Rentals'), findsOneWidget);
      expect(find.text('2 ACTIVE CYCLES'), findsOneWidget);
      expect(
        find.text('1 PAYMENT DUE SOON'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Demo User'),
        findsOneWidget,
      );

      expect(find.text("Jam'iya"), findsNothing);
      expect(find.text('Associations'), findsNothing);
      expect(
        find.textContaining('Darra Intelligence'),
        findsNothing,
      );

      expect(
        find.textContaining(
          RegExp(r'[\u0600-\u06FF]'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Main navigation contains four approved destinations',
    (WidgetTester tester) async {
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
      expect(find.text('Alerts'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.text('Wallet'));
      await tester.pump();

      expect(selectedDestination, 1);
    },
  );
}