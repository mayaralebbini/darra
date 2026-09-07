import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/data/wallet_repository.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef WalletLoader = Future<UnifiedWalletData> Function();

final walletLoaderProvider = Provider<WalletLoader>((Ref ref) {
  final WalletRepository repository = ref.watch(walletRepositoryProvider);
  return repository.getUnifiedWallet;
});

final unifiedWalletProvider = FutureProvider<UnifiedWalletData>((
  Ref ref,
) async {
  final WalletLoader loader = ref.watch(walletLoaderProvider);

  try {
    final UnifiedWalletData data = await loader();

    _validateWalletData(data);

    return data;
  } on WalletFailure {
    rethrow;
  } on ApiFailure catch (error) {
    throw _mapWalletApiFailure(error);
  } on FormatException {
    throw WalletFailure.inconsistentResponse();
  } catch (_) {
    throw WalletFailure.unknown();
  }
}, retry: (int retryCount, Object error) => null);

void _validateWalletData(UnifiedWalletData data) {
  if (!data.isConsistent) {
    throw WalletFailure.inconsistentResponse();
  }
}

WalletFailure _mapWalletApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return WalletFailure.authenticationRequired();

    case 'WALLET_ACCESS_FORBIDDEN':
      return WalletFailure.forbidden();

    case 'WALLET_UNAVAILABLE':
    case 'WALLET_TRANSACTIONS_UNAVAILABLE':
      return WalletFailure.unavailable();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      WalletFailure.authenticationRequired(),

    ApiFailureType.forbidden => WalletFailure.forbidden(),

    ApiFailureType.network || ApiFailureType.timeout => WalletFailure.network(),

    ApiFailureType.server => WalletFailure.server(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => WalletFailure.unavailable(),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => WalletFailure.inconsistentResponse(),

    _ => WalletFailure.unknown(),
  };
}
