import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalContractCodeExecutor =
    Future<RentalContractCodeSubmissionResult> Function(
      RentalContractCodeSubmissionRequest request,
    );

final rentalContractCodeExecutorProvider = Provider<RentalContractCodeExecutor>(
  (Ref ref) {
    final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

    return repository.submitContractCode;
  },
);

final rentalContractCodeProvider =
    NotifierProvider<
      RentalContractCodeNotifier,
      RentalContractCodeSubmissionState
    >(RentalContractCodeNotifier.new);

class RentalContractCodeNotifier
    extends Notifier<RentalContractCodeSubmissionState> {
  RentalContractCodeSubmissionRequest? _retryRequest;

  @override
  RentalContractCodeSubmissionState build() {
    return const RentalContractCodeSubmissionState.idle();
  }

  Future<RentalContractCodeSubmissionResult?> submit(String rawCode) async {
    if (state.isSubmitting) {
      return null;
    }

    final String code = RentalContractCodeRules.normalize(rawCode);

    if (!RentalContractCodeRules.isSubmittable(code)) {
      _retryRequest = null;

      state = const RentalContractCodeSubmissionState.failed(
        RentalContractCodeFailure.emptyCode(),
      );

      return null;
    }

    final RentalContractCodeSubmissionRequest request =
        _resolveSubmissionRequest(code);

    state = const RentalContractCodeSubmissionState.submitting();

    try {
      final RentalContractCodeExecutor executor = ref.read(
        rentalContractCodeExecutorProvider,
      );

      final RentalContractCodeSubmissionResult result = await executor(request);

      _retryRequest = null;

      state = RentalContractCodeSubmissionState.succeeded(result);

      return result;
    } on RentalContractCodeFailure catch (error) {
      _handleFailure(request: request, failure: error);

      return null;
    } on ApiFailure catch (error) {
      _handleFailure(request: request, failure: _mapApiFailure(error));

      return null;
    } on FormatException {
      const RentalContractCodeFailure failure =
          RentalContractCodeFailure.unexpected();

      _handleFailure(request: request, failure: failure);

      return null;
    } catch (_) {
      const RentalContractCodeFailure failure =
          RentalContractCodeFailure.unexpected();

      _handleFailure(request: request, failure: failure);

      return null;
    }
  }

  RentalContractCodeSubmissionRequest _resolveSubmissionRequest(
    String normalizedCode,
  ) {
    final RentalContractCodeSubmissionRequest? retryRequest = _retryRequest;

    final RentalContractCodeFailure? previousFailure = state.failure;

    final bool canReusePreviousRequest =
        retryRequest != null &&
        retryRequest.code == normalizedCode &&
        previousFailure?.shouldReuseIdempotencyKey == true;

    if (canReusePreviousRequest) {
      return retryRequest;
    }

    return RentalContractCodeSubmissionRequest(
      code: normalizedCode,
      idempotencyKey: _generateIdempotencyKey(),
    );
  }

  void _handleFailure({
    required RentalContractCodeSubmissionRequest request,
    required RentalContractCodeFailure failure,
  }) {
    if (failure.shouldReuseIdempotencyKey) {
      _retryRequest = request;
    } else {
      _retryRequest = null;
    }

    state = RentalContractCodeSubmissionState.failed(failure);
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    final RentalContractCodeFailure? failure = state.failure;

    if (failure?.shouldReuseIdempotencyKey != true) {
      _retryRequest = null;
    }

    state = const RentalContractCodeSubmissionState.idle();
  }

  void reset() {
    _retryRequest = null;
    state = const RentalContractCodeSubmissionState.idle();
  }

  String _generateIdempotencyKey() {
    final int timestamp = DateTime.now().microsecondsSinceEpoch;

    return 'rental-link-$timestamp';
  }
}

RentalContractCodeFailure _mapApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'INVALID_CONTRACT_CODE':
    case 'CONTRACT_CODE_NOT_FOUND':
      return const RentalContractCodeFailure.invalidCode();

    case 'CONTRACT_CODE_UNAVAILABLE':
      return const RentalContractCodeFailure.codeUnavailable();

    case 'DUPLICATE_RENTAL_LINK_REQUEST':
      return const RentalContractCodeFailure.duplicateRequest();

    case 'IDEMPOTENCY_CONFLICT':
    case 'IDEMPOTENCY_KEY_REQUIRED':
      return const RentalContractCodeFailure.requestConflict();

    case 'IDEMPOTENCY_IN_PROGRESS':
    case 'RENTAL_LINK_REQUEST_UNAVAILABLE':
      return const RentalContractCodeFailure.server();

    case 'AUTHENTICATION_REQUIRED':
      return const RentalContractCodeFailure.authenticationRequired();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      const RentalContractCodeFailure.authenticationRequired(),

    ApiFailureType.rateLimited => const RentalContractCodeFailure.rateLimited(),

    ApiFailureType.network ||
    ApiFailureType.timeout => const RentalContractCodeFailure.network(),

    ApiFailureType.server ||
    ApiFailureType.unavailable => const RentalContractCodeFailure.server(),

    ApiFailureType.validation ||
    ApiFailureType.notFound => const RentalContractCodeFailure.invalidCode(),

    _ => const RentalContractCodeFailure.unexpected(),
  };
}
