import 'dart:async';

import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_contract_review_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_contract_review_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RentalTenantContractReviewNotifier', () {
    test('loads the authoritative pending tenant review', () async {
      final RentalTenantContractReview pendingReview = _buildReview();

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTenantContractReviewLoaderProvider.overrideWithValue((
            String contractId,
          ) async {
            expect(contractId, 'rental-contract-002');

            return pendingReview;
          }),
        ],
      );

      addTearDown(container.dispose);

      final RentalTenantContractReviewNotifier notifier = container.read(
        rentalTenantContractReviewProvider.notifier,
      );

      final RentalTenantContractReview? result = await notifier.load(
        'rental-contract-002',
      );

      final RentalTenantContractReviewState state = container.read(
        rentalTenantContractReviewProvider,
      );

      expect(result, isNotNull);
      expect(state.isReady, isTrue);
      expect(state.contractId, 'rental-contract-002');
      expect(state.review?.revisionNumber, 2);
      expect(state.review?.status, RentalContractStatus.waitingForTenantReview);
      expect(state.review?.contractName, 'Dabouq Home Rental');
      expect(state.review?.landlord.fullName, 'Lina Haddad');
      expect(state.review?.schedule.length, 4);
      expect(state.review?.revisionHistory.length, 1);
      expect(state.canApprove, isTrue);
      expect(state.canReturnWithNotes, isTrue);
      expect(state.failure, isNull);
    });

    test(
      'approves the current revision once and synchronizes Rentals Home',
      () async {
        int approveCallCount = 0;

        final RentalTenantContractReview pendingReview = _buildReview();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantContractReviewLoaderProvider.overrideWithValue(
              (String contractId) async => pendingReview,
            ),
            rentalTenantContractReviewApproveExecutorProvider.overrideWithValue(
              (String contractId, {required int revisionNumber}) async {
                approveCallCount++;

                expect(contractId, pendingReview.contractId);
                expect(revisionNumber, pendingReview.revisionNumber);

                return RentalTenantContractReviewApproveResult(
                  contractId: contractId,
                  status: RentalContractStatus.approved,
                  revisionNumber: revisionNumber,
                  approvedAt: DateTime.utc(2026, 8, 12, 8, 30),
                );
              },
            ),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantContractReviewNotifier notifier = container.read(
          rentalTenantContractReviewProvider.notifier,
        );

        await notifier.load(pendingReview.contractId);

        final RentalTenantContractReviewApproveResult? result = await notifier
            .approve();

        final RentalTenantContractReviewState state = container.read(
          rentalTenantContractReviewProvider,
        );

        expect(result, isNotNull);
        expect(approveCallCount, 1);

        expect(state.isReady, isTrue);
        expect(state.review?.status, RentalContractStatus.approved);
        expect(state.review?.isReadOnly, isTrue);
        expect(state.canApprove, isFalse);
        expect(state.canReturnWithNotes, isFalse);
        expect(state.feedbackMessage, 'Contract approved successfully.');

        final RentalHomeData homeData = _requireRentalHomeData(container);

        final RentalContractSummary synchronizedContract = _requireContract(
          homeData,
          pendingReview.contractId,
        );

        expect(synchronizedContract.status, RentalContractStatus.approved);
        expect(synchronizedContract.permissions.canReviewContract, isFalse);

        expect(
          _hasTenantReviewAttention(
            homeData,
            contractId: pendingReview.contractId,
          ),
          isFalse,
        );

        expect(
          homeData.summary.needsAttentionCount,
          homeData.needsAttention.length,
        );

        final RentalTenantContractReviewApproveResult? secondAttempt =
            await notifier.approve();

        expect(secondAttempt, isNull);
        expect(approveCallCount, 1);
      },
    );

    test(
      'returns the current revision with normalized notes and synchronizes tenant Home',
      () async {
        int returnCallCount = 0;
        String? capturedNotes;

        final RentalTenantContractReview pendingReview = _buildReview();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantContractReviewLoaderProvider.overrideWithValue(
              (String contractId) async => pendingReview,
            ),
            rentalTenantContractReviewReturnExecutorProvider.overrideWithValue((
              String contractId, {
              required int revisionNumber,
              required String notes,
            }) async {
              returnCallCount++;
              capturedNotes = notes;

              expect(contractId, pendingReview.contractId);
              expect(revisionNumber, pendingReview.revisionNumber);

              return RentalTenantContractReviewReturnResult(
                contractId: contractId,
                status: RentalContractStatus.returnedWithNotes,
                revisionNumber: revisionNumber,
                returnedAt: DateTime.utc(2026, 8, 12, 8, 45),
              );
            }),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantContractReviewNotifier notifier = container.read(
          rentalTenantContractReviewProvider.notifier,
        );

        await notifier.load(pendingReview.contractId);

        final RentalTenantContractReviewReturnResult? result = await notifier
            .returnWithNotes(notes: '  Please correct the unit information.  ');

        final RentalTenantContractReviewState state = container.read(
          rentalTenantContractReviewProvider,
        );

        expect(result, isNotNull);
        expect(returnCallCount, 1);
        expect(capturedNotes, 'Please correct the unit information.');

        expect(state.review?.status, RentalContractStatus.returnedWithNotes);
        expect(state.review?.isReadOnly, isTrue);
        expect(state.canApprove, isFalse);
        expect(state.canReturnWithNotes, isFalse);

        expect(
          state.feedbackMessage,
          'Contract returned to the landlord with your notes.',
        );

        final RentalHomeData homeData = _requireRentalHomeData(container);

        final RentalContractSummary synchronizedContract = _requireContract(
          homeData,
          pendingReview.contractId,
        );

        expect(
          synchronizedContract.status,
          RentalContractStatus.returnedWithNotes,
        );

        expect(synchronizedContract.permissions.canReviewContract, isFalse);

        // This is the tenant's Home. Returning the contract must not
        // fabricate landlord edit permissions for the tenant.
        expect(synchronizedContract.permissions.canEdit, isFalse);

        expect(
          _hasTenantReviewAttention(
            homeData,
            contractId: pendingReview.contractId,
          ),
          isFalse,
        );

        // The landlord receives Returned-With-Notes attention through the
        // landlord's authoritative Home response, not through this tenant
        // client store.
        expect(
          _hasReturnedWithNotesAttention(
            homeData,
            contractId: pendingReview.contractId,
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
      'reloads the newer authoritative revision after revision conflict',
      () async {
        int loadCallCount = 0;
        int approveCallCount = 0;

        final RentalTenantContractReview revisionTwo = _buildReview(
          revisionNumber: 2,
        );

        final RentalTenantContractReview revisionThree = _buildReview(
          revisionNumber: 3,
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantContractReviewLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              loadCallCount++;

              if (loadCallCount == 1) {
                return revisionTwo;
              }

              return revisionThree;
            }),
            rentalTenantContractReviewApproveExecutorProvider.overrideWithValue(
              (String contractId, {required int revisionNumber}) async {
                approveCallCount++;

                throw RentalTenantContractReviewFailure.revisionConflict();
              },
            ),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantContractReviewNotifier notifier = container.read(
          rentalTenantContractReviewProvider.notifier,
        );

        await notifier.load(revisionTwo.contractId);

        expect(
          container
              .read(rentalTenantContractReviewProvider)
              .review
              ?.revisionNumber,
          2,
        );

        final RentalTenantContractReviewApproveResult? result = await notifier
            .approve();

        final RentalTenantContractReviewState state = container.read(
          rentalTenantContractReviewProvider,
        );

        expect(result, isNull);
        expect(approveCallCount, 1);
        expect(loadCallCount, 2);

        expect(state.isReady, isTrue);
        expect(state.review?.revisionNumber, 3);
        expect(
          state.review?.status,
          RentalContractStatus.waitingForTenantReview,
        );

        expect(
          state.feedbackMessage,
          'A newer contract revision is available. '
          'Review the latest version.',
        );

        expect(state.canApprove, isTrue);
        expect(state.canReturnWithNotes, isTrue);
      },
    );

    test(
      'reloads authoritative read-only state when review was already processed',
      () async {
        int loadCallCount = 0;
        int approveCallCount = 0;

        final RentalTenantContractReview pendingReview = _buildReview();

        final RentalTenantContractReview approvedReview = _buildReview(
          status: RentalContractStatus.approved,
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantContractReviewLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              loadCallCount++;

              if (loadCallCount == 1) {
                return pendingReview;
              }

              return approvedReview;
            }),
            rentalTenantContractReviewApproveExecutorProvider.overrideWithValue(
              (String contractId, {required int revisionNumber}) async {
                approveCallCount++;

                throw RentalTenantContractReviewFailure.alreadyProcessed();
              },
            ),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantContractReviewNotifier notifier = container.read(
          rentalTenantContractReviewProvider.notifier,
        );

        await notifier.load(pendingReview.contractId);

        final RentalTenantContractReviewApproveResult? result = await notifier
            .approve();

        final RentalTenantContractReviewState state = container.read(
          rentalTenantContractReviewProvider,
        );

        expect(result, isNull);
        expect(approveCallCount, 1);
        expect(loadCallCount, 2);

        expect(state.isReady, isTrue);
        expect(state.review?.status, RentalContractStatus.approved);
        expect(state.review?.isReadOnly, isTrue);

        expect(
          state.feedbackMessage,
          'This contract review was refreshed to its latest status.',
        );

        final RentalHomeData homeData = _requireRentalHomeData(container);

        final RentalContractSummary synchronizedContract = _requireContract(
          homeData,
          pendingReview.contractId,
        );

        expect(synchronizedContract.status, RentalContractStatus.approved);
        expect(synchronizedContract.permissions.canReviewContract, isFalse);

        expect(
          _hasTenantReviewAttention(
            homeData,
            contractId: pendingReview.contractId,
          ),
          isFalse,
        );
      },
    );

    test('reloads authoritative state after contract state conflict', () async {
      int loadCallCount = 0;
      int returnCallCount = 0;

      final RentalTenantContractReview pendingReview = _buildReview();

      final RentalTenantContractReview returnedReview = _buildReview(
        status: RentalContractStatus.returnedWithNotes,
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTenantContractReviewLoaderProvider.overrideWithValue((
            String contractId,
          ) async {
            loadCallCount++;

            if (loadCallCount == 1) {
              return pendingReview;
            }

            return returnedReview;
          }),
          rentalTenantContractReviewReturnExecutorProvider.overrideWithValue((
            String contractId, {
            required int revisionNumber,
            required String notes,
          }) async {
            returnCallCount++;

            throw RentalTenantContractReviewFailure.stateConflict();
          }),
        ],
      );

      addTearDown(container.dispose);

      final RentalTenantContractReviewNotifier notifier = container.read(
        rentalTenantContractReviewProvider.notifier,
      );

      await notifier.load(pendingReview.contractId);

      final RentalTenantContractReviewReturnResult? result = await notifier
          .returnWithNotes(notes: 'Please update the property details.');

      final RentalTenantContractReviewState state = container.read(
        rentalTenantContractReviewProvider,
      );

      expect(result, isNull);
      expect(returnCallCount, 1);
      expect(loadCallCount, 2);

      expect(state.isReady, isTrue);
      expect(state.review?.status, RentalContractStatus.returnedWithNotes);
      expect(state.review?.isReadOnly, isTrue);

      expect(
        state.feedbackMessage,
        'The contract state changed. '
        'The latest review has been loaded.',
      );

      final RentalHomeData homeData = _requireRentalHomeData(container);

      final RentalContractSummary synchronizedContract = _requireContract(
        homeData,
        pendingReview.contractId,
      );

      expect(
        synchronizedContract.status,
        RentalContractStatus.returnedWithNotes,
      );
      expect(synchronizedContract.permissions.canReviewContract, isFalse);
    });

    test('hides protected contract data when permission is denied', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalTenantContractReviewLoaderProvider.overrideWithValue((
            String contractId,
          ) async {
            throw RentalTenantContractReviewFailure.permissionDenied();
          }),
        ],
      );

      addTearDown(container.dispose);

      final RentalTenantContractReviewNotifier notifier = container.read(
        rentalTenantContractReviewProvider.notifier,
      );

      final RentalTenantContractReview? result = await notifier.load(
        'rental-contract-002',
      );

      final RentalTenantContractReviewState state = container.read(
        rentalTenantContractReviewProvider,
      );

      expect(result, isNull);
      expect(state.hasFailure, isTrue);
      expect(state.review, isNull);
      expect(state.hasProtectedData, isFalse);

      expect(
        state.failure?.type,
        RentalTenantContractReviewFailureType.permissionDenied,
      );

      expect(
        state.failure?.message,
        'You do not have access to this contract review.',
      );
    });

    test(
      'hides protected contract data when authentication is required',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantContractReviewLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalTenantContractReviewFailure.authenticationRequired();
            }),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantContractReviewNotifier notifier = container.read(
          rentalTenantContractReviewProvider.notifier,
        );

        final RentalTenantContractReview? result = await notifier.load(
          'rental-contract-002',
        );

        final RentalTenantContractReviewState state = container.read(
          rentalTenantContractReviewProvider,
        );

        expect(result, isNull);
        expect(state.hasFailure, isTrue);
        expect(state.review, isNull);
        expect(state.hasProtectedData, isFalse);

        expect(
          state.failure?.type,
          RentalTenantContractReviewFailureType.authenticationRequired,
        );

        expect(
          state.failure?.message,
          'Your session has expired. Please sign in again.',
        );

        expect(state.canRetry, isFalse);
      },
    );

    test(
      'blocks a second local decision while approval is in progress',
      () async {
        int approveCallCount = 0;

        final Completer<RentalTenantContractReviewApproveResult> completer =
            Completer<RentalTenantContractReviewApproveResult>();

        final RentalTenantContractReview pendingReview = _buildReview();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalTenantContractReviewLoaderProvider.overrideWithValue(
              (String contractId) async => pendingReview,
            ),
            rentalTenantContractReviewApproveExecutorProvider.overrideWithValue(
              (String contractId, {required int revisionNumber}) {
                approveCallCount++;

                return completer.future;
              },
            ),
          ],
        );

        addTearDown(container.dispose);

        final RentalTenantContractReviewNotifier notifier = container.read(
          rentalTenantContractReviewProvider.notifier,
        );

        await notifier.load(pendingReview.contractId);

        final Future<RentalTenantContractReviewApproveResult?> firstAttempt =
            notifier.approve();

        final RentalTenantContractReviewState decidingState = container.read(
          rentalTenantContractReviewProvider,
        );

        expect(decidingState.isDeciding, isTrue);
        expect(decidingState.isApproving, isTrue);
        expect(approveCallCount, 1);

        final RentalTenantContractReviewApproveResult? secondAttempt =
            await notifier.approve();

        expect(secondAttempt, isNull);
        expect(approveCallCount, 1);

        completer.complete(
          RentalTenantContractReviewApproveResult(
            contractId: pendingReview.contractId,
            status: RentalContractStatus.approved,
            revisionNumber: pendingReview.revisionNumber,
            approvedAt: DateTime.utc(2026, 8, 12, 9),
          ),
        );

        final RentalTenantContractReviewApproveResult? firstResult =
            await firstAttempt;

        expect(firstResult, isNotNull);
        expect(approveCallCount, 1);

        final RentalTenantContractReviewState finalState = container.read(
          rentalTenantContractReviewProvider,
        );

        expect(finalState.isReady, isTrue);
        expect(finalState.review?.status, RentalContractStatus.approved);
      },
    );
  });
}

