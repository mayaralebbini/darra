import 'dart:async';

import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_termination_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RNT-08 termination context', () {
    test('loads an eligible authoritative contract context', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(rentalHomeStoreProvider.notifier).save(_homeData());

      final RentalTerminationRequestContext context = await container.read(
        rentalTerminationRequestContextProvider('rental-contract-001').future,
      );

      expect(context.contractId, 'rental-contract-001');
      expect(context.displayId, 'RNT-1001');
      expect(context.contractName, 'Jubeiha Apartment Rental');
      expect(context.role, RentalContractRole.landlord);
      expect(context.contractStatus, RentalContractStatus.active);
      expect(context.otherPartyName, 'Demo Tenant');
      expect(context.canRequestTermination, isTrue);
      expect(context.hasPendingTermination, isFalse);
      expect(context.isEligibleToRequest, isTrue);
    });

    test('loads an existing pending termination as non-requestable', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(rentalHomeStoreProvider.notifier)
          .save(
            _homeData(
              status: RentalContractStatus.terminationRequested,
              canRequestTermination: false,
            ),
          );

      final RentalTerminationRequestContext context = await container.read(
        rentalTerminationRequestContextProvider('rental-contract-001').future,
      );

      expect(context.contractStatus, RentalContractStatus.terminationRequested);
      expect(context.hasPendingTermination, isTrue);
      expect(context.canRequestTermination, isFalse);
      expect(context.isEligibleToRequest, isFalse);
    });

    test('rejects a blank route contract ID before loading', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      await expectLater(
        container.read(rentalTerminationRequestContextProvider('   ').future),
        throwsA(_terminationFailure(RentalTerminationFailureType.notFound)),
      );
    });

    test('rejects a mismatched authoritative context response', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationContextLoaderProvider.overrideWithValue((
            String contractId,
          ) async {
            return const RentalTerminationRequestContext(
              contractId: 'different-contract',
              displayId: 'RNT-9999',
              contractName: 'Different Contract',
              role: RentalContractRole.landlord,
              contractStatus: RentalContractStatus.active,
              otherPartyName: 'Demo Tenant',
              canRequestTermination: true,
              hasPendingTermination: false,
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(
          rentalTerminationRequestContextProvider('rental-contract-001').future,
        ),
        throwsA(
          _terminationFailure(
            RentalTerminationFailureType.inconsistentResponse,
          ),
        ),
      );
    });
  });

  group('RNT-08 termination submission', () {
    test(
      'normalizes reason, creates pending request, and synchronizes requester',
      () async {
        final List<RentalTerminationRequestCommand> commands =
            <RentalTerminationRequestCommand>[];

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTerminationRequestExecutorProvider.overrideWithValue((
              RentalTerminationRequestCommand command,
            ) async {
              commands.add(command);

              return _successResult();
            }),
          ],
        );

        addTearDown(container.dispose);

        container.read(rentalHomeStoreProvider.notifier).save(_homeData());

        final ProviderSubscription<RentalTerminationSubmissionState>
        subscription = _keepControllerAlive(container);
        addTearDown(subscription.close);

        final RentalTerminationRequestController controller = container.read(
          rentalTerminationRequestControllerProvider.notifier,
        );

        final RentalTerminationRequestResult? result = await controller.submit(
          contractId: 'rental-contract-001',
          reason: '  Moving to another home.  ',
        );

        expect(result, isNotNull);
        expect(result!.requestId, 'rental-termination-001');
        expect(result.status, RentalTerminationRequestStatus.pending);
        expect(
          result.contractStatus,
          RentalContractStatus.terminationRequested,
        );

        expect(commands, hasLength(1));
        expect(commands.single.contractId, 'rental-contract-001');
        expect(commands.single.reason, 'Moving to another home.');
        expect(commands.single.idempotencyKey.trim(), isNotEmpty);

        final RentalTerminationSubmissionState submissionState = container.read(
          rentalTerminationRequestControllerProvider,
        );

        expect(submissionState.isSubmitting, isFalse);
        expect(submissionState.pendingCommand, isNull);
        expect(submissionState.failure, isNull);
        expect(submissionState.result, same(result));

        final RentalHomeData? homeData = container.read(
          rentalHomeStoreProvider,
        );

        expect(homeData, isNotNull);

        final RentalContractSummary synchronizedContract =
            homeData!.contracts.single;

        expect(
          synchronizedContract.status,
          RentalContractStatus.terminationRequested,
        );
        expect(synchronizedContract.permissions.canRequestTermination, isFalse);
        expect(synchronizedContract.permissions.canReviewTermination, isFalse);

        // The requester must not fabricate the other party's attention item.
        expect(homeData.needsAttention, isEmpty);
        expect(homeData.summary.needsAttentionCount, 0);
      },
    );

    test('rejects whitespace-only reason without calling executor', () async {
      int executorCalls = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationRequestExecutorProvider.overrideWithValue((
            RentalTerminationRequestCommand command,
          ) async {
            executorCalls += 1;

            return _successResult();
          }),
        ],
      );

      addTearDown(container.dispose);

      final ProviderSubscription<RentalTerminationSubmissionState>
      subscription = _keepControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationRequestController controller = container.read(
        rentalTerminationRequestControllerProvider.notifier,
      );

      final RentalTerminationRequestResult? result = await controller.submit(
        contractId: 'rental-contract-001',
        reason: '     ',
      );

      expect(result, isNull);
      expect(executorCalls, 0);

      final RentalTerminationSubmissionState state = container.read(
        rentalTerminationRequestControllerProvider,
      );

      expect(state.failure?.type, RentalTerminationFailureType.invalidRequest);
      expect(state.pendingCommand, isNull);
      expect(state.hasRetryableFailure, isFalse);
    });

    test('prevents duplicate in-flight submission', () async {
      final Completer<RentalTerminationRequestResult> completer =
          Completer<RentalTerminationRequestResult>();

      int executorCalls = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationRequestExecutorProvider.overrideWithValue((
            RentalTerminationRequestCommand command,
          ) {
            executorCalls += 1;
            return completer.future;
          }),
        ],
      );

      addTearDown(container.dispose);

      container.read(rentalHomeStoreProvider.notifier).save(_homeData());

      final ProviderSubscription<RentalTerminationSubmissionState>
      subscription = _keepControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationRequestController controller = container.read(
        rentalTerminationRequestControllerProvider.notifier,
      );

      final Future<RentalTerminationRequestResult?> firstSubmission = controller
          .submit(
            contractId: 'rental-contract-001',
            reason: 'Moving to another home.',
          );

      expect(
        container.read(rentalTerminationRequestControllerProvider).isSubmitting,
        isTrue,
      );

      final RentalTerminationRequestResult? duplicateResult = await controller
          .submit(
            contractId: 'rental-contract-001',
            reason: 'Moving to another home.',
          );

      expect(duplicateResult, isNull);
      expect(executorCalls, 1);

      completer.complete(_successResult());

      final RentalTerminationRequestResult? firstResult = await firstSubmission;

      expect(firstResult, isNotNull);
      expect(executorCalls, 1);
    });

    test('retry reuses the same Idempotency-Key', () async {
      final List<RentalTerminationRequestCommand> commands =
          <RentalTerminationRequestCommand>[];

      int executorCalls = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationRequestExecutorProvider.overrideWithValue((
            RentalTerminationRequestCommand command,
          ) async {
            executorCalls += 1;
            commands.add(command);

            if (executorCalls == 1) {
              throw const RentalTerminationFailure.network();
            }

            return _successResult();
          }),
        ],
      );

      addTearDown(container.dispose);

      container.read(rentalHomeStoreProvider.notifier).save(_homeData());

      final ProviderSubscription<RentalTerminationSubmissionState>
      subscription = _keepControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationRequestController controller = container.read(
        rentalTerminationRequestControllerProvider.notifier,
      );

      final RentalTerminationRequestResult? firstResult = await controller
          .submit(
            contractId: 'rental-contract-001',
            reason: 'Moving to another home.',
          );

      expect(firstResult, isNull);

      final RentalTerminationSubmissionState failedState = container.read(
        rentalTerminationRequestControllerProvider,
      );

      expect(failedState.failure?.type, RentalTerminationFailureType.network);
      expect(failedState.hasRetryableFailure, isTrue);
      expect(failedState.pendingCommand, isNotNull);

      final String originalIdempotencyKey =
          failedState.pendingCommand!.idempotencyKey;

      final RentalTerminationRequestResult? retryResult = await controller
          .retry();

      expect(retryResult, isNotNull);
      expect(executorCalls, 2);
      expect(commands, hasLength(2));
      expect(commands[1].idempotencyKey, originalIdempotencyKey);
      expect(commands[1].idempotencyKey, commands[0].idempotencyKey);

      final RentalTerminationSubmissionState finalState = container.read(
        rentalTerminationRequestControllerProvider,
      );

      expect(finalState.pendingCommand, isNull);
      expect(finalState.failure, isNull);
      expect(finalState.result, isNotNull);
    });

    test(
      'a changed reason after retryable failure creates a new key',
      () async {
        final List<RentalTerminationRequestCommand> commands =
            <RentalTerminationRequestCommand>[];

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTerminationRequestExecutorProvider.overrideWithValue((
              RentalTerminationRequestCommand command,
            ) async {
              commands.add(command);
              throw const RentalTerminationFailure.network();
            }),
          ],
        );

        addTearDown(container.dispose);

        final ProviderSubscription<RentalTerminationSubmissionState>
        subscription = _keepControllerAlive(container);
        addTearDown(subscription.close);

        final RentalTerminationRequestController controller = container.read(
          rentalTerminationRequestControllerProvider.notifier,
        );

        await controller.submit(
          contractId: 'rental-contract-001',
          reason: 'First reason.',
        );

        final String firstKey = container
            .read(rentalTerminationRequestControllerProvider)
            .pendingCommand!
            .idempotencyKey;

        await controller.submit(
          contractId: 'rental-contract-001',
          reason: 'Updated reason.',
        );

        final RentalTerminationSubmissionState secondState = container.read(
          rentalTerminationRequestControllerProvider,
        );

        expect(commands, hasLength(2));
        expect(commands[0].reason, 'First reason.');
        expect(commands[1].reason, 'Updated reason.');
        expect(commands[1].idempotencyKey, isNot(firstKey));
        expect(
          secondState.pendingCommand?.idempotencyKey,
          commands[1].idempotencyKey,
        );
      },
    );

    test(
      'non-retryable already-pending failure does not preserve command',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTerminationRequestExecutorProvider.overrideWithValue((
              RentalTerminationRequestCommand command,
            ) async {
              throw const RentalTerminationFailure.alreadyPending();
            }),
          ],
        );

        addTearDown(container.dispose);

        final ProviderSubscription<RentalTerminationSubmissionState>
        subscription = _keepControllerAlive(container);
        addTearDown(subscription.close);

        final RentalTerminationRequestController controller = container.read(
          rentalTerminationRequestControllerProvider.notifier,
        );

        final RentalTerminationRequestResult? result = await controller.submit(
          contractId: 'rental-contract-001',
          reason: 'Moving to another home.',
        );

        expect(result, isNull);

        final RentalTerminationSubmissionState state = container.read(
          rentalTerminationRequestControllerProvider,
        );

        expect(
          state.failure?.type,
          RentalTerminationFailureType.alreadyPending,
        );
        expect(state.failure?.canRetry, isFalse);
        expect(state.pendingCommand, isNull);
        expect(state.hasRetryableFailure, isFalse);
      },
    );

    test('rejects inconsistent successful backend response', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTerminationRequestExecutorProvider.overrideWithValue((
            RentalTerminationRequestCommand command,
          ) async {
            return RentalTerminationRequestResult(
              requestId: 'rental-termination-invalid',
              contractId: command.contractId,
              status: RentalTerminationRequestStatus.approved,
              contractStatus: RentalContractStatus.terminated,
              requestedByRole: RentalContractRole.landlord,
              requestedAt: DateTime.utc(2026, 8, 13, 7, 30),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      final ProviderSubscription<RentalTerminationSubmissionState>
      subscription = _keepControllerAlive(container);
      addTearDown(subscription.close);

      final RentalTerminationRequestController controller = container.read(
        rentalTerminationRequestControllerProvider.notifier,
      );

      final RentalTerminationRequestResult? result = await controller.submit(
        contractId: 'rental-contract-001',
        reason: 'Moving to another home.',
      );

      expect(result, isNull);

      final RentalTerminationSubmissionState state = container.read(
        rentalTerminationRequestControllerProvider,
      );

      expect(
        state.failure?.type,
        RentalTerminationFailureType.inconsistentResponse,
      );
      expect(state.pendingCommand, isNull);
      expect(state.result, isNull);
    });
  });

  group('RNT-08 status contract', () {
    test('maps supported termination request API statuses', () {
      expect(
        RentalTerminationRequestStatusX.fromApiValue('PENDING'),
        RentalTerminationRequestStatus.pending,
      );

      expect(
        RentalTerminationRequestStatusX.fromApiValue('approved'),
        RentalTerminationRequestStatus.approved,
      );

      expect(
        RentalTerminationRequestStatusX.fromApiValue(' rejected '),
        RentalTerminationRequestStatus.rejected,
      );

      expect(RentalTerminationRequestStatus.pending.apiValue, 'PENDING');
    });

    test('rejects unsupported termination request API status', () {
      expect(
        () => RentalTerminationRequestStatusX.fromApiValue('CANCELLED'),
        throwsArgumentError,
      );
    });
  });
}

