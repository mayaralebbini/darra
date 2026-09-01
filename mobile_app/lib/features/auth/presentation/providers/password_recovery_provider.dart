import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/data/password_recovery_repository.dart';
import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';
import 'package:darra_app/features/auth/presentation/providers/password_recovery_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ForgotPasswordExecutor =
    Future<ForgotPasswordResult> Function(ForgotPasswordRequest request);

typedef ResetPasswordExecutor =
    Future<ResetPasswordResult> Function(ResetPasswordRequest request);

final Provider<TrainingPasswordPolicy> trainingPasswordPolicyProvider =
    Provider<TrainingPasswordPolicy>((Ref ref) {
      return const TrainingPasswordPolicy();
    });

final Provider<ForgotPasswordExecutor> forgotPasswordExecutorProvider =
    Provider<ForgotPasswordExecutor>((Ref ref) {
      final PasswordRecoveryRepository repository = ref.watch(
        passwordRecoveryRepositoryProvider,
      );

      return (ForgotPasswordRequest request) async {
        try {
          return await repository.forgotPassword(request);
        } on ApiFailure catch (failure) {
          throw _mapForgotFailure(failure);
        }
      };
    });

final Provider<ResetPasswordExecutor> resetPasswordExecutorProvider =
    Provider<ResetPasswordExecutor>((Ref ref) {
      final PasswordRecoveryRepository repository = ref.watch(
        passwordRecoveryRepositoryProvider,
      );

      return (ResetPasswordRequest request) async {
        try {
          return await repository.resetPassword(request);
        } on ApiFailure catch (failure) {
          throw _mapResetFailure(failure);
        }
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
  PasswordRecoveryContext? build() {
    return null;
  }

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
    } catch (_, stackTrace) {
      state = AsyncError<ForgotPasswordResult?>(
        PasswordRecoveryFailure.forgotUnknown(),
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
    } catch (_, stackTrace) {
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

PasswordRecoveryFailure _mapForgotFailure(ApiFailure failure) {
  return switch (failure.type) {
    ApiFailureType.network ||
    ApiFailureType.timeout => PasswordRecoveryFailure.network(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => PasswordRecoveryFailure.unavailable(),

    ApiFailureType.validation => PasswordRecoveryFailure.validation(),

    ApiFailureType.invalidResponse =>
      PasswordRecoveryFailure.inconsistentResponse(),

    ApiFailureType.server => PasswordRecoveryFailure.forgotServer(),

    _ => PasswordRecoveryFailure.forgotUnknown(),
  };
}

PasswordRecoveryFailure _mapResetFailure(ApiFailure failure) {
  switch (failure.code) {
    case 'INVALID_RECOVERY_CONTEXT':
      return PasswordRecoveryFailure.expired();

    case 'PASSWORD_CONFIRMATION_MISMATCH':
      return PasswordRecoveryFailure.mismatch();

    case 'PASSWORD_TOO_LONG':
      return PasswordRecoveryFailure.weakPassword();
  }

  return switch (failure.type) {
    ApiFailureType.network ||
    ApiFailureType.timeout => PasswordRecoveryFailure.network(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => PasswordRecoveryFailure.unavailable(),

    ApiFailureType.validation => PasswordRecoveryFailure.weakPassword(),

    ApiFailureType.invalidResponse =>
      PasswordRecoveryFailure.inconsistentResponse(),

    ApiFailureType.server => PasswordRecoveryFailure.server(),

    _ => PasswordRecoveryFailure.unknown(),
  };
}
