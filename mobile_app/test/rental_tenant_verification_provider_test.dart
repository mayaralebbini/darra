import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_verification_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_verification_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RentalTenantVerificationNotifier', () {
    test('loads a pending verification request', () async {
      final RentalTenantVerificationRequest pendingRequest = _buildRequest();

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTenantVerificationLoaderProvider.overrideWithValue((
            String requestId,
          ) async {
            expect(requestId, 'rental-link-request-001');

            return pendingRequest;
          }),
        ],
      );

      addTearDown(container.dispose);

      final RentalTenantVerificationNotifier notifier = container.read(
        rentalTenantVerificationProvider.notifier,
      );

      final RentalTenantVerificationRequest? result = await notifier.load(
        'rental-link-request-001',
      );

      final RentalTenantVerificationState state = container.read(
        rentalTenantVerificationProvider,
      );

      expect(result, isNotNull);
      expect(state.isReady, isTrue);
      expect(state.requestId, 'rental-link-request-001');
      expect(state.request?.status, RentalTenantVerificationStatus.pending);
      expect(state.canApprove, isTrue);
      expect(state.canReject, isTrue);
      expect(state.failure, isNull);
    });

    test('approves a pending username once and becomes read-only', () async {
      int approveCallCount = 0;

      final RentalTenantVerificationRequest pendingRequest = _buildRequest();

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTenantVerificationLoaderProvider.overrideWithValue(
            (String requestId) async => pendingRequest,
          ),
          rentalTenantVerificationApproveExecutorProvider.overrideWithValue((
            String requestId,
          ) async {
            approveCallCount++;

            return RentalTenantVerificationApproveResult(
              requestId: requestId,
              contractId: pendingRequest.contractId,
              requestStatus: RentalTenantVerificationStatus.approved,
              contractStatus: 'WAITING_FOR_TENANT_REVIEW',
              tenant: RentalTenantVerificationTenant(
                userId: pendingRequest.requester.userId,
                username: pendingRequest.requester.username,
                fullName: pendingRequest.requester.fullName,
              ),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      final RentalTenantVerificationNotifier notifier = container.read(
        rentalTenantVerificationProvider.notifier,
      );

      await notifier.load(pendingRequest.requestId);

      final RentalTenantVerificationApproveResult? result = await notifier
          .approve();

      final RentalTenantVerificationState state = container.read(
        rentalTenantVerificationProvider,
      );

      expect(result, isNotNull);
      expect(approveCallCount, 1);

      expect(state.request?.status, RentalTenantVerificationStatus.approved);

      expect(state.request?.isReadOnly, isTrue);
      expect(state.canApprove, isFalse);
      expect(state.canReject, isFalse);

      expect(
        state.feedbackMessage,
        'Tenant username approved. '
        'The contract is ready for tenant review.',
      );

      final RentalHomeData homeData = _requireRentalHomeData(container);
      final RentalContractSummary synchronizedContract = _requireContract(
        homeData,
        pendingRequest.contractId,
      );

      expect(
        synchronizedContract.status,
        RentalContractStatus.waitingForTenantReview,
      );
      expect(synchronizedContract.otherPartyName, 'Demo Tenant');
      expect(
        synchronizedContract.permissions.canReviewTenantVerification,
        isFalse,
      );
      expect(
        _hasTenantVerificationAttention(
          homeData,
          requestId: pendingRequest.requestId,
          contractId: pendingRequest.contractId,
        ),
        isFalse,
      );
      expect(
        homeData.summary.needsAttentionCount,
        homeData.needsAttention.length,
      );

      final RentalTenantVerificationApproveResult? secondAttempt =
          await notifier.approve();

      expect(secondAttempt, isNull);
      expect(approveCallCount, 1);
    });

    test(
      'rejects a request and forwards an optional normalized reason',
      () async {
        String? capturedReason;
        int rejectCallCount = 0;

        final RentalTenantVerificationRequest pendingRequest = _buildRequest();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantVerificationLoaderProvider.overrideWithValue(
              (String requestId) async => pendingRequest,
            ),
            rentalTenantVerificationRejectExecutorProvider.overrideWithValue((
              String requestId, {
              String? reason,
            }) async {
              rejectCallCount++;
              capturedReason = reason;

              return RentalTenantVerificationRejectResult(
                requestId: requestId,
                contractId: pendingRequest.contractId,
                requestStatus: RentalTenantVerificationStatus.rejected,
                contractStatus: 'TENANT_VERIFICATION_REJECTED',
              );
            }),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantVerificationNotifier notifier = container.read(
          rentalTenantVerificationProvider.notifier,
        );

        await notifier.load(pendingRequest.requestId);

        final RentalTenantVerificationRejectResult? result = await notifier
            .reject(reason: '  This is not the intended tenant account.  ');

        final RentalTenantVerificationState state = container.read(
          rentalTenantVerificationProvider,
        );

        expect(result, isNotNull);
        expect(rejectCallCount, 1);

        expect(capturedReason, 'This is not the intended tenant account.');

        expect(state.request?.status, RentalTenantVerificationStatus.rejected);

        expect(state.request?.isReadOnly, isTrue);
        expect(state.canApprove, isFalse);
        expect(state.canReject, isFalse);

        expect(state.feedbackMessage, 'Tenant username request rejected.');

        final RentalHomeData homeData = _requireRentalHomeData(container);
        final RentalContractSummary synchronizedContract = _requireContract(
          homeData,
          pendingRequest.contractId,
        );

        expect(
          synchronizedContract.status,
          RentalContractStatus.tenantVerificationRejected,
        );
        expect(synchronizedContract.otherPartyName, isNull);
        expect(
          synchronizedContract.permissions.canReviewTenantVerification,
          isFalse,
        );
        expect(
          _hasTenantVerificationAttention(
            homeData,
            requestId: pendingRequest.requestId,
            contractId: pendingRequest.contractId,
          ),
          isFalse,
        );
        expect(
          homeData.summary.needsAttentionCount,
          homeData.needsAttention.length,
        );
      },
    );

    test(
      'reloads authoritative state when decision was already processed',
      () async {
        int loadCallCount = 0;
        int approveCallCount = 0;

        final RentalTenantVerificationRequest pendingRequest = _buildRequest();

        final RentalTenantVerificationRequest approvedRequest = _buildRequest(
          status: RentalTenantVerificationStatus.approved,
          permissions: const RentalTenantVerificationPermissions.readOnly(),
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantVerificationLoaderProvider.overrideWithValue((
              String requestId,
            ) async {
              loadCallCount++;

              if (loadCallCount == 1) {
                return pendingRequest;
              }

              return approvedRequest;
            }),
            rentalTenantVerificationApproveExecutorProvider.overrideWithValue((
              String requestId,
            ) async {
              approveCallCount++;

              throw RentalTenantVerificationFailure.alreadyProcessed();
            }),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantVerificationNotifier notifier = container.read(
          rentalTenantVerificationProvider.notifier,
        );

        await notifier.load(pendingRequest.requestId);

        expect(
          container.read(rentalTenantVerificationProvider).request?.status,
          RentalTenantVerificationStatus.pending,
        );

        final RentalTenantVerificationApproveResult? result = await notifier
            .approve();

        final RentalTenantVerificationState state = container.read(
          rentalTenantVerificationProvider,
        );

        expect(result, isNull);
        expect(approveCallCount, 1);
        expect(loadCallCount, 2);

        expect(state.isReady, isTrue);

        expect(state.request?.status, RentalTenantVerificationStatus.approved);

        expect(state.request?.isReadOnly, isTrue);

        expect(
          state.feedbackMessage,
          'This verification request was refreshed '
          'to its latest status.',
        );

        final RentalHomeData homeData = _requireRentalHomeData(container);
        final RentalContractSummary synchronizedContract = _requireContract(
          homeData,
          pendingRequest.contractId,
        );

        expect(
          synchronizedContract.status,
          RentalContractStatus.waitingForTenantReview,
        );
        expect(synchronizedContract.otherPartyName, 'Demo Tenant');
        expect(
          synchronizedContract.permissions.canReviewTenantVerification,
          isFalse,
        );
        expect(
          _hasTenantVerificationAttention(
            homeData,
            requestId: pendingRequest.requestId,
            contractId: pendingRequest.contractId,
          ),
          isFalse,
        );
      },
    );

    test('hides protected data when permission is denied', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTenantVerificationLoaderProvider.overrideWithValue((
            String requestId,
          ) async {
            throw RentalTenantVerificationFailure.permissionDenied();
          }),
        ],
      );

      addTearDown(container.dispose);

      final RentalTenantVerificationNotifier notifier = container.read(
        rentalTenantVerificationProvider.notifier,
      );

      final RentalTenantVerificationRequest? result = await notifier.load(
        'rental-link-request-001',
      );

      final RentalTenantVerificationState state = container.read(
        rentalTenantVerificationProvider,
      );

      expect(result, isNull);
      expect(state.hasFailure, isTrue);
      expect(state.request, isNull);
      expect(state.hasProtectedData, isFalse);

      expect(
        state.failure?.type,
        RentalTenantVerificationFailureType.permissionDenied,
      );

      expect(
        state.failure?.message,
        'You do not have access to this verification request.',
      );
    });
  });
}

RentalHomeData _requireRentalHomeData(ProviderContainer container) {
  final RentalHomeData? data = container.read(rentalHomeStoreProvider);

  expect(
    data,
    isNotNull,
    reason:
        'A processed RNT-05 decision must synchronize the temporary '
        'RNT-01 Rental Home store.',
  );

  return data!;
}

RentalContractSummary _requireContract(RentalHomeData data, String contractId) {
  return data.contracts.singleWhere(
    (RentalContractSummary contract) => contract.contractId == contractId,
  );
}

bool _hasTenantVerificationAttention(
  RentalHomeData data, {
  required String requestId,
  required String contractId,
}) {
  return data.needsAttention.any(
    (RentalNeedsAttentionItem item) =>
        item.type == RentalNeedsAttentionType.tenantVerification &&
        item.requestId == requestId &&
        item.contractId == contractId,
  );
}

RentalTenantVerificationRequest _buildRequest({
  RentalTenantVerificationStatus status =
      RentalTenantVerificationStatus.pending,
  RentalTenantVerificationPermissions permissions =
      const RentalTenantVerificationPermissions(
        canApprove: true,
        canReject: true,
      ),
}) {
  return RentalTenantVerificationRequest(
    requestId: 'rental-link-request-001',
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
