import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_contract_review_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalTenantContractReviewLoader =
    Future<RentalTenantContractReview> Function(String contractId);

typedef RentalTenantContractReviewApproveExecutor =
    Future<RentalTenantContractReviewApproveResult> Function(
      String contractId, {
      required int revisionNumber,
      bool drivingLicenseConfirmed,
    });

typedef RentalTenantContractReviewReturnExecutor =
    Future<RentalTenantContractReviewReturnResult> Function(
      String contractId, {
      required int revisionNumber,
      required String notes,
    });

final rentalTenantContractReviewLoaderProvider =
    Provider<RentalTenantContractReviewLoader>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);
      return repository.getTenantContractReview;
    });

final rentalTenantContractReviewApproveExecutorProvider =
    Provider<RentalTenantContractReviewApproveExecutor>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);
      return repository.approveTenantContractReview;
    });

final rentalTenantContractReviewReturnExecutorProvider =
    Provider<RentalTenantContractReviewReturnExecutor>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);
      return repository.returnTenantContractReview;
    });

final rentalTenantContractReviewProvider =
    NotifierProvider<
      RentalTenantContractReviewNotifier,
      RentalTenantContractReviewState
    >(RentalTenantContractReviewNotifier.new);

enum RentalTenantContractReviewViewStatus {
  idle,
  loading,
  ready,
  deciding,
  failure,
}

class RentalTenantContractReviewState {
  const RentalTenantContractReviewState._({
    required this.status,
    this.contractId,
    this.review,
    this.failure,
    this.activeDecision,
    this.feedbackMessage,
  });

  const RentalTenantContractReviewState.idle()
    : this._(status: RentalTenantContractReviewViewStatus.idle);

  const RentalTenantContractReviewState.loading({
    required String contractId,
    RentalTenantContractReview? review,
  }) : this._(
         status: RentalTenantContractReviewViewStatus.loading,
         contractId: contractId,
         review: review,
       );

  RentalTenantContractReviewState.ready({
    required RentalTenantContractReview review,
    String? feedbackMessage,
  }) : this._(
         status: RentalTenantContractReviewViewStatus.ready,
         contractId: review.contractId,
         review: review,
         feedbackMessage: feedbackMessage,
       );

  RentalTenantContractReviewState.deciding({
    required RentalTenantContractReview review,
    required RentalTenantContractReviewDecision decision,
  }) : this._(
         status: RentalTenantContractReviewViewStatus.deciding,
         contractId: review.contractId,
         review: review,
         activeDecision: decision,
       );

  const RentalTenantContractReviewState.failed({
    required String contractId,
    required RentalTenantContractReviewFailure failure,
    RentalTenantContractReview? review,
  }) : this._(
         status: RentalTenantContractReviewViewStatus.failure,
         contractId: contractId,
         review: review,
         failure: failure,
       );

  final RentalTenantContractReviewViewStatus status;
  final String? contractId;
  final RentalTenantContractReview? review;
  final RentalTenantContractReviewFailure? failure;
  final RentalTenantContractReviewDecision? activeDecision;
  final String? feedbackMessage;

  bool get isIdle {
    return status == RentalTenantContractReviewViewStatus.idle;
  }

  bool get isLoading {
    return status == RentalTenantContractReviewViewStatus.loading;
  }

  bool get isReady {
    return status == RentalTenantContractReviewViewStatus.ready;
  }

  bool get isDeciding {
    return status == RentalTenantContractReviewViewStatus.deciding;
  }

  bool get hasFailure {
    return status == RentalTenantContractReviewViewStatus.failure;
  }

  bool get isBusy {
    return isLoading || isDeciding;
  }

  bool get isApproving {
    return activeDecision == RentalTenantContractReviewDecision.approve;
  }

  bool get isReturning {
    return activeDecision == RentalTenantContractReviewDecision.returnWithNotes;
  }

  bool get canApprove {
    return isReady && (review?.canApprove ?? false);
  }

  bool get canReturnWithNotes {
    return isReady && (review?.canReturnWithNotes ?? false);
  }

  bool get canRetry {
    return failure?.canRetry ?? false;
  }

