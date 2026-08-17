import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('profileProvider', () {
    test('loads a consistent authenticated profile summary', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          profileLoaderProvider.overrideWithValue(() async {
            return _profile();
          }),
        ],
      );
      addTearDown(container.dispose);

      final DarraProfileSummary profile = await container.read(
        profileProvider.future,
      );

      expect(profile.normalizedUserId, 'user-001');
      expect(profile.normalizedFullName, 'Rana Khalil');
      expect(profile.displayUsername, '@ranakh');
      expect(profile.initials, 'RK');
      expect(profile.normalizedCurrencyCode, 'JOD');
      expect(profile.isConsistent, isTrue);
    });

    test('rejects an inconsistent successful response', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          profileLoaderProvider.overrideWithValue(() async {
            return _profile(currencyCode: 'USD');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(profileProvider.future),
        throwsA(
          isA<DarraProfileFailure>().having(
            (DarraProfileFailure failure) => failure.type,
            'type',
            DarraProfileFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('preserves authentication-required failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          profileLoaderProvider.overrideWithValue(() async {
            throw DarraProfileFailure.authenticationRequired();
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(profileProvider.future),
        throwsA(
          isA<DarraProfileFailure>().having(
            (DarraProfileFailure failure) => failure.type,
            'type',
            DarraProfileFailureType.authenticationRequired,
          ),
        ),
      );
    });

    test('wraps unexpected loader errors as unknown failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          profileLoaderProvider.overrideWithValue(() async {
            throw StateError('boom');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(profileProvider.future),
        throwsA(
          isA<DarraProfileFailure>().having(
            (DarraProfileFailure failure) => failure.type,
            'type',
            DarraProfileFailureType.unknown,
          ),
        ),
      );
    });

    test('refresh loads the latest authoritative profile response', () async {
      int loadCount = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          profileLoaderProvider.overrideWithValue(() async {
            loadCount++;

            return _profile(walletBalance: loadCount == 1 ? 1200 : 1350);
          }),
        ],
      );
      addTearDown(container.dispose);

      final DarraProfileSummary first = await container.read(
        profileProvider.future,
      );

      expect(first.walletBalance, 1200);

      await container.read(profileProvider.notifier).refresh();

      final DarraProfileSummary second = container
          .read(profileProvider)
          .requireValue;

      expect(second.walletBalance, 1350);
      expect(loadCount, 2);
    });
  });
}

DarraProfileSummary _profile({
  String currencyCode = 'JOD',
  double walletBalance = 1200,
}) {
  return DarraProfileSummary(
    userId: 'user-001',
    fullName: 'Rana Khalil',
    username: 'ranakh',
    jam3eteCount: 3,
    rentalContractsCount: 1,
    walletBalance: walletBalance,
    currencyCode: currencyCode,
    permissions: const DarraProfilePermissions(
      canEditProfile: true,
      canManageMockCard: true,
      canOpenSettings: true,
    ),
  );
}
