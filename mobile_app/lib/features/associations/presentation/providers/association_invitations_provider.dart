
import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationInvitationsLoader =
    Future<AssociationInvitationsData> Function({
      required AssociationManagementData management,
    });

final associationInvitationsLoaderProvider =
    Provider<AssociationInvitationsLoader>((ref) {
      return _mockLoadAssociationInvitations;
    });

final associationInvitationsStoreProvider =
    NotifierProvider<
      AssociationInvitationsStoreNotifier,
      Map<String, AssociationInvitationsData>
    >(AssociationInvitationsStoreNotifier.new);

class AssociationInvitationsStoreNotifier
    extends Notifier<Map<String, AssociationInvitationsData>> {
  @override
  Map<String, AssociationInvitationsData> build() {
    return <String, AssociationInvitationsData>{};
  }

  void save(AssociationInvitationsData data) {
    state = <String, AssociationInvitationsData>{
      ...state,
      data.associationId: data,
    };
  }

  void remove(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    final Map<String, AssociationInvitationsData> updated =
        Map<String, AssociationInvitationsData>.of(state)
          ..remove(associationId);

    state = updated;
  }

  void clear() {
    state = <String, AssociationInvitationsData>{};
  }
}

final associationInvitationsProvider = FutureProvider.autoDispose
    .family<AssociationInvitationsData, String>((
      ref,
      String associationId,
    ) async {
      final AssociationManagementData management;

      try {
        management = await ref.watch(
          associationManagementProvider(associationId).future,
        );
      } on AssociationManagementLoadFailure catch (error) {
        throw _mapManagementFailure(error);
      } catch (_) {
        throw const AssociationInvitationsFailure.unknown();
      }

      if (!management.permissions.canOpenInvitations) {
        throw const AssociationInvitationsFailure.permissionDenied();
      }

      final AssociationInvitationsData? storedData = ref.watch(
        associationInvitationsStoreProvider.select((
          Map<String, AssociationInvitationsData> values,
        ) {
          return values[associationId];
        }),
      );

      AssociationInvitationsData data;

      if (storedData != null) {
        data = _synchronizeWithManagement(
          currentData: storedData,
          management: management,
        );
      } else {
        final AssociationInvitationsLoader loader = ref.watch(
          associationInvitationsLoaderProvider,
        );

        data = await loader(management: management);
      }

      if (data.hasInconsistentData) {
        throw const AssociationInvitationsFailure.inconsistentData();
      }

      return data;
    }, retry: (int retryCount, Object error) => null);

final associationInvitationActionProvider =
    NotifierProvider<
      AssociationInvitationActionNotifier,
      AssociationInvitationActionState
    >(AssociationInvitationActionNotifier.new);

