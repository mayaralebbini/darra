import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_contract_review_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalTenantContractReviewLoader =
    Future<RentalTenantContractReview> Function(String contractId);

typedef RentalTenantContractReviewApproveExecutor =
    Future<RentalTenantContractReviewApproveResult> Function(
      String contractId, {
      required int revisionNumber,
    });

typedef RentalTenantContractReviewReturnExecutor =
    Future<RentalTenantContractReviewReturnResult> Function(
      String contractId, {
      required int revisionNumber,
      required String notes,
    });

final _rentalTenantContractReviewMockStoreProvider =
    Provider<_RentalTenantContractReviewMockStore>((ref) {
      return _RentalTenantContractReviewMockStore();
    });

final rentalTenantContractReviewLoaderProvider =
    Provider<RentalTenantContractReviewLoader>((ref) {
      final _RentalTenantContractReviewMockStore store = ref.read(
        _rentalTenantContractReviewMockStoreProvider,
      );

      return store.load;
    });

final rentalTenantContractReviewApproveExecutorProvider =
    Provider<RentalTenantContractReviewApproveExecutor>((ref) {
      final _RentalTenantContractReviewMockStore store = ref.read(
        _rentalTenantContractReviewMockStoreProvider,
      );

      return store.approve;
    });

final rentalTenantContractReviewReturnExecutorProvider =
    Provider<RentalTenantContractReviewReturnExecutor>((ref) {
      final _RentalTenantContractReviewMockStore store = ref.read(
        _rentalTenantContractReviewMockStoreProvider,
      );

      return store.returnWithNotes;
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

  Future<RentalTenantContractReviewApproveResult?> approve() async {
    final RentalTenantContractReview? currentReview = state.review;

    if (currentReview == null || state.isBusy || !currentReview.canApprove) {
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
      );

      _validateApproveResult(review: currentReview, result: result);

      final RentalTenantContractReview updatedReview = currentReview.copyWith(
        status: RentalContractStatus.approved,
        permissions: const RentalTenantContractReviewPermissions.readOnly(),
      );

      _synchronizeRentalHomeWithProcessedReview(updatedReview);

      state = RentalTenantContractReviewState.ready(
        review: updatedReview,
        feedbackMessage: 'Contract approved successfully.',
      );

      return result;
    } on RentalTenantContractReviewFailure catch (failure) {
      await _handleDecisionFailure(review: currentReview, failure: failure);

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

      _synchronizeRentalHomeWithProcessedReview(updatedReview);

      state = RentalTenantContractReviewState.ready(
        review: updatedReview,
        feedbackMessage: 'Contract returned to the landlord with your notes.',
      );

      return result;
    } on RentalTenantContractReviewFailure catch (failure) {
      await _handleDecisionFailure(review: currentReview, failure: failure);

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
        'A newer contract revision is available. Review the latest version.',

      RentalTenantContractReviewFailureType.alreadyProcessed =>
        'This contract review was refreshed to its latest status.',

      RentalTenantContractReviewFailureType.stateConflict =>
        'The contract state changed. The latest review has been loaded.',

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

      _synchronizeRentalHomeWithProcessedReview(loadedReview);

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

  void _synchronizeRentalHomeWithProcessedReview(
    RentalTenantContractReview review,
  ) {
    if (review.status != RentalContractStatus.approved &&
        review.status != RentalContractStatus.returnedWithNotes) {
      return;
    }

    ref
        .read(rentalHomeStoreProvider.notifier)
        .synchronizeTenantContractReviewDecision(
          contractId: review.contractId,
          contractStatus: review.status,
        );
  }
}

void _validateLoadedReview({
  required String requestedContractId,
  required RentalTenantContractReview review,
}) {
  if (review.contractId.trim() != requestedContractId.trim()) {
    throw const RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.inconsistentResponse,
      message:
          'The contract review response does not match the requested contract.',
    );
  }

  if (review.contractId.trim().isEmpty ||
      review.displayId.trim().isEmpty ||
      review.contractName.trim().isEmpty ||
      review.revisionNumber <= 0) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (review.status != RentalContractStatus.waitingForTenantReview &&
      review.status != RentalContractStatus.approved &&
      review.status != RentalContractStatus.returnedWithNotes) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (review.landlord.userId.trim().isEmpty ||
      review.landlord.fullName.trim().isEmpty) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (!review.endDate.isAfter(review.startDate)) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  if (review.monthlyRent <= 0 || review.scheduledPaymentAmount <= 0) {
    throw RentalTenantContractReviewFailure.inconsistentResponse();
  }

  final double expectedScheduledPayment =
      review.monthlyRent * review.paymentFrequency.months;

  if (!_moneyEquals(review.scheduledPaymentAmount, expectedScheduledPayment)) {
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
      property.rooms <= 0 ||
      property.bathrooms <= 0 ||
      property.approximateAreaSqM <= 0) {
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

    if (item.amount <= 0 ||
        !_moneyEquals(item.amount, review.scheduledPaymentAmount) ||
        item.status.trim().isEmpty) {
      throw RentalTenantContractReviewFailure.inconsistentResponse();
    }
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

class _RentalTenantContractReviewMockStore {
  _RentalTenantContractReviewMockStore()
    : _reviews = <String, RentalTenantContractReview>{
        'rental-contract-002': _buildInitialTenantReview(),
      };

  final Map<String, RentalTenantContractReview> _reviews;

  Future<RentalTenantContractReview> load(String contractId) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final RentalTenantContractReview? review = _reviews[contractId.trim()];

    if (review == null) {
      throw RentalTenantContractReviewFailure.notFound();
    }

    return review;
  }

  Future<RentalTenantContractReviewApproveResult> approve(
    String contractId, {
    required int revisionNumber,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final RentalTenantContractReview currentReview = _requireReview(contractId);

    if (!currentReview.isWaitingForTenantReview) {
      throw RentalTenantContractReviewFailure.alreadyProcessed();
    }

    if (revisionNumber != currentReview.revisionNumber) {
      throw RentalTenantContractReviewFailure.revisionConflict();
    }

    if (!currentReview.permissions.canApprove) {
      throw RentalTenantContractReviewFailure.stateConflict();
    }

    final DateTime approvedAt = DateTime.now().toUtc();

    final RentalTenantContractReview updatedReview = currentReview.copyWith(
      status: RentalContractStatus.approved,
      permissions: const RentalTenantContractReviewPermissions.readOnly(),
    );

    _reviews[currentReview.contractId] = updatedReview;

    return RentalTenantContractReviewApproveResult(
      contractId: currentReview.contractId,
      status: RentalContractStatus.approved,
      revisionNumber: currentReview.revisionNumber,
      approvedAt: approvedAt,
    );
  }

  Future<RentalTenantContractReviewReturnResult> returnWithNotes(
    String contractId, {
    required int revisionNumber,
    required String notes,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final String normalizedNotes = notes.trim();

    if (normalizedNotes.isEmpty) {
      throw RentalTenantContractReviewFailure.invalidDecision();
    }

    final RentalTenantContractReview currentReview = _requireReview(contractId);

    if (!currentReview.isWaitingForTenantReview) {
      throw RentalTenantContractReviewFailure.alreadyProcessed();
    }

    if (revisionNumber != currentReview.revisionNumber) {
      throw RentalTenantContractReviewFailure.revisionConflict();
    }

    if (!currentReview.permissions.canReturnWithNotes) {
      throw RentalTenantContractReviewFailure.stateConflict();
    }

    final DateTime returnedAt = DateTime.now().toUtc();

    final RentalTenantContractReview updatedReview = currentReview.copyWith(
      status: RentalContractStatus.returnedWithNotes,
      permissions: const RentalTenantContractReviewPermissions.readOnly(),
    );

    _reviews[currentReview.contractId] = updatedReview;

    return RentalTenantContractReviewReturnResult(
      contractId: currentReview.contractId,
      status: RentalContractStatus.returnedWithNotes,
      revisionNumber: currentReview.revisionNumber,
      returnedAt: returnedAt,
    );
  }

  RentalTenantContractReview _requireReview(String contractId) {
    final RentalTenantContractReview? review = _reviews[contractId.trim()];

    if (review == null) {
      throw RentalTenantContractReviewFailure.notFound();
    }

    return review;
  }
}

RentalTenantContractReview _buildInitialTenantReview() {
  final RentalHomeData homeData = RentalMockCatalog.homeData(DateTime.now());

  final RentalContractSummary contract = homeData.contracts.singleWhere(
    (RentalContractSummary item) => item.contractId == 'rental-contract-002',
  );

  if (contract.role != RentalContractRole.tenant ||
      contract.status != RentalContractStatus.waitingForTenantReview ||
      !contract.permissions.canReviewContract ||
      contract.otherPartyName == null ||
      contract.otherPartyName!.trim().isEmpty) {
    throw StateError(
      'The RNT-06 mock contract is inconsistent with Rentals Home.',
    );
  }

  final RentalPaymentFrequency? paymentFrequency =
      RentalPaymentFrequency.fromMonths(contract.paymentFrequencyMonths);

  if (paymentFrequency == null) {
    throw StateError(
      'The RNT-06 mock contract uses an unsupported payment frequency.',
    );
  }

  final double scheduledPaymentAmount =
      contract.monthlyRent * paymentFrequency.months;

  final List<RentalTenantContractReviewScheduleItem> schedule =
      _buildAuthoritativeMockSchedule(
        startDate: contract.startDate,
        endDate: contract.endDate,
        frequency: paymentFrequency,
        amount: scheduledPaymentAmount,
      );

  return RentalTenantContractReview(
    contractId: contract.contractId,
    displayId: contract.displayId,
    contractName: contract.contractName,
    status: contract.status,
    revisionNumber: 2,
    landlord: RentalTenantContractReviewLandlord(
      userId: 'user-landlord-002',
      fullName: contract.otherPartyName!,
    ),
    description:
        'Synthetic rental contract used for the DARRA training project.',
    startDate: contract.startDate,
    endDate: contract.endDate,
    monthlyRent: contract.monthlyRent,
    paymentFrequency: paymentFrequency,
    scheduledPaymentAmount: scheduledPaymentAmount,
    upfront: RentalTenantContractReviewUpfront(
      received: false,
      amount: 0,
      fullMonthsCovered: 0,
      remainderAmount: 0,
      firstDeductionDate: contract.startDate,
    ),
    terms:
        'Simulated rent follows the authoritative payment schedule shown '
        'in DARRA.',
    notes:
        'This revision was updated after the tenant feedback on the '
        'previous review.',
    property: RentalTenantContractReviewProperty(
      name: contract.propertyName,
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
    schedule: schedule,
    revisionHistory: <RentalTenantContractRevisionHistoryItem>[
      RentalTenantContractRevisionHistoryItem(
        revisionNumber: 1,
        submittedAt: DateTime.utc(2026, 8, 10, 8),
        tenantDecision: RentalTenantContractRevisionDecision.returnedWithNotes,
        tenantNotes: 'Please clarify the property floor and unit information.',
        decidedAt: DateTime.utc(2026, 8, 10, 9, 30),
      ),
    ],
    permissions: const RentalTenantContractReviewPermissions(
      canApprove: true,
      canReturnWithNotes: true,
    ),
  );
}

List<RentalTenantContractReviewScheduleItem> _buildAuthoritativeMockSchedule({
  required DateTime startDate,
  required DateTime endDate,
  required RentalPaymentFrequency frequency,
  required double amount,
}) {
  if (startDate.day != 1) {
    throw StateError(
      'The temporary RNT-06 mock schedule requires a whole-month seed.',
    );
  }

  final List<RentalTenantContractReviewScheduleItem> items =
      <RentalTenantContractReviewScheduleItem>[];

  DateTime periodStart = DateTime(
    startDate.year,
    startDate.month,
    startDate.day,
  );

  int sequence = 1;

  while (!periodStart.isAfter(endDate)) {
    final DateTime nextPeriodStart = DateTime(
      periodStart.year,
      periodStart.month + frequency.months,
      1,
    );

    final DateTime periodEnd = nextPeriodStart.subtract(
      const Duration(days: 1),
    );

    if (periodEnd.isAfter(endDate)) {
      break;
    }

    items.add(
      RentalTenantContractReviewScheduleItem(
        sequence: sequence,
        periodStart: periodStart,
        periodEnd: periodEnd,
        scheduledDate: periodStart,
        amount: amount,
        status: 'SCHEDULED',
      ),
    );

    sequence += 1;
    periodStart = nextPeriodStart;
  }

  if (items.isEmpty || !_isSameDate(items.last.periodEnd, endDate)) {
    throw StateError(
      'The temporary RNT-06 mock seed does not form a complete '
      'whole-period authoritative schedule.',
    );
  }

  return List<RentalTenantContractReviewScheduleItem>.unmodifiable(items);
}

bool _isSameDate(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
