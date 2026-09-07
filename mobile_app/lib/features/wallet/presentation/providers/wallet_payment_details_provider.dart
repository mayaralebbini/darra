import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/data/wallet_repository.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef WalletPaymentDetailsLoader =
    Future<WalletPaymentDetails> Function(String paymentId);

final walletPaymentDetailsLoaderProvider = Provider<WalletPaymentDetailsLoader>(
  (Ref ref) {
    final WalletRepository repository = ref.watch(walletRepositoryProvider);
    return repository.getPaymentDetails;
  },
);

final walletPaymentDetailsProvider =
    FutureProvider.family<WalletPaymentDetails, String>((
      Ref ref,
      String paymentId,
    ) async {
      final String normalizedPaymentId = paymentId.trim();

      if (normalizedPaymentId.isEmpty) {
        throw WalletPaymentDetailsFailure.inconsistentResponse();
      }

      final WalletPaymentDetailsLoader loader = ref.watch(
        walletPaymentDetailsLoaderProvider,
      );

      try {
        final WalletPaymentDetails details = await loader(normalizedPaymentId);

        _validatePaymentDetails(
          requestedPaymentId: normalizedPaymentId,
          details: details,
        );

        return details;
      } on WalletPaymentDetailsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapPaymentDetailsApiFailure(error);
      } on FormatException {
        throw WalletPaymentDetailsFailure.inconsistentResponse();
      } catch (_) {
        throw WalletPaymentDetailsFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

void _validatePaymentDetails({
  required String requestedPaymentId,
  required WalletPaymentDetails details,
}) {
  if (!details.isConsistent) {
    throw WalletPaymentDetailsFailure.inconsistentResponse();
  }

  if (details.normalizedPaymentId != requestedPaymentId) {
    throw WalletPaymentDetailsFailure.inconsistentResponse();
  }
}

WalletPaymentDetailsFailure _mapPaymentDetailsApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return WalletPaymentDetailsFailure.authenticationRequired();

    case 'PAYMENT_FORBIDDEN':
      return WalletPaymentDetailsFailure.forbidden();

    case 'PAYMENT_NOT_FOUND':
      return WalletPaymentDetailsFailure.notFound();

    case 'PAYMENT_UNAVAILABLE':
      return WalletPaymentDetailsFailure.unavailable();

    case 'INVALID_PAYMENT_ID':
      return WalletPaymentDetailsFailure.notFound();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      WalletPaymentDetailsFailure.authenticationRequired(),

    ApiFailureType.forbidden => WalletPaymentDetailsFailure.forbidden(),

    ApiFailureType.notFound => WalletPaymentDetailsFailure.notFound(),

    ApiFailureType.network ||
    ApiFailureType.timeout => WalletPaymentDetailsFailure.network(),

    ApiFailureType.server => WalletPaymentDetailsFailure.server(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => WalletPaymentDetailsFailure.unavailable(),

    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse =>
      WalletPaymentDetailsFailure.inconsistentResponse(),

    _ => WalletPaymentDetailsFailure.unknown(),
  };
}
