import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/domain/models/association_join_requests_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/domain/models/join_by_code_models.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';

abstract interface class AssociationsRepository {
  Future<AssociationHomeData> getHome();

  Future<List<PublicAssociationSummary>> getPublicAssociations();

  Future<AssociationDetails> getAssociationDetails(String associationId);

  Future<JoinCodeValidationResult> validateJoinCode(String code);

  Future<void> submitJoinRequest({
    required String associationId,
    required int requestedShares,
    String? joinCode,
  });

  Future<void> cancelJoinRequest(String requestId);

  Future<AssociationJoinRequestsData> getManagementJoinRequests(
    String associationId,
  );

  Future<AssociationJoinRequestApprovalData> approveJoinRequest(
    String requestId,
  );

  Future<void> rejectJoinRequest(String requestId);

  Future<AssociationInvitationsData> getManagementInvitations(
    String associationId,
  );

  Future<AssociationInvitationSummary> sendInvitation({
    required String associationId,
    required String username,
    required int requestedShares,
  });

  Future<void> cancelInvitation(String invitationId);

  Future<ReceivedAssociationInvitationsData> getReceivedInvitations();

  Future<ReceivedAssociationInvitationAcceptanceData> acceptInvitation(
    String invitationId,
  );

  Future<void> declineInvitation(String invitationId);

  Future<Jam3eteCreationResult> createJam3ete(
    Jam3eteCreationDraft draft, {
    required String idempotencyKey,
  });
}

class AssociationJoinRequestApprovalData {
  const AssociationJoinRequestApprovalData({
    required this.associationId,
    required this.requestId,
    required this.memberId,
    required this.sharesCount,
  });

  final String associationId;
  final String requestId;
  final String memberId;
  final int sharesCount;
}

class ReceivedAssociationInvitationAcceptanceData {
  const ReceivedAssociationInvitationAcceptanceData({
    required this.associationId,
    required this.invitationId,
    required this.memberId,
    required this.sharesCount,
  });

  final String associationId;
  final String invitationId;
  final String memberId;
  final int sharesCount;
}

class DioAssociationsRepository implements AssociationsRepository {
  const DioAssociationsRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AssociationHomeData> getHome() async {
    final response = await _apiClient.get<AssociationHomeData>(
      'users/me/associations',
      decodeData: _decodeHome,
    );

    return response.data;
  }

  @override
  Future<List<PublicAssociationSummary>> getPublicAssociations() async {
    final response = await _apiClient.get<List<PublicAssociationSummary>>(
      'associations',
      queryParameters: <String, dynamic>{'visibility': 'PUBLIC'},
      decodeData: _decodePublicAssociations,
    );

    return response.data;
  }

  @override
  Future<AssociationDetails> getAssociationDetails(String associationId) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    final response = await _apiClient.get<AssociationDetails>(
      'associations/${Uri.encodeComponent(normalizedId)}',
      decodeData: _decodeAssociationDetails,
    );

