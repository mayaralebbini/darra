import 'dart:convert';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/public_associations_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Jam3eteCreationExecutor =
    Future<Jam3eteCreationResult> Function(Jam3eteCreationDraft draft);

final jam3eteCreationExecutorProvider = Provider<Jam3eteCreationExecutor>((
  Ref ref,
) {
  final AssociationsRepository repository = ref.watch(
    associationsRepositoryProvider,
  );

  String? pendingIdempotencyKey;
  String? pendingDraftFingerprint;
  int idempotencySequence = 0;

  return (Jam3eteCreationDraft draft) async {
    final String fingerprint = jsonEncode(draft.toCreateRequest());

    if (pendingIdempotencyKey == null ||
        pendingDraftFingerprint != fingerprint) {
      idempotencySequence += 1;
      pendingIdempotencyKey =
          'jam3ete-create-${DateTime.now().microsecondsSinceEpoch}-$idempotencySequence';
      pendingDraftFingerprint = fingerprint;
    }

    try {
      final Jam3eteCreationResult result = await repository.createJam3ete(
        draft,
        idempotencyKey: pendingIdempotencyKey!,
      );

      pendingIdempotencyKey = null;
      pendingDraftFingerprint = null;

      return result;
    } on ApiFailure catch (failure) {
      final bool preserveKey = _shouldPreserveIdempotencyKey(failure);

      if (!preserveKey) {
        pendingIdempotencyKey = null;
        pendingDraftFingerprint = null;
      }

      throw _mapCreationFailure(failure);
    }
  };
});

final jam3eteCreationProvider =
    NotifierProvider<Jam3eteCreationNotifier, Jam3eteCreationSubmissionState>(
      Jam3eteCreationNotifier.new,
    );

class Jam3eteCreationNotifier extends Notifier<Jam3eteCreationSubmissionState> {
  @override
  Jam3eteCreationSubmissionState build() {
    return const Jam3eteCreationSubmissionState.idle();
  }

  Future<Jam3eteCreationResult?> createJam3ete(
    Jam3eteCreationDraft draft,
  ) async {
    if (state.isCreating) {
      return null;
    }

    if (!draft.isValid()) {
      state = Jam3eteCreationSubmissionState.failed(
        Jam3eteCreationFailure.invalidDraft(),
      );

      return null;
    }

    state = const Jam3eteCreationSubmissionState.creating();

    try {
      final Jam3eteCreationExecutor executor = ref.read(
        jam3eteCreationExecutorProvider,
      );

      final Jam3eteCreationResult result = await executor(draft);

      state = Jam3eteCreationSubmissionState.succeeded(result);

      ref.invalidate(associationHomeProvider);

      if (result.isPublic) {
        ref.invalidate(publicAssociationsProvider);
      }

      return result;
    } on Jam3eteCreationFailure catch (error) {
      state = Jam3eteCreationSubmissionState.failed(error);

      return null;
    } catch (_) {
      state = Jam3eteCreationSubmissionState.failed(
        Jam3eteCreationFailure.unexpected(),
      );

      return null;
    }
  }

  void reset() {
    state = const Jam3eteCreationSubmissionState.idle();
  }

  void clearFailure() {
    if (!state.hasFailure) {
      return;
    }

    state = const Jam3eteCreationSubmissionState.idle();
  }
}

bool _shouldPreserveIdempotencyKey(ApiFailure failure) {
  if (failure.code == 'IDEMPOTENCY_REQUEST_IN_PROGRESS') {
    return true;
  }

  return switch (failure.type) {
    ApiFailureType.validation ||
    ApiFailureType.authenticationRequired ||
    ApiFailureType.forbidden ||
    ApiFailureType.notFound ||
    ApiFailureType.conflict => false,
    _ => true,
  };
}

Jam3eteCreationFailure _mapCreationFailure(ApiFailure failure) {
  if (failure.code == 'IDEMPOTENCY_REQUEST_IN_PROGRESS') {
    return Jam3eteCreationFailure.server();
  }

  return switch (failure.type) {
    ApiFailureType.validation => Jam3eteCreationFailure.invalidDraft(),
    ApiFailureType.conflict => Jam3eteCreationFailure.conflict(),
    ApiFailureType.network ||
    ApiFailureType.timeout => Jam3eteCreationFailure.network(),
    ApiFailureType.server ||
    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => Jam3eteCreationFailure.server(),
    _ => Jam3eteCreationFailure.unexpected(),
  };
}
