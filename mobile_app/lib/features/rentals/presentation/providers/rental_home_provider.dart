import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalHomeLoader = Future<RentalHomeData> Function();

final rentalHomeLoaderProvider = Provider<RentalHomeLoader>((Ref ref) {
  final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

  return repository.getHome;
});

final rentalHomeStoreProvider =
    NotifierProvider<RentalHomeStoreNotifier, RentalHomeData?>(
      RentalHomeStoreNotifier.new,
    );

class RentalHomeStoreNotifier extends Notifier<RentalHomeData?> {
  @override
  RentalHomeData? build() {
    return null;
  }

  void save(RentalHomeData data) {
    _validateRentalHomeData(data);
    state = data;
  }

  bool synchronizeTenantVerificationDecision({
    required String requestId,
    required String contractId,
    required RentalContractStatus contractStatus,
    String? linkedTenantName,
  }) {
    final String normalizedRequestId = requestId.trim();
    final String normalizedContractId = contractId.trim();

    if (normalizedRequestId.isEmpty || normalizedContractId.isEmpty) {
      return false;
    }

    final RentalHomeData sourceData =
        state ?? RentalMockCatalog.homeData(DateTime.now());

    final int contractIndex = sourceData.contracts.indexWhere(
      (RentalContractSummary contract) =>
          contract.contractId.trim() == normalizedContractId,
    );

    if (contractIndex < 0) {
      return false;
    }

    final RentalContractSummary currentContract =
        sourceData.contracts[contractIndex];

    final String? normalizedLinkedTenantName =
        linkedTenantName?.trim().isNotEmpty ?? false
        ? linkedTenantName!.trim()
        : null;

    final RentalContractSummary updatedContract = RentalContractSummary(
      contractId: currentContract.contractId,
      displayId: currentContract.displayId,
      contractName: currentContract.contractName,
      role: currentContract.role,
      status: contractStatus,
      propertyName: currentContract.propertyName,
      otherPartyName: normalizedLinkedTenantName,
      monthlyRent: currentContract.monthlyRent,
      paymentFrequencyMonths: currentContract.paymentFrequencyMonths,
      startDate: currentContract.startDate,
      endDate: currentContract.endDate,
      permissions: RentalContractPermissions(
        canOpen: currentContract.permissions.canOpen,
        canEdit: currentContract.permissions.canEdit,
        canReviewTenantVerification: false,
        canReviewContract: currentContract.permissions.canReviewContract,
        canRequestTermination:
            currentContract.permissions.canRequestTermination,
        canReviewTermination: currentContract.permissions.canReviewTermination,
      ),
    );

    final List<RentalContractSummary> updatedContracts =
        List<RentalContractSummary>.of(sourceData.contracts);

    updatedContracts[contractIndex] = updatedContract;

    final List<RentalNeedsAttentionItem> updatedNeedsAttention = sourceData
        .needsAttention
        .where((RentalNeedsAttentionItem item) {
          final bool isProcessedVerificationRequest =
              item.type == RentalNeedsAttentionType.tenantVerification &&
              item.contractId.trim() == normalizedContractId &&
              item.requestId?.trim() == normalizedRequestId;

          return !isProcessedVerificationRequest;
        })
        .toList(growable: false);

    final RentalHomeData updatedData = RentalHomeData(
      summary: RentalHomeSummary(
        totalContracts: updatedContracts.length,
        needsAttentionCount: updatedNeedsAttention.length,
      ),
      permissions: sourceData.permissions,
      needsAttention: List<RentalNeedsAttentionItem>.unmodifiable(
        updatedNeedsAttention,
      ),
      contracts: List<RentalContractSummary>.unmodifiable(updatedContracts),
    );

    _validateRentalHomeData(updatedData);

    state = updatedData;

    return true;
  }