    return response.data;
  }

  @override
  Future<JoinCodeValidationResult> validateJoinCode(String code) async {
    final String normalizedCode = JoinCodeRules.normalize(code);

    if (!JoinCodeRules.isValidFormat(normalizedCode)) {
      throw const FormatException('A valid Jam3ete join code is required.');
    }

    final response = await _apiClient.post<JoinCodeValidationResult>(
      'associations/join-codes/validate',
      data: <String, dynamic>{'code': normalizedCode},
      decodeData: _decodeJoinCodeValidation,
    );

    return response.data;
  }

  @override
  Future<void> submitJoinRequest({
    required String associationId,
    required int requestedShares,
    String? joinCode,
  }) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    if (requestedShares <= 0) {
      throw const FormatException(
        'Requested shares must be greater than zero.',
      );
    }

    final String? normalizedCode = joinCode == null
        ? null
        : JoinCodeRules.normalize(joinCode);

    final Map<String, dynamic> requestData = <String, dynamic>{
      'requestedShares': requestedShares,
    };

    if (normalizedCode != null && normalizedCode.isNotEmpty) {
      if (!JoinCodeRules.isValidFormat(normalizedCode)) {
        throw const FormatException('A valid Jam3ete join code is required.');
      }

      requestData['joinCode'] = normalizedCode;
    }

    await _apiClient.post<void>(
      'associations/${Uri.encodeComponent(normalizedId)}/join-requests',
      data: requestData,
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'join request result',
        );

        if (_requireString(json['associationId'], 'associationId') !=
                normalizedId ||
            _requireString(json['requestStatus'], 'requestStatus') !=
                'PENDING' ||
            _requireInt(json['requestedShares'], 'requestedShares') !=
                requestedShares) {
          throw const FormatException(
            'The join request response is inconsistent.',
          );
        }
      },
    );
  }

  @override
  Future<void> cancelJoinRequest(String requestId) async {
    final String normalizedId = requestId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The join request id is required.');
    }

    await _apiClient.patch<void>(
      'association-join-requests/${Uri.encodeComponent(normalizedId)}/cancel',
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'join request cancellation',
        );

        if (_requireString(json['requestId'], 'requestId') != normalizedId ||
            _requireString(json['requestStatus'], 'requestStatus') !=
                'CANCELLED') {
          throw const FormatException(
            'The join request cancellation response is inconsistent.',
          );
        }
      },
    );
  }

  @override
  Future<AssociationJoinRequestsData> getManagementJoinRequests(
    String associationId,
  ) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    final response = await _apiClient.get<AssociationJoinRequestsData>(
      'associations/${Uri.encodeComponent(normalizedId)}/management/join-requests',
      decodeData: _decodeManagementJoinRequests,
    );

    return response.data;
  }

  @override
  Future<AssociationJoinRequestApprovalData> approveJoinRequest(
    String requestId,
  ) async {
    final String normalizedId = requestId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The join request id is required.');
    }

    final response = await _apiClient.patch<AssociationJoinRequestApprovalData>(
      'association-join-requests/${Uri.encodeComponent(normalizedId)}/approve',
      decodeData: (Object? value) =>
          _decodeJoinRequestApproval(value, expectedRequestId: normalizedId),
    );

    return response.data;
  }

  @override
  Future<void> rejectJoinRequest(String requestId) async {
    final String normalizedId = requestId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The join request id is required.');
    }

    await _apiClient.patch<void>(
      'association-join-requests/${Uri.encodeComponent(normalizedId)}/reject',
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'join request rejection',
        );

        if (_requireString(json['requestId'], 'requestId') != normalizedId ||
            _requireString(json['requestStatus'], 'requestStatus') !=
                'REJECTED') {
          throw const FormatException(
            'The join request rejection response is inconsistent.',
          );
        }
      },
    );
  }

  @override
  Future<AssociationInvitationsData> getManagementInvitations(
    String associationId,
  ) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    final response = await _apiClient.get<AssociationInvitationsData>(
      'associations/${Uri.encodeComponent(normalizedId)}/management/invitations',
      decodeData: _decodeManagementInvitations,
    );

    return response.data;
  }

  @override
  Future<AssociationInvitationSummary> sendInvitation({
    required String associationId,
    required String username,
    required int requestedShares,
  }) async {
    final String normalizedId = associationId.trim();
    final String normalizedUsername = _normalizeUsername(username);

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    if (normalizedUsername.isEmpty) {
      throw const FormatException('The username is required.');
    }

    if (requestedShares <= 0) {
      throw const FormatException(
        'Requested shares must be greater than zero.',
      );
    }

    final response = await _apiClient.post<AssociationInvitationSummary>(
      'associations/${Uri.encodeComponent(normalizedId)}/management/invitations',
      data: <String, dynamic>{
        'username': normalizedUsername,
        'requestedShares': requestedShares,
      },
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'sent invitation result',
        );

        if (_requireString(json['associationId'], 'associationId') !=
            normalizedId) {
          throw const FormatException(
            'The sent invitation response is inconsistent.',
          );
        }

        return _decodeManagementInvitation(
          _requireObject(json['invitation'], 'invitation'),
        );
      },
    );

    return response.data;
  }

  @override
  Future<void> cancelInvitation(String invitationId) async {
    final String normalizedId = invitationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The invitation id is required.');
    }

    await _apiClient.patch<void>(
      'association-invitations/${Uri.encodeComponent(normalizedId)}/cancel',
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'invitation cancellation',
        );

        if (_requireString(json['invitationId'], 'invitationId') !=
                normalizedId ||
            _requireString(json['status'], 'status') != 'CANCELLED') {
          throw const FormatException(
            'The invitation cancellation response is inconsistent.',
          );
        }
      },
    );
  }

  @override
  Future<ReceivedAssociationInvitationsData> getReceivedInvitations() async {
    final response = await _apiClient.get<ReceivedAssociationInvitationsData>(
      'users/me/association-invitations',
      decodeData: _decodeReceivedInvitations,
    );

    return response.data;
  }

  @override
  Future<ReceivedAssociationInvitationAcceptanceData> acceptInvitation(
    String invitationId,
  ) async {
    final String normalizedId = invitationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The invitation id is required.');
    }

    final response = await _apiClient
        .patch<ReceivedAssociationInvitationAcceptanceData>(
          'association-invitations/${Uri.encodeComponent(normalizedId)}/accept',
          decodeData: (Object? value) => _decodeReceivedInvitationAcceptance(
            value,
            expectedInvitationId: normalizedId,
          ),
        );

    return response.data;
  }

  @override
  Future<void> declineInvitation(String invitationId) async {
    final String normalizedId = invitationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The invitation id is required.');
    }

    await _apiClient.patch<void>(
      'association-invitations/${Uri.encodeComponent(normalizedId)}/decline',
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'invitation decline result',
        );

        if (_requireString(json['invitationId'], 'invitationId') !=
                normalizedId ||
            _requireString(json['invitationStatus'], 'invitationStatus') !=
                'DECLINED') {
          throw const FormatException(
            'The invitation decline response is inconsistent.',
          );
        }
      },
    );
  }

  @override
  Future<Jam3eteCreationResult> createJam3ete(
    Jam3eteCreationDraft draft, {
    required String idempotencyKey,
  }) async {
    final String normalizedKey = idempotencyKey.trim();

    if (normalizedKey.isEmpty) {
      throw const FormatException('The idempotency key is required.');
    }

    final response = await _apiClient.post<Jam3eteCreationResult>(
      'associations',
      data: draft.toCreateRequest(),
      headers: <String, dynamic>{'Idempotency-Key': normalizedKey},
      decodeData: _decodeCreationResult,
    );

    return response.data;
  }
}

