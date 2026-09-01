import 'package:darra_app/core/network/api_providers.dart';
import 'package:darra_app/features/auth/data/password_recovery_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<PasswordRecoveryRepository> passwordRecoveryRepositoryProvider =
    Provider<PasswordRecoveryRepository>((Ref ref) {
      return DioPasswordRecoveryRepository(ref.watch(apiClientProvider));
    });
