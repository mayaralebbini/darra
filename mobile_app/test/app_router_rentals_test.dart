import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_details_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_request_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('real app router opens RNT-07 Contract Details screen', (
    WidgetTester tester,
  ) async {
    appRouter.go('/rentals/rental-contract-001');

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
    );

    await tester.pump();

    // Allow RNT-07 mock supplemental loaders to complete.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(RentalContractDetailsScreen), findsOneWidget);

    expect(
      find.text(
        'The Rental Contract Details screen is pending implementation.',
      ),
      findsNothing,
    );
  });

  testWidgets(
    'real app router opens RNT-08 Request Contract Termination screen',
    (WidgetTester tester) async {
      // Set the route before mounting to avoid rebuilding a previous
      // Rentals route from the shared application router.
      appRouter.go('/rentals/rental-contract-001/termination/request');

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
      );

      await tester.pump();

      // Allow the RNT-08 mock context loader to complete.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        find.byType(RentalContractTerminationRequestScreen),
        findsOneWidget,
      );

      expect(
        find.text(
          'The Request Contract Termination screen is pending implementation.',
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'real app router opens RNT-09 Review Contract Termination screen',
    (WidgetTester tester) async {
      // Use the real pending-termination fixture so the complete
      // contractId + requestId route is exercised.
      appRouter.go(
        '/rentals/rental-contract-004/'
        'termination/rental-termination-request-001/review',
      );

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
      );

      await tester.pump();

      // Allow Contract Details and RNT-09 request mock reads to complete.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(
        find.byType(RentalContractTerminationReviewScreen),
        findsOneWidget,
      );

      expect(find.text('Review Contract Termination'), findsOneWidget);

      expect(
        find.text(
          'The Review Contract Termination screen is pending implementation.',
        ),
        findsNothing,
      );
    },
  );
}
