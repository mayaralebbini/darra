import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_edit_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_contract_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_verification_models.dart';

abstract interface class RentalsRepository {
  Future<RentalHomeData> getHome();

  Future<RentalContractCodeSubmissionResult> submitContractCode(
    RentalContractCodeSubmissionRequest request,
  );

  Future<RentalContractEditData> getContractForEdit(String contractId);

  Future<RentalContractCreateResult> createContract(
    RentalContractCreateRequest request, {
    required String idempotencyKey,
  });

  Future<RentalContractResubmitResult> resubmitContract(
    RentalContractResubmitRequest request, {
    required String idempotencyKey,
  });

  Future<RentalTenantVerificationRequest> getTenantVerification(
    String requestId,
  );

  Future<RentalTenantVerificationApproveResult> approveTenantVerification(
    String requestId,
  );

  Future<RentalTenantVerificationRejectResult> rejectTenantVerification(
    String requestId, {
    String? reason,
  });

  Future<RentalTenantContractReview> getTenantContractReview(String contractId);

  Future<RentalTenantContractReviewApproveResult> approveTenantContractReview(
    String contractId, {
    required int revisionNumber,
    bool drivingLicenseConfirmed = false,
  });

  Future<RentalTenantContractReviewReturnResult> returnTenantContractReview(
    String contractId, {
    required int revisionNumber,
    required String notes,
  });

  Future<RentalContractDetails> getContractDetails(String contractId);

  Future<RentalContractDetailsPayments> getContractPayments(String contractId);

  Future<RentalContractDetailsHistory> getContractHistory(String contractId);

  Future<RentalTerminationRequestResult> createTerminationRequest(
    RentalTerminationRequestCommand command,
  );

  Future<RentalTerminationReviewRequest> getTerminationRequest(
    String contractId,
  );

  Future<RentalTerminationApprovalResult> approveTermination(String requestId);

  Future<RentalTerminationRejectionResult> rejectTermination(
    String requestId, {
    String? note,
  });
}

