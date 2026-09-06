import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/join_by_code_models.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final joinByCodeValidationProvider = FutureProvider.autoDispose
    .family<JoinCodeValidationResult, String>((Ref ref, String rawCode) async {
      final String code = JoinCodeRules.normalize(rawCode);

      if (!JoinCodeRules.isValidFormat(code)) {
        return const JoinCodeValidationResult.invalid();
      }

      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      try {
        return await repository.validateJoinCode(code);
      } on ApiFailure catch (error) {
        return switch (error.code) {
          'JOIN_CODE_NOT_FOUND' => const JoinCodeValidationResult.invalid(),
          'JOIN_CODE_EXPIRED' => const JoinCodeValidationResult.expired(),
          'JOIN_CODE_ALREADY_USED' =>
            const JoinCodeValidationResult.alreadyUsed(),
          'JOIN_CODE_UNAVAILABLE' =>
            const JoinCodeValidationResult.unavailable(),
          _ => throw JoinCodeValidationException(message: error.message),
        };
      } on FormatException {
        throw const JoinCodeValidationException();
      }
    }, retry: (int retryCount, Object error) => null);
