import 'dart:async';

import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_code_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rentals_home_screen.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_attention_card.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_card.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_contract_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildHomeScreen({
    RentalHomeLoader? loader,
    RentalContractCodeExecutor? contractCodeExecutor,
  }) {
    return ProviderScope(
      overrides: [
        rentalHomeLoaderProvider.overrideWithValue(
          loader ?? _defaultRentalHomeLoader,
        ),
        rentalContractCodeExecutorProvider.overrideWithValue(
          contractCodeExecutor ?? _successfulContractCodeExecutor,
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: RentalsHomeScreen())),
    );
  }

  Widget buildRoutedHome({required GoRouter router}) {
    return ProviderScope(
      overrides: [
        rentalHomeLoaderProvider.overrideWithValue(_defaultRentalHomeLoader),
        rentalContractCodeExecutorProvider.overrideWithValue(
          _successfulContractCodeExecutor,
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('RNT-01 displays approved Rentals Home content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildHomeScreen());

    await tester.pumpAndSettle();

    expect(find.text('Manage Your Rentals'), findsOneWidget);

    expect(find.text('ADD NEW CONTRACT'), findsOneWidget);

    expect(find.text('HAVE A CONTRACT CODE?'), findsOneWidget);

    expect(find.text('CONTINUE'), findsOneWidget);

    expect(find.text('Needs Attention'), findsNWidgets(2));

    expect(find.text('My Rentals'), findsOneWidget);

    expect(find.text('Apartment 12 Rental'), findsOneWidget);

    expect(find.text('Dabouq Home Rental'), findsOneWidget);

    expect(find.text('Jubeiha Apartment Rental'), findsOneWidget);

    expect(find.text('Shmeisani Studio Rental'), findsOneWidget);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets('RNT-01 filters rentals by Landlord and Tenant role', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildHomeScreen());

    await tester.pumpAndSettle();

    Finder contractTitle(String title) {
      return find.descendant(
        of: find.byType(RentalContractCard),
        matching: find.text(title),
      );
    }

    expect(contractTitle('Apartment 12 Rental'), findsOneWidget);

    expect(contractTitle('Dabouq Home Rental'), findsOneWidget);

    expect(contractTitle('Jubeiha Apartment Rental'), findsOneWidget);

    expect(contractTitle('Shmeisani Studio Rental'), findsOneWidget);

    final Finder landlordFilter = find.text('Landlord');

    await tester.ensureVisible(landlordFilter);

    await tester.tap(landlordFilter);

    await tester.pumpAndSettle();

    expect(contractTitle('Apartment 12 Rental'), findsOneWidget);

    expect(contractTitle('Jubeiha Apartment Rental'), findsOneWidget);

    expect(contractTitle('Dabouq Home Rental'), findsNothing);

    expect(contractTitle('Shmeisani Studio Rental'), findsNothing);

    final Finder tenantFilter = find.text('Tenant');

    await tester.tap(tenantFilter);

    await tester.pumpAndSettle();

    expect(contractTitle('Apartment 12 Rental'), findsNothing);

    expect(contractTitle('Jubeiha Apartment Rental'), findsNothing);

    expect(contractTitle('Dabouq Home Rental'), findsOneWidget);

    expect(contractTitle('Shmeisani Studio Rental'), findsOneWidget);
  });

  testWidgets(
    'RNT-01 submits Contract Code without showing protected preview',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildHomeScreen());

      await tester.pumpAndSettle();

      final Finder codeInput = find.byWidgetPredicate((Widget widget) {
        return widget is TextField &&
            widget.decoration?.hintText == 'Enter Contract Code';
      });

      await tester.enterText(codeInput, 'rnt9k2');

      await tester.pump();

      expect(find.text('RNT9K2'), findsOneWidget);

      final Finder continueButton = find.text('CONTINUE');

      await tester.ensureVisible(continueButton);

      await tester.tap(continueButton);

      await tester.pumpAndSettle();

      expect(
        find.text(
          'Your request was sent to the landlord '
          'for username verification.',
        ),
        findsOneWidget,
      );

      expect(find.text('Contract Preview'), findsNothing);

      expect(find.text('Rental Contract Preview'), findsNothing);

      expect(find.text('Landlord Details'), findsNothing);
    },
  );

  testWidgets('RNT-01 displays invalid Contract Code feedback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildHomeScreen(contractCodeExecutor: _invalidContractCodeExecutor),
    );

    await tester.pumpAndSettle();

    final Finder codeInput = find.byWidgetPredicate((Widget widget) {
      return widget is TextField &&
          widget.decoration?.hintText == 'Enter Contract Code';
    });

    await tester.enterText(codeInput, 'ABC999');

    await tester.pump();

    final Finder continueButton = find.text('CONTINUE');

    await tester.ensureVisible(continueButton);

    await tester.tap(continueButton);

    await tester.pumpAndSettle();

    expect(
      find.text('This Contract Code is invalid or unavailable.'),
      findsOneWidget,
    );
  });

  testWidgets('RNT-01 displays Rental Home load failure safely', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildHomeScreen(loader: _networkFailureRentalHomeLoader),
    );

    await tester.pumpAndSettle();

    expect(
      find.text(
        'Rental information could not be loaded. '
        'Check your connection.',
      ),
      findsOneWidget,
    );

    expect(find.text('Retry'), findsOneWidget);
  });

  test(
    'RNT-01 Contract Code provider blocks duplicate submit while loading',
    () async {
      final Completer<RentalContractCodeSubmissionResult> completer =
          Completer<RentalContractCodeSubmissionResult>();

      int executorCalls = 0;

      Future<RentalContractCodeSubmissionResult> executor(
        RentalContractCodeSubmissionRequest request,
      ) {
        executorCalls += 1;

        return completer.future;
      }

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalContractCodeExecutorProvider.overrideWithValue(executor),
        ],
      );

      addTearDown(container.dispose);

      final RentalContractCodeNotifier notifier = container.read(
        rentalContractCodeProvider.notifier,
      );

      final Future<RentalContractCodeSubmissionResult?> firstSubmission =
          notifier.submit('RNT9K2');

      final Future<RentalContractCodeSubmissionResult?> secondSubmission =
          notifier.submit('RNT9K2');

      expect(executorCalls, 1);

      expect(await secondSubmission, isNull);

      completer.complete(
        RentalContractCodeSubmissionResult(
          requestId: 'rental-link-request-test-001',
          status: RentalLinkRequestStatus.pending,
          submittedAt: DateTime(2026, 8, 10, 12),
        ),
      );

      final RentalContractCodeSubmissionResult? result = await firstSubmission;

      expect(result?.requestId, 'rental-link-request-test-001');

      expect(executorCalls, 1);

      expect(container.read(rentalContractCodeProvider).hasSucceeded, isTrue);
    },
  );

  test('RNT-01 Contract Code retry reuses the same Idempotency-Key', () async {
    final List<RentalContractCodeSubmissionRequest> requests =
        <RentalContractCodeSubmissionRequest>[];

    int attempt = 0;

    Future<RentalContractCodeSubmissionResult> executor(
      RentalContractCodeSubmissionRequest request,
    ) async {
      requests.add(request);

      attempt += 1;

      if (attempt == 1) {
        throw const RentalContractCodeFailure.network();
      }

      return RentalContractCodeSubmissionResult(
        requestId: 'rental-link-request-test-002',
        status: RentalLinkRequestStatus.pending,
        submittedAt: DateTime(2026, 8, 10, 12),
      );
    }

    final ProviderContainer container = ProviderContainer(
      overrides: [
        rentalContractCodeExecutorProvider.overrideWithValue(executor),
      ],
    );

    addTearDown(container.dispose);

    final RentalContractCodeNotifier notifier = container.read(
      rentalContractCodeProvider.notifier,
    );

    final RentalContractCodeSubmissionResult? firstResult = await notifier
        .submit(' rnt9k2 ');

    expect(firstResult, isNull);

    expect(requests, hasLength(1));

    expect(requests.first.code, 'RNT9K2');

    expect(
      container.read(rentalContractCodeProvider).failure?.type,
      RentalContractCodeFailureType.network,
    );

    final String firstIdempotencyKey = requests.first.idempotencyKey;

    final RentalContractCodeSubmissionResult? retryResult = await notifier
        .submit('RNT9K2');

    expect(retryResult?.requestId, 'rental-link-request-test-002');

    expect(requests, hasLength(2));

    expect(requests[1].idempotencyKey, firstIdempotencyKey);

    expect(container.read(rentalContractCodeProvider).hasSucceeded, isTrue);
  });

  testWidgets('RNT-01 Tenant Verification action opens RNT-05 route', (
    WidgetTester tester,
  ) async {
    final GoRouter router = _buildTestRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(buildRoutedHome(router: router));

    await tester.pumpAndSettle();

    final Finder attentionCard = find.ancestor(
      of: find.text('TENANT VERIFICATION'),
      matching: find.byType(RentalAttentionCard),
    );

    expect(attentionCard, findsOneWidget);

    await tester.ensureVisible(attentionCard);

    await tester.tap(attentionCard);

    await tester.pumpAndSettle();

    expect(find.text('TEST RNT-05'), findsOneWidget);

    expect(find.text('rental-link-request-001'), findsOneWidget);
  });

  testWidgets('RNT-01 Contract Review action opens RNT-06 route', (
    WidgetTester tester,
  ) async {
    final GoRouter router = _buildTestRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(buildRoutedHome(router: router));

    await tester.pumpAndSettle();

    final Finder attentionCard = find.ancestor(
      of: find.text('CONTRACT REVIEW'),
      matching: find.byType(RentalAttentionCard),
    );

    expect(attentionCard, findsOneWidget);

    await tester.ensureVisible(attentionCard);

    await tester.tap(attentionCard);

    await tester.pumpAndSettle();

    expect(find.text('Contract Review'), findsOneWidget);

    expect(find.text('Pending Tenant Review'), findsOneWidget);

    expect(find.text('Dabouq Home Rental'), findsOneWidget);

    expect(find.text('Lina Haddad'), findsOneWidget);
  });

  testWidgets('RNT-01 Contract card opens RNT-07 route when permitted', (
    WidgetTester tester,
  ) async {
    final GoRouter router = _buildTestRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(buildRoutedHome(router: router));

    await tester.pumpAndSettle();

    final Finder contractCard = find.ancestor(
      of: find.text('Jubeiha Apartment Rental'),
      matching: find.byType(RentalContractCard),
    );

    expect(contractCard, findsOneWidget);

    await tester.ensureVisible(contractCard);

    await tester.tap(contractCard);

    await tester.pumpAndSettle();

    expect(find.text('TEST RNT-07'), findsOneWidget);

    expect(find.text('rental-contract-003'), findsOneWidget);
  });

  testWidgets('RNT-01 Termination Review action opens RNT-09 route', (
    WidgetTester tester,
  ) async {
    final GoRouter router = _buildTestRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(buildRoutedHome(router: router));

    await tester.pumpAndSettle();

    final Finder attentionCard = find.ancestor(
      of: find.text('TERMINATION REQUEST'),
      matching: find.byType(RentalAttentionCard),
    );

    expect(attentionCard, findsOneWidget);

    await tester.ensureVisible(attentionCard);

    await tester.tap(attentionCard);

    await tester.pumpAndSettle();

    expect(find.text('TEST RNT-09'), findsOneWidget);

    expect(find.text('rental-contract-004'), findsOneWidget);

    expect(find.text('rental-termination-request-001'), findsOneWidget);
  });
}