  bool synchronizeTenantContractReviewDecision({
    required String contractId,
    required RentalContractStatus contractStatus,
  }) {
    final String normalizedContractId = contractId.trim();

    if (normalizedContractId.isEmpty) {
      return false;
    }

    if (contractStatus != RentalContractStatus.approved &&
        contractStatus != RentalContractStatus.returnedWithNotes) {
      return false;
    }

    final RentalHomeData sourceData =
        state ?? RentalMockCatalog.homeData(DateTime.now());

    final int contractIndex = sourceData.contracts.indexWhere(
      (RentalContractSummary contract) =>
          contract.contractId.trim() == normalizedContractId,
    );

    if (contractIndex < 0) {
      return false;
    }

    final RentalContractSummary currentContract =
        sourceData.contracts[contractIndex];

    final RentalContractSummary updatedContract = RentalContractSummary(
      contractId: currentContract.contractId,
      displayId: currentContract.displayId,
      contractName: currentContract.contractName,
      role: currentContract.role,
      status: contractStatus,
      propertyName: currentContract.propertyName,
      otherPartyName: currentContract.otherPartyName,
      monthlyRent: currentContract.monthlyRent,
      paymentFrequencyMonths: currentContract.paymentFrequencyMonths,
      startDate: currentContract.startDate,
      endDate: currentContract.endDate,
      permissions: RentalContractPermissions(
        canOpen: currentContract.permissions.canOpen,
        canEdit: currentContract.permissions.canEdit,
        canReviewTenantVerification:
            currentContract.permissions.canReviewTenantVerification,
        canReviewContract: false,
        canRequestTermination:
            currentContract.permissions.canRequestTermination,
        canReviewTermination: currentContract.permissions.canReviewTermination,
      ),
    );

    final List<RentalContractSummary> updatedContracts =
        List<RentalContractSummary>.of(sourceData.contracts);

    updatedContracts[contractIndex] = updatedContract;

    final List<RentalNeedsAttentionItem> updatedNeedsAttention = sourceData
        .needsAttention
        .where((RentalNeedsAttentionItem item) {
          final bool isProcessedTenantReview =
              item.type == RentalNeedsAttentionType.tenantContractReview &&
              item.contractId.trim() == normalizedContractId;

          return !isProcessedTenantReview;
        })
        .toList(growable: false);

    final RentalHomeData updatedData = RentalHomeData(
      summary: RentalHomeSummary(
        totalContracts: updatedContracts.length,
        needsAttentionCount: updatedNeedsAttention.length,
      ),
      permissions: sourceData.permissions,
      needsAttention: List<RentalNeedsAttentionItem>.unmodifiable(
        updatedNeedsAttention,
      ),
      contracts: List<RentalContractSummary>.unmodifiable(updatedContracts),
    );

    _validateRentalHomeData(updatedData);

    state = updatedData;

    return true;
  }

  bool synchronizeTerminationRequestCreated({
    required String contractId,
    required RentalContractStatus contractStatus,
  }) {
    final String normalizedContractId = contractId.trim();

    if (normalizedContractId.isEmpty ||
        contractStatus != RentalContractStatus.terminationRequested) {
      return false;
    }

    final RentalHomeData sourceData =
        state ?? RentalMockCatalog.homeData(DateTime.now());

    final int contractIndex = sourceData.contracts.indexWhere(
      (RentalContractSummary contract) =>
          contract.contractId.trim() == normalizedContractId,
    );

    if (contractIndex < 0) {
      return false;
    }

    final RentalContractSummary currentContract =
        sourceData.contracts[contractIndex];

    final RentalContractSummary updatedContract = RentalContractSummary(
      contractId: currentContract.contractId,
      displayId: currentContract.displayId,
      contractName: currentContract.contractName,
      role: currentContract.role,
      status: contractStatus,
      propertyName: currentContract.propertyName,
      otherPartyName: currentContract.otherPartyName,
      monthlyRent: currentContract.monthlyRent,
      paymentFrequencyMonths: currentContract.paymentFrequencyMonths,
      startDate: currentContract.startDate,
      endDate: currentContract.endDate,
      permissions: RentalContractPermissions(
        canOpen: currentContract.permissions.canOpen,
        canEdit: currentContract.permissions.canEdit,
        canReviewTenantVerification:
            currentContract.permissions.canReviewTenantVerification,
        canReviewContract: currentContract.permissions.canReviewContract,
        canRequestTermination: false,
        canReviewTermination: false,
      ),
    );

    final List<RentalContractSummary> updatedContracts =
        List<RentalContractSummary>.of(sourceData.contracts);

    updatedContracts[contractIndex] = updatedContract;

    final RentalHomeData updatedData = RentalHomeData(
      summary: RentalHomeSummary(
        totalContracts: updatedContracts.length,
        needsAttentionCount: sourceData.needsAttention.length,
      ),
      permissions: sourceData.permissions,
      needsAttention: List<RentalNeedsAttentionItem>.unmodifiable(
        sourceData.needsAttention,
      ),
      contracts: List<RentalContractSummary>.unmodifiable(updatedContracts),
    );

    _validateRentalHomeData(updatedData);

    state = updatedData;

    return true;
  }