class DioRentalsRepository implements RentalsRepository {
  const DioRentalsRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<RentalHomeData> getHome() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/contracts/me',
      decodeData: (Object? value) {
        return _requireObject(value, 'rental home');
      },
    );

    if (response.code != 'RENTAL_HOME_LOADED') {
      throw const FormatException('Unexpected Rental Home response code.');
    }

    return _decodeRentalHome(response.data);
  }

  @override
  Future<RentalContractCodeSubmissionResult> submitContractCode(
    RentalContractCodeSubmissionRequest request,
  ) async {
    final String code = RentalContractCodeRules.normalize(request.code);

    if (!RentalContractCodeRules.isSubmittable(code)) {
      throw const FormatException('A Rental Contract Code is required.');
    }

    final String idempotencyKey = request.idempotencyKey.trim();

    if (idempotencyKey.isEmpty) {
      throw const FormatException('An Idempotency-Key is required.');
    }

    final response = await _apiClient.post<Map<String, dynamic>>(
      'rentals/contracts/link-requests/by-code',
      headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
      data: <String, dynamic>{'code': code},
      decodeData: (Object? value) {
        return _requireObject(value, 'rental link request result');
      },
    );

    if (response.code != 'RENTAL_LINK_REQUEST_CREATED') {
      throw const FormatException(
        'Unexpected Rental Contract Code response code.',
      );
    }

    final Map<String, dynamic> data = response.data;

    final String status = _requireString(
      data['status'],
      'status',
    ).toUpperCase();

    if (status != 'PENDING') {
      throw const FormatException('Rental link request must return PENDING.');
    }

    return RentalContractCodeSubmissionResult(
      requestId: _requireString(data['requestId'], 'requestId'),
      status: RentalLinkRequestStatus.pending,
      submittedAt: _requireDateTime(data['submittedAt'], 'submittedAt'),
    );
  }

  @override
  Future<RentalContractEditData> getContractForEdit(String contractId) async {
    final String normalizedId = contractId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('A Rental Contract ID is required.');
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}/edit',
      decodeData: (Object? value) {
        return _requireObject(value, 'rental contract edit');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_EDIT_LOADED') {
      throw const FormatException(
        'Unexpected Rental Contract Edit response code.',
      );
    }

    return RentalContractEditData.fromJson(response.data);
  }

  @override
  Future<RentalContractCreateResult> createContract(
    RentalContractCreateRequest request, {
    required String idempotencyKey,
  }) async {
    final String normalizedKey = idempotencyKey.trim();

    if (normalizedKey.isEmpty) {
      throw const FormatException('An Idempotency-Key is required.');
    }

    final response = await _apiClient.post<Map<String, dynamic>>(
      'rentals/contracts',
      headers: <String, dynamic>{'Idempotency-Key': normalizedKey},
      data: request.toJson(),
      decodeData: (Object? value) {
        return _requireObject(value, 'created rental contract');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_CREATED') {
      throw const FormatException(
        'Unexpected Rental Contract Create response code.',
      );
    }

    return RentalContractCreateResult.fromApiResponse(<String, dynamic>{
      'success': true,
      'code': response.code,
      'message': response.message,
      'data': response.data,
    });
  }

  @override
  Future<RentalContractResubmitResult> resubmitContract(
    RentalContractResubmitRequest request, {
    required String idempotencyKey,
  }) async {
    final String contractId = request.contractId.trim();
    final String normalizedKey = idempotencyKey.trim();

    if (contractId.isEmpty) {
      throw const FormatException('A Rental Contract ID is required.');
    }

    if (normalizedKey.isEmpty) {
      throw const FormatException('An Idempotency-Key is required.');
    }

    final response = await _apiClient.patch<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(contractId)}/resubmit',
      headers: <String, dynamic>{'Idempotency-Key': normalizedKey},
      data: request.toJson(),
      decodeData: (Object? value) {
        return _requireObject(value, 'resubmitted rental contract');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_RESUBMITTED') {
      throw const FormatException(
        'Unexpected Rental Contract Resubmit response code.',
      );
    }

    return RentalContractResubmitResult.fromApiResponse(<String, dynamic>{
      'success': true,
      'code': response.code,
      'message': response.message,
      'data': response.data,
    });
  }

  @override
  Future<RentalTenantVerificationRequest> getTenantVerification(
    String requestId,
  ) async {
    final String normalizedId = _requireIdentifier(
      requestId,
      'Rental tenant verification request ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/link-requests/${Uri.encodeComponent(normalizedId)}',
      decodeData: (Object? value) {
        return _requireObject(value, 'tenant verification request');
      },
    );

    if (response.code != 'RENTAL_LINK_REQUEST_LOADED') {
      throw const FormatException(
        'Unexpected Rental Tenant Verification response code.',
      );
    }

    return _decodeTenantVerification(response.data);
  }

  @override
  Future<RentalTenantVerificationApproveResult> approveTenantVerification(
    String requestId,
  ) async {
    final String normalizedId = _requireIdentifier(
      requestId,
      'Rental tenant verification request ID',
    );

    final response = await _apiClient.patch<Map<String, dynamic>>(
      'rentals/link-requests/${Uri.encodeComponent(normalizedId)}/approve',
      data: const <String, dynamic>{},
      decodeData: (Object? value) {
        return _requireObject(value, 'tenant verification approval');
      },
    );

    if (response.code != 'RENTAL_TENANT_VERIFIED') {
      throw const FormatException(
        'Unexpected Rental Tenant Verification approval response code.',
      );
    }

    return _decodeTenantVerificationApproval(response.data);
  }

  @override
  Future<RentalTenantVerificationRejectResult> rejectTenantVerification(
    String requestId, {
    String? reason,
  }) async {
    final String normalizedId = _requireIdentifier(
      requestId,
      'Rental tenant verification request ID',
    );

    final String normalizedReason = reason?.trim() ?? '';

    final response = await _apiClient.patch<Map<String, dynamic>>(
      'rentals/link-requests/${Uri.encodeComponent(normalizedId)}/reject',
      data: normalizedReason.isEmpty
          ? const <String, dynamic>{}
          : <String, dynamic>{'reason': normalizedReason},
      decodeData: (Object? value) {
        return _requireObject(value, 'tenant verification rejection');
      },
    );

    if (response.code != 'RENTAL_TENANT_VERIFICATION_REJECTED') {
      throw const FormatException(
        'Unexpected Rental Tenant Verification rejection response code.',
      );
    }

    return _decodeTenantVerificationRejection(response.data);
  }

  @override
  Future<RentalTenantContractReview> getTenantContractReview(
    String contractId,
  ) async {
    final String normalizedId = _requireIdentifier(
      contractId,
      'Rental Contract ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}/review',
      decodeData: (Object? value) {
        return _requireObject(value, 'tenant contract review');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_REVIEW_LOADED') {
      throw const FormatException(
        'Unexpected Rental Tenant Contract Review response code.',
      );
    }

    return _decodeTenantContractReview(response.data);
  }

  @override
  Future<RentalTenantContractReviewApproveResult> approveTenantContractReview(
    String contractId, {
    required int revisionNumber,
    bool drivingLicenseConfirmed = false,
  }) async {
    final String normalizedId = _requireIdentifier(
      contractId,
      'Rental Contract ID',
    );

    if (revisionNumber < 1) {
      throw const FormatException('A valid rental revision is required.');
    }

    final response = await _apiClient.patch<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}/approve',
      data: <String, dynamic>{
        'revisionNumber': revisionNumber,
        // Only sent for vehicle contracts, so older backends keep working.
        if (drivingLicenseConfirmed) 'drivingLicenseConfirmed': true,
      },
      decodeData: (Object? value) {
        return _requireObject(value, 'tenant contract approval');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_APPROVED') {
      throw const FormatException(
        'Unexpected Rental Contract approval response code.',
      );
    }

    return RentalTenantContractReviewApproveResult(
      contractId: _requireString(response.data['contractId'], 'contractId'),
      status: _parseStatus(_requireString(response.data['status'], 'status')),
      revisionNumber: _requireInt(
        response.data['revisionNumber'],
        'revisionNumber',
      ),
      approvedAt: _requireDateTime(response.data['approvedAt'], 'approvedAt'),
    );
  }

  @override
  Future<RentalTenantContractReviewReturnResult> returnTenantContractReview(
    String contractId, {
    required int revisionNumber,
    required String notes,
  }) async {
    final String normalizedId = _requireIdentifier(
      contractId,
      'Rental Contract ID',
    );
    final String normalizedNotes = notes.trim();

    if (revisionNumber < 1) {
      throw const FormatException('A valid rental revision is required.');
    }

    if (normalizedNotes.isEmpty) {
      throw const FormatException('Tenant return notes are required.');
    }

    final response = await _apiClient.patch<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}/return',
      data: <String, dynamic>{
        'revisionNumber': revisionNumber,
        'notes': normalizedNotes,
      },
      decodeData: (Object? value) {
        return _requireObject(value, 'tenant contract return result');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_RETURNED') {
      throw const FormatException(
        'Unexpected Rental Contract return response code.',
      );
    }

    return RentalTenantContractReviewReturnResult(
      contractId: _requireString(response.data['contractId'], 'contractId'),
      status: _parseStatus(_requireString(response.data['status'], 'status')),
      revisionNumber: _requireInt(
        response.data['revisionNumber'],
        'revisionNumber',
      ),
      returnedAt: _requireDateTime(response.data['returnedAt'], 'returnedAt'),
    );
  }

  @override
  Future<RentalContractDetails> getContractDetails(String contractId) async {
    final String normalizedId = _requireIdentifier(
      contractId,
      'Rental Contract ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}',
      decodeData: (Object? value) {
        return _requireObject(value, 'rental contract details');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_LOADED') {
      throw const FormatException(
        'Unexpected Rental Contract Details response code.',
      );
    }

    return _decodeContractDetails(response.data);
  }

  @override
  Future<RentalContractDetailsPayments> getContractPayments(
    String contractId,
  ) async {
    final String normalizedId = _requireIdentifier(
      contractId,
      'Rental Contract ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}/payments',
      decodeData: (Object? value) {
        return _requireObject(value, 'rental contract payments');
      },
    );

    if (response.code != 'RENTAL_PAYMENTS_LOADED') {
      throw const FormatException(
        'Unexpected Rental Contract Payments response code.',
      );
    }

    return _decodeContractPayments(response.data);
  }

  @override
  Future<RentalContractDetailsHistory> getContractHistory(
    String contractId,
  ) async {
    final String normalizedId = _requireIdentifier(
      contractId,
      'Rental Contract ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}/history',
      decodeData: (Object? value) {
        return _requireObject(value, 'rental contract history');
      },
    );

    if (response.code != 'RENTAL_CONTRACT_HISTORY_LOADED') {
      throw const FormatException(
        'Unexpected Rental Contract History response code.',
      );
    }

    return _decodeContractHistory(response.data);
  }

  @override
  Future<RentalTerminationRequestResult> createTerminationRequest(
    RentalTerminationRequestCommand command,
  ) async {
    final String contractId = _requireIdentifier(
      command.contractId,
      'Rental Contract ID',
    );
    final String reason = command.reason.trim();
    final String idempotencyKey = command.idempotencyKey.trim();

    if (reason.isEmpty) {
      throw const FormatException('A rental termination reason is required.');
    }

    if (idempotencyKey.isEmpty) {
      throw const FormatException('An Idempotency-Key is required.');
    }

    final response = await _apiClient.post<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(contractId)}/termination-requests',
      headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
      data: <String, dynamic>{'reason': reason},
      decodeData: (Object? value) {
        return _requireObject(value, 'rental termination request result');
      },
    );

    if (response.code != 'RENTAL_TERMINATION_REQUEST_CREATED') {
      throw const FormatException(
        'Unexpected Rental Termination Request response code.',
      );
    }

    return _decodeTerminationRequestCreated(response.data);
  }

  @override
  Future<RentalTerminationReviewRequest> getTerminationRequest(
    String contractId,
  ) async {
    final String normalizedId = _requireIdentifier(
      contractId,
      'Rental Contract ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'rentals/contracts/${Uri.encodeComponent(normalizedId)}/termination-request',
      decodeData: (Object? value) {
        return _requireObject(value, 'rental termination request');
      },
    );

    if (response.code != 'RENTAL_TERMINATION_REQUEST_LOADED') {
      throw const FormatException(
        'Unexpected Rental Termination Review response code.',
      );
    }

    return _decodeTerminationReviewRequest(response.data);
  }

  @override
  Future<RentalTerminationApprovalResult> approveTermination(
    String requestId,
  ) async {
    final String normalizedId = _requireIdentifier(
      requestId,
      'Rental Termination Request ID',
    );

    final response = await _apiClient.patch<Map<String, dynamic>>(
      'rental-termination-requests/${Uri.encodeComponent(normalizedId)}/approve',
      data: const <String, dynamic>{},
      decodeData: (Object? value) {
        return _requireObject(value, 'rental termination approval');
      },
    );

    if (response.code != 'RENTAL_TERMINATION_APPROVED') {
      throw const FormatException(
        'Unexpected Rental Termination approval response code.',
      );
    }

    return _decodeTerminationApproval(response.data);
  }

  @override
  Future<RentalTerminationRejectionResult> rejectTermination(
    String requestId, {
    String? note,
  }) async {
    final String normalizedId = _requireIdentifier(
      requestId,
      'Rental Termination Request ID',
    );
    final String? normalizedNote = note == null || note.trim().isEmpty
        ? null
        : note.trim();

    final response = await _apiClient.patch<Map<String, dynamic>>(
      'rental-termination-requests/${Uri.encodeComponent(normalizedId)}/reject',
      data: normalizedNote == null
          ? const <String, dynamic>{}
          : <String, dynamic>{'note': normalizedNote},
      decodeData: (Object? value) {
        return _requireObject(value, 'rental termination rejection');
      },
    );

    if (response.code != 'RENTAL_TERMINATION_REJECTED') {
      throw const FormatException(
        'Unexpected Rental Termination rejection response code.',
      );
    }

    return _decodeTerminationRejection(response.data);
  }
}