class AssociationInvitationActionNotifier
    extends Notifier<AssociationInvitationActionState> {
  @override
  AssociationInvitationActionState build() {
    return const AssociationInvitationActionState();
  }

  Future<AssociationInvitationActionResult?> send({
    required String associationId,
    required String username,
    required int requestedShares,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = const AssociationInvitationActionState(
      status: AssociationInvitationActionStatus.submitting,
      actionType: AssociationInvitationActionType.send,
    );

    try {
      final String normalizedUsername =
          username.trim().toLowerCase();

      if (!_isValidUsername(normalizedUsername)) {
        throw const AssociationInvitationActionFailure
            .invalidUsername();
      }

      if (requestedShares <= 0) {
        throw const AssociationInvitationActionFailure
            .invalidShareCount();
      }

      final AssociationInvitationsData currentInvitations =
          await _loadCurrentInvitations(associationId);

      _validateSendAccess(currentInvitations);

      if (currentInvitations.hasPendingInvitationForUsername(
        normalizedUsername,
      )) {
        throw const AssociationInvitationActionFailure
            .duplicatePendingInvitation();
      }

      final AssociationMembersData currentMembers =
          await _loadCurrentMembers(associationId);

      if (requestedShares > currentInvitations.availableShares ||
          requestedShares > currentMembers.availableShares) {
        throw const AssociationInvitationActionFailure
            .insufficientCapacity();
      }

      final _MockInvitationCandidate candidate =
          _resolveCandidate(normalizedUsername);

      final String candidateMemberId =
          'member-${candidate.userId}';

      final bool alreadyMember = currentMembers.members.any((
        AssociationMemberSummary member,
      ) {
        return member.memberId == candidateMemberId;
      });

      if (alreadyMember) {
        throw const AssociationInvitationActionFailure
            .memberAlreadyExists();
      }

      final String invitationId =
          'invitation-${candidate.userId}-${DateTime.now().microsecondsSinceEpoch}';

      final AssociationInvitationSummary newInvitation =
          AssociationInvitationSummary(
            invitationId: invitationId,
            userId: candidate.userId,
            username: normalizedUsername,
            fullName: candidate.fullName,
            initials: candidate.initials,
            requestedShares: requestedShares,
            sentAt: DateTime.now(),
            status: AssociationInvitationStatus.pending,
          );

      final AssociationInvitationsData updatedData =
          currentInvitations.copyWith(
            invitations:
                List<AssociationInvitationSummary>.unmodifiable(
                  <AssociationInvitationSummary>[
                    newInvitation,
                    ...currentInvitations.invitations,
                  ],
                ),
          );

      if (updatedData.hasInconsistentData) {
        throw const AssociationInvitationActionFailure.conflict();
      }

      await Future<void>.delayed(
        const Duration(milliseconds: 500),
      );

      ref
          .read(associationInvitationsStoreProvider.notifier)
          .save(updatedData);

      final AssociationInvitationActionResult result =
          AssociationInvitationActionResult(
            associationId: associationId,
            invitationId: invitationId,
            actionType: AssociationInvitationActionType.send,
            username: normalizedUsername,
            fullName: candidate.fullName,
            requestedShares: requestedShares,
          );

      state = AssociationInvitationActionState(
        status: AssociationInvitationActionStatus.success,
        actionType: AssociationInvitationActionType.send,
        invitationId: invitationId,
        result: result,
      );

      return result;
    } on AssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: error,
      );

      return null;
    } on AssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return null;
    } on AssociationMembersFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: _mapMembersFailureToActionFailure(error),
      );

      return null;
    } catch (_) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: const AssociationInvitationActionFailure.unknown(),
      );

      return null;
    }
  }

  Future<AssociationInvitationActionResult?> cancel({
    required String associationId,
    required String invitationId,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = AssociationInvitationActionState(
      status: AssociationInvitationActionStatus.submitting,
      actionType: AssociationInvitationActionType.cancel,
      invitationId: invitationId,
    );

    try {
      final AssociationInvitationsData currentData =
          await _loadCurrentInvitations(associationId);

      _validateCancelAccess(currentData);

      final AssociationInvitationSummary? invitation =
          currentData.invitationById(invitationId);

      if (invitation == null) {
        throw const AssociationInvitationActionFailure.notFound();
      }

      if (!invitation.isPending) {
        throw const AssociationInvitationActionFailure.conflict();
      }

      final List<AssociationInvitationSummary> updatedInvitations =
          currentData.invitations.map((
            AssociationInvitationSummary item,
          ) {
            if (item.invitationId != invitationId) {
              return item;
            }

            return item.copyWith(
              status: AssociationInvitationStatus.cancelled,
            );
          }).toList(growable: false);

      final AssociationInvitationsData updatedData =
          currentData.copyWith(
            invitations:
                List<AssociationInvitationSummary>.unmodifiable(
                  updatedInvitations,
                ),
          );

      if (updatedData.hasInconsistentData) {
        throw const AssociationInvitationActionFailure.conflict();
      }

      await Future<void>.delayed(
        const Duration(milliseconds: 450),
      );

      ref
          .read(associationInvitationsStoreProvider.notifier)
          .save(updatedData);

      final AssociationInvitationActionResult result =
          AssociationInvitationActionResult(
            associationId: associationId,
            invitationId: invitationId,
            actionType: AssociationInvitationActionType.cancel,
            username: invitation.username,
            fullName: invitation.fullName,
            requestedShares: invitation.requestedShares,
          );

      state = AssociationInvitationActionState(
        status: AssociationInvitationActionStatus.success,
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        result: result,
      );

      return result;
    } on AssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        failure: error,
      );

      return null;
    } on AssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return null;
    } catch (_) {
      _setFailure(
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        failure: const AssociationInvitationActionFailure.unknown(),
      );

      return null;
    }
  }

  Future<AssociationInvitationsData> _loadCurrentInvitations(
    String associationId,
  ) async {
    final AssociationInvitationsData? storedData = ref.read(
      associationInvitationsStoreProvider,
    )[associationId];

    if (storedData != null) {
      return storedData;
    }

    return ref.read(
      associationInvitationsProvider(associationId).future,
    );
  }

  Future<AssociationMembersData> _loadCurrentMembers(
    String associationId,
  ) async {
    final AssociationMembersData? storedData = ref.read(
      associationMembersStoreProvider,
    )[associationId];

    if (storedData != null) {
      return storedData;
    }

    return ref.read(
      associationMembersProvider(associationId).future,
    );
  }

  void _validateSendAccess(
    AssociationInvitationsData data,
  ) {
    if (data.hasInconsistentData) {
      throw const AssociationInvitationActionFailure.conflict();
    }

    if (!data.permissions.canOpenInvitations) {
      throw const AssociationInvitationActionFailure.forbidden();
    }

    if (!data.lifecycleAllowsNewInvitations) {
      throw const AssociationInvitationActionFailure
          .lifecycleReadOnly();
    }

    if (data.availableShares <= 0) {
      throw const AssociationInvitationActionFailure
          .insufficientCapacity();
    }
  }

  void _validateCancelAccess(
    AssociationInvitationsData data,
  ) {
    if (data.hasInconsistentData) {
      throw const AssociationInvitationActionFailure.conflict();
    }

    if (!data.permissions.canOpenInvitations) {
      throw const AssociationInvitationActionFailure.forbidden();
    }

    if (!data.lifecycleAllowsNewInvitations) {
      throw const AssociationInvitationActionFailure
          .lifecycleReadOnly();
    }
  }

  void _setFailure({
    required AssociationInvitationActionType actionType,
    required AssociationInvitationActionFailure failure,
    String? invitationId,
  }) {
    state = AssociationInvitationActionState(
      status: AssociationInvitationActionStatus.failure,
      actionType: actionType,
      invitationId: invitationId,
      failure: failure,
    );
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    state = const AssociationInvitationActionState();
  }

  void reset() {
    state = const AssociationInvitationActionState();
  }
}

