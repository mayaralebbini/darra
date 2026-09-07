import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:darra_app/features/wallet/data/wallet_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<WalletRepository> walletRepositoryProvider =
    Provider<WalletRepository>((Ref ref) {
      return DioWalletRepository(ref.watch(authenticatedApiClientProvider));
    });