  bool synchronizeTerminationReviewDecision({
    required String requestId,
    required String contractId,
    required RentalContractStatus contractStatus,
  }) {
    final String normalizedRequestId = requestId.trim();
    final String normalizedContractId = contractId.trim();

    if (normalizedRequestId.isEmpty || normalizedContractId.isEmpty) {
      return false;
    }

    final bool isSupportedDecisionStatus =
        contractStatus == RentalContractStatus.terminated ||
        contractStatus == RentalContractStatus.terminationRejected;

    if (!isSupportedDecisionStatus) {
      return false;
    }

    final RentalHomeData sourceData =
        state ?? RentalMockCatalog.homeData(DateTime.now());

    final int contractIndex = sourceData.contracts.indexWhere(
      (RentalContractSummary contract) =>
          contract.contractId.trim() == normalizedContractId,
    );

    if (contractIndex < 0) {
      return false;
    }

    final RentalContractSummary currentContract =
        sourceData.contracts[contractIndex];

    final RentalContractSummary updatedContract = RentalContractSummary(
      contractId: currentContract.contractId,
      displayId: currentContract.displayId,
      contractName: currentContract.contractName,
      role: currentContract.role,
      status: contractStatus,
      propertyName: currentContract.propertyName,
      otherPartyName: currentContract.otherPartyName,
      monthlyRent: currentContract.monthlyRent,
      paymentFrequencyMonths: currentContract.paymentFrequencyMonths,
      startDate: currentContract.startDate,
      endDate: currentContract.endDate,
      permissions: RentalContractPermissions(
        canOpen: currentContract.permissions.canOpen,
        canEdit: false,
        canReviewTenantVerification: false,
        canReviewContract: false,
        canRequestTermination: false,
        canReviewTermination: false,
      ),
    );

    final List<RentalContractSummary> updatedContracts =
        List<RentalContractSummary>.of(sourceData.contracts);

    updatedContracts[contractIndex] = updatedContract;

    final List<RentalNeedsAttentionItem> updatedNeedsAttention = sourceData
        .needsAttention
        .where((RentalNeedsAttentionItem item) {
          final bool isProcessedTerminationRequest =
              item.type == RentalNeedsAttentionType.terminationRequest &&
              item.contractId.trim() == normalizedContractId &&
              item.requestId?.trim() == normalizedRequestId;

          return !isProcessedTerminationRequest;
        })
        .toList(growable: false);

    final RentalHomeData updatedData = RentalHomeData(
      summary: RentalHomeSummary(
        totalContracts: updatedContracts.length,
        needsAttentionCount: updatedNeedsAttention.length,
      ),
      permissions: sourceData.permissions,
      needsAttention: List<RentalNeedsAttentionItem>.unmodifiable(
        updatedNeedsAttention,
      ),
      contracts: List<RentalContractSummary>.unmodifiable(updatedContracts),
    );

    _validateRentalHomeData(updatedData);

    state = updatedData;

    return true;
  }

  void clear() {
    state = null;
  }
}

final rentalHomeProvider = FutureProvider.autoDispose<RentalHomeData>((
  ref,
) async {
  final RentalHomeLoader loader = ref.watch(rentalHomeLoaderProvider);

  try {
    final RentalHomeData data = await loader();

    _validateRentalHomeData(data);

    return data;
  } on RentalHomeFailure {
    rethrow;
  } on ApiFailure catch (error) {
    throw _mapRentalHomeApiFailure(error);
  } on FormatException {
    throw const RentalHomeFailure.inconsistentData();
  } catch (_) {
    throw const RentalHomeFailure.unknown();
  }
}, retry: (int retryCount, Object error) => null);

final rentalNeedsAttentionCountProvider = Provider<int>((ref) {
  final AsyncValue<RentalHomeData> state = ref.watch(rentalHomeProvider);

  return state.asData?.value.summary.needsAttentionCount ?? 0;
});

enum RentalHomeFailureType {
  authenticationRequired,
  forbidden,
  inconsistentData,
  unavailable,
  network,
  unknown,
}

class RentalHomeFailure implements Exception {
  const RentalHomeFailure._(this.type);

  const RentalHomeFailure.authenticationRequired()
    : this._(RentalHomeFailureType.authenticationRequired);

  const RentalHomeFailure.forbidden() : this._(RentalHomeFailureType.forbidden);

  const RentalHomeFailure.inconsistentData()
    : this._(RentalHomeFailureType.inconsistentData);

  const RentalHomeFailure.unavailable()
    : this._(RentalHomeFailureType.unavailable);

  const RentalHomeFailure.network() : this._(RentalHomeFailureType.network);

  const RentalHomeFailure.unknown() : this._(RentalHomeFailureType.unknown);

  final RentalHomeFailureType type;

  String get message {
    return switch (type) {
      RentalHomeFailureType.authenticationRequired =>
        L10n.current.errorSessionExpired,
      RentalHomeFailureType.forbidden => L10n.current.rentalsNotAllowed,
      RentalHomeFailureType.inconsistentData =>
        L10n.current.rentalInfoNotDisplayed,
      RentalHomeFailureType.unavailable =>
        L10n.current.rentalsTemporarilyUnavailable,
      RentalHomeFailureType.network =>
        L10n.current.rentalInfoCouldNotLoadConnection,
      RentalHomeFailureType.unknown => L10n.current.rentalsLoadUnknown,
    };
  }