ProviderSubscription<RentalTerminationSubmissionState> _keepControllerAlive(
  ProviderContainer container,
) {
  return container.listen<RentalTerminationSubmissionState>(
    rentalTerminationRequestControllerProvider,
    (
      RentalTerminationSubmissionState? previous,
      RentalTerminationSubmissionState next,
    ) {},
    fireImmediately: true,
  );
}

RentalHomeData _homeData({
  RentalContractStatus status = RentalContractStatus.active,
  bool canRequestTermination = true,
  bool canReviewTermination = false,
}) {
  final RentalContractSummary contract = RentalContractSummary(
    contractId: 'rental-contract-001',
    displayId: 'RNT-1001',
    contractName: 'Jubeiha Apartment Rental',
    role: RentalContractRole.landlord,
    status: status,
    propertyName: 'Jubeiha Apartment',
    otherPartyName: 'Demo Tenant',
    monthlyRent: 450,
    paymentFrequencyMonths: 1,
    startDate: DateTime(2026, 8, 1),
    endDate: DateTime(2027, 7, 31),
    permissions: RentalContractPermissions(
      canOpen: true,
      canEdit: false,
      canReviewTenantVerification: false,
      canReviewContract: false,
      canRequestTermination: canRequestTermination,
      canReviewTermination: canReviewTermination,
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

RentalTerminationRequestResult _successResult() {
  return RentalTerminationRequestResult(
    requestId: 'rental-termination-001',
    contractId: 'rental-contract-001',
    status: RentalTerminationRequestStatus.pending,
    contractStatus: RentalContractStatus.terminationRequested,
    requestedByRole: RentalContractRole.landlord,
    requestedAt: DateTime.utc(2026, 8, 13, 7, 30),
  );
}

Matcher _terminationFailure(RentalTerminationFailureType expectedType) {
  return isA<RentalTerminationFailure>().having(
    (RentalTerminationFailure failure) => failure.type,
    'type',
    expectedType,
  );
}
