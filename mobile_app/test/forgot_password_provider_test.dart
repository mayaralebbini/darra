import 'dart:async';

import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';
import 'package:darra_app/features/auth/presentation/providers/password_recovery_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-04 forgotPasswordProvider', () {
    test('normalizes identifier before executor call', () async {
      late ForgotPasswordRequest captured;

      final ProviderContainer container = _container(
        executor: (ForgotPasswordRequest request) async {
          captured = request;
          return _result();
        },
      );
      addTearDown(container.dispose);

      final bool started = await container
          .read(forgotPasswordProvider.notifier)
          .startRecovery(
            const ForgotPasswordRequest(identifier: '  demo@example.com  '),
          );

      expect(started, isTrue);
      expect(captured.normalizedIdentifier, 'demo@example.com');
      expect(captured.identifierType, PasswordRecoveryIdentifierType.email);
    });

    test('accepts a supported mobile identifier', () async {
      late ForgotPasswordRequest captured;

      final ProviderContainer container = _container(
        executor: (ForgotPasswordRequest request) async {
          captured = request;
          return _result();
        },
      );

      addTearDown(container.dispose);

      final bool started = await container
          .read(forgotPasswordProvider.notifier)
          .startRecovery(
            const ForgotPasswordRequest(identifier: '079 123 4567'),
          );

      expect(started, isTrue);

      expect(captured.identifierType, PasswordRecoveryIdentifierType.mobile);

      expect(captured.compactMobileIdentifier, '0791234567');

      expect(container.read(passwordRecoveryContextProvider), isNotNull);
    });

    test('rejects invalid identifier before executor call', () async {
      int calls = 0;

      final ProviderContainer container = _container(
        executor: (ForgotPasswordRequest request) async {
          calls++;
          return _result();
        },
      );
      addTearDown(container.dispose);

      final bool started = await container
          .read(forgotPasswordProvider.notifier)
          .startRecovery(
            const ForgotPasswordRequest(identifier: 'not-an-identifier'),
          );

      expect(started, isFalse);
      expect(calls, 0);

      final AsyncValue<ForgotPasswordResult?> state = container.read(
        forgotPasswordProvider,
      );

      expect(state.hasError, isTrue);
      expect(
        (state.error! as PasswordRecoveryFailure).type,
        PasswordRecoveryFailureType.validation,
      );
    });

    test(
      'stores opaque recovery context after generic accepted result',
      () async {
        final ProviderContainer container = _container(
          executor: (ForgotPasswordRequest request) async => _result(),
        );
        addTearDown(container.dispose);

        final bool started = await container
            .read(forgotPasswordProvider.notifier)
            .startRecovery(
              const ForgotPasswordRequest(identifier: 'unknown@example.com'),
            );

        expect(started, isTrue);

        final ForgotPasswordResult result = container
            .read(forgotPasswordProvider)
            .requireValue!;

        expect(result.message, ForgotPasswordResult.genericAcceptedMessage);
        expect(
          container.read(passwordRecoveryContextProvider)?.recoveryId,
          'training-recovery-test',
        );
      },
    );

    test('blocks duplicate submissions while request is in flight', () async {
      final Completer<ForgotPasswordResult> completer =
          Completer<ForgotPasswordResult>();
      int calls = 0;

      final ProviderContainer container = _container(
        executor: (ForgotPasswordRequest request) {
          calls++;
          return completer.future;
        },
      );
      addTearDown(container.dispose);

      final Future<bool> first = container
          .read(forgotPasswordProvider.notifier)
          .startRecovery(
            const ForgotPasswordRequest(identifier: 'demo@example.com'),
          );

      final bool second = await container
          .read(forgotPasswordProvider.notifier)
          .startRecovery(
            const ForgotPasswordRequest(identifier: 'demo@example.com'),
          );

      expect(second, isFalse);
      expect(calls, 1);

      completer.complete(_result());

      expect(await first, isTrue);
    });

    test('network failure remains privacy-safe and retryable', () async {
      final ProviderContainer container = _container(
        executor: (ForgotPasswordRequest request) async {
          throw PasswordRecoveryFailure.network();
        },
      );
      addTearDown(container.dispose);

      final bool started = await container
          .read(forgotPasswordProvider.notifier)
          .startRecovery(
            const ForgotPasswordRequest(identifier: 'demo@example.com'),
          );

      expect(started, isFalse);

      final PasswordRecoveryFailure failure =
          container.read(forgotPasswordProvider).error!
              as PasswordRecoveryFailure;

      expect(failure.type, PasswordRecoveryFailureType.network);
      expect(failure.canRetry, isTrue);
      expect(failure.message, contains('Check your connection and try again'));
    });
  });
}

ProviderContainer _container({ForgotPasswordExecutor? executor}) {
  return ProviderContainer(
    overrides: [
      if (executor != null)
        forgotPasswordExecutorProvider.overrideWithValue(executor),
    ],
  );
}

ForgotPasswordResult _result() {
  return ForgotPasswordResult(
    recoveryContext: PasswordRecoveryContext(
      recoveryId: 'training-recovery-test',
      issuedAt: DateTime(2026, 8, 17, 16),
      isTraining: true,
    ),
  );
}
