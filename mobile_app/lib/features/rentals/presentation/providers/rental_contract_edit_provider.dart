import 'package:darra_app/core/localization/l10n.dart';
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
        throw RentalContractEditFailure(
          type: RentalContractEditFailureType.invalidContractId,
          message: L10n.current.validContractIdRequired,
        );
      }

      final RentalContractEditLoader loader = ref.watch(
        rentalContractEditLoaderProvider,
      );

      try {
        final RentalContractEditData data = await loader(normalizedContractId);

        if (data.contractId != normalizedContractId) {
          throw RentalContractEditFailure(
            type: RentalContractEditFailureType.inconsistentData,
            message: L10n.current.backendDifferentContract,
          );
        }

        final List<String> validationErrors = data.validate();

        if (validationErrors.isNotEmpty) {
          throw RentalContractEditFailure(
            type: RentalContractEditFailureType.inconsistentData,
            message: L10n.current.editableDataInconsistent(
              validationErrors.join(' '),
            ),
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
          message: L10n.current.editableResponseInvalidDetail(error.message),
        );
      } on FormatException {
        throw RentalContractEditFailure(
          type: RentalContractEditFailureType.inconsistentData,
          message: L10n.current.editableResponseInvalid,
        );
      } catch (_) {
        throw RentalContractEditFailure(
          type: RentalContractEditFailureType.unknown,
          message: L10n.current.contractCouldNotLoadForEditing,
        );
      }
    }, retry: (int retryCount, Object error) => null);

RentalContractEditFailure _mapEditApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'RENTAL_CONTRACT_EDIT_FORBIDDEN':
      return RentalContractEditFailure(
        type: RentalContractEditFailureType.forbidden,
        message: L10n.current.noPermissionEditContract,
      );

    case 'RENTAL_CONTRACT_NOT_FOUND':
      return RentalContractEditFailure(
        type: RentalContractEditFailureType.notFound,
        message: L10n.current.rentalContractCouldNotBeFound,
      );

    case 'RENTAL_CONTRACT_EDIT_STATE_CONFLICT':
      return RentalContractEditFailure(
        type: RentalContractEditFailureType.stateConflict,
        message: L10n.current.contractNoLongerAvailableEditing,
      );

    case 'RENTAL_CONTRACT_EDIT_UNAVAILABLE':
      return RentalContractEditFailure(
        type: RentalContractEditFailureType.unavailable,
        message: L10n.current.latestRevisionTemporarilyUnavailable,
      );
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired => RentalContractEditFailure(
      type: RentalContractEditFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
    ),

    ApiFailureType.forbidden => RentalContractEditFailure(
      type: RentalContractEditFailureType.forbidden,
      message: L10n.current.noPermissionEditContract,
    ),

    ApiFailureType.notFound => RentalContractEditFailure(
      type: RentalContractEditFailureType.notFound,
      message: L10n.current.rentalContractCouldNotBeFound,
    ),

    ApiFailureType.conflict => RentalContractEditFailure(
      type: RentalContractEditFailureType.stateConflict,
      message: L10n.current.contractNoLongerAvailableEditing,
    ),

    ApiFailureType.network ||
    ApiFailureType.timeout => RentalContractEditFailure(
      type: RentalContractEditFailureType.network,
      message: L10n.current.checkConnectionLoadContract,
    ),

    ApiFailureType.unavailable => RentalContractEditFailure(
      type: RentalContractEditFailureType.unavailable,
      message: L10n.current.latestRevisionTemporarilyUnavailable,
    ),

    ApiFailureType.server => RentalContractEditFailure(
      type: RentalContractEditFailureType.server,
      message: L10n.current.contractCouldNotLoadNow,
    ),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => RentalContractEditFailure(
      type: RentalContractEditFailureType.inconsistentData,
      message: L10n.current.editableResponseInvalid,
    ),

    _ => RentalContractEditFailure(
      type: RentalContractEditFailureType.unknown,
      message: L10n.current.contractCouldNotLoadForEditing,
    ),
  };
}
