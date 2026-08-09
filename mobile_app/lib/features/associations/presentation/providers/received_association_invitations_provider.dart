import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ReceivedAssociationInvitationsLoader =
    Future<ReceivedAssociationInvitationsData> Function();

final receivedAssociationInvitationsLoaderProvider =
    Provider<ReceivedAssociationInvitationsLoader>((ref) {
      return _mockLoadReceivedAssociationInvitations;
    });

final receivedAssociationInvitationsStoreProvider =
    NotifierProvider<
      ReceivedAssociationInvitationsStoreNotifier,
      ReceivedAssociationInvitationsData?
    >(ReceivedAssociationInvitationsStoreNotifier.new);

class ReceivedAssociationInvitationsStoreNotifier
    extends Notifier<ReceivedAssociationInvitationsData?> {
  @override
  ReceivedAssociationInvitationsData? build() {
    return null;
  }

  void save(ReceivedAssociationInvitationsData data) {
    state = data;
  }

  void clear() {
    state = null;
  }
}

final receivedAssociationInvitationsProvider =
    FutureProvider.autoDispose<ReceivedAssociationInvitationsData>((ref) async {
      final ReceivedAssociationInvitationsData? storedData = ref.watch(
        receivedAssociationInvitationsStoreProvider,
      );

      if (storedData != null) {
        final ReceivedAssociationInvitationsData normalized =
            _normalizeExpiredInvitations(storedData);

        if (normalized.hasInconsistentData) {
          throw const ReceivedAssociationInvitationsFailure.inconsistentData();
        }

        return normalized;
      }

      final ReceivedAssociationInvitationsLoader loader = ref.watch(
        receivedAssociationInvitationsLoaderProvider,
      );

      final ReceivedAssociationInvitationsData loadedData;

      try {
        loadedData = await loader();
      } on ReceivedAssociationInvitationsFailure {
        rethrow;
      } catch (_) {
        throw const ReceivedAssociationInvitationsFailure.unknown();
      }

      final ReceivedAssociationInvitationsData normalized =
          _normalizeExpiredInvitations(loadedData);

      if (normalized.hasInconsistentData) {
        throw const ReceivedAssociationInvitationsFailure.inconsistentData();
      }

      return normalized;
    }, retry: (int retryCount, Object error) => null);

final receivedAssociationPendingInvitationCountProvider = Provider<int>((ref) {
  final AsyncValue<ReceivedAssociationInvitationsData> invitationsState = ref
      .watch(receivedAssociationInvitationsProvider);

  return invitationsState.asData?.value.pendingCount ?? 0;
});

final receivedAssociationInvitationActionProvider =
    NotifierProvider<
      ReceivedAssociationInvitationActionNotifier,
      ReceivedAssociationInvitationActionState
    >(ReceivedAssociationInvitationActionNotifier.new);

