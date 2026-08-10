import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';

class RentalMockCatalog {
  const RentalMockCatalog._();

  static RentalHomeData homeData(DateTime now) {
    final List<_RentalHomeMockSeed> seeds = _buildSeeds(now);

    final List<RentalContractSummary> contracts = seeds
        .map((_RentalHomeMockSeed seed) => seed.toContractSummary())
        .toList(growable: false);

    final List<RentalNeedsAttentionItem> needsAttention =
        seeds
            .where((_RentalHomeMockSeed seed) => seed.attentionType != null)
            .map((_RentalHomeMockSeed seed) => seed.toAttentionItem())
            .toList(growable: false)
          ..sort(
            (RentalNeedsAttentionItem first, RentalNeedsAttentionItem second) =>
                second.createdAt.compareTo(first.createdAt),
          );

    return RentalHomeData(
      summary: RentalHomeSummary(
        totalContracts: contracts.length,
        needsAttentionCount: needsAttention.length,
      ),
      permissions: const RentalHomePermissions(
        canCreateContract: true,
        canSubmitContractCode: true,
      ),
      needsAttention: List<RentalNeedsAttentionItem>.unmodifiable(
        needsAttention,
      ),
      contracts: List<RentalContractSummary>.unmodifiable(contracts),
    );
  }

  static List<_RentalHomeMockSeed> _buildSeeds(DateTime now) {
    DateTime dateOnly(int year, int month, int day) {
      return DateTime(year, month, day);
    }

    DateTime monthsFromNow(int monthsAhead, int day) {
      return DateTime(now.year, now.month + monthsAhead, day);
    }

    return <_RentalHomeMockSeed>[
      _RentalHomeMockSeed(
        contractId: 'rental-contract-001',
        displayId: 'RNT-1001',
        contractName: 'Apartment 12 Rental',
        role: RentalContractRole.landlord,
        status: RentalContractStatus.waitingForTenantVerification,
        propertyName: 'Al Yasmeen Apartment',
        otherPartyName: null,
        monthlyRent: 450,
        paymentFrequencyMonths: 1,
        startDate: monthsFromNow(1, 1),
        endDate: DateTime(now.year + 1, now.month, 31),
        permissions: const RentalContractPermissions(
          canOpen: true,
          canEdit: false,
          canReviewTenantVerification: true,
          canReviewContract: false,
          canRequestTermination: false,
          canReviewTermination: false,
        ),
        attentionType: RentalNeedsAttentionType.tenantVerification,
        attentionRequestId: 'rental-link-request-001',
        attentionTitle: 'Tenant verification required',
        attentionCreatedAt: now.subtract(const Duration(minutes: 45)),
      ),
      _RentalHomeMockSeed(
        contractId: 'rental-contract-002',
        displayId: 'RNT-1002',
        contractName: 'Dabouq Home Rental',
        role: RentalContractRole.tenant,
        status: RentalContractStatus.waitingForTenantReview,
        propertyName: 'Dabouq Residence',
        otherPartyName: 'Lina Haddad',
        monthlyRent: 550,
        paymentFrequencyMonths: 3,
        startDate: monthsFromNow(2, 1),
        endDate: DateTime(now.year + 1, now.month + 1, 30),
        permissions: const RentalContractPermissions(
          canOpen: true,
          canEdit: false,
          canReviewTenantVerification: false,
          canReviewContract: true,
          canRequestTermination: false,
          canReviewTermination: false,
        ),
        attentionType: RentalNeedsAttentionType.tenantContractReview,
        attentionTitle: 'Contract review required',
        attentionCreatedAt: now.subtract(const Duration(hours: 2)),
      ),
      _RentalHomeMockSeed(
        contractId: 'rental-contract-003',
        displayId: 'RNT-1003',
        contractName: 'Jubeiha Apartment Rental',
        role: RentalContractRole.landlord,
        status: RentalContractStatus.active,
        propertyName: 'Jubeiha Garden Apartment',
        otherPartyName: 'Omar Al-Zoubi',
        monthlyRent: 300,
        paymentFrequencyMonths: 1,
        startDate: DateTime(now.year, now.month - 3, 1),
        endDate: DateTime(now.year + 1, now.month - 4, 28),
        permissions: const RentalContractPermissions(
          canOpen: true,
          canEdit: false,
          canReviewTenantVerification: false,
          canReviewContract: false,
          canRequestTermination: true,
          canReviewTermination: false,
        ),
      ),
      _RentalHomeMockSeed(
        contractId: 'rental-contract-004',
        displayId: 'RNT-1004',
        contractName: 'Shmeisani Studio Rental',
        role: RentalContractRole.tenant,
        status: RentalContractStatus.terminationRequested,
        propertyName: 'Shmeisani Studio',
        otherPartyName: 'Tariq Awad',
        monthlyRent: 275,
        paymentFrequencyMonths: 1,
        startDate: dateOnly(now.year, now.month - 5, 1),
        endDate: DateTime(now.year + 1, now.month - 6, 28),
        permissions: const RentalContractPermissions(
          canOpen: true,
          canEdit: false,
          canReviewTenantVerification: false,
          canReviewContract: false,
          canRequestTermination: false,
          canReviewTermination: true,
        ),
        attentionType: RentalNeedsAttentionType.terminationRequest,
        attentionRequestId: 'rental-termination-request-001',
        attentionTitle: 'Termination request needs your decision',
        attentionCreatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}

class _RentalHomeMockSeed {
  const _RentalHomeMockSeed({
    required this.contractId,
    required this.displayId,
    required this.contractName,
    required this.role,
    required this.status,
    required this.propertyName,
    required this.otherPartyName,
    required this.monthlyRent,
    required this.paymentFrequencyMonths,
    required this.startDate,
    required this.endDate,
    required this.permissions,
    this.attentionType,
    this.attentionRequestId,
    this.attentionTitle,
    this.attentionCreatedAt,
  });

  final String contractId;
  final String displayId;
  final String contractName;
  final RentalContractRole role;
  final RentalContractStatus status;
  final String propertyName;
  final String? otherPartyName;
  final double monthlyRent;
  final int paymentFrequencyMonths;
  final DateTime startDate;
  final DateTime endDate;
  final RentalContractPermissions permissions;

  final RentalNeedsAttentionType? attentionType;
  final String? attentionRequestId;
  final String? attentionTitle;
  final DateTime? attentionCreatedAt;

  RentalContractSummary toContractSummary() {
    return RentalContractSummary(
      contractId: contractId,
      displayId: displayId,
      contractName: contractName,
      role: role,
      status: status,
      propertyName: propertyName,
      otherPartyName: otherPartyName,
      monthlyRent: monthlyRent,
      paymentFrequencyMonths: paymentFrequencyMonths,
      startDate: startDate,
      endDate: endDate,
      permissions: permissions,
    );
  }

  RentalNeedsAttentionItem toAttentionItem() {
    final RentalNeedsAttentionType resolvedType = attentionType!;
    final String resolvedTitle = attentionTitle!;
    final DateTime resolvedCreatedAt = attentionCreatedAt!;

    return RentalNeedsAttentionItem(
      type: resolvedType,
      contractId: contractId,
      requestId: attentionRequestId,
      title: resolvedTitle,
      createdAt: resolvedCreatedAt,
    );
  }
}
