import 'package:darra_app/features/associations/domain/models/join_by_code_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final joinByCodeValidationProvider = FutureProvider.autoDispose
    .family<JoinCodeValidationResult, String>((ref, String rawCode) async {
      final String code = JoinCodeRules.normalize(rawCode);

      if (!JoinCodeRules.isValidFormat(code)) {
        return const JoinCodeValidationResult.invalid();
      }

      // Temporary simulated validation.
      //
      // Replace with:
      // AssociationRepository.validateJoinCode(code)
      // after the NestJS API is implemented.
      await Future<void>.delayed(const Duration(milliseconds: 600));

      final DateTime now = DateTime.now();

      return switch (code) {
        'JAM123' => JoinCodeValidationResult.valid(
          preview: JoinCodePreview(
            associationId: 'private-code-association-001',
            name: 'Private Growth Circle',
            ownerName: 'Rana Khalil',
            monthlyContribution: 120,
            totalShares: 10,
            filledShares: 6,
            startDate: DateTime(now.year, now.month + 2, 1),
          ),
        ),
        'EXP123' => const JoinCodeValidationResult.expired(),
        'USED01' => const JoinCodeValidationResult.alreadyUsed(),
        'ERR500' => throw const JoinCodeValidationException(),
        _ => const JoinCodeValidationResult.invalid(),
      };
    });