  bool get isRetryable {
    return switch (type) {
      RentalHomeFailureType.unavailable ||
      RentalHomeFailureType.network ||
      RentalHomeFailureType.unknown => true,

      RentalHomeFailureType.authenticationRequired ||
      RentalHomeFailureType.forbidden ||
      RentalHomeFailureType.inconsistentData => false,
    };
  }

  @override
  String toString() {
    return 'RentalHomeFailure(type: $type)';
  }
}

RentalHomeFailure _mapRentalHomeApiFailure(ApiFailure error) {
  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      const RentalHomeFailure.authenticationRequired(),

    ApiFailureType.forbidden => const RentalHomeFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout => const RentalHomeFailure.network(),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => const RentalHomeFailure.inconsistentData(),

    ApiFailureType.server ||
    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => const RentalHomeFailure.unavailable(),

    _ => const RentalHomeFailure.unknown(),
  };
}

void _validateRentalHomeData(RentalHomeData data) {
  if (data.summary.totalContracts < 0 || data.summary.needsAttentionCount < 0) {
    throw const RentalHomeFailure.inconsistentData();
  }

  // The current RNT-01 contract returns the complete Home arrays.
  // Pagination is not part of the approved contract.
  if (data.summary.totalContracts != data.contracts.length) {
    throw const RentalHomeFailure.inconsistentData();
  }

  if (data.summary.needsAttentionCount != data.needsAttention.length) {
    throw const RentalHomeFailure.inconsistentData();
  }

  final Set<String> contractIds = <String>{};
  final Set<String> displayIds = <String>{};
  final Map<String, RentalContractSummary> contractsById =
      <String, RentalContractSummary>{};

  for (final RentalContractSummary contract in data.contracts) {
    if (contract.contractId.trim().isEmpty ||
        contract.displayId.trim().isEmpty ||
        contract.contractName.trim().isEmpty ||
        contract.propertyName.trim().isEmpty) {
      throw const RentalHomeFailure.inconsistentData();
    }

    if (!contractIds.add(contract.contractId)) {
      throw const RentalHomeFailure.inconsistentData();
    }

    if (!displayIds.add(contract.displayId)) {
      throw const RentalHomeFailure.inconsistentData();
    }

    if (contract.monthlyRent <= 0) {
      throw const RentalHomeFailure.inconsistentData();
    }

    if (!_isSupportedBilling(contract)) {
      throw const RentalHomeFailure.inconsistentData();
    }

    if (!rentalEndDateIsValid(
      contract.pricingUnit,
      contract.startDate,
      contract.endDate,
    )) {
      throw const RentalHomeFailure.inconsistentData();
    }

    contractsById[contract.contractId] = contract;
  }

  for (final RentalNeedsAttentionItem item in data.needsAttention) {
    if (item.contractId.trim().isEmpty || item.title.trim().isEmpty) {
      throw const RentalHomeFailure.inconsistentData();
    }

    final RentalContractSummary? contract = contractsById[item.contractId];

    if (contract == null) {
      throw const RentalHomeFailure.inconsistentData();
    }

    switch (item.type) {
      case RentalNeedsAttentionType.tenantVerification:
        if (!_hasRequestId(item) ||
            !contract.permissions.canReviewTenantVerification) {
          throw const RentalHomeFailure.inconsistentData();
        }

      case RentalNeedsAttentionType.tenantContractReview:
        if (!contract.permissions.canReviewContract) {
          throw const RentalHomeFailure.inconsistentData();
        }

      case RentalNeedsAttentionType.returnedWithNotes:
        if (!contract.permissions.canEdit) {
          throw const RentalHomeFailure.inconsistentData();
        }

      case RentalNeedsAttentionType.paymentIssue:
      // Payment-specific navigation and permissions belong to the
      // shared Wallet / Payment Details scope.
      //
      // RNT-01 may display the backend-provided attention item, but
      // this provider must not fabricate payment permissions.

      case RentalNeedsAttentionType.terminationRequest:
        if (!_hasRequestId(item) ||
            !contract.permissions.canReviewTermination) {
          throw const RentalHomeFailure.inconsistentData();
        }
    }
  }
}

bool _isSupportedBilling(RentalContractSummary contract) {
  final int? units = contract.paymentFrequencyMonths;

  if (contract.pricingUnit != RentalPricingUnit.month) {
    // Single-payment DAY / WEEK contracts have no billing option.
    return units == null ||
        RentalPricingRules.billingOptions(
          contract.category,
          contract.pricingUnit,
        ).contains(units);
  }

  return units != null &&
      RentalPricingRules.billingOptions(
        contract.category,
        RentalPricingUnit.month,
      ).contains(units);
}

bool _hasRequestId(RentalNeedsAttentionItem item) {
  final String? requestId = item.requestId;

  return requestId != null && requestId.trim().isNotEmpty;
}