class ReceivedAssociationInvitationActionNotifier
    extends Notifier<ReceivedAssociationInvitationActionState> {
  @override
  ReceivedAssociationInvitationActionState build() {
    return const ReceivedAssociationInvitationActionState();
  }

  Future<ReceivedAssociationInvitationActionResult?> accept({
    required String invitationId,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = ReceivedAssociationInvitationActionState(
      status: ReceivedAssociationInvitationActionStatus.submitting,
      actionType: ReceivedAssociationInvitationActionType.accept,
      invitationId: invitationId,
    );

    try {
      final ReceivedAssociationInvitationsData initialData =
          await _loadCurrentData();

      _validateData(initialData);

      final ReceivedAssociationInvitation? initialInvitation = initialData
          .invitationById(invitationId);

      if (initialInvitation == null) {
        throw const ReceivedAssociationInvitationActionFailure.invitationNotFound();
      }

      _validatePendingInvitation(initialInvitation);

      if (initialInvitation.alreadyMember) {
        throw const ReceivedAssociationInvitationActionFailure.alreadyMember();
      }

      if (initialInvitation.requestedShares >
          initialInvitation.availableShares) {
        throw const ReceivedAssociationInvitationActionFailure.insufficientCapacity();
      }

      // Simulated backend request.
      //
      // Future endpoint:
      // PATCH /api/association-invitations/:invitationId/accept
      //
      // The real backend must revalidate the latest invitation state,
      // membership state, Jam3ete lifecycle, and available capacity
      // inside one transaction.
      await Future<void>.delayed(const Duration(milliseconds: 500));

      final ReceivedAssociationInvitationsData latestData =
          await _loadCurrentData();

      _validateData(latestData);

      final ReceivedAssociationInvitation? latestInvitation = latestData
          .invitationById(invitationId);

      if (latestInvitation == null) {
        throw const ReceivedAssociationInvitationActionFailure.invitationNotFound();
      }

      _validatePendingInvitation(latestInvitation);

      if (latestInvitation.alreadyMember) {
        throw const ReceivedAssociationInvitationActionFailure.alreadyMember();
      }

      if (latestInvitation.requestedShares > latestInvitation.availableShares) {
        throw const ReceivedAssociationInvitationActionFailure.insufficientCapacity();
      }

      final int updatedFilledShares =
          latestInvitation.filledShares + latestInvitation.requestedShares;

      final int updatedAvailableShares =
          latestInvitation.availableShares - latestInvitation.requestedShares;

      final ReceivedAssociationInvitation acceptedInvitation = latestInvitation
          .copyWith(
            status: ReceivedAssociationInvitationStatus.accepted,
            alreadyMember: true,
            filledShares: updatedFilledShares,
            availableShares: updatedAvailableShares,
          );

      final ReceivedAssociationInvitationsData updatedData = _replaceInvitation(
        data: latestData,
        invitation: acceptedInvitation,
      );

      _validateData(updatedData);

      ref
          .read(receivedAssociationInvitationsStoreProvider.notifier)
          .save(updatedData);

      final ReceivedAssociationInvitationActionResult result =
          ReceivedAssociationInvitationActionResult(
            invitationId: acceptedInvitation.invitationId,
            associationId: acceptedInvitation.associationId,
            associationName: acceptedInvitation.associationName,
            requestedShares: acceptedInvitation.requestedShares,
            actionType: ReceivedAssociationInvitationActionType.accept,
            status: ReceivedAssociationInvitationStatus.accepted,
            membershipId:
                'membership-${acceptedInvitation.associationId}-current-user',
          );

      state = ReceivedAssociationInvitationActionState(
        status: ReceivedAssociationInvitationActionStatus.success,
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        result: result,
      );

      return result;
    } on ReceivedAssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        failure: error,
      );

      return null;
    } on ReceivedAssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return null;
    } catch (_) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        failure: const ReceivedAssociationInvitationActionFailure.unknown(),
      );

      return null;
    }
  }

  Future<ReceivedAssociationInvitationActionResult?> decline({
    required String invitationId,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = ReceivedAssociationInvitationActionState(
      status: ReceivedAssociationInvitationActionStatus.submitting,
      actionType: ReceivedAssociationInvitationActionType.decline,
      invitationId: invitationId,
    );

    try {
      final ReceivedAssociationInvitationsData initialData =
          await _loadCurrentData();

      _validateData(initialData);

      final ReceivedAssociationInvitation? initialInvitation = initialData
          .invitationById(invitationId);

      if (initialInvitation == null) {
        throw const ReceivedAssociationInvitationActionFailure.invitationNotFound();
      }

      _validatePendingInvitation(initialInvitation);

      if (initialInvitation.alreadyMember) {
        throw const ReceivedAssociationInvitationActionFailure.alreadyMember();
      }

      // Simulated backend request.
      //
      // Future endpoint:
      // PATCH /api/association-invitations/:invitationId/decline
      await Future<void>.delayed(const Duration(milliseconds: 450));

      final ReceivedAssociationInvitationsData latestData =
          await _loadCurrentData();

      _validateData(latestData);

      final ReceivedAssociationInvitation? latestInvitation = latestData
          .invitationById(invitationId);

      if (latestInvitation == null) {
        throw const ReceivedAssociationInvitationActionFailure.invitationNotFound();
      }

      _validatePendingInvitation(latestInvitation);

      if (latestInvitation.alreadyMember) {
        throw const ReceivedAssociationInvitationActionFailure.alreadyMember();
      }

      final ReceivedAssociationInvitation declinedInvitation = latestInvitation
          .copyWith(status: ReceivedAssociationInvitationStatus.declined);

      final ReceivedAssociationInvitationsData updatedData = _replaceInvitation(
        data: latestData,
        invitation: declinedInvitation,
      );

      _validateData(updatedData);

      ref
          .read(receivedAssociationInvitationsStoreProvider.notifier)
          .save(updatedData);

      final ReceivedAssociationInvitationActionResult result =
          ReceivedAssociationInvitationActionResult(
            invitationId: declinedInvitation.invitationId,
            associationId: declinedInvitation.associationId,
            associationName: declinedInvitation.associationName,
            requestedShares: declinedInvitation.requestedShares,
            actionType: ReceivedAssociationInvitationActionType.decline,
            status: ReceivedAssociationInvitationStatus.declined,
          );

      state = ReceivedAssociationInvitationActionState(
        status: ReceivedAssociationInvitationActionStatus.success,
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        result: result,
      );

      return result;
    } on ReceivedAssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        failure: error,
      );

      return null;
    } on ReceivedAssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return null;
    } catch (_) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        failure: const ReceivedAssociationInvitationActionFailure.unknown(),
      );

      return null;
    }
  }

  Future<ReceivedAssociationInvitationsData> _loadCurrentData() async {
    final ReceivedAssociationInvitationsData? storedData = ref.read(
      receivedAssociationInvitationsStoreProvider,
    );

    if (storedData != null) {
      return _normalizeExpiredInvitations(storedData);
    }

    return ref.read(receivedAssociationInvitationsProvider.future);
  }

  void _validateData(ReceivedAssociationInvitationsData data) {
    if (data.hasInconsistentData) {
      throw const ReceivedAssociationInvitationActionFailure.conflict();
    }
  }

  void _validatePendingInvitation(ReceivedAssociationInvitation invitation) {
    if (invitation.isExpired) {
      throw const ReceivedAssociationInvitationActionFailure.invitationExpired();
    }

    if (!invitation.isPending) {
      throw const ReceivedAssociationInvitationActionFailure.invitationAlreadyProcessed();
    }
  }

  void _setFailure({
    required ReceivedAssociationInvitationActionType actionType,
    required String invitationId,
    required ReceivedAssociationInvitationActionFailure failure,
  }) {
    state = ReceivedAssociationInvitationActionState(
      status: ReceivedAssociationInvitationActionStatus.failure,
      actionType: actionType,
      invitationId: invitationId,
      failure: failure,
    );
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    state = const ReceivedAssociationInvitationActionState();
  }

  void reset() {
    state = const ReceivedAssociationInvitationActionState();
  }
}