RentalHomeData _requireRentalHomeData(ProviderContainer container) {
  final RentalHomeData? data = container.read(rentalHomeStoreProvider);

  expect(
    data,
    isNotNull,
    reason:
        'A processed RNT-06 decision must synchronize the temporary '
        'RNT-01 Rentals Home store.',
  );

  return data!;
}

RentalContractSummary _requireContract(RentalHomeData data, String contractId) {
  return data.contracts.singleWhere(
    (RentalContractSummary contract) => contract.contractId == contractId,
  );
}

bool _hasTenantReviewAttention(
  RentalHomeData data, {
  required String contractId,
}) {
  return data.needsAttention.any(
    (RentalNeedsAttentionItem item) =>
        item.type == RentalNeedsAttentionType.tenantContractReview &&
        item.contractId == contractId,
  );
}

bool _hasReturnedWithNotesAttention(
  RentalHomeData data, {
  required String contractId,
}) {
  return data.needsAttention.any(
    (RentalNeedsAttentionItem item) =>
        item.type == RentalNeedsAttentionType.returnedWithNotes &&
        item.contractId == contractId,
  );
}

RentalTenantContractReview _buildReview({
  RentalContractStatus status = RentalContractStatus.waitingForTenantReview,
  int revisionNumber = 2,
  RentalTenantContractReviewPermissions? permissions,
}) {
  final RentalTenantContractReviewPermissions resolvedPermissions =
      permissions ??
      (status == RentalContractStatus.waitingForTenantReview
          ? const RentalTenantContractReviewPermissions(
              canApprove: true,
              canReturnWithNotes: true,
            )
          : const RentalTenantContractReviewPermissions.readOnly());

  return RentalTenantContractReview(
    contractId: 'rental-contract-002',
    displayId: 'RNT-1002',
    contractName: 'Dabouq Home Rental',
    status: status,
    revisionNumber: revisionNumber,
    landlord: const RentalTenantContractReviewLandlord(
      userId: 'user-landlord-002',
      fullName: 'Lina Haddad',
    ),
    description:
        'Synthetic rental contract used for the DARRA training project.',
    startDate: DateTime.utc(2026, 10, 1),
    endDate: DateTime.utc(2027, 9, 30),
    monthlyRent: 550,
    paymentFrequency: RentalPaymentFrequency.everyThreeMonths,
    scheduledPaymentAmount: 1650,
    upfront: RentalTenantContractReviewUpfront(
      received: false,
      amount: 0,
      fullMonthsCovered: 0,
      remainderAmount: 0,
      firstDeductionDate: DateTime.utc(2026, 10, 1),
    ),
    terms:
        'Simulated rent follows the authoritative payment schedule shown '
        'in DARRA.',
    notes:
        'This revision was updated after the tenant feedback on the '
        'previous review.',
    property: const RentalTenantContractReviewProperty(
      name: 'Dabouq Residence',
      type: RentalPropertyType.house,
      governorate: 'Amman',
      cityArea: 'Dabouq',
      detailedAddress: 'Training address in Dabouq',
      buildingNumber: '24',
      floorNumber: '1',
      unitNumber: 'A',
      rooms: 4,
      bathrooms: 3,
      approximateAreaSqM: 220,
      furnished: false,
      description:
          'Synthetic residential property used only for DARRA training.',
    ),
    schedule: <RentalTenantContractReviewScheduleItem>[
      RentalTenantContractReviewScheduleItem(
        sequence: 1,
        periodStart: DateTime.utc(2026, 10, 1),
        periodEnd: DateTime.utc(2026, 12, 31),
        scheduledDate: DateTime.utc(2026, 10, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalTenantContractReviewScheduleItem(
        sequence: 2,
        periodStart: DateTime.utc(2027, 1, 1),
        periodEnd: DateTime.utc(2027, 3, 31),
        scheduledDate: DateTime.utc(2027, 1, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalTenantContractReviewScheduleItem(
        sequence: 3,
        periodStart: DateTime.utc(2027, 4, 1),
        periodEnd: DateTime.utc(2027, 6, 30),
        scheduledDate: DateTime.utc(2027, 4, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalTenantContractReviewScheduleItem(
        sequence: 4,
        periodStart: DateTime.utc(2027, 7, 1),
        periodEnd: DateTime.utc(2027, 9, 30),
        scheduledDate: DateTime.utc(2027, 7, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
    ],
    revisionHistory: <RentalTenantContractRevisionHistoryItem>[
      RentalTenantContractRevisionHistoryItem(
        revisionNumber: 1,
        submittedAt: DateTime.utc(2026, 8, 10, 8),
        tenantDecision: RentalTenantContractRevisionDecision.returnedWithNotes,
        tenantNotes: 'Please clarify the property floor and unit information.',
        decidedAt: DateTime.utc(2026, 8, 10, 9, 30),
      ),
    ],
    permissions: resolvedPermissions,
  );
}
