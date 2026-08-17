import 'dart:async';

import 'package:darra_app/features/wallet/domain/models/mock_payment_card_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/mock_payment_card_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-16 mockPaymentCardProvider', () {
    test('loads a consistent active mock card', () async {
      final ProviderContainer container = _container(
        loader: () async => _card(),
      );
      addTearDown(container.dispose);

      final MockPaymentCardViewState state = await container.read(
        mockPaymentCardProvider.future,
      );

      expect(state.card, isNotNull);
      expect(state.card!.maskedNumber, '••••  ••••  ••••  4242');
      expect(state.card!.formattedExpiry, '12/30');
    });

    test('supports the no-card state', () async {
      final ProviderContainer container = _container(loader: () async => null);
      addTearDown(container.dispose);

      final MockPaymentCardViewState state = await container.read(
        mockPaymentCardProvider.future,
      );

      expect(state.card, isNull);
      expect(state.isBusy, isFalse);
    });

    test('rejects an inconsistent loaded card', () async {
      final ProviderContainer container = _container(
        loader: () async => _card(last4: '42'),
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(mockPaymentCardProvider.future),
        throwsA(
          isA<MockPaymentCardFailure>().having(
            (MockPaymentCardFailure failure) => failure.type,
            'type',
            MockPaymentCardFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('creates a card and adopts authoritative response', () async {
      final ProviderContainer container = _container(
        loader: () async => null,
        creator: () async => _card(last4: '9090'),
      );
      addTearDown(container.dispose);

      await container.read(mockPaymentCardProvider.future);

      final bool created = await container
          .read(mockPaymentCardProvider.notifier)
          .create();

      expect(created, isTrue);

      final MockPaymentCardViewState state = container
          .read(mockPaymentCardProvider)
          .requireValue;

      expect(state.card!.last4, '9090');
      expect(state.actionFailure, isNull);
    });

    test('blocks duplicate create while an action is in progress', () async {
      final Completer<MockPaymentCard> completer = Completer<MockPaymentCard>();
      int createCalls = 0;

      final ProviderContainer container = _container(
        loader: () async => null,
        creator: () {
          createCalls++;
          return completer.future;
        },
      );
      addTearDown(container.dispose);

      await container.read(mockPaymentCardProvider.future);

      final Future<bool> first = container
          .read(mockPaymentCardProvider.notifier)
          .create();

      final bool second = await container
          .read(mockPaymentCardProvider.notifier)
          .create();

      expect(second, isFalse);
      expect(createCalls, 1);

      completer.complete(_card());
      expect(await first, isTrue);
    });

    test(
      'removes current card without changing historical records here',
      () async {
        String? removedId;

        final ProviderContainer container = _container(
          loader: () async => _card(),
          remover: (String mockCardId) async {
            removedId = mockCardId;
          },
        );
        addTearDown(container.dispose);

        await container.read(mockPaymentCardProvider.future);

        final bool removed = await container
            .read(mockPaymentCardProvider.notifier)
            .remove();

        expect(removed, isTrue);
        expect(removedId, 'mock-card-001');
        expect(
          container.read(mockPaymentCardProvider).requireValue.card,
          isNull,
        );
      },
    );

    test(
      'authentication failure during create hides protected card state',
      () async {
        final ProviderContainer container = _container(
          loader: () async => null,
          creator: () async {
            throw MockPaymentCardFailure.authenticationRequired();
          },
        );
        addTearDown(container.dispose);

        await container.read(mockPaymentCardProvider.future);

        final bool created = await container
            .read(mockPaymentCardProvider.notifier)
            .create();

        expect(created, isFalse);

        final AsyncValue<MockPaymentCardViewState> state = container.read(
          mockPaymentCardProvider,
        );

        expect(state.hasError, isTrue);
        expect(state.asData, isNull);
        expect(
          (state.error! as MockPaymentCardFailure).type,
          MockPaymentCardFailureType.authenticationRequired,
        );
      },
    );

    test(
      'forbidden failure during remove hides protected card state',
      () async {
        final ProviderContainer container = _container(
          loader: () async => _card(),
          remover: (String mockCardId) async {
            throw MockPaymentCardFailure.forbidden();
          },
        );
        addTearDown(container.dispose);

        await container.read(mockPaymentCardProvider.future);

        final bool removed = await container
            .read(mockPaymentCardProvider.notifier)
            .remove();

        expect(removed, isFalse);

        final AsyncValue<MockPaymentCardViewState> state = container.read(
          mockPaymentCardProvider,
        );

        expect(state.hasError, isTrue);
        expect(state.asData, isNull);
        expect(
          (state.error! as MockPaymentCardFailure).type,
          MockPaymentCardFailureType.forbidden,
        );
      },
    );

    test('already-exists conflict reloads authoritative active card', () async {
      int loadCalls = 0;

      final ProviderContainer container = _container(
        loader: () async {
          loadCalls++;
          return loadCalls == 1 ? null : _card(last4: '7777');
        },
        creator: () async {
          throw MockPaymentCardFailure.alreadyExists();
        },
      );
      addTearDown(container.dispose);

      await container.read(mockPaymentCardProvider.future);

      final bool created = await container
          .read(mockPaymentCardProvider.notifier)
          .create();

      expect(created, isFalse);

      final MockPaymentCardViewState state = container
          .read(mockPaymentCardProvider)
          .requireValue;

      expect(state.card!.last4, '7777');
      expect(
        state.actionFailure!.type,
        MockPaymentCardFailureType.alreadyExists,
      );
      expect(loadCalls, 2);
    });

    test(
      'already-removed conflict reloads authoritative empty state',
      () async {
        int loadCalls = 0;

        final ProviderContainer container = _container(
          loader: () async {
            loadCalls++;
            return loadCalls == 1 ? _card() : null;
          },
          remover: (String mockCardId) async {
            throw MockPaymentCardFailure.alreadyRemoved();
          },
        );
        addTearDown(container.dispose);

        await container.read(mockPaymentCardProvider.future);

        final bool removed = await container
            .read(mockPaymentCardProvider.notifier)
            .remove();

        expect(removed, isFalse);

        final MockPaymentCardViewState state = container
            .read(mockPaymentCardProvider)
            .requireValue;

        expect(state.card, isNull);
        expect(
          state.actionFailure!.type,
          MockPaymentCardFailureType.alreadyRemoved,
        );
        expect(loadCalls, 2);
      },
    );
  });
}

ProviderContainer _container({
  MockPaymentCardLoader? loader,
  MockPaymentCardCreator? creator,
  MockPaymentCardRemover? remover,
}) {
  return ProviderContainer(
    overrides: [
      if (loader != null)
        mockPaymentCardLoaderProvider.overrideWithValue(loader),
      if (creator != null)
        mockPaymentCardCreatorProvider.overrideWithValue(creator),
      if (remover != null)
        mockPaymentCardRemoverProvider.overrideWithValue(remover),
    ],
  );
}

MockPaymentCard _card({String last4 = '4242'}) {
  return MockPaymentCard(
    mockCardId: 'mock-card-001',
    status: MockPaymentCardStatus.active,
    last4: last4,
    expiryMonth: 12,
    expiryYear: 2030,
    createdAt: DateTime(2026, 8, 17, 10, 30),
  );
}