ReceivedAssociationInvitationsData _replaceInvitation({
  required ReceivedAssociationInvitationsData data,
  required ReceivedAssociationInvitation invitation,
}) {
  final List<ReceivedAssociationInvitation> updatedInvitations = data
      .invitations
      .map((ReceivedAssociationInvitation current) {
        if (current.invitationId != invitation.invitationId) {
          return current;
        }

        return invitation;
      })
      .toList(growable: false);

  return data.copyWith(
    invitations: List<ReceivedAssociationInvitation>.unmodifiable(
      updatedInvitations,
    ),
  );
}

ReceivedAssociationInvitationsData _normalizeExpiredInvitations(
  ReceivedAssociationInvitationsData data,
) {
  bool changed = false;

  final List<ReceivedAssociationInvitation> normalizedInvitations = data
      .invitations
      .map((ReceivedAssociationInvitation invitation) {
        if (invitation.status == ReceivedAssociationInvitationStatus.pending &&
            invitation.hasExpiredByDate) {
          changed = true;

          return invitation.copyWith(
            status: ReceivedAssociationInvitationStatus.expired,
          );
        }

        return invitation;
      })
      .toList(growable: false);

  if (!changed) {
    return data;
  }

  return data.copyWith(
    invitations: List<ReceivedAssociationInvitation>.unmodifiable(
      normalizedInvitations,
    ),
  );
}

ReceivedAssociationInvitationActionFailure _mapLoadFailureToActionFailure(
  ReceivedAssociationInvitationsFailure failure,
) {
  return switch (failure.type) {
    ReceivedAssociationInvitationsFailureType.authenticationRequired =>
      const ReceivedAssociationInvitationActionFailure.unavailable(),

    ReceivedAssociationInvitationsFailureType.inconsistentData =>
      const ReceivedAssociationInvitationActionFailure.conflict(),

    ReceivedAssociationInvitationsFailureType.unavailable =>
      const ReceivedAssociationInvitationActionFailure.unavailable(),

    ReceivedAssociationInvitationsFailureType.unknown =>
      const ReceivedAssociationInvitationActionFailure.unknown(),
  };
}