Future<AssociationInvitationsData> _mockLoadAssociationInvitations({
  required AssociationManagementData management,
}) async {
  await Future<void>.delayed(
    const Duration(milliseconds: 450),
  );

  final AssociationInvitationsPermissions permissions =
      AssociationInvitationsPermissions(
        canManage: management.permissions.canManage,
        canInviteMembers: management.permissions.canInviteMembers,
      );

  final AssociationPrivateInvitationAccess? privateAccess =
      management.isPrivate
      ? AssociationPrivateInvitationAccess(
          joinCode: _mockJoinCode(management.associationId),
          canCopyCode:
              management.privateAccess?.joinCodeAvailable ?? false,
          canShareCode:
              management.privateAccess?.canSharePrivateInvitation ??
              false,
        )
      : null;

  if (management.associationId != 'owner-association-001') {
    final AssociationInvitationsData data =
        AssociationInvitationsData(
          associationId: management.associationId,
          displayId: management.displayId,
          name: management.name,
          visibility: management.visibility,
          status: management.status,
          totalShares: management.totalShares,
          filledShares: management.filledShares,
          availableShares: management.availableShares,
          permissions: permissions,
          privateAccess: privateAccess,
          invitations: const <AssociationInvitationSummary>[],
        );

    if (data.hasInconsistentData) {
      throw const AssociationInvitationsFailure.inconsistentData();
    }

    return data;
  }

  final DateTime now = DateTime.now();

  final AssociationInvitationsData data =
      AssociationInvitationsData(
        associationId: management.associationId,
        displayId: management.displayId,
        name: management.name,
        visibility: management.visibility,
        status: management.status,
        totalShares: management.totalShares,
        filledShares: management.filledShares,
        availableShares: management.availableShares,
        permissions: permissions,
        privateAccess: privateAccess,
        invitations: <AssociationInvitationSummary>[
          AssociationInvitationSummary(
            invitationId: 'invitation-maya-001',
            userId: 'maya-001',
            username: 'maya.khalil',
            fullName: 'Maya Khalil',
            initials: 'MK',
            requestedShares: 1,
            sentAt: now.subtract(const Duration(days: 2)),
            status: AssociationInvitationStatus.pending,
          ),
          AssociationInvitationSummary(
            invitationId: 'invitation-ali-001',
            userId: 'ali-001',
            username: 'ali.nasser',
            fullName: 'Ali Nasser',
            initials: 'AN',
            requestedShares: 1,
            sentAt: now.subtract(const Duration(days: 6)),
            status: AssociationInvitationStatus.accepted,
          ),
          AssociationInvitationSummary(
            invitationId: 'invitation-sara-001',
            userId: 'sara-001',
            username: 'sara.odeh',
            fullName: 'Sara Odeh',
            initials: 'SO',
            requestedShares: 2,
            sentAt: now.subtract(const Duration(days: 9)),
            status: AssociationInvitationStatus.declined,
          ),
        ],
      );

  if (data.hasInconsistentData) {
    throw const AssociationInvitationsFailure.inconsistentData();
  }

  return data;
}

