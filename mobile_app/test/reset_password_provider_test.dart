import 'dart:async';

import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';
import 'package:darra_app/features/auth/presentation/providers/password_recovery_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-05 resetPasswordProvider', () {
    test(
      'updates with valid recovery context and clears context on success',
      () async {
        late ResetPasswordRequest captured;

        final ProviderContainer container = _container(
          executor: (ResetPasswordRequest request) async {
            captured = request;
            return const ResetPasswordResult();
          },
        );
        addTearDown(container.dispose);

        _seedContext(container);

        final bool updated = await container
            .read(resetPasswordProvider.notifier)
            .updatePassword(
              newPassword: 'Password1',
              confirmPassword: 'Password1',
            );

        expect(updated, isTrue);
        expect(captured.recoveryContext.recoveryId, 'training-reset-test');
        expect(captured.newPassword, 'Password1');
        expect(container.read(passwordRecoveryContextProvider), isNull);
        expect(
          container.read(resetPasswordProvider).requireValue?.message,
          ResetPasswordResult.successMessage,
        );
      },
    );

    test('blocks reset when recovery context is missing', () async {
      int calls = 0;

      final ProviderContainer container = _container(
        executor: (ResetPasswordRequest request) async {
          calls++;
          return const ResetPasswordResult();
        },
      );
      addTearDown(container.dispose);

      final bool updated = await container
          .read(resetPasswordProvider.notifier)
          .updatePassword(
            newPassword: 'Password1',
            confirmPassword: 'Password1',
          );

      expect(updated, isFalse);
      expect(calls, 0);

      final PasswordRecoveryFailure failure =
          container.read(resetPasswordProvider).error!
              as PasswordRecoveryFailure;

      expect(failure.type, PasswordRecoveryFailureType.expired);
      expect(
        failure.message,
        'This recovery step is no longer valid. Start again.',
      );
    });

    test('blocks weak password before executor call', () async {
      int calls = 0;

      final ProviderContainer container = _container(
        executor: (ResetPasswordRequest request) async {
          calls++;
          return const ResetPasswordResult();
        },
      );
      addTearDown(container.dispose);

      _seedContext(container);

      final bool updated = await container
          .read(resetPasswordProvider.notifier)
          .updatePassword(newPassword: 'short', confirmPassword: 'short');

      expect(updated, isFalse);
      expect(calls, 0);

      final PasswordRecoveryFailure failure =
          container.read(resetPasswordProvider).error!
              as PasswordRecoveryFailure;

      expect(failure.type, PasswordRecoveryFailureType.weakPassword);
    });

    test('blocks mismatched passwords before executor call', () async {
      int calls = 0;

      final ProviderContainer container = _container(
        executor: (ResetPasswordRequest request) async {
          calls++;
          return const ResetPasswordResult();
        },
      );
      addTearDown(container.dispose);

      _seedContext(container);

      final bool updated = await container
          .read(resetPasswordProvider.notifier)
          .updatePassword(
            newPassword: 'Password1',
            confirmPassword: 'Password2',
          );

      expect(updated, isFalse);
      expect(calls, 0);

      final PasswordRecoveryFailure failure =
          container.read(resetPasswordProvider).error!
              as PasswordRecoveryFailure;

      expect(failure.type, PasswordRecoveryFailureType.mismatch);
      expect(failure.message, 'The passwords do not match.');
    });

    test('blocks duplicate submissions while update is in flight', () async {
      final Completer<ResetPasswordResult> completer =
          Completer<ResetPasswordResult>();
      int calls = 0;

      final ProviderContainer container = _container(
        executor: (ResetPasswordRequest request) {
          calls++;
          return completer.future;
        },
      );
      addTearDown(container.dispose);

      _seedContext(container);

      final Future<bool> first = container
          .read(resetPasswordProvider.notifier)
          .updatePassword(
            newPassword: 'Password1',
            confirmPassword: 'Password1',
          );

      final bool second = await container
          .read(resetPasswordProvider.notifier)
          .updatePassword(
            newPassword: 'Password1',
            confirmPassword: 'Password1',
          );

      expect(second, isFalse);
      expect(calls, 1);

      completer.complete(const ResetPasswordResult());

      expect(await first, isTrue);
    });

    test('network failure is retryable and preserves valid context', () async {
      final ProviderContainer container = _container(
        executor: (ResetPasswordRequest request) async {
          throw PasswordRecoveryFailure.network();
        },
      );
      addTearDown(container.dispose);

      _seedContext(container);

      final bool updated = await container
          .read(resetPasswordProvider.notifier)
          .updatePassword(
            newPassword: 'Password1',
            confirmPassword: 'Password1',
          );

      expect(updated, isFalse);
      expect(container.read(passwordRecoveryContextProvider), isNotNull);

      final PasswordRecoveryFailure failure =
          container.read(resetPasswordProvider).error!
              as PasswordRecoveryFailure;

      expect(failure.type, PasswordRecoveryFailureType.network);
      expect(failure.canRetry, isTrue);
    });

    test('expired executor response clears recovery context', () async {
      final ProviderContainer container = _container(
        executor: (ResetPasswordRequest request) async {
          throw PasswordRecoveryFailure.expired();
        },
      );
      addTearDown(container.dispose);

      _seedContext(container);

      final bool updated = await container
          .read(resetPasswordProvider.notifier)
          .updatePassword(
            newPassword: 'Password1',
            confirmPassword: 'Password1',
          );

      expect(updated, isFalse);
      expect(container.read(passwordRecoveryContextProvider), isNull);

      final PasswordRecoveryFailure failure =
          container.read(resetPasswordProvider).error!
              as PasswordRecoveryFailure;

      expect(failure.type, PasswordRecoveryFailureType.expired);
    });
  });
}

ProviderContainer _container({ResetPasswordExecutor? executor}) {
  return ProviderContainer(
    overrides: [
      if (executor != null)
        resetPasswordExecutorProvider.overrideWithValue(executor),
    ],
  );
}

void _seedContext(ProviderContainer container) {
  container
      .read(passwordRecoveryContextProvider.notifier)
      .setAuthoritativeContext(
        PasswordRecoveryContext(
          recoveryId: 'training-reset-test',
          issuedAt: DateTime(2026, 8, 17, 18),
          isTraining: true,
        ),
      );
}
