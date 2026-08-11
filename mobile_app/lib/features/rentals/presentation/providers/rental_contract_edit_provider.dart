import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/rental_contract_edit_models.dart';

enum RentalContractEditFailureType {
  invalidContractId,
  authenticationRequired,
  forbidden,
  notFound,
  stateConflict,
  unavailable,
  network,
  server,
  inconsistentData,
  unknown,
}

class RentalContractEditFailure implements Exception {
  const RentalContractEditFailure({required this.type, required this.message});

  final RentalContractEditFailureType type;
  final String message;

  bool get isRetryable {
    switch (type) {
      case RentalContractEditFailureType.unavailable:
      case RentalContractEditFailureType.network:
      case RentalContractEditFailureType.server:
      case RentalContractEditFailureType.unknown:
        return true;

      case RentalContractEditFailureType.invalidContractId:
      case RentalContractEditFailureType.authenticationRequired:
      case RentalContractEditFailureType.forbidden:
      case RentalContractEditFailureType.notFound:
      case RentalContractEditFailureType.stateConflict:
      case RentalContractEditFailureType.inconsistentData:
        return false;
    }
  }

  @override
  String toString() {
    return 'RentalContractEditFailure('
        'type: $type, '
        'message: $message'
        ')';
  }
}

typedef RentalContractEditLoader =
    Future<RentalContractEditData> Function(String contractId);

final rentalContractEditLoaderProvider = Provider<RentalContractEditLoader>((
  ref,
) {
  return _mockLoadRentalContractEdit;
});

/// Loads the latest backend-authoritative editable revision.
///
/// When NestJS is connected later, only
/// [rentalContractEditLoaderProvider] needs to be replaced.
/// RNT-02 itself remains independent of the transport layer.
final rentalContractEditProvider = FutureProvider.autoDispose
    .family<RentalContractEditData, String>(
      (ref, contractId) async {
        final String normalizedContractId = contractId.trim();

        if (normalizedContractId.isEmpty) {
          throw const RentalContractEditFailure(
            type: RentalContractEditFailureType.invalidContractId,
            message: 'A valid contract ID is required.',
          );
        }

        final RentalContractEditLoader loader = ref.watch(
          rentalContractEditLoaderProvider,
        );

        try {
          final RentalContractEditData data = await loader(
            normalizedContractId,
          );

          if (data.contractId != normalizedContractId) {
            throw const RentalContractEditFailure(
              type: RentalContractEditFailureType.inconsistentData,
              message: 'The backend returned data for a different contract.',
            );
          }

          final List<String> validationErrors = data.validate();

          if (validationErrors.isNotEmpty) {
            throw RentalContractEditFailure(
              type: RentalContractEditFailureType.inconsistentData,
              message:
                  'The editable contract data is inconsistent: '
                  '${validationErrors.join(' ')}',
            );
          }

          return data;
        } on RentalContractEditFailure {
          rethrow;
        } on RentalContractEditDataException catch (error) {
          throw RentalContractEditFailure(
            type: RentalContractEditFailureType.inconsistentData,
            message:
                'The editable contract response is invalid: '
                '${error.message}',
          );
        } catch (_) {
          throw const RentalContractEditFailure(
            type: RentalContractEditFailureType.unknown,
            message: 'The contract could not be loaded for editing.',
          );
        }
      },

      // RNT-02 provides an explicit Retry action in the UI.
      // Keep each load attempt deterministic and do not let
      // Riverpod automatically retry failed backend requests.
      retry: (int retryCount, Object error) => null,
    );

Future<RentalContractEditData> _mockLoadRentalContractEdit(
  String contractId,
) async {
  await Future<void>.delayed(const Duration(milliseconds: 450));

  switch (contractId) {
    case 'rental-contract-returned-001':
      return RentalContractEditData.fromApiResponse(
        _returnedContractApiResponse(),
      );

    case 'rental-edit-auth':
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.authenticationRequired,
        message: 'Your session has expired. Please sign in again.',
      );

    case 'rental-edit-forbidden':
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.forbidden,
        message: 'You do not have permission to edit this contract.',
      );

    case 'rental-edit-conflict':
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.stateConflict,
        message: 'This contract is no longer available for editing.',
      );

    case 'rental-edit-unavailable':
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.unavailable,
        message: 'The latest contract revision is temporarily unavailable.',
      );

    case 'rental-edit-network':
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.network,
        message: 'Check your connection and try loading the contract again.',
      );

    case 'rental-edit-server':
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.server,
        message:
            'The contract could not be loaded right now. Please try again.',
      );

    case 'rental-edit-invalid-data':
      return RentalContractEditData.fromApiResponse(
        _invalidReturnedContractApiResponse(),
      );

    case 'rental-edit-missing':
    default:
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.notFound,
        message: 'The rental contract could not be found.',
      );
  }
}

