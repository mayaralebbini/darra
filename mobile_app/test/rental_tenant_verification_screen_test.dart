import 'dart:async';

import 'package:darra_app/features/rentals/domain/models/rental_tenant_verification_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_verification_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('RNT-05 RentalTenantVerificationScreen', () {
    testWidgets('shows loading before the verification request arrives', (
      WidgetTester tester,
    ) async {
      final Completer<RentalTenantVerificationRequest> completer =
          Completer<RentalTenantVerificationRequest>();

      await tester.pumpWidget(
        _buildScreen(
          loader: (String requestId) {
            return completer.future;
          },
        ),
      );

      await tester.pump();

      expect(
        find.byKey(const Key('tenant-verification-loading')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('tenant-verification-requester-card')),
        findsNothing,
      );

      completer.complete(_buildRequest());

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('tenant-verification-loading')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('tenant-verification-requester-card')),
        findsOneWidget,
      );
    });

    testWidgets(
      'shows only the approved safe requester and contract information',
      (WidgetTester tester) async {
        await tester.pumpWidget(_buildScreen());

        await tester.pumpAndSettle();

        expect(
          find.text('Is this the intended tenant account?'),
          findsOneWidget,
        );

        expect(find.text('Demo Tenant'), findsOneWidget);
        expect(find.text('@tenant.demo'), findsOneWidget);

        expect(find.text('Apartment 12 Rental'), findsOneWidget);
        expect(find.text('RNT-1001'), findsOneWidget);
        expect(find.text('Al Yasmeen Apartment'), findsOneWidget);

        expect(find.text('PENDING'), findsOneWidget);

        expect(
          find.byKey(const Key('tenant-verification-approve-button')),
          findsOneWidget,
        );

        expect(
          find.byKey(const Key('tenant-verification-reject-button')),
          findsOneWidget,
        );

        // RNT-05 verifies the requesting username only.
        expect(find.text('Verified ID'), findsNothing);
        expect(find.text('#772-B'), findsNothing);
        expect(find.byType(Image), findsNothing);

        expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
      },
    );

    testWidgets('approves the intended username after explicit confirmation', (
      WidgetTester tester,
    ) async {
      int approveCalls = 0;
      String? capturedRequestId;

      await tester.pumpWidget(
        _buildScreen(
          approveExecutor: (String requestId) async {
            approveCalls += 1;
            capturedRequestId = requestId;

            return RentalTenantVerificationApproveResult(
              requestId: requestId,
              contractId: 'rental-contract-001',
              requestStatus: RentalTenantVerificationStatus.approved,
              contractStatus: 'WAITING_FOR_TENANT_REVIEW',
              tenant: const RentalTenantVerificationTenant(
                userId: 'user-tenant-001',
                username: 'tenant.demo',
                fullName: 'Demo Tenant',
              ),
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      final Finder approveButton = find.byKey(
        const Key('tenant-verification-approve-button'),
      );

      await tester.ensureVisible(approveButton);
      await tester.tap(approveButton);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('tenant-verification-approve-dialog')),
        findsOneWidget,
      );

      expect(
        find.text('Confirm that @tenant.demo is the intended tenant?'),
        findsOneWidget,
      );

      expect(approveCalls, 0);

      await tester.tap(
        find.byKey(const Key('tenant-verification-approve-confirm')),
      );

      await tester.pumpAndSettle();

      expect(approveCalls, 1);
      expect(capturedRequestId, 'rental-link-request-001');

      expect(find.text('APPROVED — ready for tenant review'), findsOneWidget);

      expect(
        find.text(
          'Tenant username approved. '
          'The contract is ready for tenant review.',
        ),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('tenant-verification-approve-button')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('tenant-verification-reject-button')),
        findsNothing,
      );
    });

    testWidgets(
      'rejects the username and forwards the optional normalized reason',
      (WidgetTester tester) async {
        int rejectCalls = 0;
        String? capturedRequestId;
        String? capturedReason;

        await tester.pumpWidget(
          _buildScreen(
            rejectExecutor: (String requestId, {String? reason}) async {
              rejectCalls += 1;
              capturedRequestId = requestId;
              capturedReason = reason;

              return RentalTenantVerificationRejectResult(
                requestId: requestId,
                contractId: 'rental-contract-001',
                requestStatus: RentalTenantVerificationStatus.rejected,
                contractStatus: 'TENANT_VERIFICATION_REJECTED',
              );
            },
          ),
        );

        await tester.pumpAndSettle();

        final Finder rejectButton = find.byKey(
          const Key('tenant-verification-reject-button'),
        );

        await tester.ensureVisible(rejectButton);
        await tester.tap(rejectButton);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('tenant-verification-reject-dialog')),
          findsOneWidget,
        );

        expect(find.text('Reject this username request?'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('tenant-verification-reject-reason')),
          '  This is not the intended tenant account.  ',
        );

        await tester.tap(
          find.byKey(const Key('tenant-verification-reject-confirm')),
        );

        await tester.pumpAndSettle();

        expect(rejectCalls, 1);
        expect(capturedRequestId, 'rental-link-request-001');

        expect(capturedReason, 'This is not the intended tenant account.');

        expect(find.text('REJECTED — username not linked'), findsOneWidget);

        expect(find.text('Tenant username request rejected.'), findsOneWidget);

        expect(
          find.byKey(const Key('tenant-verification-approve-button')),
          findsNothing,
        );

        expect(
          find.byKey(const Key('tenant-verification-reject-button')),
          findsNothing,
        );
      },
    );

    testWidgets('already approved request is displayed read-only', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _buildScreen(
          loader: (String requestId) async {
            return _buildRequest(
              status: RentalTenantVerificationStatus.approved,
              permissions: const RentalTenantVerificationPermissions.readOnly(),
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('APPROVED — ready for tenant review'), findsOneWidget);

      expect(
        find.byKey(const Key('tenant-verification-read-only-status')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('tenant-verification-approve-button')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('tenant-verification-reject-button')),
        findsNothing,
      );

      expect(
        find.textContaining(
          'This does not approve the contract on the tenant\'s behalf.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('permission failure hides protected request information', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _buildScreen(
          loader: (String requestId) async {
            throw RentalTenantVerificationFailure.permissionDenied();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Access Not Available'), findsOneWidget);

      expect(
        find.text('You do not have access to this verification request.'),
        findsOneWidget,
      );

      expect(find.text('Demo Tenant'), findsNothing);
      expect(find.text('@tenant.demo'), findsNothing);
      expect(find.text('Apartment 12 Rental'), findsNothing);
      expect(find.text('Al Yasmeen Apartment'), findsNothing);

      expect(
        find.byKey(const Key('tenant-verification-requester-card')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('tenant-verification-contract-summary')),
        findsNothing,
      );
    });

    testWidgets('retry reloads a temporary unavailable request', (
      WidgetTester tester,
    ) async {
      int loadCalls = 0;

      await tester.pumpWidget(
        _buildScreen(
          loader: (String requestId) async {
            loadCalls += 1;

            if (loadCalls == 1) {
              throw RentalTenantVerificationFailure.unavailable();
            }

            return _buildRequest();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(loadCalls, 1);

      expect(find.text('Unable to Load Request'), findsOneWidget);

      expect(
        find.byKey(const Key('tenant-verification-retry-button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('tenant-verification-retry-button')),
      );

      await tester.pumpAndSettle();

      expect(loadCalls, 2);

      expect(
        find.byKey(const Key('tenant-verification-requester-card')),
        findsOneWidget,
      );

      expect(find.text('Demo Tenant'), findsOneWidget);
      expect(find.text('@tenant.demo'), findsOneWidget);
    });

    testWidgets('Open Contract navigates using the authoritative contractId', (
      WidgetTester tester,
    ) async {
      final GoRouter router = _buildTestRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rentalTenantVerificationLoaderProvider.overrideWithValue(
              _successfulLoader,
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pumpAndSettle();

      final Finder openContractButton = find.byKey(
        const Key('tenant-verification-open-contract-button'),
      );

      await tester.ensureVisible(openContractButton);
      await tester.tap(openContractButton);

      await tester.pumpAndSettle();

      expect(find.text('TEST RNT-07'), findsOneWidget);

      expect(find.text('rental-contract-001'), findsOneWidget);
    });
  });
}

Widget _buildScreen({
  RentalTenantVerificationLoader? loader,
  RentalTenantVerificationApproveExecutor? approveExecutor,
  RentalTenantVerificationRejectExecutor? rejectExecutor,
}) {
  return ProviderScope(
    overrides: [
      rentalTenantVerificationLoaderProvider.overrideWithValue(
        loader ?? _successfulLoader,
      ),
      rentalTenantVerificationApproveExecutorProvider.overrideWithValue(
        approveExecutor ?? _successfulApproveExecutor,
      ),
      rentalTenantVerificationRejectExecutorProvider.overrideWithValue(
        rejectExecutor ?? _successfulRejectExecutor,
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: const RentalTenantVerificationScreen(
        requestId: 'rental-link-request-001',
      ),
    ),
  );
}

Future<RentalTenantVerificationRequest> _successfulLoader(
  String requestId,
) async {
  return _buildRequest(requestId: requestId);
}

Future<RentalTenantVerificationApproveResult> _successfulApproveExecutor(
  String requestId,
) async {
  return const RentalTenantVerificationApproveResult(
    requestId: 'rental-link-request-001',
    contractId: 'rental-contract-001',
    requestStatus: RentalTenantVerificationStatus.approved,
    contractStatus: 'WAITING_FOR_TENANT_REVIEW',
    tenant: RentalTenantVerificationTenant(
      userId: 'user-tenant-001',
      username: 'tenant.demo',
      fullName: 'Demo Tenant',
    ),
  );
}

Future<RentalTenantVerificationRejectResult> _successfulRejectExecutor(
  String requestId, {
  String? reason,
}) async {
  return const RentalTenantVerificationRejectResult(
    requestId: 'rental-link-request-001',
    contractId: 'rental-contract-001',
    requestStatus: RentalTenantVerificationStatus.rejected,
    contractStatus: 'TENANT_VERIFICATION_REJECTED',
  );
}

RentalTenantVerificationRequest _buildRequest({
  String requestId = 'rental-link-request-001',
  RentalTenantVerificationStatus status =
      RentalTenantVerificationStatus.pending,
  RentalTenantVerificationPermissions permissions =
      const RentalTenantVerificationPermissions(
        canApprove: true,
        canReject: true,
      ),
}) {
  return RentalTenantVerificationRequest(
    requestId: requestId,
    contractId: 'rental-contract-001',
    contractDisplayId: 'RNT-1001',
    contractName: 'Apartment 12 Rental',
    propertyName: 'Al Yasmeen Apartment',
    requester: const RentalTenantVerificationRequester(
      userId: 'user-tenant-001',
      username: 'tenant.demo',
      fullName: 'Demo Tenant',
      initials: 'DT',
    ),
    status: status,
    requestedAt: DateTime.utc(2026, 8, 10, 9, 20),
    permissions: permissions,
  );
}

GoRouter _buildTestRouter() {
  return GoRouter(
    initialLocation: '/rentals/verification-requests/rental-link-request-001',
    routes: <RouteBase>[
      GoRoute(
        path: '/rentals',
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Center(child: Text('TEST RENTALS HOME')));
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'verification-requests/:requestId',
            builder: (BuildContext context, GoRouterState state) {
              return RentalTenantVerificationScreen(
                requestId: state.pathParameters['requestId']!,
              );
            },
          ),
          GoRoute(
            path: ':contractId',
            builder: (BuildContext context, GoRouterState state) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Text('TEST RNT-07'),
                      Text(state.pathParameters['contractId']!),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}
