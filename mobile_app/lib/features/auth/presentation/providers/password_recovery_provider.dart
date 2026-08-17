import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/password_recovery_models.dart';

typedef ForgotPasswordExecutor =
    Future<ForgotPasswordResult> Function(ForgotPasswordRequest request);

final forgotPasswordExecutorProvider = Provider<ForgotPasswordExecutor>((ref) {
  return (ForgotPasswordRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));

    if (!request.isValid) {
      throw PasswordRecoveryFailure.validation();
    }

    return ForgotPasswordResult(
      recoveryContext: PasswordRecoveryContext(
        recoveryId:
            'training-recovery-${DateTime.now().microsecondsSinceEpoch}',
        issuedAt: DateTime.now(),
        isTraining: true,
      ),
    );
  };
});

final passwordRecoveryContextProvider =
    NotifierProvider<
      PasswordRecoveryContextController,
      PasswordRecoveryContext?
    >(PasswordRecoveryContextController.new);

class PasswordRecoveryContextController
    extends Notifier<PasswordRecoveryContext?> {
  @override
  PasswordRecoveryContext? build() => null;

  void setAuthoritativeContext(PasswordRecoveryContext context) {
    if (!context.isConsistent) {
      return;
    }

    state = context;
  }

  void clear() {
    state = null;
  }
}

final forgotPasswordProvider =
    NotifierProvider<
      ForgotPasswordController,
      AsyncValue<ForgotPasswordResult?>
    >(ForgotPasswordController.new);

class ForgotPasswordController
    extends Notifier<AsyncValue<ForgotPasswordResult?>> {
  @override
  AsyncValue<ForgotPasswordResult?> build() {
    return const AsyncData<ForgotPasswordResult?>(null);
  }

  Future<bool> startRecovery(ForgotPasswordRequest request) async {
    if (state.isLoading) {
      return false;
    }

    if (!request.isValid) {
      state = AsyncError<ForgotPasswordResult?>(
        PasswordRecoveryFailure.validation(),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading<ForgotPasswordResult?>();

    try {
      final ForgotPasswordExecutor executor = ref.read(
        forgotPasswordExecutorProvider,
      );

      final ForgotPasswordResult result = await executor(
        ForgotPasswordRequest(identifier: request.normalizedIdentifier),
      );

      if (!result.isConsistent) {
        throw PasswordRecoveryFailure.inconsistentResponse();
      }

      ref
          .read(passwordRecoveryContextProvider.notifier)
          .setAuthoritativeContext(result.recoveryContext);

      state = AsyncData<ForgotPasswordResult?>(result);
      return true;
    } on PasswordRecoveryFailure catch (failure, stackTrace) {
      state = AsyncError<ForgotPasswordResult?>(failure, stackTrace);
      return false;
    } catch (error, stackTrace) {
      state = AsyncError<ForgotPasswordResult?>(
        PasswordRecoveryFailure.unknown(),
        stackTrace,
      );
      return false;
    }
  }

  void clearFailure() {
    if (state.hasError) {
      state = const AsyncData<ForgotPasswordResult?>(null);
    }
  }

  void reset() {
    state = const AsyncData<ForgotPasswordResult?>(null);
    ref.read(passwordRecoveryContextProvider.notifier).clear();
  }
}
