import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/wallet/presentation/screens/unified_wallet_screen.dart';
import 'package:darra_app/shared/navigation/darra_app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('real app router opens MOB-08 Unified Wallet screen', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.wallet);

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);

    expect(find.byType(UnifiedWalletScreen), findsOneWidget);

    expect(
      find.text('The Unified Wallet screen is pending implementation.'),
      findsNothing,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });

  testWidgets('real app router opens MOB-09 All Transactions route', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletTransactions);

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);

    expect(find.text('All Transactions'), findsWidgets);

    expect(
      find.text('The All Transactions screen is pending implementation.'),
      findsOneWidget,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });

  testWidgets('real app router opens MOB-10 Transaction Details route', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletTransactionDetails('wallet-transaction-001'));

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);

    expect(find.text('Transaction Details'), findsWidgets);

    expect(
      find.text('The Transaction Details screen is pending implementation.'),
      findsOneWidget,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });

  testWidgets('real app router opens MOB-11 Payment Details route', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletPaymentDetails('wallet-payment-001'));

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);

    expect(find.text('Payment Details'), findsWidgets);

    expect(
      find.text('The Payment Details screen is pending implementation.'),
      findsOneWidget,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });

  testWidgets('real app router opens MOB-16 Mock Payment Card route', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletCard);

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);

    expect(find.text('Mock Payment Card'), findsWidgets);

    expect(
      find.text('The Mock Payment Card screen is pending implementation.'),
      findsOneWidget,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });
}

Future<void> _pumpRouter(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        homeSummaryProvider.overrideWith((ref) async {
          return const HomeSummary(
            displayName: 'Demo User',
            activeJam3eteCycles: 2,
            rentalPaymentsDueSoon: 1,
            unreadNotifications: 3,
          );
        }),
      ],
      child: MaterialApp.router(routerConfig: appRouter),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();
}
