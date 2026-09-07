import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:darra_app/features/wallet/data/mock_payment_card_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<MockPaymentCardRepository> mockPaymentCardRepositoryProvider =
    Provider<MockPaymentCardRepository>((Ref ref) {
      return DioMockPaymentCardRepository(
        ref.watch(authenticatedApiClientProvider),
      );
    });