  bool get hasProtectedData {
    return review != null;
  }
}

class RentalTenantContractReviewNotifier
    extends Notifier<RentalTenantContractReviewState> {
  @override
  RentalTenantContractReviewState build() {
    return const RentalTenantContractReviewState.idle();
  }

  Future<RentalTenantContractReview?> load(
    String contractId, {
    bool force = false,
  }) async {
    final String normalizedContractId = contractId.trim();

    if (normalizedContractId.isEmpty) {
      state = RentalTenantContractReviewState.failed(
        contractId: '',
        failure: RentalTenantContractReviewFailure.notFound(),
      );

      return null;
    }

    if (state.isDeciding) {
      return null;
    }

    if (!force &&
        state.isReady &&
        state.contractId == normalizedContractId &&
        state.review != null) {
      return state.review;
    }

    final RentalTenantContractReview? previousReview =
        state.contractId == normalizedContractId ? state.review : null;

    state = RentalTenantContractReviewState.loading(
      contractId: normalizedContractId,
      review: previousReview,
    );

    return _executeLoad(
      contractId: normalizedContractId,
      fallbackReview: previousReview,
    );
  }

  Future<RentalTenantContractReview?> retry() async {
    final String contractId = state.contractId?.trim() ?? '';

    if (contractId.isEmpty || state.isBusy) {
      return null;
    }

    return load(contractId, force: true);
  }

  /// Approves the latest revision. Vehicle contracts additionally require
  /// the tenant's [drivingLicenseConfirmed] acknowledgment (no license
  /// number is collected); returning for changes never requires it.
  Future<RentalTenantContractReviewApproveResult?> approve({
    bool drivingLicenseConfirmed = false,
  }) async {
    final RentalTenantContractReview? currentReview = state.review;

    if (currentReview == null || state.isBusy || !currentReview.canApprove) {
      return null;
    }

    if (currentReview.requiresDrivingLicenseConfirmation &&
        !drivingLicenseConfirmed) {
      return null;
    }

    state = RentalTenantContractReviewState.deciding(
      review: currentReview,
      decision: RentalTenantContractReviewDecision.approve,
    );

    try {
      final RentalTenantContractReviewApproveExecutor executor = ref.read(
        rentalTenantContractReviewApproveExecutorProvider,
      );

      final RentalTenantContractReviewApproveResult result = await executor(
        currentReview.contractId,
        revisionNumber: currentReview.revisionNumber,
        drivingLicenseConfirmed:
            currentReview.requiresDrivingLicenseConfirmation &&
            drivingLicenseConfirmed,
      );

      _validateApproveResult(review: currentReview, result: result);

      final RentalTenantContractReview updatedReview = currentReview.copyWith(
        status: RentalContractStatus.approved,
        permissions: const RentalTenantContractReviewPermissions.readOnly(),
      );

      ref.invalidate(rentalHomeProvider);

      state = RentalTenantContractReviewState.ready(
        review: updatedReview,
        feedbackMessage: L10n.current.contractApprovedSuccessfully,
      );

      return result;
    } on RentalTenantContractReviewFailure catch (failure) {
      await _handleDecisionFailure(review: currentReview, failure: failure);

      return null;
    } on ApiFailure catch (error) {
      await _handleDecisionFailure(
        review: currentReview,
        failure: _mapTenantContractReviewApiFailure(error),
      );

      return null;
    } on FormatException {
      _setFailure(
        contractId: currentReview.contractId,
        fallbackReview: currentReview,
        failure: RentalTenantContractReviewFailure.inconsistentResponse(),
      );

      return null;
    } catch (_) {
      _setFailure(
        contractId: currentReview.contractId,
        fallbackReview: currentReview,
        failure: RentalTenantContractReviewFailure.unexpected(),
      );

      return null;
    }
  }

  Future<RentalTenantContractReviewReturnResult?> returnWithNotes({
    required String notes,
  }) async {
    final RentalTenantContractReview? currentReview = state.review;

    if (currentReview == null ||
        state.isBusy ||
        !currentReview.canReturnWithNotes) {
      return null;
    }

    final String normalizedNotes = notes.trim();

    if (normalizedNotes.isEmpty) {
      return null;
    }

    state = RentalTenantContractReviewState.deciding(
      review: currentReview,
      decision: RentalTenantContractReviewDecision.returnWithNotes,
    );

    try {
      final RentalTenantContractReviewReturnExecutor executor = ref.read(
        rentalTenantContractReviewReturnExecutorProvider,
      );

      final RentalTenantContractReviewReturnResult result = await executor(
        currentReview.contractId,
        revisionNumber: currentReview.revisionNumber,
        notes: normalizedNotes,
      );

      _validateReturnResult(review: currentReview, result: result);

      final RentalTenantContractReview updatedReview = currentReview.copyWith(
        status: RentalContractStatus.returnedWithNotes,
        permissions: const RentalTenantContractReviewPermissions.readOnly(),
      );

      ref.invalidate(rentalHomeProvider);

      state = RentalTenantContractReviewState.ready(
        review: updatedReview,
        feedbackMessage: L10n.current.contractReturnedToLandlord,
      );

      return result;
    } on RentalTenantContractReviewFailure catch (failure) {
      await _handleDecisionFailure(review: currentReview, failure: failure);

      return null;
    } on ApiFailure catch (error) {
      await _handleDecisionFailure(
        review: currentReview,
        failure: _mapTenantContractReviewApiFailure(error),
      );

      return null;
    } on FormatException {
      _setFailure(
        contractId: currentReview.contractId,
        fallbackReview: currentReview,
        failure: RentalTenantContractReviewFailure.inconsistentResponse(),
      );

      return null;
    } catch (_) {
      _setFailure(
        contractId: currentReview.contractId,
        fallbackReview: currentReview,
        failure: RentalTenantContractReviewFailure.unexpected(),
      );

      return null;
    }
  }

  Future<void> _handleDecisionFailure({
    required RentalTenantContractReview review,
    required RentalTenantContractReviewFailure failure,
  }) async {
    if (!failure.shouldReloadAuthoritativeState) {
      _setFailure(
        contractId: review.contractId,
        fallbackReview: review,
        failure: failure,
      );

      return;
    }

    state = RentalTenantContractReviewState.loading(
      contractId: review.contractId,
      review: review,
    );

    final String feedbackMessage = switch (failure.type) {
      RentalTenantContractReviewFailureType.revisionConflict =>
        L10n.current.newerRevisionAvailable,

      RentalTenantContractReviewFailureType.alreadyProcessed =>
        L10n.current.contractReviewRefreshed,

      RentalTenantContractReviewFailureType.stateConflict =>
        L10n.current.contractStateChangedReviewLoaded,

      _ => failure.message,
    };

    await _executeLoad(
      contractId: review.contractId,
      fallbackReview: review,
      feedbackMessage: feedbackMessage,
    );
  }

  Future<RentalTenantContractReview?> _executeLoad({
    required String contractId,
    RentalTenantContractReview? fallbackReview,
    String? feedbackMessage,
  }) async {
    try {
      final RentalTenantContractReviewLoader loader = ref.read(
        rentalTenantContractReviewLoaderProvider,
      );

      final RentalTenantContractReview loadedReview = await loader(contractId);

      _validateLoadedReview(
        requestedContractId: contractId,
        review: loadedReview,
      );

      state = RentalTenantContractReviewState.ready(
        review: loadedReview,
        feedbackMessage: feedbackMessage,
      );

      return loadedReview;
    } on RentalTenantContractReviewFailure catch (failure) {
      _setFailure(
        contractId: contractId,
        fallbackReview: fallbackReview,
        failure: failure,
      );

      return null;
    } on ApiFailure catch (error) {
      _setFailure(
        contractId: contractId,
        fallbackReview: fallbackReview,
        failure: _mapTenantContractReviewApiFailure(error),
      );

      return null;
    } on FormatException {
      _setFailure(
        contractId: contractId,
        fallbackReview: fallbackReview,
        failure: RentalTenantContractReviewFailure.inconsistentResponse(),
      );

      return null;
    } catch (_) {
      _setFailure(
        contractId: contractId,
        fallbackReview: fallbackReview,
        failure: RentalTenantContractReviewFailure.unexpected(),
      );

      return null;
    }
  }

  void _setFailure({
    required String contractId,
    required RentalTenantContractReviewFailure failure,
    RentalTenantContractReview? fallbackReview,
  }) {
    state = RentalTenantContractReviewState.failed(
      contractId: contractId,
      failure: failure,
      review: failure.shouldHideProtectedData ? null : fallbackReview,
    );
  }

  void clearFeedback() {
    if (!state.isReady || state.review == null) {
      return;
    }

    state = RentalTenantContractReviewState.ready(review: state.review!);
  }

  void reset() {
    state = const RentalTenantContractReviewState.idle();
  }
}