RentalTerminationRequestResult _decodeTerminationRequestCreated(
  Map<String, dynamic> json,
) {
  return RentalTerminationRequestResult(
    requestId: _requireString(json['requestId'], 'requestId'),
    contractId: _requireString(json['contractId'], 'contractId'),
    status: RentalTerminationRequestStatusX.fromApiValue(
      _requireString(json['status'], 'status'),
    ),
    contractStatus: _parseStatus(
      _requireString(json['contractStatus'], 'contractStatus'),
    ),
    requestedByRole: _parseRole(
      _requireString(json['requestedByRole'], 'requestedByRole'),
    ),
    requestedAt: _requireDateTime(json['requestedAt'], 'requestedAt'),
  );
}

RentalTerminationReviewRequest _decodeTerminationReviewRequest(
  Map<String, dynamic> json,
) {
  final Map<String, dynamic> requester = _requireObject(
    json['requester'],
    'requester',
  );
  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final Object? decisionValue = json['decision'];
  final RentalTerminationReviewDecision? decision = decisionValue == null
      ? null
      : _decodeTerminationReviewDecision(
          _requireObject(decisionValue, 'decision'),
        );

  return RentalTerminationReviewRequest(
    requestId: _requireString(json['requestId'], 'requestId'),
    contractId: _requireString(json['contractId'], 'contractId'),
    status: RentalTerminationRequestStatusX.fromApiValue(
      _requireString(json['status'], 'status'),
    ),
    requester: RentalTerminationReviewRequester(
      userId: _requireString(requester['userId'], 'requester.userId'),
      role: _parseRole(_requireString(requester['role'], 'requester.role')),
      fullName: _requireString(requester['fullName'], 'requester.fullName'),
    ),
    reason: _requireString(json['reason'], 'reason'),
    requestedAt: _requireDateTime(json['requestedAt'], 'requestedAt'),
    permissions: RentalTerminationReviewPermissions(
      canApprove: _requireBool(
        permissions['canApprove'],
        'permissions.canApprove',
      ),
      canReject: _requireBool(
        permissions['canReject'],
        'permissions.canReject',
      ),
    ),
    decision: decision,
  );
}

RentalTerminationReviewDecision _decodeTerminationReviewDecision(
  Map<String, dynamic> json,
) {
  final RentalTerminationRequestStatus status =
      RentalTerminationRequestStatusX.fromApiValue(
        _requireString(json['status'], 'decision.status'),
      );

  if (status == RentalTerminationRequestStatus.pending) {
    throw const FormatException(
      'A processed termination decision cannot be PENDING.',
    );
  }

  return RentalTerminationReviewDecision(
    status: status,
    decidedAt: _requireDateTime(json['decidedAt'], 'decision.decidedAt'),
    note: _optionalString(json['note'], 'decision.note'),
    effectiveAt: _optionalDateTime(json['effectiveAt'], 'decision.effectiveAt'),
  );
}