AssociationHomeData _decodeHome(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'Jam3ete home');

  final List<AssociationGroupSummary> createdGroups = _decodeHomeGroups(
    json['createdGroups'],
    'createdGroups',
  );

  final List<AssociationGroupSummary> joinedGroups = _decodeHomeGroups(
    json['joinedGroups'],
    'joinedGroups',
  );

  final List<AssociationGroupSummary> pendingGroups = _decodeHomeGroups(
    json['pendingGroups'],
    'pendingGroups',
  );

  final List<AssociationPendingAction> pendingActions =
      _requireList(json['pendingActions'], 'pendingActions')
          .map((Object? item) {
            final Map<String, dynamic> action = _requireObject(
              item,
              'pending action',
            );

            final String type = _requireString(action['type'], 'type');

            return AssociationPendingAction(
              id: _requireString(action['id'], 'id'),
              type: switch (type) {
                'INVITATION' => AssociationPendingActionType.invitation,
                'JOIN_REQUEST' => AssociationPendingActionType.joinRequest,
                _ => throw FormatException(
                  'Unsupported pending action type: $type',
                ),
              },
              title: _requireString(action['title'], 'title'),
              description: _requireString(action['description'], 'description'),
            );
          })
          .toList(growable: false);

  final Set<String> createdIds = createdGroups
      .map((AssociationGroupSummary group) => group.id)
      .toSet();

  final bool joinedContainsCreated = joinedGroups.any(
    (AssociationGroupSummary group) => createdIds.contains(group.id),
  );

  if (joinedContainsCreated) {
    throw const FormatException(
      'A Jam3ete cannot appear as both created and joined.',
    );
  }

  return AssociationHomeData(
    createdGroups: List<AssociationGroupSummary>.unmodifiable(createdGroups),
    joinedGroups: List<AssociationGroupSummary>.unmodifiable(joinedGroups),
    pendingGroups: List<AssociationGroupSummary>.unmodifiable(pendingGroups),
    pendingActions: List<AssociationPendingAction>.unmodifiable(pendingActions),
  );
}

List<AssociationGroupSummary> _decodeHomeGroups(Object? value, String label) {
  return _requireList(value, label)
      .map((Object? item) {
        final Map<String, dynamic> group = _requireObject(
          item,
          'Jam3ete group',
        );

        final String role = _requireString(group['role'], 'role');
        final String status = _requireString(group['status'], 'status');

        final int filledShares = _requireInt(
          group['filledShares'],
          'filledShares',
        );
        final int totalShares = _requireInt(
          group['totalShares'],
          'totalShares',
        );

        if (totalShares <= 0 ||
            filledShares < 0 ||
            filledShares > totalShares) {
          throw const FormatException('The Jam3ete share totals are invalid.');
        }

        final AssociationRole associationRole = switch (role) {
          'OWNER' => AssociationRole.owner,
          'MEMBER' => AssociationRole.member,
          'REQUESTER' => AssociationRole.requester,
          _ => throw FormatException('Unsupported Jam3ete role: $role'),
        };

        final AssociationStatus associationStatus = _decodeHomeStatus(status);

        return AssociationGroupSummary(
          id: _requireString(group['id'], 'id'),
          name: _requireString(group['name'], 'name'),
          role: associationRole,
          status: associationStatus,
          monthlyContribution: _requireNumber(
            group['monthlyContribution'],
            'monthlyContribution',
          ),
          startDateLabel: associationStatus == AssociationStatus.pending
              ? 'Pending approval'
              : _formatMonthYear(_requireDate(group['startDate'], 'startDate')),
          filledShares: filledShares,
          totalShares: totalShares,
          nextActionLabel: _nextHomeAction(associationRole, associationStatus),
        );
      })
      .toList(growable: false);
}

AssociationStatus _decodeHomeStatus(String value) {
  return switch (value) {
    'ACTIVE' => AssociationStatus.active,
    'OPEN_FOR_JOINING' => AssociationStatus.open,
    'FULL' => AssociationStatus.full,
    'READY_TO_START' => AssociationStatus.ready,
    'PENDING' => AssociationStatus.pending,
    'SUSPENDED' => AssociationStatus.suspended,
    _ => throw FormatException('Unsupported Jam3ete home status: $value'),
  };
}

