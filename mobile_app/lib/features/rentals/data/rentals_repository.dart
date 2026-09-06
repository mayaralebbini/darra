import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_edit_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';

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

    final String requestId = _requireString(data['requestId'], 'requestId');

    final String status = _requireString(
      data['status'],
      'status',
    ).toUpperCase();

    if (status != 'PENDING') {
      throw const FormatException('Rental link request must return PENDING.');
    }

    return RentalContractCodeSubmissionResult(
      requestId: requestId,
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
          monthlyRent: _requireDouble(item['monthlyRent'], 'monthlyRent'),
          paymentFrequencyMonths: _requireInt(
            item['paymentFrequencyMonths'],
            'paymentFrequencyMonths',
          ),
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

double _requireDouble(Object? value, String field) {
  if (value is num && value.isFinite) {
    return value.toDouble();
  }

  throw FormatException('Expected $field to be a finite number.');
}

DateTime _requireDate(Object? value, String field) {
  final String raw = _requireString(value, field);

  final DateTime? parsed = DateTime.tryParse(raw);

  if (parsed == null) {
    throw FormatException('Expected $field to be a valid date.');
  }

  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime _requireDateTime(Object? value, String field) {
  final String raw = _requireString(value, field);

  final DateTime? parsed = DateTime.tryParse(raw);

  if (parsed == null) {
    throw FormatException('Expected $field to be a valid timestamp.');
  }

  return parsed;
}