RentalTerminationApprovalResult _decodeTerminationApproval(
  Map<String, dynamic> json,
) {
  return RentalTerminationApprovalResult(
    requestId: _requireString(json['requestId'], 'requestId'),
    contractId: _requireString(json['contractId'], 'contractId'),
    requestStatus: RentalTerminationRequestStatusX.fromApiValue(
      _requireString(json['requestStatus'], 'requestStatus'),
    ),
    contractStatus: _parseStatus(
      _requireString(json['contractStatus'], 'contractStatus'),
    ),
    effectiveAt: _requireDateTime(json['effectiveAt'], 'effectiveAt'),
  );
}

RentalTerminationRejectionResult _decodeTerminationRejection(
  Map<String, dynamic> json,
) {
  return RentalTerminationRejectionResult(
    requestId: _requireString(json['requestId'], 'requestId'),
    contractId: _requireString(json['contractId'], 'contractId'),
    requestStatus: RentalTerminationRequestStatusX.fromApiValue(
      _requireString(json['requestStatus'], 'requestStatus'),
    ),
    contractStatus: _parseStatus(
      _requireString(json['contractStatus'], 'contractStatus'),
    ),
    decidedAt: _requireDateTime(json['decidedAt'], 'decidedAt'),
  );
}

RentalHomeData _decodeRentalHome(Map<String, dynamic> json) {
  final Map<String, dynamic> summaryJson = _requireObject(
    json['summary'],
    'summary',
  );

  final Map<String, dynamic> permissionsJson = _requireObject(
    json['permissions'],
    'permissions',
  );

  final List<Object?> attentionJson = _requireList(
    json['needsAttention'],
    'needsAttention',
  );

  final List<Object?> contractsJson = _requireList(
    json['contracts'],
    'contracts',
  );

  final List<RentalNeedsAttentionItem> attention = attentionJson
      .map<RentalNeedsAttentionItem>((Object? value) {
        final Map<String, dynamic> item = _requireObject(
          value,
          'needs attention item',
        );

        return RentalNeedsAttentionItem(
          type: _parseAttentionType(
            _requireString(item['type'], 'needsAttention.type'),
          ),
          contractId: _requireString(
            item['contractId'],
            'needsAttention.contractId',
          ),
          requestId: _optionalString(
            item['requestId'],
            'needsAttention.requestId',
          ),
          title: _requireString(item['title'], 'needsAttention.title'),
          createdAt: _requireDateTime(
            item['createdAt'],
            'needsAttention.createdAt',
          ),
        );
      })
      .toList(growable: false);

  final List<RentalContractSummary> contracts = contractsJson
      .map<RentalContractSummary>((Object? value) {
        final Map<String, dynamic> item = _requireObject(
          value,
          'rental contract summary',
        );

        final Map<String, dynamic> contractPermissions = _requireObject(
          item['permissions'],
          'contract.permissions',
        );

        return RentalContractSummary(
          contractId: _requireString(item['contractId'], 'contractId'),
          displayId: _requireString(item['displayId'], 'displayId'),
          contractName: _requireString(item['contractName'], 'contractName'),
          role: _parseRole(_requireString(item['role'], 'role')),
          status: _parseStatus(_requireString(item['status'], 'status')),
          propertyName: _requireString(item['propertyName'], 'propertyName'),
          otherPartyName: _optionalString(item['otherParty'], 'otherParty'),
          monthlyRent: _requireDouble(
            item['monthlyRent'] ?? item['unitPrice'],
            'monthlyRent',
          ),
          paymentFrequencyMonths: _optionalInt(
            item['paymentFrequencyMonths'] ?? item['billingEveryUnits'],
            'paymentFrequencyMonths',
          ),
          asset: RentalAssetInfo.fromJson(item),
          pricing: RentalPricingInfo.fromJson(item),
          startDate: _requireDate(item['startDate'], 'startDate'),
          endDate: _requireDate(item['endDate'], 'endDate'),
          permissions: RentalContractPermissions(
            canOpen: _requireBool(
              contractPermissions['canOpen'],
              'permissions.canOpen',
            ),
            canEdit: _requireBool(
              contractPermissions['canEdit'],
              'permissions.canEdit',
            ),
            canReviewTenantVerification: _requireBool(
              contractPermissions['canReviewTenantVerification'],
              'permissions.canReviewTenantVerification',
            ),
            canReviewContract: _requireBool(
              contractPermissions['canReviewContract'],
              'permissions.canReviewContract',
            ),
            canRequestTermination: _requireBool(
              contractPermissions['canRequestTermination'],
              'permissions.canRequestTermination',
            ),
            canReviewTermination: _requireBool(
              contractPermissions['canReviewTermination'],
              'permissions.canReviewTermination',
            ),
          ),
        );
      })
      .toList(growable: false);

  return RentalHomeData(
    summary: RentalHomeSummary(
      totalContracts: _requireInt(
        summaryJson['totalContracts'],
        'summary.totalContracts',
      ),
      needsAttentionCount: _requireInt(
        summaryJson['needsAttentionCount'],
        'summary.needsAttentionCount',
      ),
    ),
    permissions: RentalHomePermissions(
      canCreateContract: _requireBool(
        permissionsJson['canCreateContract'],
        'permissions.canCreateContract',
      ),
      canSubmitContractCode: _requireBool(
        permissionsJson['canSubmitContractCode'],
        'permissions.canSubmitContractCode',
      ),
    ),
    needsAttention: List<RentalNeedsAttentionItem>.unmodifiable(attention),
    contracts: List<RentalContractSummary>.unmodifiable(contracts),
  );
}

RentalTenantVerificationRequest _decodeTenantVerification(
  Map<String, dynamic> json,
) {
  final Map<String, dynamic> requester = _requireObject(
    json['requester'],
    'requester',
  );
  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  return RentalTenantVerificationRequest(
    requestId: _requireString(json['requestId'], 'requestId'),
    contractId: _requireString(json['contractId'], 'contractId'),
    contractDisplayId: _requireString(
      json['contractDisplayId'],
      'contractDisplayId',
    ),
    contractName: _requireString(json['contractName'], 'contractName'),
    propertyName: _requireString(json['propertyName'], 'propertyName'),
    category:
        RentalCategoryX.fromApiValue(json['category']?.toString()) ??
        RentalCategory.residential,
    requester: RentalTenantVerificationRequester(
      userId: _requireString(requester['userId'], 'requester.userId'),
      username: _requireString(requester['username'], 'requester.username'),
      fullName: _requireString(requester['fullName'], 'requester.fullName'),
      initials: _requireString(requester['initials'], 'requester.initials'),
    ),
    status: _parseTenantVerificationStatus(
      _requireString(json['status'], 'status'),
    ),
    requestedAt: _requireDateTime(json['requestedAt'], 'requestedAt'),
    permissions: RentalTenantVerificationPermissions(
      canApprove: _requireBool(
        permissions['canApprove'],
        'permissions.canApprove',
      ),
      canReject: _requireBool(
        permissions['canReject'],
        'permissions.canReject',
      ),
    ),
  );
}

