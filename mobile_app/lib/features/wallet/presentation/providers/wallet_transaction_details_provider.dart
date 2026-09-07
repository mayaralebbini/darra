import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/data/wallet_repository.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transaction_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef WalletTransactionDetailsLoader =
    Future<WalletTransactionDetails> Function(String transactionId);

final walletTransactionDetailsLoaderProvider =
    Provider<WalletTransactionDetailsLoader>((Ref ref) {
      final WalletRepository repository = ref.watch(walletRepositoryProvider);
      return repository.getTransactionDetails;
    });

final walletTransactionDetailsProvider = FutureProvider.autoDispose
    .family<WalletTransactionDetails, String>((
      Ref ref,
      String transactionId,
    ) async {
      final String normalizedTransactionId = transactionId.trim();

      if (normalizedTransactionId.isEmpty) {
        throw WalletTransactionDetailsFailure.inconsistentResponse();
      }

      final WalletTransactionDetailsLoader loader = ref.watch(
        walletTransactionDetailsLoaderProvider,
      );

      try {
        final WalletTransactionDetails details = await loader(
          normalizedTransactionId,
        );

        _validateTransactionDetails(
          requestedTransactionId: normalizedTransactionId,
          details: details,
        );

        return details;
      } on WalletTransactionDetailsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapTransactionDetailsApiFailure(error);
      } on FormatException {
        throw WalletTransactionDetailsFailure.inconsistentResponse();
      } catch (_) {
        throw WalletTransactionDetailsFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

void _validateTransactionDetails({
  required String requestedTransactionId,
  required WalletTransactionDetails details,
}) {
  if (!details.isConsistent) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }

  if (details.transaction.transactionId.trim() != requestedTransactionId) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }
}

WalletTransactionDetailsFailure _mapTransactionDetailsApiFailure(
  ApiFailure error,
) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return WalletTransactionDetailsFailure.authenticationRequired();

    case 'TRANSACTION_FORBIDDEN':
      return WalletTransactionDetailsFailure.forbidden();

    case 'TRANSACTION_NOT_FOUND':
      return WalletTransactionDetailsFailure.notFound();

    case 'TRANSACTION_UNAVAILABLE':
      return WalletTransactionDetailsFailure.unavailable();

    case 'INVALID_TRANSACTION_ID':
      return WalletTransactionDetailsFailure.notFound();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      WalletTransactionDetailsFailure.authenticationRequired(),

    ApiFailureType.forbidden => WalletTransactionDetailsFailure.forbidden(),

    ApiFailureType.notFound => WalletTransactionDetailsFailure.notFound(),

    ApiFailureType.network ||
    ApiFailureType.timeout => WalletTransactionDetailsFailure.network(),

    ApiFailureType.server => WalletTransactionDetailsFailure.server(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => WalletTransactionDetailsFailure.unavailable(),

    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse =>
      WalletTransactionDetailsFailure.inconsistentResponse(),

    _ => WalletTransactionDetailsFailure.unknown(),
  };
}