Future<RentalHomeData> _defaultRentalHomeLoader() async {
  return RentalMockCatalog.homeData(DateTime(2026, 8, 10, 12));
}

Future<RentalHomeData> _networkFailureRentalHomeLoader() async {
  throw const RentalHomeFailure.network();
}

Future<RentalContractCodeSubmissionResult> _successfulContractCodeExecutor(
  RentalContractCodeSubmissionRequest request,
) async {
  return RentalContractCodeSubmissionResult(
    requestId: 'rental-link-request-test-success',
    status: RentalLinkRequestStatus.pending,
    submittedAt: DateTime(2026, 8, 10, 12),
  );
}

Future<RentalContractCodeSubmissionResult> _invalidContractCodeExecutor(
  RentalContractCodeSubmissionRequest request,
) async {
  throw const RentalContractCodeFailure.invalidCode();
}

GoRouter _buildTestRouter() {
  return GoRouter(
    initialLocation: AppRoutes.rentals,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.rentals,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: RentalsHomeScreen());
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'verification-requests/:requestId',
            builder: (BuildContext context, GoRouterState state) {
              return _TestRouteScreen(
                title: 'TEST RNT-05',
                values: <String>[state.pathParameters['requestId']!],
              );
            },
          ),
          GoRoute(
            path: ':contractId',
            builder: (BuildContext context, GoRouterState state) {
              return _TestRouteScreen(
                title: 'TEST RNT-07',
                values: <String>[state.pathParameters['contractId']!],
              );
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'tenant-review',
                builder: (BuildContext context, GoRouterState state) {
                  return RentalTenantContractReviewScreen(
                    contractId: state.pathParameters['contractId'] ?? '',
                  );
                },
              ),
              GoRoute(
                path: 'termination/:requestId/review',
                builder: (BuildContext context, GoRouterState state) {
                  return _TestRouteScreen(
                    title: 'TEST RNT-09',
                    values: <String>[
                      state.pathParameters['contractId']!,
                      state.pathParameters['requestId']!,
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _TestRouteScreen extends StatelessWidget {
  const _TestRouteScreen({required this.title, required this.values});

  final String title;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(title),
            for (final String value in values) Text(value),
          ],
        ),
      ),
    );
  }
}