RentalTenantVerificationApproveResult _decodeTenantVerificationApproval(
  Map<String, dynamic> json,
) {
  final Map<String, dynamic> tenant = _requireObject(json['tenant'], 'tenant');

  return RentalTenantVerificationApproveResult(
    requestId: _requireString(json['requestId'], 'requestId'),
    contractId: _requireString(json['contractId'], 'contractId'),
    requestStatus: _parseTenantVerificationStatus(
      _requireString(json['requestStatus'], 'requestStatus'),
    ),
    contractStatus: _requireString(json['contractStatus'], 'contractStatus'),
    tenant: RentalTenantVerificationTenant(
      userId: _requireString(tenant['userId'], 'tenant.userId'),
      username: _requireString(tenant['username'], 'tenant.username'),
      fullName: _requireString(tenant['fullName'], 'tenant.fullName'),
    ),
  );
}

RentalTenantVerificationRejectResult _decodeTenantVerificationRejection(
  Map<String, dynamic> json,
) {
  return RentalTenantVerificationRejectResult(
    requestId: _requireString(json['requestId'], 'requestId'),
    contractId: _requireString(json['contractId'], 'contractId'),
    requestStatus: _parseTenantVerificationStatus(
      _requireString(json['requestStatus'], 'requestStatus'),
    ),
    contractStatus: _requireString(json['contractStatus'], 'contractStatus'),
  );
}

RentalTenantContractReview _decodeTenantContractReview(
  Map<String, dynamic> json,
) {
  final Map<String, dynamic> landlord = _requireObject(
    json['landlord'],
    'landlord',
  );
  final Map<String, dynamic> upfront = _requireObject(
    json['upfront'],
    'upfront',
  );
  final Map<String, dynamic> property = _requireObject(
    json['property'],
    'property',
  );
  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final RentalPricingInfo pricing = RentalPricingInfo.fromJson(json);

  final RentalPaymentFrequency? paymentFrequency = pricing.isMonthly
      ? _parsePaymentFrequency(
          _requireInt(json['paymentFrequencyMonths'], 'paymentFrequencyMonths'),
        )
      : null;

  final List<RentalTenantContractReviewScheduleItem> schedule =
      _requireList(json['schedule'], 'schedule')
          .map<RentalTenantContractReviewScheduleItem>((Object? value) {
            final Map<String, dynamic> item = _requireObject(
              value,
              'tenant review schedule item',
            );

            return RentalTenantContractReviewScheduleItem(
              sequence: _requireInt(item['sequence'], 'schedule.sequence'),
              periodStart: _requireDate(
                item['periodStart'],
                'schedule.periodStart',
              ),
              periodEnd: _requireDate(item['periodEnd'], 'schedule.periodEnd'),
              scheduledDate: _requireDate(
                item['scheduledDate'],
                'schedule.scheduledDate',
              ),
              amount: _requireDouble(item['amount'], 'schedule.amount'),
              status: _requireString(item['status'], 'schedule.status'),
            );
          })
          .toList(growable: false);

  final List<RentalTenantContractRevisionHistoryItem> revisionHistory =
      _requireList(json['revisionHistory'], 'revisionHistory')
          .map<RentalTenantContractRevisionHistoryItem>((Object? value) {
            final Map<String, dynamic> item = _requireObject(
              value,
              'tenant review revision history item',
            );

            return RentalTenantContractRevisionHistoryItem(
              revisionNumber: _requireInt(
                item['revisionNumber'],
                'revisionHistory.revisionNumber',
              ),
              submittedAt: _requireDateTime(
                item['submittedAt'],
                'revisionHistory.submittedAt',
              ),
              tenantDecision: _parseTenantRevisionDecision(
                _requireString(
                  item['tenantDecision'],
                  'revisionHistory.tenantDecision',
                ),
              ),
              tenantNotes: _optionalString(
                item['tenantNotes'],
                'revisionHistory.tenantNotes',
              ),
              decidedAt: _optionalDateTime(
                item['decidedAt'],
                'revisionHistory.decidedAt',
              ),
            );
          })
          .toList(growable: false);

  return RentalTenantContractReview(
    contractId: _requireString(json['contractId'], 'contractId'),
    displayId: _requireString(json['displayId'], 'displayId'),
    contractName: _requireString(json['contractName'], 'contractName'),
    status: _parseStatus(_requireString(json['status'], 'status')),
    revisionNumber: _requireInt(json['revisionNumber'], 'revisionNumber'),
    landlord: RentalTenantContractReviewLandlord(
      userId: _requireString(landlord['userId'], 'landlord.userId'),
      fullName: _requireString(landlord['fullName'], 'landlord.fullName'),
    ),
    description: _requireText(json['description'], 'description'),
    startDate: _requireDate(json['startDate'], 'startDate'),
    endDate: _requireDate(json['endDate'], 'endDate'),
    monthlyRent: pricing.isMonthly
        ? _requireDouble(json['monthlyRent'], 'monthlyRent')
        : _requireDouble(json['unitPrice'], 'unitPrice'),
    paymentFrequency: paymentFrequency,
    pricing: pricing,
    requiresDrivingLicenseConfirmation:
        json['requiresDrivingLicenseConfirmation'] == true,
    scheduledPaymentAmount: _requireDouble(
      json['scheduledPaymentAmount'],
      'scheduledPaymentAmount',
    ),
    upfront: RentalTenantContractReviewUpfront(
      received: _requireBool(upfront['received'], 'upfront.received'),
      amount: _requireDouble(upfront['amount'], 'upfront.amount'),
      fullMonthsCovered: _requireInt(
        upfront['fullMonthsCovered'],
        'upfront.fullMonthsCovered',
      ),
      remainderAmount: _requireDouble(
        upfront['remainderAmount'],
        'upfront.remainderAmount',
      ),
      firstDeductionDate: _optionalDate(
        upfront['firstDeductionDate'],
        'upfront.firstDeductionDate',
      ),
    ),
    terms: _requireText(json['terms'], 'terms'),
    notes: _requireText(json['notes'], 'notes'),
    property: RentalTenantContractReviewProperty(
      name: _requireString(property['name'], 'property.name'),
      asset: RentalAssetInfo.fromJson(json, property: property),
      type: property['type'] == null
          ? null
          : _parsePropertyType(
              _requireString(property['type'], 'property.type'),
            ),
      governorate: _requireString(
        property['governorate'],
        'property.governorate',
      ),
      cityArea: _requireString(property['cityArea'], 'property.cityArea'),
      detailedAddress: _requireString(
        property['detailedAddress'],
        'property.detailedAddress',
      ),
      buildingNumber: _requireText(
        property['buildingNumber'],
        'property.buildingNumber',
      ),
      floorNumber: _requireText(
        property['floorNumber'],
        'property.floorNumber',
      ),
      unitNumber: _requireText(property['unitNumber'], 'property.unitNumber'),
      rooms: _optionalInt(property['rooms'], 'property.rooms'),
      bathrooms: _optionalInt(property['bathrooms'], 'property.bathrooms'),
      approximateAreaSqM: _optionalDouble(
        property['approximateAreaSqM'],
        'property.approximateAreaSqM',
      ),
      furnished: _requireBool(property['furnished'], 'property.furnished'),
      description: _requireText(
        property['description'],
        'property.description',
      ),
    ),
    schedule: List<RentalTenantContractReviewScheduleItem>.unmodifiable(
      schedule,
    ),
    revisionHistory: List<RentalTenantContractRevisionHistoryItem>.unmodifiable(
      revisionHistory,
    ),
    permissions: RentalTenantContractReviewPermissions(
      canApprove: _requireBool(
        permissions['canApprove'],
        'permissions.canApprove',
      ),
      canReturnWithNotes: _requireBool(
        permissions['canReturnWithNotes'],
        'permissions.canReturnWithNotes',
      ),
    ),
    attachments: RentalContractAttachment.listFromJson(json['attachments']),
  );
}

