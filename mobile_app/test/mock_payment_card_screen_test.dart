import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/wallet/domain/models/mock_payment_card_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/mock_payment_card_provider.dart';
import 'package:darra_app/features/wallet/presentation/screens/mock_payment_card_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('MOB-16 Mock Payment Card screen', () {
    testWidgets('renders active demo card without sensitive card inputs', (
      WidgetTester tester,
    ) async {
      await _pumpMockCard(tester, card: _card());

      expect(find.byType(MockPaymentCardScreen), findsOneWidget);
      expect(find.text('TRAINING / DEMO CARD'), findsOneWidget);
      expect(find.text('••••  ••••  ••••  4242'), findsOneWidget);
      expect(find.text('Rana Khalil'), findsWidgets);
      expect(find.text('12/30'), findsOneWidget);
      expect(find.text('DARRA Demo'), findsOneWidget);

      expect(find.text('Card Number'), findsNothing);
      expect(find.text('CVV'), findsNothing);
      expect(find.text('Edit Card Details'), findsNothing);
      expect(find.text('Save Changes'), findsNothing);
      expect(find.byType(TextFormField), findsNothing);
    });

    testWidgets('empty state creates a system-generated mock card', (
      WidgetTester tester,
    ) async {
      await _pumpMockCard(
        tester,
        card: null,
        creator: () async => _card(last4: '5050'),
      );

      expect(find.text('No Mock Card'), findsOneWidget);
      expect(find.text('Create Mock Card'), findsOneWidget);

      await tester.tap(find.byKey(const Key('mock-card-create-button')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('••••  ••••  ••••  5050'), findsOneWidget);
      expect(find.text('Mock card created.'), findsOneWidget);
    });

    testWidgets('remove requires confirmation and cancel preserves card', (
      WidgetTester tester,
    ) async {
      int removeCalls = 0;

      await _pumpMockCard(
        tester,
        card: _card(),
        remover: (String mockCardId) async {
          removeCalls++;
        },
      );

      await _ensureVisibleAndTap(
        tester,
        find.byKey(const Key('mock-card-remove-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Remove Mock Card?'), findsOneWidget);
      expect(
        find.textContaining('Past simulated payments and transactions'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(removeCalls, 0);
      expect(find.text('••••  ••••  ••••  4242'), findsOneWidget);
    });

    testWidgets('confirmed remove returns to no-card state', (
      WidgetTester tester,
    ) async {
      String? removedMockCardId;

      await _pumpMockCard(
        tester,
        card: _card(),
        remover: (String mockCardId) async {
          removedMockCardId = mockCardId;
        },
      );

      await _ensureVisibleAndTap(
        tester,
        find.byKey(const Key('mock-card-remove-button')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(removedMockCardId, 'mock-card-001');
      expect(find.text('No Mock Card'), findsOneWidget);
      expect(find.text('Mock card removed.'), findsOneWidget);
    });

    testWidgets('profile name is the card-holder source of truth', (
      WidgetTester tester,
    ) async {
      await _pumpMockCard(
        tester,
        card: _card(),
        profile: _profile(fullName: 'Rana Ahmad Khalil'),
      );

      expect(find.text('Rana Ahmad Khalil'), findsWidgets);
      expect(find.text('Rana Khalil'), findsNothing);
    });

    testWidgets('profile permission denial prevents card data loading', (
      WidgetTester tester,
    ) async {
      int cardLoads = 0;

      await _pumpMockCard(
        tester,
        profile: _profile(
          permissions: const DarraProfilePermissions(
            canEditProfile: true,
            canManageMockCard: false,
            canOpenSettings: true,
          ),
        ),
        loader: () async {
          cardLoads++;
          return _card();
        },
      );

      expect(find.text('Mock Card Unavailable'), findsOneWidget);
      expect(
        find.text('You are not allowed to manage a mock payment card.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('mock-card-visual')), findsNothing);
      expect(cardLoads, 0);
    });

    testWidgets('initial authentication failure hides protected card data', (
      WidgetTester tester,
    ) async {
      await _pumpMockCard(
        tester,
        cardFailure: MockPaymentCardFailure.authenticationRequired(),
      );

      expect(find.text('Session Required'), findsOneWidget);
      expect(find.byKey(const Key('mock-payment-card-content')), findsNothing);
      expect(find.text('••••  ••••  ••••  4242'), findsNothing);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('authentication failure during create hides protected state', (
      WidgetTester tester,
    ) async {
      await _pumpMockCard(
        tester,
        card: null,
        creator: () async {
          throw MockPaymentCardFailure.authenticationRequired();
        },
      );

      await tester.tap(find.byKey(const Key('mock-card-create-button')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Session Required'), findsOneWidget);
      expect(find.byKey(const Key('mock-payment-card-content')), findsNothing);
      expect(find.text('No Mock Card'), findsNothing);
    });

    testWidgets('already-exists conflict refreshes authoritative card', (
      WidgetTester tester,
    ) async {
      int loadCalls = 0;

      await _pumpMockCard(
        tester,
        loader: () async {
          loadCalls++;
          return loadCalls == 1 ? null : _card(last4: '7777');
        },
        creator: () async {
          throw MockPaymentCardFailure.alreadyExists();
        },
      );

      await tester.tap(find.byKey(const Key('mock-card-create-button')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('A mock card already exists.'), findsOneWidget);
      expect(find.text('••••  ••••  ••••  7777'), findsOneWidget);
    });

    testWidgets('retryable initial failure can recover', (
      WidgetTester tester,
    ) async {
      int loadCalls = 0;

      await _pumpMockCard(
        tester,
        loader: () async {
          loadCalls++;

          if (loadCalls == 1) {
            throw MockPaymentCardFailure.network();
          }

          return _card();
        },
      );

      expect(find.text('Mock Card Unavailable'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('••••  ••••  ••••  4242'), findsOneWidget);
      expect(loadCalls, 2);
    });
  });
}

Future<void> _ensureVisibleAndTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<GoRouter> _pumpMockCard(
  WidgetTester tester, {
  DarraProfileSummary? profile,
  MockPaymentCard? card,
  MockPaymentCardFailure? cardFailure,
  MockPaymentCardLoader? loader,
  MockPaymentCardCreator? creator,
  MockPaymentCardRemover? remover,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.walletCard,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.walletCard,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: MockPaymentCardScreen());
        },
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Wallet Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Profile Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Login Destination'));
        },
      ),
    ],
  );

  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileLoaderProvider.overrideWithValue(
          () async => profile ?? _profile(),
        ),
        mockPaymentCardLoaderProvider.overrideWithValue(
          loader ??
              () async {
                if (cardFailure != null) {
                  throw cardFailure;
                }

                return card;
              },
        ),
        if (creator != null)
          mockPaymentCardCreatorProvider.overrideWithValue(creator),
        if (remover != null)
          mockPaymentCardRemoverProvider.overrideWithValue(remover),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();

  return router;
}

DarraProfileSummary _profile({
  String fullName = 'Rana Khalil',
  DarraProfilePermissions permissions = const DarraProfilePermissions(
    canEditProfile: true,
    canManageMockCard: true,
    canOpenSettings: true,
  ),
}) {
  return DarraProfileSummary(
    userId: 'user-001',
    fullName: fullName,
    username: 'ranakh',
    jam3eteCount: 3,
    rentalContractsCount: 1,
    walletBalance: 1200,
    currencyCode: 'JOD',
    permissions: permissions,
  );
}

MockPaymentCard _card({String last4 = '4242'}) {
  return MockPaymentCard(
    mockCardId: 'mock-card-001',
    status: MockPaymentCardStatus.active,
    last4: last4,
    expiryMonth: 12,
    expiryYear: 2030,
    createdAt: DateTime(2026, 8, 17, 10, 30),
  );
}