void _validateLoadedReview({
  required String requestedContractId,
  required RentalTenantContractReview review,
}) {
  if (review.contractId.trim() != requestedContractId.trim()) {
    throw RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.inconsistentResponse,
      message: L10n.current.contractReviewResponseMismatch,
    );
  }

  if (review.contractId.trim().isEmpty ||
      review.displayId.trim().isEmpty ||
      review.contractName.trim().isEmpty ||
      review.revisionNumber <= 0) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  final bool isReadableReviewStatus = switch (review.status) {
    RentalContractStatus.waitingForTenantReview ||
    RentalContractStatus.returnedWithNotes ||
    RentalContractStatus.approved ||
    RentalContractStatus.readyToStart ||
    RentalContractStatus.active ||
    RentalContractStatus.expired ||
    RentalContractStatus.terminationRequested ||
    RentalContractStatus.terminationRejected ||
    RentalContractStatus.terminated => true,

    RentalContractStatus.draft ||
    RentalContractStatus.waitingForTenantVerification ||
    RentalContractStatus.tenantVerificationRejected ||
    RentalContractStatus.cancelled => false,
  };

  if (!isReadableReviewStatus) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (review.landlord.userId.trim().isEmpty ||
      review.landlord.fullName.trim().isEmpty) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (!rentalEndDateIsValid(
    review.pricingUnit,
    review.startDate,
    review.endDate,
  )) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (review.monthlyRent <= 0 || review.scheduledPaymentAmount <= 0) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  final RentalPaymentFrequency? frequency = review.paymentFrequency;

  if (review.pricingUnit == RentalPricingUnit.month &&
      (frequency == null ||
          !_moneyEquals(
            review.scheduledPaymentAmount,
            review.monthlyRent * frequency.months,
          ))) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  _validateProperty(review.property);
  _validateUpfront(review.upfront);
  _validateSchedule(review);
  _validateRevisionHistory(review);

  if (review.isProcessedReview && review.permissions.canDecide) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (!review.isWaitingForTenantReview && review.permissions.canDecide) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }
}