RentalContractDetails _decodeContractDetails(Map<String, dynamic> json) {
  final Map<String, dynamic> landlord = _requireObject(
    json['landlord'],
    'landlord',
  );
  final Map<String, dynamic> property = _requireObject(
    json['property'],
    'property',
  );
  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final Object? tenantValue = json['tenant'];
  final RentalContractDetailsParty? tenant = tenantValue == null
      ? null
      : _decodeDetailsParty(_requireObject(tenantValue, 'tenant'), 'tenant');

  final Object? terminationValue = json['termination'];
  final RentalContractDetailsTerminationSummary? termination =
      terminationValue == null
      ? null
      : _decodeTerminationSummary(
          _requireObject(terminationValue, 'termination'),
        );

  // Pre-category backends signalled the payment configuration through
  // monthlyRent; DAY / WEEK contracts have no monthly rent, so the
  // scheduled payment amount is used as the signal as well.
  final bool hasPaymentConfiguration =
      (json.containsKey('monthlyRent') && json['monthlyRent'] != null) ||
      (json.containsKey('scheduledPaymentAmount') &&
          json['scheduledPaymentAmount'] != null);

  RentalContractDetailsPaymentConfiguration? payment;

  if (hasPaymentConfiguration) {
    final Map<String, dynamic> upfront = _requireObject(
      json['upfront'],
      'upfront',
    );

    final List<RentalContractDetailsScheduleItem> schedule =
        _requireList(json['schedule'], 'schedule')
            .map<RentalContractDetailsScheduleItem>((Object? value) {
              final Map<String, dynamic> item = _requireObject(
                value,
                'contract schedule item',
              );

              return RentalContractDetailsScheduleItem(
                sequence: _requireInt(item['sequence'], 'schedule.sequence'),
                periodStart: _requireDate(
                  item['periodStart'],
                  'schedule.periodStart',
                ),
                periodEnd: _requireDate(
                  item['periodEnd'],
                  'schedule.periodEnd',
                ),
                scheduledDate: _requireDate(
                  item['scheduledDate'],
                  'schedule.scheduledDate',
                ),
                amount: _requireDouble(item['amount'], 'schedule.amount'),
                status: _requireString(item['status'], 'schedule.status'),
              );
            })
            .toList(growable: false);

    final RentalPricingInfo pricing = RentalPricingInfo.fromJson(json);

    payment = RentalContractDetailsPaymentConfiguration(
      pricing: pricing,
      monthlyRent: pricing.isMonthly
          ? _requireDouble(json['monthlyRent'], 'monthlyRent')
          : _requireDouble(json['unitPrice'], 'unitPrice'),
      paymentFrequency: pricing.isMonthly
          ? _parsePaymentFrequency(
              _requireInt(
                json['paymentFrequencyMonths'],
                'paymentFrequencyMonths',
              ),
            )
          : null,
      scheduledPaymentAmount: _requireDouble(
        json['scheduledPaymentAmount'],
        'scheduledPaymentAmount',
      ),
      upfront: RentalContractDetailsUpfront(
        received: _requireBool(upfront['received'], 'upfront.received'),
        amount: _requireDouble(upfront['amount'], 'upfront.amount'),
        fullMonthsCovered: _requireInt(
          upfront['fullMonthsCovered'],
          'upfront.fullMonthsCovered',
        ),
        remainderAmount: _requireDouble(
          upfront['remainderAmount'],
          'upfront.remainderAmount',
        ),
        firstDeductionDate: _optionalDate(
          upfront['firstDeductionDate'],
          'upfront.firstDeductionDate',
        ),
      ),
      schedule: List<RentalContractDetailsScheduleItem>.unmodifiable(schedule),
    );
  }

  return RentalContractDetails(
    contractId: _requireString(json['contractId'], 'contractId'),
    displayId: _requireString(json['displayId'], 'displayId'),
    contractName: _requireString(json['contractName'], 'contractName'),
    role: _parseRole(_requireString(json['role'], 'role')),
    status: _parseStatus(_requireString(json['status'], 'status')),
    revisionNumber: _requireInt(json['revisionNumber'], 'revisionNumber'),
    landlord: _decodeDetailsParty(landlord, 'landlord'),
    tenant: tenant,
    property: RentalContractDetailsProperty(
      name: _requireString(property['name'], 'property.name'),
      asset: RentalAssetInfo.fromJson(json, property: property),
      type: property['type'] == null
          ? null
          : _parsePropertyType(
              _requireString(property['type'], 'property.type'),
            ),
      governorate: _requireString(
        property['governorate'],
        'property.governorate',
      ),
      cityArea: _requireString(property['cityArea'], 'property.cityArea'),
      detailedAddress: _requireString(
        property['detailedAddress'],
        'property.detailedAddress',
      ),
      buildingNumber: _optionalString(
        property['buildingNumber'],
        'property.buildingNumber',
      ),
      floorNumber: _optionalString(
        property['floorNumber'],
        'property.floorNumber',
      ),
      unitNumber: _optionalString(
        property['unitNumber'],
        'property.unitNumber',
      ),
      rooms: _optionalInt(property['rooms'], 'property.rooms'),
      bathrooms: _optionalInt(property['bathrooms'], 'property.bathrooms'),
      approximateAreaSqM: _optionalDouble(
        property['approximateAreaSqM'],
        'property.approximateAreaSqM',
      ),
      furnished: _requireBool(property['furnished'], 'property.furnished'),
      description: _optionalString(
        property['description'],
        'property.description',
      ),
    ),
    startDate: _requireDate(json['startDate'], 'startDate'),
    endDate: _requireDate(json['endDate'], 'endDate'),
    description: _optionalString(json['description'], 'description'),
    terms: _optionalString(json['terms'], 'terms'),
    notes: _optionalString(json['notes'], 'notes'),
    payment: payment,
    termination: termination,
    permissions: RentalContractDetailsPermissions(
      canEdit: _requireBool(permissions['canEdit'], 'permissions.canEdit'),
      canRequestTermination: _requireBool(
        permissions['canRequestTermination'],
        'permissions.canRequestTermination',
      ),
      canReviewTermination: _requireBool(
        permissions['canReviewTermination'],
        'permissions.canReviewTermination',
      ),
    ),
    attachments: RentalContractAttachment.listFromJson(json['attachments']),
  );
}

