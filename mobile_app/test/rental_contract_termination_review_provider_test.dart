import 'dart:async';

import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_termination_review_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RNT-09 termination review read', () {
    test(
      'loads the pending request for the receiving contract party',
      () async {
        final ProviderContainer container = _reviewContainer();
        addTearDown(container.dispose);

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
        final ProviderContainer container = _reviewContainer();
        addTearDown(container.dispose);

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
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalContractDetailsLoaderProvider.overrideWithValue(
            (String contractId) async => _selfRequesterContractDetails(),
          ),
          rentalTerminationReviewRequestLoaderProvider.overrideWithValue(
            (String contractId) async => _selfRequesterReviewRequest(),
          ),
        ],
      );
      addTearDown(container.dispose);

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
            rentalContractDetailsLoaderProvider.overrideWithValue(
              (String contractId) async => _reviewerContractDetails(),
            ),
            rentalTerminationReviewRequestLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalTerminationReviewFailure.forbidden();
            }),
          ],
        );

        addTearDown(container.dispose);

        await expectLater(
          container.read(rentalTerminationReviewProvider(_reviewKey()).future),
          throwsA(_reviewFailure(RentalTerminationReviewFailureType.forbidden)),
        );
      },
    );
  });

  group('RNT-09 termination decisions', () {
    test(
      'approves pending request and keeps the backend result authoritative',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue(
              (String contractId) async => _reviewerContractDetails(),
            ),
            rentalTerminationReviewRequestLoaderProvider.overrideWithValue(
              (String contractId) async => _pendingReviewRequest(),
            ),
            rentalTerminationReviewApproveExecutorProvider.overrideWithValue((
              RentalTerminationApproveCommand command,
            ) async {
              return RentalTerminationApprovalResult(
                requestId: command.requestId,
                contractId: 'rental-contract-004',
                requestStatus: RentalTerminationRequestStatus.approved,
                contractStatus: RentalContractStatus.terminated,
                effectiveAt: DateTime.utc(2026, 8, 13, 11),
              );
            }),
          ],
        );
        addTearDown(container.dispose);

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
      },
    );

    test(
      'rejects pending request without locally treating it as terminated',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTerminationReviewRejectExecutorProvider.overrideWithValue((
              RentalTerminationRejectCommand command,
            ) async {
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
        expect(
          result.contractStatus == RentalContractStatus.terminated,
          isFalse,
        );

        final RentalTerminationReviewDecisionState state = container.read(
          rentalTerminationReviewDecisionControllerProvider,
        );
        expect(state.failure, isNull);
        expect(state.rejectionResult, same(result));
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
            rentalContractDetailsLoaderProvider.overrideWithValue(
              (String contractId) async => _reviewerContractDetails(),
            ),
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

ProviderContainer _reviewContainer() {
  return ProviderContainer(
    overrides: [
      rentalContractDetailsLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        expect(contractId, 'rental-contract-004');
        return _reviewerContractDetails();
      }),
      rentalTerminationReviewRequestLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        expect(contractId, 'rental-contract-004');
        return _pendingReviewRequest();
      }),
    ],
  );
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

RentalContractDetails _reviewerContractDetails() {
  return _terminationContractDetails(
    contractId: 'rental-contract-004',
    displayId: 'RNT-1004',
    contractName: 'Training Termination Rental',
    role: RentalContractRole.tenant,
    requesterRole: RentalContractRole.landlord,
    canReviewTermination: true,
    requestId: 'rental-termination-request-001',
  );
}

RentalContractDetails _selfRequesterContractDetails() {
  return _terminationContractDetails(
    contractId: 'rental-contract-001',
    displayId: 'RNT-1001',
    contractName: 'Jubeiha Apartment Rental',
    role: RentalContractRole.landlord,
    requesterRole: RentalContractRole.landlord,
    canReviewTermination: false,
    requestId: 'rental-contract-001-termination-request',
  );
}

RentalContractDetails _terminationContractDetails({
  required String contractId,
  required String displayId,
  required String contractName,
  required RentalContractRole role,
  required RentalContractRole requesterRole,
  required bool canReviewTermination,
  required String requestId,
}) {
  return RentalContractDetails(
    contractId: contractId,
    displayId: displayId,
    contractName: contractName,
    role: role,
    status: RentalContractStatus.terminationRequested,
    revisionNumber: 2,
    landlord: const RentalContractDetailsParty(
      userId: 'user-landlord-linked',
      fullName: 'Demo Landlord',
    ),
    tenant: const RentalContractDetailsParty(
      userId: 'user-tenant-current',
      fullName: 'Demo Tenant',
    ),
    property: const RentalContractDetailsProperty(
      name: 'Training Property',
      type: RentalPropertyType.apartment,
      governorate: 'Amman',
      cityArea: 'Jubeiha',
      detailedAddress: 'Training address only',
      buildingNumber: '10',
      floorNumber: '2',
      unitNumber: '4',
      rooms: 3,
      bathrooms: 2,
      approximateAreaSqM: 140,
      furnished: false,
      description: 'Synthetic property used only for tests.',
    ),
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 12, 31),
    description: 'Synthetic contract used only for tests.',
    terms: 'Training terms only.',
    notes: null,
    payment: null,
    termination: RentalContractDetailsTerminationSummary(
      requestId: requestId,
      status: 'PENDING',
      requestedAt: DateTime.utc(2026, 8, 10, 9),
      requestedByRole: requesterRole,
    ),
    permissions: RentalContractDetailsPermissions(
      canEdit: false,
      canRequestTermination: false,
      canReviewTermination: canReviewTermination,
    ),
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

RentalTerminationReviewRequest _selfRequesterReviewRequest() {
  return RentalTerminationReviewRequest(
    requestId: 'rental-contract-001-termination-request',
    contractId: 'rental-contract-001',
    status: RentalTerminationRequestStatus.pending,
    requester: const RentalTerminationReviewRequester(
      userId: 'user-landlord-current',
      role: RentalContractRole.landlord,
      fullName: 'Demo Landlord',
    ),
    reason: 'The landlord requested the simulated termination.',
    requestedAt: DateTime.utc(2026, 8, 10, 9),
    permissions: const RentalTerminationReviewPermissions.none(),
    decision: null,
  );
}

Matcher _reviewFailure(RentalTerminationReviewFailureType expectedType) {
  return isA<RentalTerminationReviewFailure>().having(
    (RentalTerminationReviewFailure failure) => failure.type,
    'type',
    expectedType,
  );
}
