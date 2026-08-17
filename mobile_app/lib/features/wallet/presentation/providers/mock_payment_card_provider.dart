import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/mock_payment_card_models.dart';

typedef MockPaymentCardLoader = Future<MockPaymentCard?> Function();
typedef MockPaymentCardCreator = Future<MockPaymentCard> Function();
typedef MockPaymentCardRemover = Future<void> Function(String mockCardId);

final mockPaymentCardSimulationStoreProvider =
    Provider<MockPaymentCardSimulationStore>((ref) {
      return MockPaymentCardSimulationStore.seeded();
    });

final mockPaymentCardLoaderProvider = Provider<MockPaymentCardLoader>((ref) {
  final MockPaymentCardSimulationStore store = ref.watch(
    mockPaymentCardSimulationStoreProvider,
  );

  return store.load;
});

final mockPaymentCardCreatorProvider = Provider<MockPaymentCardCreator>((ref) {
  final MockPaymentCardSimulationStore store = ref.watch(
    mockPaymentCardSimulationStoreProvider,
  );

  return store.create;
});

final mockPaymentCardRemoverProvider = Provider<MockPaymentCardRemover>((ref) {
  final MockPaymentCardSimulationStore store = ref.watch(
    mockPaymentCardSimulationStoreProvider,
  );

  return store.remove;
});

final mockPaymentCardProvider =
    AsyncNotifierProvider<MockPaymentCardController, MockPaymentCardViewState>(
      MockPaymentCardController.new,
      retry: (int retryCount, Object error) => null,
    );

class MockPaymentCardController
    extends AsyncNotifier<MockPaymentCardViewState> {
  @override
  Future<MockPaymentCardViewState> build() async {
    return MockPaymentCardViewState(card: await _loadCard());
  }

  Future<void> refresh() async {
    state = const AsyncLoading<MockPaymentCardViewState>();

    try {
      state = AsyncData<MockPaymentCardViewState>(
        MockPaymentCardViewState(card: await _loadCard()),
      );
    } catch (error, stackTrace) {
      state = AsyncError<MockPaymentCardViewState>(error, stackTrace);
    }
  }

  Future<bool> create() async {
    final MockPaymentCardViewState? current = state.asData?.value;

    if (current == null || current.isBusy || current.card != null) {
      return false;
    }

    state = AsyncData<MockPaymentCardViewState>(
      current.copyWith(isCreating: true, clearActionFailure: true),
    );

    try {
      final MockPaymentCard card = await ref.read(
        mockPaymentCardCreatorProvider,
      )();

      if (!card.isConsistent) {
        throw MockPaymentCardFailure.inconsistentResponse();
      }

      state = AsyncData<MockPaymentCardViewState>(
        MockPaymentCardViewState(card: card),
      );

      return true;
    } on MockPaymentCardFailure catch (failure, stackTrace) {
      return _handleCreateFailure(
        previous: current,
        failure: failure,
        stackTrace: stackTrace,
      );
    } catch (_) {
      state = AsyncData<MockPaymentCardViewState>(
        current.copyWith(
          isCreating: false,
          actionFailure: MockPaymentCardFailure.unknown(),
        ),
      );
      return false;
    }
  }

  Future<bool> remove() async {
    final MockPaymentCardViewState? current = state.asData?.value;
    final MockPaymentCard? card = current?.card;

    if (current == null || current.isBusy || card == null) {
      return false;
    }

    state = AsyncData<MockPaymentCardViewState>(
      current.copyWith(isRemoving: true, clearActionFailure: true),
    );

    try {
      await ref.read(mockPaymentCardRemoverProvider)(card.mockCardId);

      state = const AsyncData<MockPaymentCardViewState>(
        MockPaymentCardViewState(card: null),
      );

      return true;
    } on MockPaymentCardFailure catch (failure, stackTrace) {
      return _handleRemoveFailure(
        previous: current,
        failure: failure,
        stackTrace: stackTrace,
      );
    } catch (_) {
      state = AsyncData<MockPaymentCardViewState>(
        current.copyWith(
          isRemoving: false,
          actionFailure: MockPaymentCardFailure.unknown(),
        ),
      );
      return false;
    }
  }

  void clearActionFailure() {
    final MockPaymentCardViewState? current = state.asData?.value;

    if (current == null || current.actionFailure == null) {
      return;
    }

    state = AsyncData<MockPaymentCardViewState>(
      current.copyWith(clearActionFailure: true),
    );
  }

  Future<MockPaymentCard?> _loadCard() async {
    final MockPaymentCardLoader loader = ref.read(
      mockPaymentCardLoaderProvider,
    );

    try {
      final MockPaymentCard? card = await loader();

      if (card != null && !card.isConsistent) {
        throw MockPaymentCardFailure.inconsistentResponse();
      }

      return card;
    } on MockPaymentCardFailure {
      rethrow;
    } catch (_) {
      throw MockPaymentCardFailure.unknown();
    }
  }

  Future<bool> _handleCreateFailure({
    required MockPaymentCardViewState previous,
    required MockPaymentCardFailure failure,
    required StackTrace stackTrace,
  }) async {
    if (failure.shouldHideProtectedData) {
      state = AsyncError<MockPaymentCardViewState>(failure, stackTrace);
      return false;
    }

    if (failure.type == MockPaymentCardFailureType.alreadyExists) {
      await _reloadAfterConflict(failure);
      return false;
    }

    state = AsyncData<MockPaymentCardViewState>(
      previous.copyWith(isCreating: false, actionFailure: failure),
    );

    return false;
  }

  Future<bool> _handleRemoveFailure({
    required MockPaymentCardViewState previous,
    required MockPaymentCardFailure failure,
    required StackTrace stackTrace,
  }) async {
    if (failure.shouldHideProtectedData) {
      state = AsyncError<MockPaymentCardViewState>(failure, stackTrace);
      return false;
    }

    if (failure.type == MockPaymentCardFailureType.alreadyRemoved) {
      await _reloadAfterConflict(failure);
      return false;
    }

    state = AsyncData<MockPaymentCardViewState>(
      previous.copyWith(isRemoving: false, actionFailure: failure),
    );

    return false;
  }

  Future<void> _reloadAfterConflict(MockPaymentCardFailure failure) async {
    try {
      final MockPaymentCard? card = await _loadCard();

      state = AsyncData<MockPaymentCardViewState>(
        MockPaymentCardViewState(card: card, actionFailure: failure),
      );
    } catch (error, stackTrace) {
      state = AsyncError<MockPaymentCardViewState>(error, stackTrace);
    }
  }
}