AssociationInvitationsData _synchronizeWithManagement({
  required AssociationInvitationsData currentData,
  required AssociationManagementData management,
}) {
  final AssociationPrivateInvitationAccess? privateAccess;

  if (!management.isPrivate) {
    privateAccess = null;
  } else {
    privateAccess =
        currentData.privateAccess ??
        AssociationPrivateInvitationAccess(
          joinCode: _mockJoinCode(management.associationId),
          canCopyCode:
              management.privateAccess?.joinCodeAvailable ?? false,
          canShareCode:
              management.privateAccess?.canSharePrivateInvitation ??
              false,
        );
  }

  return currentData.copyWith(
    displayId: management.displayId,
    name: management.name,
    visibility: management.visibility,
    status: management.status,
    totalShares: management.totalShares,
    filledShares: management.filledShares,
    availableShares: management.availableShares,
    permissions: AssociationInvitationsPermissions(
      canManage: management.permissions.canManage,
      canInviteMembers: management.permissions.canInviteMembers,
    ),
    privateAccess: privateAccess,
    clearPrivateAccess: !management.isPrivate,
  );
}

AssociationInvitationsFailure _mapManagementFailure(
  AssociationManagementLoadFailure failure,
) {
  return switch (failure.type) {
    AssociationManagementFailureType.notFound =>
      const AssociationInvitationsFailure.notFound(),

    AssociationManagementFailureType.permissionDenied =>
      const AssociationInvitationsFailure.permissionDenied(),

    AssociationManagementFailureType.managementDisabled =>
      const AssociationInvitationsFailure.managementDisabled(),

    AssociationManagementFailureType.unavailable =>
      const AssociationInvitationsFailure.unavailable(),

    AssociationManagementFailureType.unknown =>
      const AssociationInvitationsFailure.unknown(),
  };
}

AssociationInvitationActionFailure
_mapLoadFailureToActionFailure(
  AssociationInvitationsFailure failure,
) {
  return switch (failure.type) {
    AssociationInvitationsFailureType.permissionDenied ||
    AssociationInvitationsFailureType.managementDisabled =>
      const AssociationInvitationActionFailure.forbidden(),

    AssociationInvitationsFailureType.notFound =>
      const AssociationInvitationActionFailure.notFound(),

    AssociationInvitationsFailureType.inconsistentData =>
      const AssociationInvitationActionFailure.conflict(),

    AssociationInvitationsFailureType.unavailable =>
      const AssociationInvitationActionFailure.unavailable(),

    AssociationInvitationsFailureType.unknown =>
      const AssociationInvitationActionFailure.unknown(),
  };
}