Future<ReceivedAssociationInvitationsData>
_mockLoadReceivedAssociationInvitations() async {
  await Future<void>.delayed(const Duration(milliseconds: 450));

  final DateTime now = DateTime.now();

  final ReceivedAssociationInvitationsData data =
      ReceivedAssociationInvitationsData(
        invitations: <ReceivedAssociationInvitation>[
          ReceivedAssociationInvitation(
            invitationId: 'invitation-001',
            associationId: 'invitation-association-001',
            displayId: 'DR-4812',
            associationName: 'Friends Planning Circle',
            inviterName: 'Dana Mahmoud',
            inviterInitials: 'DM',
            requestedShares: 2,
            monthlyContribution: 80,
            totalShares: 10,
            filledShares: 5,
            availableShares: 5,
            plannedStartDate: _futureMonth(now, 3),
            sentAt: now.subtract(const Duration(days: 2)),
            expiresAt: now.add(const Duration(days: 5)),
            status: ReceivedAssociationInvitationStatus.pending,
            alreadyMember: false,
          ),
          ReceivedAssociationInvitation(
            invitationId: 'invitation-history-accepted-001',
            associationId: 'history-association-accepted-001',
            displayId: 'DR-2714',
            associationName: 'Future Goals Circle',
            inviterName: 'Lina Haddad',
            inviterInitials: 'LH',
            requestedShares: 1,
            monthlyContribution: 100,
            totalShares: 10,
            filledShares: 8,
            availableShares: 2,
            plannedStartDate: _futureMonth(now, 2),
            sentAt: now.subtract(const Duration(days: 18)),
            expiresAt: now.subtract(const Duration(days: 11)),
            status: ReceivedAssociationInvitationStatus.accepted,
            alreadyMember: true,
          ),
          ReceivedAssociationInvitation(
            invitationId: 'invitation-history-declined-001',
            associationId: 'history-association-declined-001',
            displayId: 'DR-6359',
            associationName: 'Study Savings Circle',
            inviterName: 'Omar Khalil',
            inviterInitials: 'OK',
            requestedShares: 1,
            monthlyContribution: 60,
            totalShares: 8,
            filledShares: 4,
            availableShares: 4,
            plannedStartDate: _futureMonth(now, 4),
            sentAt: now.subtract(const Duration(days: 14)),
            expiresAt: now.subtract(const Duration(days: 7)),
            status: ReceivedAssociationInvitationStatus.declined,
            alreadyMember: false,
          ),
          ReceivedAssociationInvitation(
            invitationId: 'invitation-history-cancelled-001',
            associationId: 'history-association-cancelled-001',
            displayId: 'DR-7426',
            associationName: 'Community Friends',
            inviterName: 'Sara Nasser',
            inviterInitials: 'SN',
            requestedShares: 2,
            monthlyContribution: 90,
            totalShares: 10,
            filledShares: 6,
            availableShares: 4,
            plannedStartDate: _futureMonth(now, 3),
            sentAt: now.subtract(const Duration(days: 11)),
            expiresAt: now.subtract(const Duration(days: 4)),
            status: ReceivedAssociationInvitationStatus.cancelled,
            alreadyMember: false,
          ),
          ReceivedAssociationInvitation(
            invitationId: 'invitation-history-expired-001',
            associationId: 'history-association-expired-001',
            displayId: 'DR-8531',
            associationName: 'Weekend Planning Circle',
            inviterName: 'Yousef Ahmad',
            inviterInitials: 'YA',
            requestedShares: 1,
            monthlyContribution: 75,
            totalShares: 6,
            filledShares: 3,
            availableShares: 3,
            plannedStartDate: _futureMonth(now, 5),
            sentAt: now.subtract(const Duration(days: 10)),
            expiresAt: now.subtract(const Duration(days: 3)),
            status: ReceivedAssociationInvitationStatus.expired,
            alreadyMember: false,
          ),
        ],
      );

  if (data.hasInconsistentData) {
    throw const ReceivedAssociationInvitationsFailure.inconsistentData();
  }

  return data;
}

DateTime _futureMonth(DateTime now, int monthsAhead) {
  return DateTime(now.year, now.month + monthsAhead, 1);
}