String _nextHomeAction(AssociationRole role, AssociationStatus status) {
  if (status == AssociationStatus.pending) {
    return 'View request';
  }

  if (status == AssociationStatus.suspended) {
    return 'View group';
  }

  if (role == AssociationRole.owner) {
    return status == AssociationStatus.ready
        ? 'Review schedule'
        : 'Manage group';
  }

  return status == AssociationStatus.active || status == AssociationStatus.ready
      ? 'View schedule'
      : 'View group';
}

List<PublicAssociationSummary> _decodePublicAssociations(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'public associations',
  );

  return _requireList(json['associations'], 'associations')
      .map((Object? item) {
        final Map<String, dynamic> association = _requireObject(
          item,
          'public association',
        );

        final String visibility = _requireString(
          association['visibility'],
          'visibility',
        );

        if (visibility != 'PUBLIC') {
          throw const FormatException(
            'The public directory returned a non-public Jam3ete.',
          );
        }

        final int totalShares = _requireInt(
          association['totalShares'],
          'totalShares',
        );
        final int filledShares = _requireInt(
          association['filledShares'],
          'filledShares',
        );
        final int availableShares = _requireInt(
          association['availableShares'],
          'availableShares',
        );

        if (totalShares <= 0 ||
            filledShares < 0 ||
            filledShares > totalShares ||
            availableShares < 0 ||
            filledShares + availableShares != totalShares) {
          throw const FormatException(
            'The public Jam3ete capacity is invalid.',
          );
        }

        return PublicAssociationSummary(
          id: _requireString(association['id'], 'id'),
          name: _requireString(association['name'], 'name'),
          ownerName: _requireString(association['ownerName'], 'ownerName'),
          status: _decodePublicStatus(
            _requireString(association['status'], 'status'),
          ),
          monthlyContribution: _requireNumber(
            association['monthlyContribution'],
            'monthlyContribution',
          ),
          startDate: _requireDate(association['startDate'], 'startDate'),
          totalShares: totalShares,
          filledShares: filledShares,
          isPublic: true,
        );
      })
      .toList(growable: false);
}

PublicAssociationStatus _decodePublicStatus(String value) {
  return switch (value) {
    'OPEN_FOR_JOINING' => PublicAssociationStatus.openForJoining,
    'FULL' => PublicAssociationStatus.full,
    'READY_TO_START' => PublicAssociationStatus.ready,
    'ACTIVE' => PublicAssociationStatus.active,
    _ => throw FormatException('Unsupported public Jam3ete status: $value'),
  };
}

AssociationDetails _decodeAssociationDetails(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'association details',
  );

  final Map<String, dynamic> owner = _requireObject(json['owner'], 'owner');

  final Map<String, dynamic>? pendingRequest = _optionalObject(
    json['pendingJoinRequest'],
    'pendingJoinRequest',
  );

  final Map<String, dynamic>? invitation = _optionalObject(
    json['invitation'],
    'invitation',
  );

  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final int totalShares = _requireInt(json['totalShares'], 'totalShares');
  final int filledShares = _requireInt(json['filledShares'], 'filledShares');
  final int availableShares = _requireInt(
    json['availableShares'],
    'availableShares',
  );
  final int approvedMembers = _requireInt(
    json['approvedMembers'],
    'approvedMembers',
  );

  if (totalShares <= 0 ||
      filledShares < 0 ||
      filledShares > totalShares ||
      availableShares < 0 ||
      filledShares + availableShares != totalShares ||
      approvedMembers < 0) {
    throw const FormatException('The association details are inconsistent.');
  }

  return AssociationDetails(
    id: _requireString(json['id'], 'id'),
    name: _requireString(json['name'], 'name'),
    ownerName: _requireString(owner['fullName'], 'owner.fullName'),
    visibility: switch (_requireString(json['visibility'], 'visibility')) {
      'PUBLIC' => AssociationVisibility.public,
      'PRIVATE' => AssociationVisibility.private,
      final String other => throw FormatException(
        'Unsupported association visibility: $other',
      ),
    },
    status: _decodeLifecycleStatus(_requireString(json['status'], 'status')),
    relationship: _decodeRelationship(
      _requireString(json['relationship'], 'relationship'),
    ),
    monthlyContribution: _requireNumber(
      json['monthlyContribution'],
      'monthlyContribution',
    ),
    monthlyReceivingAmount: _requireNumber(
      json['monthlyReceivingAmount'],
      'monthlyReceivingAmount',
    ),
    totalShares: totalShares,
    filledShares: filledShares,
    approvedMembers: approvedMembers,
    durationMonths: _requireInt(json['monthlyCycles'], 'monthlyCycles'),
    startDate: _requireDate(json['startDate'], 'startDate'),
    description: _requireString(json['description'], 'description'),
    conditions: _decodeConditions(json['conditions']),
    pendingRequestId: pendingRequest == null
        ? null
        : _requireString(pendingRequest['requestId'], 'pending request id'),
    pendingRequestedShares: pendingRequest == null
        ? null
        : _requireInt(
            pendingRequest['requestedShares'],
            'pending requested shares',
          ),
    invitationId: invitation == null
        ? null
        : _requireString(invitation['invitationId'], 'invitation id'),
    requestCancellationAllowed: _requireBool(
      permissions['canCancelJoinRequest'],
      'canCancelJoinRequest',
    ),
  );
}

