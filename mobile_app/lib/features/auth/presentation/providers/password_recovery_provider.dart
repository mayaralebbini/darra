import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/password_recovery_models.dart';

typedef ForgotPasswordExecutor =
    Future<ForgotPasswordResult> Function(ForgotPasswordRequest request);

typedef ResetPasswordExecutor =
    Future<ResetPasswordResult> Function(ResetPasswordRequest request);

final trainingPasswordPolicyProvider = Provider<TrainingPasswordPolicy>((ref) {
  return const TrainingPasswordPolicy();
});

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

final resetPasswordExecutorProvider = Provider<ResetPasswordExecutor>((ref) {
  return (ResetPasswordRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));

    final TrainingPasswordPolicy policy = ref.read(
      trainingPasswordPolicyProvider,
    );

    if (!request.hasValidContext) {
      throw PasswordRecoveryFailure.expired();
    }

    if (!request.meetsPolicy(policy)) {
      throw PasswordRecoveryFailure.weakPassword();
    }

    if (!request.passwordsMatch()) {
      throw PasswordRecoveryFailure.mismatch();
    }

    // Training-only executor. The password is intentionally not persisted,
    // logged, cached, or exposed here. Real mutation belongs to NestJS.
    return const ResetPasswordResult();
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

final resetPasswordProvider =
    NotifierProvider<ResetPasswordController, AsyncValue<ResetPasswordResult?>>(
      ResetPasswordController.new,
    );

class ResetPasswordController
    extends Notifier<AsyncValue<ResetPasswordResult?>> {
  @override
  AsyncValue<ResetPasswordResult?> build() {
    return const AsyncData<ResetPasswordResult?>(null);
  }

  Future<bool> updatePassword({
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (state.isLoading) {
      return false;
    }

    final PasswordRecoveryContext? recoveryContext = ref.read(
      passwordRecoveryContextProvider,
    );

    if (recoveryContext == null || !recoveryContext.isConsistent) {
      final PasswordRecoveryFailure failure = PasswordRecoveryFailure.expired();
      state = AsyncError<ResetPasswordResult?>(failure, StackTrace.current);
      ref.read(passwordRecoveryContextProvider.notifier).clear();
      return false;
    }

    final TrainingPasswordPolicy policy = ref.read(
      trainingPasswordPolicyProvider,
    );

    final ResetPasswordRequest request = ResetPasswordRequest(
      recoveryContext: recoveryContext,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );

    if (!request.meetsPolicy(policy)) {
      state = AsyncError<ResetPasswordResult?>(
        PasswordRecoveryFailure.weakPassword(),
        StackTrace.current,
      );
      return false;
    }

    if (!request.passwordsMatch()) {
      state = AsyncError<ResetPasswordResult?>(
        PasswordRecoveryFailure.mismatch(),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading<ResetPasswordResult?>();

    try {
      final ResetPasswordExecutor executor = ref.read(
        resetPasswordExecutorProvider,
      );

      final ResetPasswordResult result = await executor(request);

      if (!result.isConsistent) {
        throw PasswordRecoveryFailure.inconsistentResponse();
      }

      ref.read(passwordRecoveryContextProvider.notifier).clear();
      state = AsyncData<ResetPasswordResult?>(result);
      return true;
    } on PasswordRecoveryFailure catch (failure, stackTrace) {
      if (failure.type == PasswordRecoveryFailureType.expired) {
        ref.read(passwordRecoveryContextProvider.notifier).clear();
      }

      state = AsyncError<ResetPasswordResult?>(failure, stackTrace);
      return false;
    } catch (error, stackTrace) {
      state = AsyncError<ResetPasswordResult?>(
        PasswordRecoveryFailure.unknown(),
        stackTrace,
      );
      return false;
    }
  }

  void clearFailure() {
    if (state.hasError) {
      state = const AsyncData<ResetPasswordResult?>(null);
    }
  }

  void clearFlow() {
    state = const AsyncData<ResetPasswordResult?>(null);
    ref.read(passwordRecoveryContextProvider.notifier).clear();
  }
}
