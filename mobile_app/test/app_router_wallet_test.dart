import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/wallet/domain/models/mock_payment_card_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transaction_details_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transactions_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/mock_payment_card_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_payment_details_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transaction_details_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transactions_provider.dart';
import 'package:darra_app/features/wallet/presentation/screens/mock_payment_card_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/unified_wallet_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_payment_details_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transaction_details_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transactions_screen.dart';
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

  testWidgets('real app router opens MOB-09 All Transactions screen', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletTransactions);

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);
    expect(find.byType(WalletTransactionsScreen), findsOneWidget);

    expect(find.text('All Transactions'), findsWidgets);
    expect(find.text('Filter Transactions'), findsOneWidget);
    expect(find.text('All Modules'), findsOneWidget);

    expect(
      find.text('The All Transactions screen is pending implementation.'),
      findsNothing,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });

  testWidgets('real app router opens MOB-10 Transaction Details screen', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletTransactionDetails('wallet-transaction-1001'));

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);
    expect(find.byType(WalletTransactionDetailsScreen), findsOneWidget);

    expect(find.text('Transaction Details'), findsWidgets);
    expect(find.text('Rental Received'), findsWidgets);
    expect(find.text('+1,200.00 JOD'), findsOneWidget);

    expect(
      find.text('The Transaction Details screen is pending implementation.'),
      findsNothing,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });

  testWidgets('real app router opens MOB-11 Payment Details screen', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletPaymentDetails('wallet-payment-2001'));

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);
    expect(find.byType(WalletPaymentDetailsScreen), findsOneWidget);

    expect(find.text('Payment Details'), findsWidgets);

    expect(
      find.byKey(const Key('wallet-payment-details-content')),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('wallet-payment-details-amount')),
      findsOneWidget,
    );

    expect(find.text('1,200.00 JOD'), findsOneWidget);
    expect(find.text('RNT-1001-P001'), findsWidgets);
    expect(find.text('Dabouq Apartment'), findsWidgets);
    expect(find.text('PAID'), findsOneWidget);

    expect(
      find.text('The Payment Details screen is pending implementation.'),
      findsNothing,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });

  testWidgets('real app router opens MOB-16 Mock Payment Card screen', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.walletCard);

    await _pumpRouter(tester);

    expect(find.byType(DarraAppShell), findsOneWidget);
    expect(find.byType(MockPaymentCardScreen), findsOneWidget);

    expect(find.text('Mock Payment Card'), findsWidgets);
    expect(find.text('TRAINING / DEMO CARD'), findsOneWidget);
    expect(find.text('••••  ••••  ••••  4242'), findsOneWidget);

    expect(
      find.text('The Mock Payment Card screen is pending implementation.'),
      findsNothing,
    );

    expect(find.text('Page Not Found'), findsNothing);
  });
}

Future<void> _pumpRouter(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileLoaderProvider.overrideWithValue(
          () async => const DarraProfileSummary(
            userId: 'user-001',
            fullName: 'Rana Khalil',
            username: 'ranakh',
            jam3eteCount: 3,
            rentalContractsCount: 1,
            walletBalance: 1200,
            currencyCode: 'JOD',
            permissions: DarraProfilePermissions(
              canEditProfile: true,
              canManageMockCard: true,
              canOpenSettings: true,
            ),
          ),
        ),
        mockPaymentCardLoaderProvider.overrideWithValue(
          () async => MockPaymentCard(
            mockCardId: 'mock-card-001',
            status: MockPaymentCardStatus.active,
            last4: '4242',
            expiryMonth: 12,
            expiryYear: 2030,
            createdAt: DateTime(2026, 8, 17, 10, 30),
          ),
        ),
        homeSummaryProvider.overrideWith((ref) async {
          return const HomeSummary(
            displayName: 'Demo User',
            activeJam3eteCycles: 2,
            rentalPaymentsDueSoon: 1,
            unreadNotifications: 3,
          );
        }),
        walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
          () async => const WalletTransactionFilterOptions(
            jam3eteSources: <WalletTransactionSourceOption>[
              WalletTransactionSourceOption(
                sourceObjectId: 'association-001',
                module: WalletTransactionModule.jam3ete,
                displayName: 'Family Circle',
              ),
            ],
            rentalSources: <WalletTransactionSourceOption>[
              WalletTransactionSourceOption(
                sourceObjectId: 'rental-contract-001',
                module: WalletTransactionModule.rentals,
                displayName: 'Dabouq Apartment',
              ),
            ],
          ),
        ),
        walletTransactionsPageLoaderProvider.overrideWithValue((
          WalletTransactionsQuery query,
        ) async {
          return WalletTransactionsPage(
            transactions: <WalletTransactionRecord>[
              WalletTransactionRecord(
                transactionId: 'wallet-transaction-1001',
                paymentId: 'wallet-payment-2001',
                type: WalletTransactionType.rentalReceived,
                status: WalletTransactionStatus.completed,
                title: 'Rental Received',
                sourceObjectId: 'rental-contract-001',
                sourceDisplayName: 'Dabouq Apartment',
                canOpenSource: true,
                amount: 1200,
                occurredAt: DateTime(2026, 8, 16, 18),
              ),
            ],
            hasMore: false,
          );
        }),
        walletTransactionDetailsLoaderProvider.overrideWithValue((
          String transactionId,
        ) async {
          return WalletTransactionDetails(
            transaction: WalletTransactionRecord(
              transactionId: transactionId,
              paymentId: 'wallet-payment-2001',
              type: WalletTransactionType.rentalReceived,
              status: WalletTransactionStatus.completed,
              title: 'Rental Received',
              sourceObjectId: 'rental-contract-001',
              sourceDisplayName: 'Dabouq Apartment',
              canOpenSource: true,
              amount: 1200,
              occurredAt: DateTime(2026, 8, 16, 18, 30),
            ),
            currencyCode: 'JOD',
          );
        }),
        walletPaymentDetailsLoaderProvider.overrideWithValue((
          String paymentId,
        ) async {
          return WalletPaymentDetails(
            paymentId: paymentId,
            paymentNumber: 'RNT-1001-P001',
            source: const WalletPaymentSource(
              module: WalletTransactionModule.rentals,
              objectId: 'rental-contract-001',
              displayName: 'Dabouq Apartment',
              canOpen: true,
            ),
            amount: 1200,
            currencyCode: 'JOD',
            status: WalletPaymentStatus.paid,
            dueDate: DateTime(2026, 8, 16),
            coverage: WalletRentalPaymentCoverage(
              periodStart: DateTime(2026, 8, 1),
              periodEnd: DateTime(2026, 8, 31),
            ),
            paidAt: DateTime(2026, 8, 16, 18, 30),
            transactionId: 'wallet-transaction-1001',
            canOpenTransaction: true,
            timeline: <WalletPaymentTimelineEvent>[
              WalletPaymentTimelineEvent(
                status: WalletPaymentStatus.scheduled,
                occurredAt: DateTime(2026, 8, 9),
              ),
              WalletPaymentTimelineEvent(
                status: WalletPaymentStatus.due,
                occurredAt: DateTime(2026, 8, 16),
              ),
              WalletPaymentTimelineEvent(
                status: WalletPaymentStatus.paid,
                occurredAt: DateTime(2026, 8, 16, 18, 30),
              ),
            ],
          );
        }),
      ],
      child: MaterialApp.router(routerConfig: appRouter),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();
}