AssociationLifecycleStatus _decodeLifecycleStatus(String value) {
  return switch (value) {
    'DRAFT' => AssociationLifecycleStatus.draft,
    'OPEN_FOR_JOINING' => AssociationLifecycleStatus.openForJoining,
    'FULL' => AssociationLifecycleStatus.full,
    'READY_TO_START' => AssociationLifecycleStatus.readyToStart,
    'ACTIVE' => AssociationLifecycleStatus.active,
    'SUSPENDED' => AssociationLifecycleStatus.suspended,
    'CANCELLED' => AssociationLifecycleStatus.cancelled,
    'COMPLETED' => AssociationLifecycleStatus.completed,
    _ => throw FormatException('Unsupported association status: $value'),
  };
}

AssociationUserRelationship _decodeRelationship(String value) {
  return switch (value) {
    'GUEST' => AssociationUserRelationship.guest,
    'PENDING_REQUESTER' => AssociationUserRelationship.pendingRequester,
    'OWNER' => AssociationUserRelationship.owner,
    'MEMBER' => AssociationUserRelationship.member,
    'INVITED' => AssociationUserRelationship.invited,
    _ => throw FormatException('Unsupported association relationship: $value'),
  };
}

JoinCodeValidationResult _decodeJoinCodeValidation(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'join code validation',
  );

  if (_requireString(json['codeStatus'], 'codeStatus') != 'VALID') {
    throw const FormatException('The join code response is not valid.');
  }

  final int totalShares = _requireInt(json['totalShares'], 'totalShares');
  final int filledShares = _requireInt(json['filledShares'], 'filledShares');
  final int availableShares = _requireInt(
    json['availableShares'],
    'availableShares',
  );

  if (totalShares <= 0 ||
      filledShares < 0 ||
      availableShares <= 0 ||
      filledShares + availableShares != totalShares) {
    throw const FormatException('The join code capacity is inconsistent.');
  }

  return JoinCodeValidationResult.valid(
    preview: JoinCodePreview(
      associationId: _requireString(json['associationId'], 'associationId'),
      name: _requireString(json['name'], 'name'),
      ownerName: _requireString(json['ownerName'], 'ownerName'),
      monthlyContribution: _requireNumber(
        json['monthlyContribution'],
        'monthlyContribution',
      ),
      totalShares: totalShares,
      filledShares: filledShares,
      startDate: _requireDate(json['startDate'], 'startDate'),
    ),
  );
}

AssociationJoinRequestsData _decodeManagementJoinRequests(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'management join requests',
  );

  final int totalShares = _requireInt(json['totalShares'], 'totalShares');
  final int filledShares = _requireInt(json['filledShares'], 'filledShares');
  final int availableShares = _requireInt(
    json['availableShares'],
    'availableShares',
  );

  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final List<AssociationJoinRequestSummary> requests =
      _requireList(json['requests'], 'requests')
          .map((Object? item) {
            final Map<String, dynamic> request = _requireObject(
              item,
              'join request',
            );

            return AssociationJoinRequestSummary(
              requestId: _requireString(request['requestId'], 'requestId'),
              userId: _requireString(request['userId'], 'userId'),
              fullName: _requireString(request['fullName'], 'fullName'),
              initials: _requireString(request['initials'], 'initials'),
              requestedShares: _requireInt(
                request['requestedShares'],
                'requestedShares',
              ),
              requestedAt: _requireDate(request['requestedAt'], 'requestedAt'),
              source: switch (_requireString(request['source'], 'source')) {
                'PUBLIC' => AssociationJoinRequestSource.publicListing,
                'PRIVATE_CODE' => AssociationJoinRequestSource.privateCode,
                final String other => throw FormatException(
                  'Unsupported join request source: $other',
                ),
              },
              status: _decodeJoinRequestStatus(
                _requireString(request['status'], 'status'),
              ),
            );
          })
          .toList(growable: false);

  final AssociationJoinRequestsData data = AssociationJoinRequestsData(
    associationId: _requireString(json['associationId'], 'associationId'),
    displayId: _requireString(json['displayId'], 'displayId'),
    status: _decodeLifecycleStatus(_requireString(json['status'], 'status')),
    totalShares: totalShares,
    filledShares: filledShares,
    availableShares: availableShares,
    permissions: AssociationJoinRequestPermissions(
      canManage: _requireBool(permissions['canManage'], 'canManage'),
      canReviewJoinRequests: _requireBool(
        permissions['canReviewJoinRequests'],
        'canReviewJoinRequests',
      ),
    ),
    requests: List<AssociationJoinRequestSummary>.unmodifiable(requests),
  );

  if (data.hasInconsistentData) {
    throw const FormatException('The join request data is inconsistent.');
  }

  return data;
}

