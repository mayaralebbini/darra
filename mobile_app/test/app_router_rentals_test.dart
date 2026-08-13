import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('real app router opens RNT-07 Contract Details screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
    );

    appRouter.go('/rentals/rental-contract-001');

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(RentalContractDetailsScreen), findsOneWidget);

    expect(
      find.text(
        'The Rental Contract Details screen is pending implementation.',
      ),
      findsNothing,
    );
  });
}
