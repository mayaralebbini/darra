import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_code_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rentals_home_screen.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_attention_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('RNT-01 Returned With Notes action opens RNT-02 Edit route', (
    WidgetTester tester,
  ) async {
    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rentalHomeLoaderProvider.overrideWithValue(
            _returnedWithNotesHomeLoader,
          ),
          rentalContractCodeExecutorProvider.overrideWithValue(
            _successfulContractCodeExecutor,
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Returned Training Lease'), findsOneWidget);

    final Finder attentionCard = find.ancestor(
      of: find.text('CHANGES REQUESTED'),
      matching: find.byType(RentalAttentionCard),
    );

    expect(attentionCard, findsOneWidget);

    await tester.ensureVisible(attentionCard);

    await tester.tap(attentionCard);

    await tester.pumpAndSettle();

    expect(find.text('TEST RNT-02 EDIT'), findsOneWidget);

    expect(find.text('rental-contract-returned-001'), findsOneWidget);
  });
}

Future<RentalHomeData> _returnedWithNotesHomeLoader() async {
  return RentalHomeData(
    summary: const RentalHomeSummary(totalContracts: 1, needsAttentionCount: 1),
    permissions: const RentalHomePermissions(
      canCreateContract: true,
      canSubmitContractCode: true,
    ),
    needsAttention: <RentalNeedsAttentionItem>[
      RentalNeedsAttentionItem(
        type: RentalNeedsAttentionType.returnedWithNotes,
        contractId: 'rental-contract-returned-001',
        requestId: null,
        title: 'Contract returned with tenant notes',
        createdAt: DateTime(2026, 8, 10, 12),
      ),
    ],
    contracts: <RentalContractSummary>[
      RentalContractSummary(
        contractId: 'rental-contract-returned-001',
        displayId: 'RNT-1005',
        contractName: 'Returned Training Lease',
        role: RentalContractRole.landlord,
        status: RentalContractStatus.returnedWithNotes,
        propertyName: 'Training Apartment',
        otherPartyName: 'Training Tenant',
        monthlyRent: 450,
        paymentFrequencyMonths: 1,
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2027, 8, 31),
        permissions: const RentalContractPermissions(
          canOpen: true,
          canEdit: true,
          canReviewTenantVerification: false,
          canReviewContract: false,
          canRequestTermination: false,
          canReviewTermination: false,
        ),
      ),
    ],
  );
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

GoRouter _buildRouter() {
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
            path: ':contractId',
            builder: (BuildContext context, GoRouterState state) {
              return _TestRouteScreen(
                title: 'TEST RNT-07',
                values: <String>[state.pathParameters['contractId'] ?? ''],
              );
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'edit',
                builder: (BuildContext context, GoRouterState state) {
                  return _TestRouteScreen(
                    title: 'TEST RNT-02 EDIT',
                    values: <String>[state.pathParameters['contractId'] ?? ''],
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