AssociationJoinRequestApprovalData _decodeJoinRequestApproval(
  Object? value, {
  required String expectedRequestId,
}) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'join request approval',
  );
  final Map<String, dynamic> member = _requireObject(json['member'], 'member');

  if (_requireString(json['requestId'], 'requestId') != expectedRequestId ||
      _requireString(json['requestStatus'], 'requestStatus') != 'APPROVED' ||
      _requireString(member['role'], 'member.role') != 'MEMBER') {
    throw const FormatException(
      'The join request approval response is inconsistent.',
    );
  }

  final int sharesCount = _requireInt(member['sharesCount'], 'sharesCount');

  if (sharesCount <= 0) {
    throw const FormatException('Approved member shares are invalid.');
  }

  return AssociationJoinRequestApprovalData(
    associationId: _requireString(json['associationId'], 'associationId'),
    requestId: expectedRequestId,
    memberId: _requireString(member['memberId'], 'memberId'),
    sharesCount: sharesCount,
  );
}

AssociationInvitationsData _decodeManagementInvitations(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'management invitations',
  );
  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final AssociationVisibility visibility = switch (_requireString(
    json['visibility'],
    'visibility',
  )) {
    'PUBLIC' => AssociationVisibility.public,
    'PRIVATE' => AssociationVisibility.private,
    final String other => throw FormatException(
      'Unsupported association visibility: $other',
    ),
  };

  final Map<String, dynamic>? privateAccess = _optionalObject(
    json['privateAccess'],
    'privateAccess',
  );

  final List<AssociationInvitationSummary> invitations =
      _requireList(json['invitations'], 'invitations')
          .map((Object? item) {
            return _decodeManagementInvitation(
              _requireObject(item, 'management invitation'),
            );
          })
          .toList(growable: false);

  final AssociationInvitationsData data = AssociationInvitationsData(
    associationId: _requireString(json['associationId'], 'associationId'),
    displayId: _requireString(json['displayId'], 'displayId'),
    name: _requireString(json['name'], 'name'),
    visibility: visibility,
    status: _decodeLifecycleStatus(_requireString(json['status'], 'status')),
    totalShares: _requireInt(json['totalShares'], 'totalShares'),
    filledShares: _requireInt(json['filledShares'], 'filledShares'),
    availableShares: _requireInt(json['availableShares'], 'availableShares'),
    permissions: AssociationInvitationsPermissions(
      canManage: _requireBool(permissions['canManage'], 'canManage'),
      canInviteMembers: _requireBool(
        permissions['canInviteMembers'],
        'canInviteMembers',
      ),
    ),
    privateAccess: privateAccess == null
        ? null
        : AssociationPrivateInvitationAccess(
            joinCode: _requireString(privateAccess['joinCode'], 'joinCode'),
            canCopyCode: _requireBool(
              privateAccess['canCopyCode'],
              'canCopyCode',
            ),
            canShareCode: _requireBool(
              privateAccess['canShareCode'],
              'canShareCode',
            ),
          ),
    invitations: List<AssociationInvitationSummary>.unmodifiable(invitations),
  );

  if (data.hasInconsistentData) {
    throw const FormatException('The invitation data is inconsistent.');
  }

  return data;
}

AssociationInvitationSummary _decodeManagementInvitation(
  Map<String, dynamic> invitation,
) {
  return AssociationInvitationSummary(
    invitationId: _requireString(invitation['invitationId'], 'invitationId'),
    userId: _requireString(invitation['userId'], 'userId'),
    username: _requireString(invitation['username'], 'username'),
    fullName: _requireString(invitation['fullName'], 'fullName'),
    initials: _requireString(invitation['initials'], 'initials'),
    requestedShares: _requireInt(
      invitation['requestedShares'],
      'requestedShares',
    ),
    sentAt: _requireDate(invitation['sentAt'], 'sentAt'),
    status: switch (_requireString(invitation['status'], 'status')) {
      'PENDING' => AssociationInvitationStatus.pending,
      'ACCEPTED' => AssociationInvitationStatus.accepted,
      'DECLINED' => AssociationInvitationStatus.declined,
      'CANCELLED' => AssociationInvitationStatus.cancelled,
      final String other => throw FormatException(
        'Unsupported invitation status: $other',
      ),
    },
  );
}

