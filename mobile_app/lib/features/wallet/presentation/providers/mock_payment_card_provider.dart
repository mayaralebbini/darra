import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/data/mock_payment_card_repository.dart';
import 'package:darra_app/features/wallet/domain/models/mock_payment_card_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/mock_payment_card_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef MockPaymentCardLoader = Future<MockPaymentCard?> Function();
typedef MockPaymentCardCreator = Future<MockPaymentCard> Function();
typedef MockPaymentCardRemover = Future<void> Function(String mockCardId);

final mockPaymentCardLoaderProvider = Provider<MockPaymentCardLoader>((ref) {
  final MockPaymentCardRepository repository = ref.watch(
    mockPaymentCardRepositoryProvider,
  );

  return () async {
    try {
      return await repository.getMyMockPaymentCard();
    } on ApiFailure catch (failure) {
      throw _mapMockPaymentCardFailure(failure);
    }
  };
});

final mockPaymentCardCreatorProvider = Provider<MockPaymentCardCreator>((ref) {
  final MockPaymentCardRepository repository = ref.watch(
    mockPaymentCardRepositoryProvider,
  );

  return () async {
    try {
      return await repository.createMyMockPaymentCard();
    } on ApiFailure catch (failure) {
      throw _mapMockPaymentCardFailure(failure);
    }
  };
});

final mockPaymentCardRemoverProvider = Provider<MockPaymentCardRemover>((ref) {
  final MockPaymentCardRepository repository = ref.watch(
    mockPaymentCardRepositoryProvider,
  );

  return (String mockCardId) async {
    try {
      await repository.removeMyMockPaymentCard(mockCardId);
    } on ApiFailure catch (failure) {
      throw _mapMockPaymentCardFailure(failure);
    }
  };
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

MockPaymentCardFailure _mapMockPaymentCardFailure(ApiFailure failure) {
  switch (failure.code) {
    case 'MOCK_PAYMENT_CARD_ALREADY_EXISTS':
      return MockPaymentCardFailure.alreadyExists();

    case 'MOCK_PAYMENT_CARD_ALREADY_REMOVED':
      return MockPaymentCardFailure.alreadyRemoved();

    case 'MOCK_PAYMENT_CARD_UNAVAILABLE':
      return MockPaymentCardFailure.unavailable();
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired =>
      MockPaymentCardFailure.authenticationRequired(),

    ApiFailureType.forbidden => MockPaymentCardFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout => MockPaymentCardFailure.network(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited ||
    ApiFailureType.notFound => MockPaymentCardFailure.unavailable(),

    ApiFailureType.server => MockPaymentCardFailure.server(),

    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => MockPaymentCardFailure.inconsistentResponse(),

    _ => MockPaymentCardFailure.unknown(),
  };
}