RentalContractDetailsPayments _decodeContractPayments(
  Map<String, dynamic> json,
) {
  final List<RentalContractDetailsPaymentRecord> records =
      _requireList(json['payments'], 'payments')
          .map<RentalContractDetailsPaymentRecord>((Object? value) {
            final Map<String, dynamic> item = _requireObject(
              value,
              'rental payment record',
            );

            final String rawStatus = _requireString(
              item['status'],
              'payment.status',
            );
            final RentalContractDetailsPaymentStatus? status =
                RentalContractDetailsPaymentStatus.fromApiValue(rawStatus);

            if (status == null) {
              throw FormatException(
                'Unsupported rental payment status: $rawStatus.',
              );
            }

            return RentalContractDetailsPaymentRecord(
              paymentId: _requireString(item['paymentId'], 'payment.paymentId'),
              paymentNumber: _requireString(
                item['paymentNumber'],
                'payment.paymentNumber',
              ),
              sequence: _requireInt(item['sequence'], 'payment.sequence'),
              periodStart: _requireDate(
                item['periodStart'],
                'payment.periodStart',
              ),
              periodEnd: _requireDate(item['periodEnd'], 'payment.periodEnd'),
              scheduledDate: _requireDate(
                item['scheduledDate'],
                'payment.scheduledDate',
              ),
              amount: _requireDouble(item['amount'], 'payment.amount'),
              status: status,
              transactionId: _optionalString(
                item['transactionId'],
                'payment.transactionId',
              ),
              paidAt: _optionalDateTime(item['paidAt'], 'payment.paidAt'),
            );
          })
          .toList(growable: false);

  return RentalContractDetailsPayments(
    contractId: _requireString(json['contractId'], 'contractId'),
    payments: List<RentalContractDetailsPaymentRecord>.unmodifiable(records),
  );
}

RentalContractDetailsHistory _decodeContractHistory(Map<String, dynamic> json) {
  final List<RentalContractDetailsHistoryItem> items =
      _requireList(json['items'], 'items')
          .map<RentalContractDetailsHistoryItem>((Object? value) {
            final Map<String, dynamic> item = _requireObject(
              value,
              'rental contract history item',
            );

            return RentalContractDetailsHistoryItem(
              kind: _parseHistoryKind(
                _requireString(item['kind'], 'history.kind'),
              ),
              title: _requireString(item['title'], 'history.title'),
              description: _requireString(
                item['description'],
                'history.description',
              ),
              occurredAt: _requireDateTime(
                item['occurredAt'],
                'history.occurredAt',
              ),
              revisionNumber: _optionalInt(
                item['revisionNumber'],
                'history.revisionNumber',
              ),
            );
          })
          .toList(growable: false);

  return RentalContractDetailsHistory(
    contractId: _requireString(json['contractId'], 'contractId'),
    items: List<RentalContractDetailsHistoryItem>.unmodifiable(items),
  );
}

RentalContractDetailsParty _decodeDetailsParty(
  Map<String, dynamic> json,
  String field,
) {
  return RentalContractDetailsParty(
    userId: _requireString(json['userId'], '$field.userId'),
    fullName: _requireString(json['fullName'], '$field.fullName'),
  );
}

RentalContractDetailsTerminationSummary _decodeTerminationSummary(
  Map<String, dynamic> json,
) {
  final String? rawRole = _optionalString(
    json['requestedByRole'],
    'termination.requestedByRole',
  );

  return RentalContractDetailsTerminationSummary(
    requestId: _requireString(json['requestId'], 'termination.requestId'),
    status: _requireString(json['status'], 'termination.status'),
    requestedAt: _requireDateTime(
      json['requestedAt'],
      'termination.requestedAt',
    ),
    requestedByRole: rawRole == null ? null : _parseRole(rawRole),
  );
}

RentalContractRole _parseRole(String value) {
  return switch (value.trim().toUpperCase()) {
    'LANDLORD' => RentalContractRole.landlord,
    'TENANT' => RentalContractRole.tenant,
    final String other => throw FormatException(
      'Unsupported Rental role: $other',
    ),
  };
}