AssociationInvitationActionFailure
_mapMembersFailureToActionFailure(
  AssociationMembersFailure failure,
) {
  return switch (failure.type) {
    AssociationMembersFailureType.permissionDenied ||
    AssociationMembersFailureType.managementDisabled =>
      const AssociationInvitationActionFailure.forbidden(),

    AssociationMembersFailureType.notFound =>
      const AssociationInvitationActionFailure.notFound(),

    AssociationMembersFailureType.inconsistentData =>
      const AssociationInvitationActionFailure.conflict(),

    AssociationMembersFailureType.unavailable =>
      const AssociationInvitationActionFailure.unavailable(),

    AssociationMembersFailureType.unknown =>
      const AssociationInvitationActionFailure.unknown(),
  };
}

bool _isValidUsername(String username) {
  return RegExp(
    r'^[a-z0-9][a-z0-9._-]{2,29}$',
  ).hasMatch(username);
}

_MockInvitationCandidate _resolveCandidate(
  String username,
) {
  final _MockInvitationCandidate? known =
      _knownCandidates[username];

  if (known != null) {
    return known;
  }

  final List<String> nameParts = username
      .split(RegExp(r'[._-]+'))
      .where((String value) => value.trim().isNotEmpty)
      .toList(growable: false);

  final String fullName = nameParts
      .map(_capitalize)
      .join(' ');

  final String initials;

  if (nameParts.length >= 2) {
    initials =
        '${nameParts.first[0]}${nameParts.last[0]}'
            .toUpperCase();
  } else if (fullName.length >= 2) {
    initials = fullName.substring(0, 2).toUpperCase();
  } else {
    initials = fullName.toUpperCase();
  }

  final String userId = username
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  return _MockInvitationCandidate(
    userId: userId,
    fullName: fullName,
    initials: initials,
  );
}

String _capitalize(String value) {
  if (value.isEmpty) {
    return value;
  }

  if (value.length == 1) {
    return value.toUpperCase();
  }

  return '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
}

String _mockJoinCode(String associationId) {
  const String alphabet =
      'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  int value = 17;

  for (final int unit in associationId.codeUnits) {
    value = ((value * 31) + unit) & 0x7fffffff;
  }

  final StringBuffer code = StringBuffer();

  for (int index = 0; index < 4; index++) {
    code.write(
      alphabet[value % alphabet.length],
    );

    value = (value ~/ alphabet.length) + 37;
  }

  return 'DR-$code';
}

class _MockInvitationCandidate {
  const _MockInvitationCandidate({
    required this.userId,
    required this.fullName,
    required this.initials,
  });

  final String userId;
  final String fullName;
  final String initials;
}

const Map<String, _MockInvitationCandidate> _knownCandidates =
    <String, _MockInvitationCandidate>{
      'current.user': _MockInvitationCandidate(
        userId: 'owner-001',
        fullName: 'Current User',
        initials: 'CU',
      ),
      'omar.alzoubi': _MockInvitationCandidate(
        userId: 'omar-001',
        fullName: 'Omar Al-Zoubi',
        initials: 'OA',
      ),
      'rana.khalil': _MockInvitationCandidate(
        userId: 'rana-001',
        fullName: 'Rana Khalil',
        initials: 'RK',
      ),
      'sami.jaber': _MockInvitationCandidate(
        userId: 'sami-001',
        fullName: 'Sami Jaber',
        initials: 'SJ',
      ),
      'lina.haddad': _MockInvitationCandidate(
        userId: 'lina-001',
        fullName: 'Lina Haddad',
        initials: 'LH',
      ),
      'farah.nasser': _MockInvitationCandidate(
        userId: 'farah-001',
        fullName: 'Farah Nasser',
        initials: 'FN',
      ),
      'yousef.odeh': _MockInvitationCandidate(
        userId: 'yousef-001',
        fullName: 'Yousef Odeh',
        initials: 'YO',
      ),
      'ahmad.alsaadi': _MockInvitationCandidate(
        userId: 'ahmad-001',
        fullName: 'Ahmad Al-Saadi',
        initials: 'AA',
      ),
      'maya.khalil': _MockInvitationCandidate(
        userId: 'maya-001',
        fullName: 'Maya Khalil',
        initials: 'MK',
      ),
      'ali.nasser': _MockInvitationCandidate(
        userId: 'ali-001',
        fullName: 'Ali Nasser',
        initials: 'AN',
      ),
      'sara.odeh': _MockInvitationCandidate(
        userId: 'sara-001',
        fullName: 'Sara Odeh',
        initials: 'SO',
      ),
    };