void _validateProperty(RentalTenantContractReviewProperty property) {
  if (property.name.trim().isEmpty ||
      property.governorate.trim().isEmpty ||
      property.cityArea.trim().isEmpty ||
      property.detailedAddress.trim().isEmpty ||
      !rentalPropertyColumnsAreConsistent(
        asset: property.asset,
        rooms: property.rooms,
        bathrooms: property.bathrooms,
        approximateAreaSqM: property.approximateAreaSqM,
        minimumRooms: 0,
      )) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }
}

void _validateUpfront(RentalTenantContractReviewUpfront upfront) {
  if (upfront.amount < 0 ||
      upfront.fullMonthsCovered < 0 ||
      upfront.remainderAmount < 0) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (upfront.received && upfront.amount <= 0) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (!upfront.received && !_moneyEquals(upfront.amount, 0)) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (!upfront.received &&
      (upfront.fullMonthsCovered != 0 ||
          !_moneyEquals(upfront.remainderAmount, 0))) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }
}

void _validateSchedule(RentalTenantContractReview review) {
  final Set<int> sequences = <int>{};

  for (int index = 0; index < review.schedule.length; index += 1) {
    final RentalTenantContractReviewScheduleItem item = review.schedule[index];

    if (item.sequence != index + 1 ||
        item.sequence <= 0 ||
        !sequences.add(item.sequence)) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }

    if (item.periodEnd.isBefore(item.periodStart)) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }

    if (item.periodStart.isBefore(review.startDate) ||
        item.periodEnd.isAfter(review.endDate)) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }

    if (item.scheduledDate.isBefore(item.periodStart) ||
        item.scheduledDate.isAfter(item.periodEnd)) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }

    if (item.amount <= 0 || item.status.trim().isEmpty) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }
  }

  if (!rentalScheduleAmountsAreConsistent(
    unit: review.pricingUnit,
    regularAmount: review.scheduledPaymentAmount,
    amounts: review.schedule
        .map((RentalTenantContractReviewScheduleItem item) => item.amount)
        .toList(growable: false),
  )) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }
}

