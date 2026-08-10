import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalContractCodeExecutor =
    Future<RentalContractCodeSubmissionResult> Function(
      RentalContractCodeSubmissionRequest request,
    );

final rentalContractCodeExecutorProvider = Provider<RentalContractCodeExecutor>(
  (ref) {
    return _mockSubmitRentalContractCode;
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

Future<RentalContractCodeSubmissionResult> _mockSubmitRentalContractCode(
  RentalContractCodeSubmissionRequest request,
) async {
  await Future<void>.delayed(const Duration(milliseconds: 650));

  final String code = request.code;

  return switch (code) {
    // Happy-path training Contract Code.
    'RNT9K2' => RentalContractCodeSubmissionResult(
      requestId: _mockRequestIdFrom(request.idempotencyKey),
      status: RentalLinkRequestStatus.pending,
      submittedAt: DateTime.now(),
    ),

    // Simulated backend failure cases used for development and tests.
    'OLD001' => throw const RentalContractCodeFailure.codeUnavailable(),

    'PEND01' => throw const RentalContractCodeFailure.duplicateRequest(),

    'RATE01' => throw const RentalContractCodeFailure.rateLimited(),

    'AUTH01' => throw const RentalContractCodeFailure.authenticationRequired(),

    'NET001' => throw const RentalContractCodeFailure.network(),

    'ERR500' => throw const RentalContractCodeFailure.server(),

    // Unknown Contract Codes are treated as invalid by the simulated
    // backend. Flutter itself does not assume the final code format.
    _ => throw const RentalContractCodeFailure.invalidCode(),
  };
}

String _mockRequestIdFrom(String idempotencyKey) {
  final String numericPart = idempotencyKey.replaceAll(RegExp('[^0-9]'), '');

  final String suffix;

  if (numericPart.length >= 8) {
    suffix = numericPart.substring(numericPart.length - 8);
  } else if (numericPart.isNotEmpty) {
    suffix = numericPart.padLeft(8, '0');
  } else {
    suffix = '00000001';
  }

  return 'rental-link-request-$suffix';
}