ReceivedAssociationInvitationsData _decodeReceivedInvitations(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'received invitations',
  );

  final List<ReceivedAssociationInvitation>
  invitations = _requireList(json['invitations'], 'invitations')
      .map((Object? item) {
        final Map<String, dynamic> invitation = _requireObject(
          item,
          'received invitation',
        );
        final Map<String, dynamic> inviter = _requireObject(
          invitation['inviter'],
          'inviter',
        );
        final Map<String, dynamic> permissions = _requireObject(
          invitation['permissions'],
          'permissions',
        );

        return ReceivedAssociationInvitation(
          invitationId: _requireString(
            invitation['invitationId'],
            'invitationId',
          ),
          associationId: _requireString(
            invitation['associationId'],
            'associationId',
          ),
          displayId: _requireString(invitation['displayId'], 'displayId'),
          associationName: _requireString(
            invitation['associationName'],
            'associationName',
          ),
          inviterName: _requireString(inviter['fullName'], 'inviter.fullName'),
          inviterInitials: _requireString(
            inviter['initials'],
            'inviter.initials',
          ),
          requestedShares: _requireInt(
            invitation['requestedShares'],
            'requestedShares',
          ),
          monthlyContribution: _requireNumber(
            invitation['monthlyContribution'],
            'monthlyContribution',
          ),
          totalShares: _requireInt(invitation['totalShares'], 'totalShares'),
          filledShares: _requireInt(invitation['filledShares'], 'filledShares'),
          availableShares: _requireInt(
            invitation['availableShares'],
            'availableShares',
          ),
          plannedStartDate: _requireDate(
            invitation['plannedStartDate'],
            'plannedStartDate',
          ),
          sentAt: _requireDate(invitation['sentAt'], 'sentAt'),
          expiresAt: _optionalDate(invitation['expiresAt'], 'expiresAt'),
          status: _decodeReceivedInvitationStatus(
            _requireString(invitation['status'], 'status'),
          ),
          alreadyMember: _requireBool(
            invitation['alreadyMember'],
            'alreadyMember',
          ),
          viewDetailsAllowed: _requireBool(
            permissions['canViewDetails'],
            'canViewDetails',
          ),
          acceptAllowed: _requireBool(permissions['canAccept'], 'canAccept'),
          declineAllowed: _requireBool(permissions['canDecline'], 'canDecline'),
        );
      })
      .toList(growable: false);

  final ReceivedAssociationInvitationsData data =
      ReceivedAssociationInvitationsData(
        invitations: List<ReceivedAssociationInvitation>.unmodifiable(
          invitations,
        ),
      );

  if (data.hasInconsistentData) {
    throw const FormatException(
      'The received invitation data is inconsistent.',
    );
  }

  return data;
}

ReceivedAssociationInvitationAcceptanceData _decodeReceivedInvitationAcceptance(
  Object? value, {
  required String expectedInvitationId,
}) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'invitation acceptance',
  );
  final Map<String, dynamic> member = _requireObject(json['member'], 'member');

  if (_requireString(json['invitationId'], 'invitationId') !=
          expectedInvitationId ||
      _requireString(json['invitationStatus'], 'invitationStatus') !=
          'ACCEPTED' ||
      _requireString(member['role'], 'member.role') != 'MEMBER') {
    throw const FormatException(
      'The invitation acceptance response is inconsistent.',
    );
  }

  final int sharesCount = _requireInt(member['sharesCount'], 'sharesCount');

  if (sharesCount <= 0) {
    throw const FormatException('Accepted invitation shares are invalid.');
  }

  return ReceivedAssociationInvitationAcceptanceData(
    associationId: _requireString(json['associationId'], 'associationId'),
    invitationId: expectedInvitationId,
    memberId: _requireString(member['memberId'], 'memberId'),
    sharesCount: sharesCount,
  );
}

AssociationJoinRequestStatus _decodeJoinRequestStatus(String value) {
  return switch (value) {
    'PENDING' => AssociationJoinRequestStatus.pending,
    'APPROVED' => AssociationJoinRequestStatus.approved,
    'REJECTED' => AssociationJoinRequestStatus.rejected,
    'CANCELLED' => AssociationJoinRequestStatus.cancelled,
    _ => throw FormatException('Unsupported join request status: $value'),
  };
}

ReceivedAssociationInvitationStatus _decodeReceivedInvitationStatus(
  String value,
) {
  return switch (value) {
    'PENDING' => ReceivedAssociationInvitationStatus.pending,
    'ACCEPTED' => ReceivedAssociationInvitationStatus.accepted,
    'DECLINED' => ReceivedAssociationInvitationStatus.declined,
    'CANCELLED' => ReceivedAssociationInvitationStatus.cancelled,
    'EXPIRED' => ReceivedAssociationInvitationStatus.expired,
    _ => throw FormatException(
      'Unsupported received invitation status: $value',
    ),
  };
}