void _validateRevisionHistory(RentalTenantContractReview review) {
  final Set<int> revisionNumbers = <int>{};

  int? previousRevisionNumber;

  for (final RentalTenantContractRevisionHistoryItem item
      in review.revisionHistory) {
    if (item.revisionNumber <= 0 ||
        item.revisionNumber >= review.revisionNumber ||
        !revisionNumbers.add(item.revisionNumber)) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }

    if (previousRevisionNumber != null &&
        item.revisionNumber >= previousRevisionNumber) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }

    if (item.wasReturnedWithNotes && !item.hasTenantNotes) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }

    previousRevisionNumber = item.revisionNumber;
  }
}

void _validateApproveResult({
  required RentalTenantContractReview review,
  required RentalTenantContractReviewApproveResult result,
}) {
  if (result.contractId.trim() != review.contractId.trim() ||
      result.revisionNumber != review.revisionNumber ||
      result.status != RentalContractStatus.approved) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }
}

void _validateReturnResult({
  required RentalTenantContractReview review,
  required RentalTenantContractReviewReturnResult result,
}) {
  if (result.contractId.trim() != review.contractId.trim() ||
      result.revisionNumber != review.revisionNumber ||
      result.status != RentalContractStatus.returnedWithNotes) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }
}

bool _moneyEquals(double first, double second) {
  return (first - second).abs() <= 0.000001;
}

RentalTenantContractReviewFailure _mapTenantContractReviewApiFailure(
  ApiFailure error,
) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return RentalTenantContractReviewFailure.authenticationRequired();

    case 'INVALID_RENTAL_REVIEW_DECISION':
      return RentalTenantContractReviewFailure.invalidDecision();

    case 'RENTAL_CONTRACT_NOT_FOUND':
      return RentalTenantContractReviewFailure.notFound();

    case 'RENTAL_REVIEW_FORBIDDEN':
      return RentalTenantContractReviewFailure.permissionDenied();

    case 'RENTAL_REVIEW_ALREADY_PROCESSED':
      return RentalTenantContractReviewFailure.alreadyProcessed();

    case 'RENTAL_REVISION_CONFLICT':
      return RentalTenantContractReviewFailure.revisionConflict();

    case 'RENTAL_CONTRACT_STATE_CONFLICT':
      return RentalTenantContractReviewFailure.stateConflict();

    case 'RENTAL_REVIEW_UNAVAILABLE':
    case 'RENTAL_REVIEW_DECISION_UNAVAILABLE':
      return RentalTenantContractReviewFailure.unavailable();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      RentalTenantContractReviewFailure.authenticationRequired(),

    ApiFailureType.forbidden =>
      RentalTenantContractReviewFailure.permissionDenied(),

    ApiFailureType.notFound => RentalTenantContractReviewFailure.notFound(),

    ApiFailureType.validation =>
      RentalTenantContractReviewFailure.invalidDecision(),

    ApiFailureType.conflict =>
      RentalTenantContractReviewFailure.stateConflict(),

    ApiFailureType.network ||
    ApiFailureType.timeout => RentalTenantContractReviewFailure.network(),

    ApiFailureType.server => RentalTenantContractReviewFailure.server(),

    ApiFailureType.unavailable || ApiFailureType.rateLimited =>
      RentalTenantContractReviewFailure.unavailable(),

    ApiFailureType.invalidResponse || ApiFailureType.badResponse =>
      RentalTenantContractReviewFailure.inconsistentResponse(),

    _ => RentalTenantContractReviewFailure.unexpected(),
  };
}
