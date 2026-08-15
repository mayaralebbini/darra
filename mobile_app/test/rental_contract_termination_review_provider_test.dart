import 'dart:async';

import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_termination_review_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RNT-09 termination review read', () {
    test(
      'loads the pending request for the receiving contract party',
      () async {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);

        final RentalHomeData homeData = _reviewerHomeData();
        container.read(rentalHomeStoreProvider.notifier).save(homeData);

        final RentalTerminationReviewData data = await container.read(
          rentalTerminationReviewProvider(_reviewKey()).future,
        );

        expect(data.contract.contractId, 'rental-contract-004');
        expect(data.request.requestId, 'rental-termination-request-001');
        expect(data.contract.status, RentalContractStatus.terminationRequested);
        expect(data.request.status, RentalTerminationRequestStatus.pending);

        expect(data.request.requester.role, isNot(data.contract.role));
        expect(data.isCurrentUserRequester, isFalse);

        expect(data.request.permissions.canApprove, isTrue);
        expect(data.request.permissions.canReject, isTrue);

        expect(data.canApprove, isTrue);
        expect(data.canReject, isTrue);
        expect(data.canDecide, isTrue);
        expect(data.isReadOnly, isFalse);

        expect(data.request.reason.trim(), isNotEmpty);
        expect(data.request.decision, isNull);
      },
    );

    test(
      'rejects a route request ID that does not match the backend',
      () async {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(rentalHomeStoreProvider.notifier)
            .save(_reviewerHomeData());

        await expectLater(
          container.read(
            rentalTerminationReviewProvider((
              contractId: 'rental-contract-004',
              requestId: 'different-request-id',
            )).future,
          ),
          throwsA(
            _reviewFailure(
              RentalTerminationReviewFailureType.inconsistentResponse,
            ),
          ),
        );
      },
    );

    test('keeps the requester read-only and prevents self-review', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(rentalHomeStoreProvider.notifier)
          .save(_selfRequesterHomeData());

      final RentalTerminationReviewData data = await container.read(
        rentalTerminationReviewProvider((
          contractId: 'rental-contract-001',
          requestId: 'rental-contract-001-termination-request',
        )).future,
      );

      expect(data.request.status, RentalTerminationRequestStatus.pending);

      expect(data.isCurrentUserRequester, isTrue);

      expect(data.request.permissions.canApprove, isFalse);
      expect(data.request.permissions.canReject, isFalse);

      expect(data.canApprove, isFalse);
      expect(data.canReject, isFalse);
      expect(data.canDecide, isFalse);
      expect(data.isReadOnly, isTrue);
    });

    test(
      'maps protected request failure without exposing review data',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTerminationReviewRequestLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalTerminationReviewFailure.forbidden();
            }),
          ],
        );

        addTearDown(container.dispose);

        container
            .read(rentalHomeStoreProvider.notifier)
            .save(_reviewerHomeData());

        await expectLater(
          container.read(rentalTerminationReviewProvider(_reviewKey()).future),
          throwsA(_reviewFailure(RentalTerminationReviewFailureType.forbidden)),
        );
      },
    );
  });

  group('RNT-09 termination decisions', () {
    test(
      'approves pending request, terminates contract, and synchronizes Home',
      () async {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(rentalHomeStoreProvider.notifier)
            .save(_reviewerHomeData());

        final RentalTerminationReviewData loaded = await container.read(
          rentalTerminationReviewProvider(_reviewKey()).future,
        );

        expect(loaded.canApprove, isTrue);

        final ProviderSubscription<RentalTerminationReviewDecisionState>
        subscription = _keepDecisionControllerAlive(container);
        addTearDown(subscription.close);

        final RentalTerminationReviewDecisionController controller = container
            .read(rentalTerminationReviewDecisionControllerProvider.notifier);

        final RentalTerminationApprovalResult? result = await controller
            .approve(
              contractId: 'rental-contract-004',
              requestId: 'rental-termination-request-001',
            );

        expect(result, isNotNull);

        expect(result!.requestStatus, RentalTerminationRequestStatus.approved);
        expect(result.contractStatus, RentalContractStatus.terminated);

        final RentalTerminationReviewDecisionState state = container.read(
          rentalTerminationReviewDecisionControllerProvider,
        );

        expect(state.isSubmitting, isFalse);
        expect(state.action, isNull);
        expect(state.failure, isNull);
        expect(state.approvalResult, same(result));
        expect(state.rejectionResult, isNull);

        final RentalHomeData synchronizedHome = _requireHomeData(container);

        final RentalContractSummary contract = _requireContract(
          synchronizedHome,
          'rental-contract-004',
        );

        expect(contract.status, RentalContractStatus.terminated);

        expect(contract.permissions.canOpen, isTrue);
        expect(contract.permissions.canEdit, isFalse);
        expect(contract.permissions.canReviewTenantVerification, isFalse);
        expect(contract.permissions.canReviewContract, isFalse);
        expect(contract.permissions.canRequestTermination, isFalse);
        expect(contract.permissions.canReviewTermination, isFalse);

        expect(
          _hasTerminationAttention(
            synchronizedHome,
            contractId: 'rental-contract-004',
            requestId: 'rental-termination-request-001',
          ),
          isFalse,
        );
      },
    );

    test(
      'rejects pending request, keeps contract non-terminated, and syncs Home',
      () async {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(rentalHomeStoreProvider.notifier)
            .save(_reviewerHomeData());

        await container.read(
          rentalTerminationReviewProvider(_reviewKey()).future,
        );

        final ProviderSubscription<RentalTerminationReviewDecisionState>
        subscription = _keepDecisionControllerAlive(container);
        addTearDown(subscription.close);

        final RentalTerminationReviewDecisionController controller = container
            .read(rentalTerminationReviewDecisionControllerProvider.notifier);

        final RentalTerminationRejectionResult? result = await controller
            .reject(
              contractId: 'rental-contract-004',
              requestId: 'rental-termination-request-001',
              note: 'The simulated contract should continue.',
            );

        expect(result, isNotNull);

        expect(result!.requestStatus, RentalTerminationRequestStatus.rejected);
        expect(result.contractStatus, RentalContractStatus.terminationRejected);

        final RentalHomeData synchronizedHome = _requireHomeData(container);

        final RentalContractSummary contract = _requireContract(
          synchronizedHome,
          'rental-contract-004',
        );

        expect(contract.status, RentalContractStatus.terminationRejected);
        expect(contract.status == RentalContractStatus.terminated, isFalse);

        expect(contract.permissions.canEdit, isFalse);
        expect(contract.permissions.canRequestTermination, isFalse);
        expect(contract.permissions.canReviewTermination, isFalse);

        expect(
          _hasTerminationAttention(
            synchronizedHome,
            contractId: 'rental-contract-004',
            requestId: 'rental-termination-request-001',
          ),
          isFalse,
        );
      },
    );

    test('normalizes optional rejection note before executor call', () async {
      final List<RentalTerminationRejectCommand> commands =
          <RentalTerminationRejectCommand>[];

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationReviewRejectExecutorProvider.overrideWithValue((
            RentalTerminationRejectCommand command,
          ) async {
            commands.add(command);

            return RentalTerminationRejectionResult(
              requestId: command.requestId,
              contractId: 'rental-contract-004',
              requestStatus: RentalTerminationRequestStatus.rejected,
              contractStatus: RentalContractStatus.terminationRejected,
              decidedAt: DateTime.utc(2026, 8, 13, 11),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      container
          .read(rentalHomeStoreProvider.notifier)
          .save(_reviewerHomeData());

      final ProviderSubscription<RentalTerminationReviewDecisionState>
      subscription = _keepDecisionControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationReviewDecisionController controller = container
          .read(rentalTerminationReviewDecisionControllerProvider.notifier);

      final RentalTerminationRejectionResult? result = await controller.reject(
        contractId: 'rental-contract-004',
        requestId: 'rental-termination-request-001',
        note: '   Please keep the simulated contract active.   ',
      );

      expect(result, isNotNull);
      expect(commands, hasLength(1));

      expect(
        commands.single.note,
        'Please keep the simulated contract active.',
      );
    });

    test('converts whitespace-only rejection note to null', () async {
      final List<RentalTerminationRejectCommand> commands =
          <RentalTerminationRejectCommand>[];

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationReviewRejectExecutorProvider.overrideWithValue((
            RentalTerminationRejectCommand command,
          ) async {
            commands.add(command);

            return RentalTerminationRejectionResult(
              requestId: command.requestId,
              contractId: 'rental-contract-004',
              requestStatus: RentalTerminationRequestStatus.rejected,
              contractStatus: RentalContractStatus.terminationRejected,
              decidedAt: DateTime.utc(2026, 8, 13, 11),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      container
          .read(rentalHomeStoreProvider.notifier)
          .save(_reviewerHomeData());

      final ProviderSubscription<RentalTerminationReviewDecisionState>
      subscription = _keepDecisionControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationReviewDecisionController controller = container
          .read(rentalTerminationReviewDecisionControllerProvider.notifier);

      final RentalTerminationRejectionResult? result = await controller.reject(
        contractId: 'rental-contract-004',
        requestId: 'rental-termination-request-001',
        note: '       ',
      );

      expect(result, isNotNull);
      expect(commands, hasLength(1));
      expect(commands.single.note, isNull);
    });

    test('prevents duplicate decision while approval is in flight', () async {
      final Completer<RentalTerminationApprovalResult> completer =
          Completer<RentalTerminationApprovalResult>();

      int approveCallCount = 0;
      int rejectCallCount = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationReviewApproveExecutorProvider.overrideWithValue((
            RentalTerminationApproveCommand command,
          ) {
            approveCallCount += 1;
            return completer.future;
          }),
          rentalTerminationReviewRejectExecutorProvider.overrideWithValue((
            RentalTerminationRejectCommand command,
          ) async {
            rejectCallCount += 1;

            return RentalTerminationRejectionResult(
              requestId: command.requestId,
              contractId: 'rental-contract-004',
              requestStatus: RentalTerminationRequestStatus.rejected,
              contractStatus: RentalContractStatus.terminationRejected,
              decidedAt: DateTime.utc(2026, 8, 13, 11),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      container
          .read(rentalHomeStoreProvider.notifier)
          .save(_reviewerHomeData());

      final ProviderSubscription<RentalTerminationReviewDecisionState>
      subscription = _keepDecisionControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationReviewDecisionController controller = container
          .read(rentalTerminationReviewDecisionControllerProvider.notifier);

      final Future<RentalTerminationApprovalResult?> firstDecision = controller
          .approve(
            contractId: 'rental-contract-004',
            requestId: 'rental-termination-request-001',
          );

      final RentalTerminationReviewDecisionState decidingState = container.read(
        rentalTerminationReviewDecisionControllerProvider,
      );

      expect(decidingState.isSubmitting, isTrue);
      expect(decidingState.isApproving, isTrue);
      expect(approveCallCount, 1);

      final RentalTerminationRejectionResult? duplicateDecision =
          await controller.reject(
            contractId: 'rental-contract-004',
            requestId: 'rental-termination-request-001',
            note: 'Try to reject while approval is pending.',
          );

      expect(duplicateDecision, isNull);
      expect(approveCallCount, 1);
      expect(rejectCallCount, 0);

      completer.complete(
        RentalTerminationApprovalResult(
          requestId: 'rental-termination-request-001',
          contractId: 'rental-contract-004',
          requestStatus: RentalTerminationRequestStatus.approved,
          contractStatus: RentalContractStatus.terminated,
          effectiveAt: DateTime.utc(2026, 8, 13, 11),
        ),
      );

      final RentalTerminationApprovalResult? firstResult = await firstDecision;

      expect(firstResult, isNotNull);
      expect(approveCallCount, 1);
      expect(rejectCallCount, 0);
    });

    test(
      'state conflict is non-retryable and invalidates authoritative review',
      () async {
        int requestLoadCount = 0;

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTerminationReviewRequestLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              requestLoadCount += 1;
              return _pendingReviewRequest();
            }),
            rentalTerminationReviewApproveExecutorProvider.overrideWithValue((
              RentalTerminationApproveCommand command,
            ) async {
              throw RentalTerminationReviewFailure.stateConflict();
            }),
          ],
        );

        addTearDown(container.dispose);

        container
            .read(rentalHomeStoreProvider.notifier)
            .save(_reviewerHomeData());

        await container.read(
          rentalTerminationReviewProvider(_reviewKey()).future,
        );

        expect(requestLoadCount, 1);

        final ProviderSubscription<RentalTerminationReviewDecisionState>
        subscription = _keepDecisionControllerAlive(container);
        addTearDown(subscription.close);

        final RentalTerminationReviewDecisionController controller = container
            .read(rentalTerminationReviewDecisionControllerProvider.notifier);

        final RentalTerminationApprovalResult? result = await controller
            .approve(
              contractId: 'rental-contract-004',
              requestId: 'rental-termination-request-001',
            );

        expect(result, isNull);

        final RentalTerminationReviewDecisionState state = container.read(
          rentalTerminationReviewDecisionControllerProvider,
        );

        expect(
          state.failure?.type,
          RentalTerminationReviewFailureType.stateConflict,
        );
        expect(state.failure?.canRetry, isFalse);
        expect(state.failure?.requiresAuthoritativeReload, isTrue);

        await container.read(
          rentalTerminationReviewProvider(_reviewKey()).future,
        );

        expect(
          requestLoadCount,
          2,
          reason:
              'State conflict must invalidate the stale RNT-09 read so the '
              'next read reloads authoritative state.',
        );
      },
    );

    test('rejects inconsistent successful approval response', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationReviewApproveExecutorProvider.overrideWithValue((
            RentalTerminationApproveCommand command,
          ) async {
            return RentalTerminationApprovalResult(
              requestId: command.requestId,
              contractId: 'different-contract',
              requestStatus: RentalTerminationRequestStatus.approved,
              contractStatus: RentalContractStatus.terminated,
              effectiveAt: DateTime.utc(2026, 8, 13, 11),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      container
          .read(rentalHomeStoreProvider.notifier)
          .save(_reviewerHomeData());

      final ProviderSubscription<RentalTerminationReviewDecisionState>
      subscription = _keepDecisionControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationReviewDecisionController controller = container
          .read(rentalTerminationReviewDecisionControllerProvider.notifier);

      final RentalTerminationApprovalResult? result = await controller.approve(
        contractId: 'rental-contract-004',
        requestId: 'rental-termination-request-001',
      );

      expect(result, isNull);

      final RentalTerminationReviewDecisionState state = container.read(
        rentalTerminationReviewDecisionControllerProvider,
      );

      expect(state.approvalResult, isNull);
      expect(state.rejectionResult, isNull);

      expect(
        state.failure?.type,
        RentalTerminationReviewFailureType.inconsistentResponse,
      );
    });
  });
}

RentalTerminationReviewKey _reviewKey() {
  return (
    contractId: 'rental-contract-004',
    requestId: 'rental-termination-request-001',
  );
}

ProviderSubscription<RentalTerminationReviewDecisionState>
_keepDecisionControllerAlive(ProviderContainer container) {
  return container.listen<RentalTerminationReviewDecisionState>(
    rentalTerminationReviewDecisionControllerProvider,
    (
      RentalTerminationReviewDecisionState? previous,
      RentalTerminationReviewDecisionState next,
    ) {},
    fireImmediately: true,
  );
}

RentalHomeData _reviewerHomeData() {
  return RentalMockCatalog.homeData(DateTime(2026, 8, 10, 12));
}

RentalHomeData _selfRequesterHomeData() {
  final RentalContractSummary contract = RentalContractSummary(
    contractId: 'rental-contract-001',
    displayId: 'RNT-1001',
    contractName: 'Jubeiha Apartment Rental',
    role: RentalContractRole.landlord,
    status: RentalContractStatus.terminationRequested,
    propertyName: 'Jubeiha Apartment',
    otherPartyName: 'Demo Tenant',
    monthlyRent: 450,
    paymentFrequencyMonths: 1,
    startDate: DateTime(2026, 8, 1),
    endDate: DateTime(2027, 7, 31),
    permissions: const RentalContractPermissions(
      canOpen: true,
      canEdit: false,
      canReviewTenantVerification: false,
      canReviewContract: false,
      canRequestTermination: false,
      canReviewTermination: false,
    ),
  );

  return RentalHomeData(
    summary: const RentalHomeSummary(totalContracts: 1, needsAttentionCount: 0),
    permissions: const RentalHomePermissions(
      canCreateContract: true,
      canSubmitContractCode: true,
    ),
    needsAttention: const <RentalNeedsAttentionItem>[],
    contracts: <RentalContractSummary>[contract],
  );
}

RentalTerminationReviewRequest _pendingReviewRequest() {
  return RentalTerminationReviewRequest(
    requestId: 'rental-termination-request-001',
    contractId: 'rental-contract-004',
    status: RentalTerminationRequestStatus.pending,
    requester: const RentalTerminationReviewRequester(
      userId: 'user-landlord-linked',
      role: RentalContractRole.landlord,
      fullName: 'Demo Landlord',
    ),
    reason: 'The parties want to end the simulated rental relationship early.',
    requestedAt: DateTime.utc(2026, 8, 10, 9),
    permissions: const RentalTerminationReviewPermissions(
      canApprove: true,
      canReject: true,
    ),
    decision: null,
  );
}

RentalHomeData _requireHomeData(ProviderContainer container) {
  final RentalHomeData? data = container.read(rentalHomeStoreProvider);

  expect(
    data,
    isNotNull,
    reason:
        'A processed RNT-09 decision must synchronize the temporary '
        'RNT-01 Rentals Home store.',
  );

  return data!;
}

RentalContractSummary _requireContract(RentalHomeData data, String contractId) {
  return data.contracts.singleWhere(
    (RentalContractSummary contract) => contract.contractId == contractId,
  );
}

bool _hasTerminationAttention(
  RentalHomeData data, {
  required String contractId,
  required String requestId,
}) {
  return data.needsAttention.any(
    (RentalNeedsAttentionItem item) =>
        item.type == RentalNeedsAttentionType.terminationRequest &&
        item.contractId == contractId &&
        item.requestId == requestId,
  );
}

Matcher _reviewFailure(RentalTerminationReviewFailureType expectedType) {
  return isA<RentalTerminationReviewFailure>().having(
    (RentalTerminationReviewFailure failure) => failure.type,
    'type',
    expectedType,
  );
}
