import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Jam3eteCreationExecutor =
    Future<Jam3eteCreationResult> Function(Jam3eteCreationDraft draft);

final jam3eteCreationExecutorProvider = Provider<Jam3eteCreationExecutor>((
  ref,
) {
  return _mockCreateJam3ete;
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

Future<Jam3eteCreationResult> _mockCreateJam3ete(
  Jam3eteCreationDraft draft,
) async {
  if (!draft.isValid()) {
    throw Jam3eteCreationFailure.invalidDraft();
  }

  await Future<void>.delayed(const Duration(milliseconds: 800));

  final double? contribution = draft.monthlyContributionPerShare;

  final double? receivingAmount = draft.monthlyReceivingAmount;

  final DateTime? startDate = draft.startDate;

  if (contribution == null || receivingAmount == null || startDate == null) {
    throw Jam3eteCreationFailure.invalidDraft();
  }

  final DateTime createdAt = DateTime.now();
  const int ownerFilledShares = 1;

  return Jam3eteCreationResult(
    associationId: 'mock-association-${createdAt.microsecondsSinceEpoch}',
    displayId: 'DR-${createdAt.microsecondsSinceEpoch.toString().substring(7)}',
    name: draft.name.trim(),
    type: draft.type,
    status: Jam3eteCreatedLifecycleStatus.openForJoining,
    monthlyReceivingAmount: receivingAmount,
    monthlyContributionPerShare: contribution,
    totalShares: draft.totalShares,
    monthlyCycles: draft.monthlyCycles,
    filledShares: ownerFilledShares,
    availableShares: draft.totalShares - ownerFilledShares,
    ownerReceivingTurn: draft.ownerReceivingTurn,
    startDate: startDate,
    createdAt: createdAt,
    privateAccess: draft.type == Jam3eteCreationType.privateGroup
        ? const Jam3etePrivateAccess(
            joinCode: 'DRX9B2',

            joinCodeAvailable: true,
            invitationsAvailable: true,
          )
        : null,
  );
}