RentalContractStatus _parseStatus(String value) {
  return switch (value.trim().toUpperCase()) {
    'DRAFT' => RentalContractStatus.draft,
    'WAITING_FOR_TENANT_VERIFICATION' =>
      RentalContractStatus.waitingForTenantVerification,
    'TENANT_VERIFICATION_REJECTED' =>
      RentalContractStatus.tenantVerificationRejected,
    'WAITING_FOR_TENANT_REVIEW' => RentalContractStatus.waitingForTenantReview,
    'RETURNED_WITH_NOTES' => RentalContractStatus.returnedWithNotes,
    'APPROVED' => RentalContractStatus.approved,
    'READY_TO_START' => RentalContractStatus.readyToStart,
    'ACTIVE' => RentalContractStatus.active,
    'EXPIRED' => RentalContractStatus.expired,
    'TERMINATION_REQUESTED' => RentalContractStatus.terminationRequested,
    'TERMINATION_REJECTED' => RentalContractStatus.terminationRejected,
    'TERMINATED' => RentalContractStatus.terminated,
    'CANCELLED' => RentalContractStatus.cancelled,
    final String other => throw FormatException(
      'Unsupported Rental status: $other',
    ),
  };
}

RentalNeedsAttentionType _parseAttentionType(String value) {
  return switch (value.trim().toUpperCase()) {
    'TENANT_VERIFICATION' => RentalNeedsAttentionType.tenantVerification,
    'TENANT_CONTRACT_REVIEW' => RentalNeedsAttentionType.tenantContractReview,
    'RETURNED_WITH_NOTES' => RentalNeedsAttentionType.returnedWithNotes,
    'PAYMENT_ISSUE' => RentalNeedsAttentionType.paymentIssue,
    'TERMINATION_REQUEST' => RentalNeedsAttentionType.terminationRequest,
    final String other => throw FormatException(
      'Unsupported Rental attention type: $other',
    ),
  };
}

RentalTenantVerificationStatus _parseTenantVerificationStatus(String value) {
  return switch (value.trim().toUpperCase()) {
    'PENDING' => RentalTenantVerificationStatus.pending,
    'APPROVED' => RentalTenantVerificationStatus.approved,
    'REJECTED' => RentalTenantVerificationStatus.rejected,
    final String other => throw FormatException(
      'Unsupported tenant verification status: $other',
    ),
  };
}

RentalTenantContractRevisionDecision _parseTenantRevisionDecision(
  String value,
) {
  return switch (value.trim().toUpperCase()) {
    'APPROVED' => RentalTenantContractRevisionDecision.approved,
    'RETURNED_WITH_NOTES' =>
      RentalTenantContractRevisionDecision.returnedWithNotes,
    final String other => throw FormatException(
      'Unsupported tenant revision decision: $other',
    ),
  };
}

RentalPropertyType _parsePropertyType(String value) {
  return switch (value.trim().toUpperCase()) {
    'APARTMENT' => RentalPropertyType.apartment,
    'STUDIO' => RentalPropertyType.studio,
    'HOUSE' => RentalPropertyType.house,
    'VILLA' => RentalPropertyType.villa,
    'OTHER' => RentalPropertyType.other,
    final String other => throw FormatException(
      'Unsupported Rental property type: $other',
    ),
  };
}

RentalPaymentFrequency _parsePaymentFrequency(int months) {
  final RentalPaymentFrequency? frequency = RentalPaymentFrequency.fromMonths(
    months,
  );

  if (frequency == null) {
    throw FormatException('Unsupported Rental payment frequency: $months.');
  }

  return frequency;
}

RentalContractDetailsHistoryKind _parseHistoryKind(String value) {
  return switch (value.trim().toUpperCase()) {
    'CONTRACT_CREATED' => RentalContractDetailsHistoryKind.contractCreated,
    'TENANT_LINK' => RentalContractDetailsHistoryKind.tenantLink,
    'TENANT_REVIEW' => RentalContractDetailsHistoryKind.tenantReview,
    'REVISION' => RentalContractDetailsHistoryKind.revision,
    'STATUS_CHANGE' => RentalContractDetailsHistoryKind.statusChange,
    'TERMINATION' => RentalContractDetailsHistoryKind.termination,
    'PAYMENT_STATUS' => RentalContractDetailsHistoryKind.paymentStatus,
    'OTHER' => RentalContractDetailsHistoryKind.other,
    final String other => throw FormatException(
      'Unsupported Rental history kind: $other',
    ),
  };
}

String _requireIdentifier(String value, String field) {
  final String normalized = value.trim();

  if (normalized.isEmpty) {
    throw FormatException('$field is required.');
  }

  return normalized;
}

Map<String, dynamic> _requireObject(Object? value, String field) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  throw FormatException('Expected $field to be an object.');
}

List<Object?> _requireList(Object? value, String field) {
  if (value is List) {
    return List<Object?>.from(value);
  }

  throw FormatException('Expected $field to be a list.');
}

String _requireString(Object? value, String field) {
  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }

  throw FormatException('Expected $field to be a non-empty string.');
}

String _requireText(Object? value, String field) {
  if (value is String) {
    return value;
  }

  throw FormatException('Expected $field to be text.');
}

String? _optionalString(Object? value, String field) {
  if (value == null) {
    return null;
  }

  if (value is String) {
    final String normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }

  throw FormatException('Expected $field to be a string or null.');
}

bool _requireBool(Object? value, String field) {
  if (value is bool) {
    return value;
  }

  throw FormatException('Expected $field to be a boolean.');
}

int _requireInt(Object? value, String field) {
  if (value is int) {
    return value;
  }

  if (value is num &&
      value.isFinite &&
      value.toDouble() == value.roundToDouble()) {
    return value.toInt();
  }

  throw FormatException('Expected $field to be an integer.');
}

int? _optionalInt(Object? value, String field) {
  if (value == null) {
    return null;
  }

  return _requireInt(value, field);
}

double _requireDouble(Object? value, String field) {
  if (value is num && value.isFinite) {
    return value.toDouble();
  }

  throw FormatException('Expected $field to be a finite number.');
}

double? _optionalDouble(Object? value, String field) {
  if (value == null) {
    return null;
  }

  return _requireDouble(value, field);
}

DateTime _requireDate(Object? value, String field) {
  final String raw = _requireString(value, field);
  final DateTime? parsed = DateTime.tryParse(raw);

  if (parsed == null) {
    throw FormatException('Expected $field to be a valid date.');
  }

  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime? _optionalDate(Object? value, String field) {
  if (value == null) {
    return null;
  }

  return _requireDate(value, field);
}

DateTime _requireDateTime(Object? value, String field) {
  final String raw = _requireString(value, field);
  final DateTime? parsed = DateTime.tryParse(raw);

  if (parsed == null) {
    throw FormatException('Expected $field to be a valid timestamp.');
  }

  return parsed;
}

DateTime? _optionalDateTime(Object? value, String field) {
  if (value == null) {
    return null;
  }

  return _requireDateTime(value, field);
}
