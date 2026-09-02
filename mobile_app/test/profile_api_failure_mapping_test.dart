import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/profile/data/profile_repository.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Profile API failure mapping', () {
    test('authentication failure hides protected profile data', () async {
      final DarraProfileFailure failure = await _loadFailure(
        const ApiFailure(
          type: ApiFailureType.authenticationRequired,
          code: 'AUTHENTICATION_REQUIRED',
          message: 'Synthetic auth failure.',
        ),
      );

      expect(failure.type, DarraProfileFailureType.authenticationRequired);
      expect(failure.shouldHideProtectedData, isTrue);
      expect(failure.canRetry, isFalse);
    });

    test('forbidden failure hides protected profile data', () async {
      final DarraProfileFailure failure = await _loadFailure(
        const ApiFailure(
          type: ApiFailureType.forbidden,
          code: 'PROFILE_ACCESS_FORBIDDEN',
          message: 'Synthetic forbidden failure.',
        ),
      );

      expect(failure.type, DarraProfileFailureType.forbidden);
      expect(failure.shouldHideProtectedData, isTrue);
    });

    test('network failure remains retryable', () async {
      final DarraProfileFailure failure = await _loadFailure(
        const ApiFailure(
          type: ApiFailureType.network,
          code: 'NETWORK_UNAVAILABLE',
          message: 'Synthetic network failure.',
        ),
      );

      expect(failure.type, DarraProfileFailureType.network);
      expect(failure.canRetry, isTrue);
      expect(failure.shouldHideProtectedData, isFalse);
    });

    test('backend unavailable failure remains retryable', () async {
      final DarraProfileFailure failure = await _loadFailure(
        const ApiFailure(
          type: ApiFailureType.unavailable,
          code: 'PROFILE_UNAVAILABLE',
          message: 'Synthetic service failure.',
        ),
      );

      expect(failure.type, DarraProfileFailureType.unavailable);
      expect(failure.canRetry, isTrue);
    });

    test('invalid response maps to inconsistent profile response', () async {
      final DarraProfileFailure failure = await _loadFailure(
        const ApiFailure(
          type: ApiFailureType.invalidResponse,
          code: 'INVALID_API_RESPONSE',
          message: 'Synthetic invalid response.',
        ),
      );

      expect(failure.type, DarraProfileFailureType.inconsistentResponse);
      expect(failure.canRetry, isFalse);
    });

    test('server failure maps to retryable profile server failure', () async {
      final DarraProfileFailure failure = await _loadFailure(
        const ApiFailure(
          type: ApiFailureType.server,
          code: 'INTERNAL_SERVER_ERROR',
          message: 'Synthetic server failure.',
        ),
      );

      expect(failure.type, DarraProfileFailureType.server);
      expect(failure.canRetry, isTrue);
    });
  });
}

Future<DarraProfileFailure> _loadFailure(ApiFailure apiFailure) async {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      profileRepositoryProvider.overrideWithValue(
        _FailureProfileRepository(apiFailure),
      ),
    ],
  );

  try {
    await container.read(profileProvider.future);

    throw StateError('Expected profile loading to fail.');
  } catch (error) {
    expect(error, isA<DarraProfileFailure>());

    return error as DarraProfileFailure;
  } finally {
    container.dispose();
  }
}

class _FailureProfileRepository implements ProfileRepository {
  const _FailureProfileRepository(this.failure);

  final ApiFailure failure;

  @override
  Future<DarraProfileSummary> getMyProfile() async {
    throw failure;
  }

  @override
  Future<DarraProfileSummary> updateMyProfile({
    required String fullName,
    required String username,
  }) async {
    throw failure;
  }
}