class MockPaymentCardSimulationStore {
  MockPaymentCardSimulationStore._(this._activeCard);

  factory MockPaymentCardSimulationStore.seeded() {
    return MockPaymentCardSimulationStore._(
      MockPaymentCard(
        mockCardId: 'mock-card-001',
        status: MockPaymentCardStatus.active,
        last4: '4242',
        expiryMonth: 12,
        expiryYear: 2030,
        createdAt: DateTime(2026, 8, 17, 10, 30),
      ),
    );
  }

  MockPaymentCard? _activeCard;

  Future<MockPaymentCard?> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 240));
    return _activeCard;
  }

  Future<MockPaymentCard> create() async {
    await Future<void>.delayed(const Duration(milliseconds: 420));

    if (_activeCard != null) {
      throw MockPaymentCardFailure.alreadyExists();
    }

    final MockPaymentCard created = MockPaymentCard(
      mockCardId: 'mock-card-001',
      status: MockPaymentCardStatus.active,
      last4: '4242',
      expiryMonth: 12,
      expiryYear: 2030,
      createdAt: DateTime(2026, 8, 17, 10, 30),
    );

    _activeCard = created;
    return created;
  }

  Future<void> remove(String mockCardId) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));

    final MockPaymentCard? current = _activeCard;

    if (current == null || current.normalizedMockCardId != mockCardId.trim()) {
      throw MockPaymentCardFailure.alreadyRemoved();
    }

    // Training-only soft-removal simulation. Historical payment and
    // transaction records are intentionally not modified.
    _activeCard = null;
  }
}
