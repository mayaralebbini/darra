import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_edit_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  Ref ref,
) {
  final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

  return repository.getContractForEdit;
});

final rentalContractEditProvider = FutureProvider.autoDispose
    .family<RentalContractEditData, String>((Ref ref, String contractId) async {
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
        final RentalContractEditData data = await loader(normalizedContractId);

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
      } on ApiFailure catch (error) {
        throw _mapEditApiFailure(error);
      } on RentalContractEditDataException catch (error) {
        throw RentalContractEditFailure(
          type: RentalContractEditFailureType.inconsistentData,
          message:
              'The editable contract response is invalid: '
              '${error.message}',
        );
      } on FormatException {
        throw const RentalContractEditFailure(
          type: RentalContractEditFailureType.inconsistentData,
          message: 'The editable contract response is invalid.',
        );
      } catch (_) {
        throw const RentalContractEditFailure(
          type: RentalContractEditFailureType.unknown,
          message: 'The contract could not be loaded for editing.',
        );
      }
    }, retry: (int retryCount, Object error) => null);

RentalContractEditFailure _mapEditApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'RENTAL_CONTRACT_EDIT_FORBIDDEN':
      return const RentalContractEditFailure(
        type: RentalContractEditFailureType.forbidden,
        message: 'You do not have permission to edit this contract.',
      );

    case 'RENTAL_CONTRACT_NOT_FOUND':
      return const RentalContractEditFailure(
        type: RentalContractEditFailureType.notFound,
        message: 'The rental contract could not be found.',
      );

    case 'RENTAL_CONTRACT_EDIT_STATE_CONFLICT':
      return const RentalContractEditFailure(
        type: RentalContractEditFailureType.stateConflict,
        message: 'This contract is no longer available for editing.',
      );

    case 'RENTAL_CONTRACT_EDIT_UNAVAILABLE':
      return const RentalContractEditFailure(
        type: RentalContractEditFailureType.unavailable,
        message: 'The latest contract revision is temporarily unavailable.',
      );
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired => const RentalContractEditFailure(
      type: RentalContractEditFailureType.authenticationRequired,
      message: 'Your session has expired. Please sign in again.',
    ),

    ApiFailureType.forbidden => const RentalContractEditFailure(
      type: RentalContractEditFailureType.forbidden,
      message: 'You do not have permission to edit this contract.',
    ),

    ApiFailureType.notFound => const RentalContractEditFailure(
      type: RentalContractEditFailureType.notFound,
      message: 'The rental contract could not be found.',
    ),

    ApiFailureType.conflict => const RentalContractEditFailure(
      type: RentalContractEditFailureType.stateConflict,
      message: 'This contract is no longer available for editing.',
    ),

    ApiFailureType.network ||
    ApiFailureType.timeout => const RentalContractEditFailure(
      type: RentalContractEditFailureType.network,
      message: 'Check your connection and try loading the contract again.',
    ),

    ApiFailureType.unavailable => const RentalContractEditFailure(
      type: RentalContractEditFailureType.unavailable,
      message: 'The latest contract revision is temporarily unavailable.',
    ),

    ApiFailureType.server => const RentalContractEditFailure(
      type: RentalContractEditFailureType.server,
      message: 'The contract could not be loaded right now. Please try again.',
    ),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => const RentalContractEditFailure(
      type: RentalContractEditFailureType.inconsistentData,
      message: 'The editable contract response is invalid.',
    ),

    _ => const RentalContractEditFailure(
      type: RentalContractEditFailureType.unknown,
      message: 'The contract could not be loaded for editing.',
    ),
  };
}
