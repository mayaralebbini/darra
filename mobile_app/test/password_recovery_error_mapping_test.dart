import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/data/password_recovery_repository.dart';
import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';
import 'package:darra_app/features/auth/presentation/providers/password_recovery_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/password_recovery_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Password recovery backend failure mapping', () {
    test(
      'forgot-password network failure maps to retryable network failure',
      () async {
        final _FailurePasswordRecoveryRepository repository =
            _FailurePasswordRecoveryRepository(
              forgotFailure: const ApiFailure(
                type: ApiFailureType.network,
                code: 'NETWORK_UNAVAILABLE',
                message: 'Synthetic network failure.',
              ),
            );

        final ProviderContainer container = _container(repository);
        addTearDown(container.dispose);

        final bool started = await container
            .read(forgotPasswordProvider.notifier)
            .startRecovery(
              const ForgotPasswordRequest(identifier: 'demo@example.com'),
            );

        expect(started, isFalse);

        final AsyncValue<ForgotPasswordResult?> state = container.read(
          forgotPasswordProvider,
        );

        expect(state.hasError, isTrue);

        final PasswordRecoveryFailure failure =
            state.error! as PasswordRecoveryFailure;

        expect(failure.type, PasswordRecoveryFailureType.network);
        expect(failure.canRetry, isTrue);
        expect(container.read(passwordRecoveryContextProvider), isNull);
      },
    );

    test(
      'invalid backend recovery context expires and clears local flow',
      () async {
        final _FailurePasswordRecoveryRepository repository =
            _FailurePasswordRecoveryRepository(
              resetFailure: const ApiFailure(
                type: ApiFailureType.validation,
                code: 'INVALID_RECOVERY_CONTEXT',
                message: 'Synthetic invalid recovery context.',
              ),
            );

        final ProviderContainer container = _container(repository);
        addTearDown(container.dispose);

        _seedRecoveryContext(container);

        final bool updated = await container
            .read(resetPasswordProvider.notifier)
            .updatePassword(
              newPassword: 'Password1',
              confirmPassword: 'Password1',
            );

        expect(updated, isFalse);

        final AsyncValue<ResetPasswordResult?> state = container.read(
          resetPasswordProvider,
        );

        expect(state.hasError, isTrue);

        final PasswordRecoveryFailure failure =
            state.error! as PasswordRecoveryFailure;

        expect(failure.type, PasswordRecoveryFailureType.expired);

        expect(container.read(passwordRecoveryContextProvider), isNull);
      },
    );

    test(
      'backend password-too-long error maps to password policy failure',
      () async {
        final _FailurePasswordRecoveryRepository repository =
            _FailurePasswordRecoveryRepository(
              resetFailure: const ApiFailure(
                type: ApiFailureType.validation,
                code: 'PASSWORD_TOO_LONG',
                message: 'Synthetic password-too-long failure.',
              ),
            );

        final ProviderContainer container = _container(repository);
        addTearDown(container.dispose);

        _seedRecoveryContext(container);

        final bool updated = await container
            .read(resetPasswordProvider.notifier)
            .updatePassword(
              newPassword: 'Password1',
              confirmPassword: 'Password1',
            );

        expect(updated, isFalse);

        final PasswordRecoveryFailure failure =
            container.read(resetPasswordProvider).error!
                as PasswordRecoveryFailure;

        expect(failure.type, PasswordRecoveryFailureType.weakPassword);

        expect(container.read(passwordRecoveryContextProvider), isNotNull);
      },
    );

    test(
      'reset network failure stays retryable and preserves recovery context',
      () async {
        final _FailurePasswordRecoveryRepository repository =
            _FailurePasswordRecoveryRepository(
              resetFailure: const ApiFailure(
                type: ApiFailureType.network,
                code: 'NETWORK_UNAVAILABLE',
                message: 'Synthetic reset transport failure.',
              ),
            );

        final ProviderContainer container = _container(repository);
        addTearDown(container.dispose);

        _seedRecoveryContext(container);

        final bool updated = await container
            .read(resetPasswordProvider.notifier)
            .updatePassword(
              newPassword: 'Password1',
              confirmPassword: 'Password1',
            );

        expect(updated, isFalse);

        final PasswordRecoveryFailure failure =
            container.read(resetPasswordProvider).error!
                as PasswordRecoveryFailure;

        expect(failure.type, PasswordRecoveryFailureType.network);
        expect(failure.canRetry, isTrue);

        expect(container.read(passwordRecoveryContextProvider), isNotNull);
      },
    );
  });
}

ProviderContainer _container(PasswordRecoveryRepository repository) {
  return ProviderContainer(
    overrides: [
      passwordRecoveryRepositoryProvider.overrideWithValue(repository),
    ],
  );
}

void _seedRecoveryContext(ProviderContainer container) {
  container
      .read(passwordRecoveryContextProvider.notifier)
      .setAuthoritativeContext(
        PasswordRecoveryContext(
          recoveryId: 'synthetic-error-mapping-context',
          issuedAt: DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
          isTraining: true,
        ),
      );
}

class _FailurePasswordRecoveryRepository implements PasswordRecoveryRepository {
  _FailurePasswordRecoveryRepository({this.forgotFailure, this.resetFailure});

  final Object? forgotFailure;
  final Object? resetFailure;

  @override
  Future<ForgotPasswordResult> forgotPassword(
    ForgotPasswordRequest request,
  ) async {
    final Object? failure = forgotFailure;

    if (failure != null) {
      throw failure;
    }

    return ForgotPasswordResult(
      recoveryContext: PasswordRecoveryContext(
        recoveryId: 'synthetic-fallback-context',
        issuedAt: DateTime.now().toUtc(),
        isTraining: true,
      ),
    );
  }

  @override
  Future<ResetPasswordResult> resetPassword(
    ResetPasswordRequest request,
  ) async {
    final Object? failure = resetFailure;

    if (failure != null) {
      throw failure;
    }

    return const ResetPasswordResult();
  }
}