Map<String, dynamic> _returnedContractApiResponse() {
  return <String, dynamic>{
    'success': true,
    'code': 'RENTAL_CONTRACT_EDIT_LOADED',
    'message': 'Contract edit data loaded successfully.',
    'data': <String, dynamic>{
      'contractId': 'rental-contract-returned-001',
      'displayId': 'RNT-1005',
      'status': 'RETURNED_WITH_NOTES',
      'revisionNumber': 2,
      'contract': <String, dynamic>{
        'contractName': 'Al Yasmeen Apartment Lease',
        'startDate': '2026-09-01',
        'endDate': '2027-08-31',
        'monthlyRent': 450,
        'paymentFrequencyMonths': 1,
        'description': 'Training rental agreement for Al Yasmeen Apartment.',
        'terms': 'Monthly rental payments follow the agreed schedule.',
        'notes': 'Synthetic contract used for the DARRA training project.',
        'upfront': <String, dynamic>{'received': true, 'amount': 900},
      },
      'property': <String, dynamic>{
        'name': 'Al Yasmeen Apartment',
        'type': 'APARTMENT',
        'governorate': 'Amman',
        'cityArea': 'Khalda',
        'detailedAddress': 'Training address in Khalda, Amman.',
        'buildingNumber': '12',
        'floorNumber': '3',
        'unitNumber': '12',
        'rooms': 3,
        'bathrooms': 2,
        'approximateAreaSqM': 130,
        'furnished': false,
        'description': 'Synthetic residential property used for training.',
      },
      'calculatedPreview': <String, dynamic>{
        'scheduledPaymentAmount': 450,
        'fullMonthsCovered': 2,
        'remainderAmount': 0,
      },
      'latestTenantReturn': <String, dynamic>{
        'revisionNumber': 2,
        'notes': 'Please correct the property floor information.',
        'returnedAt': '2026-08-10T12:10:00Z',
      },
      'permissions': <String, dynamic>{'canEdit': true},
    },
  };
}

Map<String, dynamic> _invalidReturnedContractApiResponse() {
  return <String, dynamic>{
    'success': true,
    'code': 'RENTAL_CONTRACT_EDIT_LOADED',
    'message': 'Contract edit data loaded successfully.',
    'data': <String, dynamic>{
      'contractId': 'rental-edit-invalid-data',
      'displayId': 'RNT-INVALID',
      'status': 'ACTIVE',
      'revisionNumber': 2,
      'contract': <String, dynamic>{
        'contractName': 'Invalid Editable Contract',
        'startDate': '2026-09-01',
        'endDate': '2027-08-31',
        'monthlyRent': 450,
        'paymentFrequencyMonths': 1,
        'description': '',
        'terms': '',
        'notes': '',
        'upfront': <String, dynamic>{'received': false, 'amount': null},
      },
      'property': <String, dynamic>{
        'name': 'Training Apartment',
        'type': 'APARTMENT',
        'governorate': 'Amman',
        'cityArea': 'Khalda',
        'detailedAddress': 'Training address only.',
        'buildingNumber': '',
        'floorNumber': '',
        'unitNumber': '',
        'rooms': 2,
        'bathrooms': 1,
        'approximateAreaSqM': 90,
        'furnished': false,
        'description': '',
      },
      'calculatedPreview': <String, dynamic>{
        'scheduledPaymentAmount': 450,
        'fullMonthsCovered': 0,
        'remainderAmount': 0,
      },
      'latestTenantReturn': <String, dynamic>{
        'revisionNumber': 2,
        'notes': 'This response intentionally represents invalid edit state.',
        'returnedAt': '2026-08-10T12:10:00Z',
      },
      'permissions': <String, dynamic>{'canEdit': true},
    },
  };
}