Jam3eteCreationResult _decodeCreationResult(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'Jam3ete creation result',
  );

  final String visibility = _requireString(json['visibility'], 'visibility');
  final String status = _requireString(json['status'], 'status');

  if (status != 'OPEN_FOR_JOINING') {
    throw FormatException('Unsupported created Jam3ete status: $status');
  }

  final Map<String, dynamic>? privateAccess = _optionalObject(
    json['privateAccess'],
    'privateAccess',
  );

  final int totalShares = _requireInt(json['totalShares'], 'totalShares');
  final int monthlyCycles = _requireInt(json['monthlyCycles'], 'monthlyCycles');
  final int filledShares = _requireInt(json['filledShares'], 'filledShares');
  final int availableShares = _requireInt(
    json['availableShares'],
    'availableShares',
  );

  if (totalShares < 2 ||
      monthlyCycles != totalShares ||
      filledShares < 1 ||
      availableShares < 0 ||
      filledShares + availableShares != totalShares) {
    throw const FormatException('The created Jam3ete capacity is invalid.');
  }

  final Jam3eteCreationType type = switch (visibility) {
    'PUBLIC' => Jam3eteCreationType.publicGroup,
    'PRIVATE' => Jam3eteCreationType.privateGroup,
    _ => throw FormatException('Unsupported created visibility: $visibility'),
  };

  if (type == Jam3eteCreationType.privateGroup && privateAccess == null) {
    throw const FormatException('Private Jam3ete access data is missing.');
  }

  if (type == Jam3eteCreationType.publicGroup && privateAccess != null) {
    throw const FormatException('Public Jam3ete returned private access data.');
  }

  return Jam3eteCreationResult(
    associationId: _requireString(json['associationId'], 'associationId'),
    displayId: _requireString(json['displayId'], 'displayId'),
    name: _requireString(json['name'], 'name'),
    type: type,
    status: Jam3eteCreatedLifecycleStatus.openForJoining,
    monthlyReceivingAmount: _requireNumber(
      json['monthlyReceivingAmount'],
      'monthlyReceivingAmount',
    ),
    monthlyContributionPerShare: _requireNumber(
      json['monthlyContributionPerShare'],
      'monthlyContributionPerShare',
    ),
    totalShares: totalShares,
    monthlyCycles: monthlyCycles,
    filledShares: filledShares,
    availableShares: availableShares,
    ownerReceivingTurn: _requireInt(
      json['ownerReceivingTurn'],
      'ownerReceivingTurn',
    ),
    startDate: _requireDate(json['startDate'], 'startDate'),
    createdAt: _requireDate(json['createdAt'], 'createdAt'),
    privateAccess: privateAccess == null
        ? null
        : Jam3etePrivateAccess(
            joinCode: _requireString(privateAccess['joinCode'], 'joinCode'),
            joinCodeAvailable: _requireBool(
              privateAccess['joinCodeAvailable'],
              'joinCodeAvailable',
            ),
            invitationsAvailable: _requireBool(
              privateAccess['invitationsAvailable'],
              'invitationsAvailable',
            ),
          ),
  );
}

List<String> _decodeConditions(Object? value) {
  final String raw = _requireString(value, 'conditions');

  final List<String> conditions = raw
      .split(RegExp(r'\r?\n'))
      .map((String item) => item.trim())
      .where((String item) => item.isNotEmpty)
      .toList(growable: false);

  if (conditions.isEmpty) {
    throw const FormatException('The association conditions are empty.');
  }

  return List<String>.unmodifiable(conditions);
}

Map<String, dynamic> _requireObject(Object? value, String label) {
  if (value is! Map) {
    throw FormatException('The $label must be a JSON object.');
  }

  try {
    return Map<String, dynamic>.from(value);
  } catch (_) {
    throw FormatException('The $label must contain string keys.');
  }
}

Map<String, dynamic>? _optionalObject(Object? value, String label) {
  if (value == null) {
    return null;
  }

  return _requireObject(value, label);
}

List<Object?> _requireList(Object? value, String label) {
  if (value is! List) {
    throw FormatException('The $label must be a JSON array.');
  }

  return List<Object?>.from(value);
}

String _requireString(Object? value, String label) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('The $label must be a non-empty string.');
  }

  return value.trim();
}

int _requireInt(Object? value, String label) {
  if (value is! int) {
    throw FormatException('The $label must be an integer.');
  }

  return value;
}

double _requireNumber(Object? value, String label) {
  if (value is! num || !value.isFinite) {
    throw FormatException('The $label must be a finite number.');
  }

  return value.toDouble();
}

bool _requireBool(Object? value, String label) {
  if (value is! bool) {
    throw FormatException('The $label must be a boolean.');
  }

  return value;
}

DateTime _requireDate(Object? value, String label) {
  final String raw = _requireString(value, label);
  final DateTime? parsed = DateTime.tryParse(raw);

  if (parsed == null) {
    throw FormatException('The $label must be a valid date.');
  }

  return parsed;
}

DateTime? _optionalDate(Object? value, String label) {
  if (value == null) {
    return null;
  }

  return _requireDate(value, label);
}

String _normalizeUsername(String value) {
  final String trimmed = value.trim();
  final String withoutAt = trimmed.startsWith('@')
      ? trimmed.substring(1)
      : trimmed;

  return withoutAt.trim().toLowerCase();
}

String _formatMonthYear(DateTime value) {
  const List<String> months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  return '${months[value.month - 1]} ${value.year}';
}
