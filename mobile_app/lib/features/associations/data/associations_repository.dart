import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/domain/models/association_join_requests_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/association_schedule_models.dart';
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

  Future<AssociationManagementData> getManagement(String associationId);

  Future<AssociationWithdrawalResult> withdrawAssociationShares({
    required String associationId,
    required List<String> shareIds,
  });

  Future<void> cancelAssociation(String associationId);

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

  Future<AssociationMembersData> getManagementMembers(String associationId);

  Future<void> updateMemberShares({
    required String associationId,
    required String memberId,
    required int sharesCount,
  });

  Future<void> removeMember({
    required String associationId,
    required String memberId,
  });

  Future<AssociationScheduleData> getManagementSchedule(String associationId);

  Future<int> updateManagementSchedule(AssociationScheduleSaveRequest request);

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
  Future<AssociationManagementData> getManagement(String associationId) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    final response = await _apiClient.get<AssociationManagementData>(
      'associations/${Uri.encodeComponent(normalizedId)}/management',
      decodeData: _decodeAssociationManagement,
    );

    if (response.data.associationId != normalizedId) {
      throw const FormatException(
        'The management response does not match the requested association.',
      );
    }

    return response.data;
  }

  @override
  Future<AssociationWithdrawalResult> withdrawAssociationShares({
    required String associationId,
    required List<String> shareIds,
  }) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty || shareIds.isEmpty) {
      throw const FormatException(
        'An association and at least one share are required.',
      );
    }

    final List<String> normalizedShareIds = shareIds
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toList(growable: false);

    if (normalizedShareIds.length != shareIds.length) {
      throw const FormatException('The selected shares are invalid.');
    }

    final response = await _apiClient.patch<AssociationWithdrawalResult>(
      'associations/${Uri.encodeComponent(normalizedId)}/withdraw-shares',
      data: <String, dynamic>{'shareIds': normalizedShareIds},
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'association withdrawal',
        );

        if (_requireString(json['associationId'], 'associationId') !=
            normalizedId) {
          throw const FormatException(
            'The withdrawal response is inconsistent.',
          );
        }

        final int remainingShares = _requireInt(
          json['remainingShares'],
          'remainingShares',
        );

        final String membershipStatus = _requireString(
          json['membershipStatus'],
          'membershipStatus',
        );

        if (remainingShares < 0 ||
            (membershipStatus != 'ACTIVE' && membershipStatus != 'WITHDRAWN')) {
          throw const FormatException('The withdrawal response is invalid.');
        }

        return AssociationWithdrawalResult(
          remainingShares: remainingShares,
          membershipStatus: membershipStatus,
        );
      },
    );

    return response.data;
  }

  @override
  Future<void> cancelAssociation(String associationId) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    await _apiClient.patch<void>(
      'associations/${Uri.encodeComponent(normalizedId)}/cancel',
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'association cancellation',
        );

        if (_requireString(json['associationId'], 'associationId') !=
                normalizedId ||
            _requireString(json['status'], 'status') != 'CANCELLED') {
          throw const FormatException(
            'The cancellation response is inconsistent.',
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
  Future<AssociationMembersData> getManagementMembers(
    String associationId,
  ) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    final response = await _apiClient.get<AssociationMembersData>(
      'associations/${Uri.encodeComponent(normalizedId)}/management/members',
      decodeData: _decodeManagementMembers,
    );

    if (response.data.associationId != normalizedId) {
      throw const FormatException(
        'The management members response is inconsistent.',
      );
    }

    return response.data;
  }

  @override
  Future<void> updateMemberShares({
    required String associationId,
    required String memberId,
    required int sharesCount,
  }) async {
    final String normalizedAssociationId = associationId.trim();
    final String normalizedMemberId = memberId.trim();

    if (normalizedAssociationId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    if (normalizedMemberId.isEmpty) {
      throw const FormatException('The member id is required.');
    }

    if (sharesCount < 1) {
      throw const FormatException(
        'The member share count must be at least one.',
      );
    }

    await _apiClient.patch<Object?>(
      'associations/${Uri.encodeComponent(normalizedAssociationId)}'
      '/members/${Uri.encodeComponent(normalizedMemberId)}/shares',
      data: <String, dynamic>{'sharesCount': sharesCount},
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'member share update',
        );

        if (_requireString(json['associationId'], 'associationId') !=
            normalizedAssociationId) {
          throw const FormatException(
            'The member share update response is inconsistent.',
          );
        }

        final Map<String, dynamic> member = _requireObject(
          json['member'],
          'member',
        );

        if (_requireString(member['memberId'], 'memberId') !=
                normalizedMemberId ||
            _requireInt(member['sharesCount'], 'sharesCount') != sharesCount) {
          throw const FormatException(
            'The member share update response is inconsistent.',
          );
        }

        _requireInt(json['totalMembers'], 'totalMembers');
        _requireInt(json['totalShares'], 'totalShares');
        _requireInt(json['filledShares'], 'filledShares');
        _requireInt(json['availableShares'], 'availableShares');

        return json;
      },
    );
  }

  @override
  Future<void> removeMember({
    required String associationId,
    required String memberId,
  }) async {
    final String normalizedAssociationId = associationId.trim();
    final String normalizedMemberId = memberId.trim();

    if (normalizedAssociationId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    if (normalizedMemberId.isEmpty) {
      throw const FormatException('The member id is required.');
    }

    await _apiClient.delete<Object?>(
      'associations/${Uri.encodeComponent(normalizedAssociationId)}'
      '/members/${Uri.encodeComponent(normalizedMemberId)}',
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'member removal',
        );

        if (_requireString(json['associationId'], 'associationId') !=
                normalizedAssociationId ||
            _requireString(json['removedMemberId'], 'removedMemberId') !=
                normalizedMemberId) {
          throw const FormatException(
            'The member removal response is inconsistent.',
          );
        }

        _requireInt(json['releasedShares'], 'releasedShares');
        _requireList(json['releasedReceivingTurns'], 'releasedReceivingTurns');
        _requireInt(json['totalMembers'], 'totalMembers');
        _requireInt(json['totalShares'], 'totalShares');
        _requireInt(json['filledShares'], 'filledShares');
        _requireInt(json['availableShares'], 'availableShares');

        return json;
      },
    );
  }

  @override
  Future<AssociationScheduleData> getManagementSchedule(
    String associationId,
  ) async {
    final String normalizedId = associationId.trim();

    if (normalizedId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    final response = await _apiClient.get<AssociationScheduleData>(
      'associations/${Uri.encodeComponent(normalizedId)}/management/schedule',
      decodeData: _decodeManagementSchedule,
    );

    if (response.data.associationId != normalizedId) {
      throw const FormatException(
        'The management schedule response is inconsistent.',
      );
    }

    return response.data;
  }

  @override
  Future<int> updateManagementSchedule(
    AssociationScheduleSaveRequest request,
  ) async {
    final String normalizedAssociationId = request.associationId.trim();

    if (normalizedAssociationId.isEmpty) {
      throw const FormatException('The association id is required.');
    }

    if (request.version < 1 ||
        request.assignments.isEmpty ||
        request.assignments
                .map(
                  (AssociationScheduleTurnAssignmentInput assignment) =>
                      assignment.turnNumber,
                )
                .toSet()
                .length !=
            request.assignments.length) {
      throw const FormatException('The receiving schedule is invalid.');
    }

    final response = await _apiClient.put<int>(
      'associations/${Uri.encodeComponent(normalizedAssociationId)}'
      '/management/schedule',
      data: <String, dynamic>{
        'version': request.version,
        'assignments': request.assignments
            .map(
              (AssociationScheduleTurnAssignmentInput assignment) =>
                  <String, dynamic>{
                    'turnNumber': assignment.turnNumber,
                    'memberId': assignment.memberId,
                  },
            )
            .toList(growable: false),
      },
      decodeData: (Object? value) {
        final Map<String, dynamic> json = _requireObject(
          value,
          'schedule update',
        );

        if (_requireString(json['associationId'], 'associationId') !=
            normalizedAssociationId) {
          throw const FormatException(
            'The schedule update response is inconsistent.',
          );
        }

        final int version = _requireInt(json['version'], 'version');

        if (version <= request.version) {
          throw const FormatException(
            'The schedule update version is inconsistent.',
          );
        }

        return version;
      },
    );

    return response.data;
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
              associationId: _requireString(
                action['associationId'],
                'associationId',
              ),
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

AssociationMembersData _decodeManagementMembers(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'management members');

  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final List<AssociationMemberSummary> members =
      _requireList(json['members'], 'members')
          .map((Object? item) {
            final Map<String, dynamic> member = _requireObject(item, 'member');

            final Object? avatarValue = member['avatarUrl'];

            final List<int> receivingTurns =
                _requireList(member['receivingTurns'], 'receivingTurns')
                    .map((Object? turn) {
                      return _requireInt(turn, 'receivingTurn');
                    })
                    .toList(growable: false);

            final Map<String, dynamic> actionPermissions = _requireObject(
              member['permissions'],
              'member.permissions',
            );

            return AssociationMemberSummary(
              memberId: _requireString(member['memberId'], 'memberId'),
              fullName: _requireString(member['fullName'], 'fullName'),
              initials: _requireString(member['initials'], 'initials'),
              avatarUrl: avatarValue == null
                  ? null
                  : _requireString(avatarValue, 'avatarUrl'),
              role: _decodeAssociationMemberRole(
                _requireString(member['role'], 'role'),
              ),
              sharesCount: _requireInt(member['sharesCount'], 'sharesCount'),
              receivingTurns: List<int>.unmodifiable(receivingTurns),
              contributionStatus: _decodeAssociationContributionStatus(
                _requireString(
                  member['contributionStatus'],
                  'contributionStatus',
                ),
              ),
              permissions: AssociationMemberActionPermissions(
                canAdjustShares: _requireBool(
                  actionPermissions['canAdjustShares'],
                  'canAdjustShares',
                ),
                canAssignTurns: _requireBool(
                  actionPermissions['canAssignTurns'],
                  'canAssignTurns',
                ),
                canRemoveMember: _requireBool(
                  actionPermissions['canRemoveMember'],
                  'canRemoveMember',
                ),
              ),
            );
          })
          .toList(growable: false);

  final AssociationMembersData data = AssociationMembersData(
    associationId: _requireString(json['associationId'], 'associationId'),
    displayId: _requireString(json['displayId'], 'displayId'),
    status: _decodeLifecycleStatus(_requireString(json['status'], 'status')),
    totalMembers: _requireInt(json['totalMembers'], 'totalMembers'),
    totalShares: _requireInt(json['totalShares'], 'totalShares'),
    filledShares: _requireInt(json['filledShares'], 'filledShares'),
    availableShares: _requireInt(json['availableShares'], 'availableShares'),
    permissions: AssociationMembersPermissions(
      canManage: _requireBool(permissions['canManage'], 'canManage'),
      canManageMembers: _requireBool(
        permissions['canManageMembers'],
        'canManageMembers',
      ),
      canInviteMembers: _requireBool(
        permissions['canInviteMembers'],
        'canInviteMembers',
      ),
    ),
    members: List<AssociationMemberSummary>.unmodifiable(members),
  );

  if (data.hasInconsistentData) {
    throw const FormatException('The management member data is inconsistent.');
  }

  return data;
}

AssociationScheduleData _decodeManagementSchedule(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'management schedule',
  );

  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final List<AssociationScheduleMemberOption> members =
      _requireList(json['members'], 'members')
          .map((Object? item) {
            final Map<String, dynamic> member = _requireObject(
              item,
              'schedule member',
            );

            final Object? avatarValue = member['avatarUrl'];

            return AssociationScheduleMemberOption(
              memberId: _requireString(member['memberId'], 'memberId'),
              fullName: _requireString(member['fullName'], 'fullName'),
              initials: _requireString(member['initials'], 'initials'),
              avatarUrl: avatarValue == null
                  ? null
                  : _requireString(avatarValue, 'avatarUrl'),
              role: _decodeAssociationMemberRole(
                _requireString(member['role'], 'role'),
              ),
              sharesCount: _requireInt(member['sharesCount'], 'sharesCount'),
              assignedTurnsCount: _requireInt(
                member['assignedTurnsCount'],
                'assignedTurnsCount',
              ),
            );
          })
          .toList(growable: false);

  final List<AssociationScheduleTurn>
  turns = _requireList(json['turns'], 'turns')
      .map((Object? item) {
        final Map<String, dynamic> turn = _requireObject(item, 'schedule turn');

        final Object? memberIdValue = turn['memberId'];
        final Object? memberNameValue = turn['memberName'];
        final Object? memberInitialsValue = turn['memberInitials'];
        final Object? memberAvatarValue = turn['memberAvatarUrl'];
        final Object? memberRoleValue = turn['memberRole'];

        return AssociationScheduleTurn(
          turnNumber: _requireInt(turn['turnNumber'], 'turnNumber'),
          scheduledDate: _requireDate(turn['scheduledDate'], 'scheduledDate'),
          assignmentState: _decodeScheduleAssignmentState(
            _requireString(turn['assignmentState'], 'assignmentState'),
          ),
          timelineState: _decodeScheduleTimelineState(
            _requireString(turn['timelineState'], 'timelineState'),
          ),
          memberId: memberIdValue == null
              ? null
              : _requireString(memberIdValue, 'memberId'),
          memberName: memberNameValue == null
              ? null
              : _requireString(memberNameValue, 'memberName'),
          memberInitials: memberInitialsValue == null
              ? null
              : _requireString(memberInitialsValue, 'memberInitials'),
          memberAvatarUrl: memberAvatarValue == null
              ? null
              : _requireString(memberAvatarValue, 'memberAvatarUrl'),
          memberRole: memberRoleValue == null
              ? null
              : _decodeAssociationMemberRole(
                  _requireString(memberRoleValue, 'memberRole'),
                ),
        );
      })
      .toList(growable: false);

  final AssociationScheduleData data = AssociationScheduleData(
    associationId: _requireString(json['associationId'], 'associationId'),
    displayId: _requireString(json['displayId'], 'displayId'),
    status: _decodeLifecycleStatus(_requireString(json['status'], 'status')),
    totalShares: _requireInt(json['totalShares'], 'totalShares'),
    startDate: _requireDate(json['startDate'], 'startDate'),
    receivingDay: _requireInt(json['receivingDay'], 'receivingDay'),
    version: _requireInt(json['version'], 'version'),
    permissions: AssociationSchedulePermissions(
      canManage: _requireBool(permissions['canManage'], 'canManage'),
      canManageSchedule: _requireBool(
        permissions['canManageSchedule'],
        'canManageSchedule',
      ),
      canEditSchedule: _requireBool(
        permissions['canEditSchedule'],
        'canEditSchedule',
      ),
    ),
    turns: List<AssociationScheduleTurn>.unmodifiable(turns),
    members: List<AssociationScheduleMemberOption>.unmodifiable(members),
  );

  if (!data.isStructurallyConsistent) {
    throw const FormatException(
      'The management schedule data is inconsistent.',
    );
  }

  return data;
}

AssociationManagementData _decodeAssociationManagement(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'association management',
  );

  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  final Map<String, dynamic> insight = _requireObject(
    json['insight'],
    'insight',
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

  final Object? privateAccessValue = json['privateAccess'];

  final AssociationManagementPrivateAccess? privateAccess =
      privateAccessValue == null
      ? null
      : (() {
          final Map<String, dynamic> privateAccessJson = _requireObject(
            privateAccessValue,
            'privateAccess',
          );

          return AssociationManagementPrivateAccess(
            joinCodeAvailable: _requireBool(
              privateAccessJson['joinCodeAvailable'],
              'joinCodeAvailable',
            ),
            invitationsAvailable: _requireBool(
              privateAccessJson['invitationsAvailable'],
              'invitationsAvailable',
            ),
          );
        })();

  final AssociationManagementActorRole actorRole = switch (_requireString(
    json['actorRole'],
    'actorRole',
  )) {
    'OWNER' => AssociationManagementActorRole.owner,
    'MEMBER' => AssociationManagementActorRole.member,
    final String other => throw FormatException(
      'Unsupported management actor role: $other',
    ),
  };

  final Map<String, dynamic> readinessJson = _requireObject(
    json['readiness'],
    'readiness',
  );

  final Object? missingItemsValue = readinessJson['missingItems'];

  if (missingItemsValue is! List ||
      missingItemsValue.any((Object? item) => item is! String)) {
    throw const FormatException(
      'The association readiness information is invalid.',
    );
  }

  final AssociationManagementReadiness readiness =
      AssociationManagementReadiness(
        isComplete: _requireBool(
          readinessJson['isComplete'],
          'readiness.isComplete',
        ),
        sharesAssigned: _requireBool(
          readinessJson['sharesAssigned'],
          'readiness.sharesAssigned',
        ),
        membersApproved: _requireBool(
          readinessJson['membersApproved'],
          'readiness.membersApproved',
        ),
        invitationsResolved: _requireBool(
          readinessJson['invitationsResolved'],
          'readiness.invitationsResolved',
        ),
        turnsAssigned: _requireBool(
          readinessJson['turnsAssigned'],
          'readiness.turnsAssigned',
        ),
        paymentCardsReady: _requireBool(
          readinessJson['paymentCardsReady'],
          'readiness.paymentCardsReady',
        ),
        missingItems: List<String>.unmodifiable(
          missingItemsValue.cast<String>(),
        ),
      );

  final Object? ownedSharesValue = json['ownedShares'];

  if (ownedSharesValue is! List) {
    throw const FormatException('The owned shares information is invalid.');
  }

  final List<AssociationOwnedShare> ownedShares = ownedSharesValue
      .map<AssociationOwnedShare>((Object? item) {
        final Map<String, dynamic> shareJson = _requireObject(
          item,
          'owned share',
        );

        final Object? receivingTurnValue = shareJson['receivingTurnNumber'];

        if (receivingTurnValue != null && receivingTurnValue is! int) {
          throw const FormatException(
            'The owned share receiving turn is invalid.',
          );
        }

        return AssociationOwnedShare(
          shareId: _requireString(shareJson['shareId'], 'shareId'),
          shareNumber: _requireInt(shareJson['shareNumber'], 'shareNumber'),
          receivingTurnNumber: receivingTurnValue as int?,
        );
      })
      .toList(growable: false);

  final AssociationManagementInsightType insightType = switch (_requireString(
    insight['type'],
    'insight.type',
  )) {
    'NONE' => AssociationManagementInsightType.none,
    'PENDING_JOIN_REQUESTS' =>
      AssociationManagementInsightType.pendingJoinRequests,
    'AVAILABLE_SHARES' => AssociationManagementInsightType.availableShares,
    'READY_TO_START' => AssociationManagementInsightType.readyToStart,
    'READINESS_INCOMPLETE' =>
      AssociationManagementInsightType.readinessIncomplete,
    'ACTIVE_CYCLE' => AssociationManagementInsightType.activeCycle,
    final String other => throw FormatException(
      'Unsupported management insight: $other',
    ),
  };

  final Object? titleValue = insight['title'];
  final Object? messageValue = insight['message'];

  if (titleValue is! String || messageValue is! String) {
    throw const FormatException('The management insight is invalid.');
  }

  final int totalShares = _requireInt(json['totalShares'], 'totalShares');

  final int filledShares = _requireInt(json['filledShares'], 'filledShares');

  final int availableShares = _requireInt(
    json['availableShares'],
    'availableShares',
  );

  final int activeMembersCount = _requireInt(
    json['activeMembersCount'],
    'activeMembersCount',
  );

  final int pendingJoinRequestsCount = _requireInt(
    json['pendingJoinRequestsCount'],
    'pendingJoinRequestsCount',
  );

  final int receivingDay = _requireInt(json['receivingDay'], 'receivingDay');

  if (totalShares <= 0 ||
      filledShares < 0 ||
      availableShares < 0 ||
      filledShares + availableShares != totalShares ||
      activeMembersCount < 0 ||
      pendingJoinRequestsCount < 0 ||
      receivingDay < 1 ||
      receivingDay > 31) {
    throw const FormatException('The association management data is invalid.');
  }

  if (visibility == AssociationVisibility.public && privateAccess != null) {
    throw const FormatException(
      'Public association management must not expose private access.',
    );
  }

  if (insightType != AssociationManagementInsightType.none &&
      (titleValue.trim().isEmpty || messageValue.trim().isEmpty)) {
    throw const FormatException('The management insight is incomplete.');
  }

  return AssociationManagementData(
    associationId: _requireString(json['associationId'], 'associationId'),
    actorRole: actorRole,
    displayId: _requireString(json['displayId'], 'displayId'),
    name: _requireString(json['name'], 'name'),
    visibility: visibility,
    status: _decodeLifecycleStatus(_requireString(json['status'], 'status')),
    totalShares: totalShares,
    filledShares: filledShares,
    availableShares: availableShares,
    activeMembersCount: activeMembersCount,
    pendingJoinRequestsCount: pendingJoinRequestsCount,
    startDate: _requireDate(json['startDate'], 'startDate'),
    receivingDay: receivingDay,
    readiness: readiness,
    ownedShares: List<AssociationOwnedShare>.unmodifiable(ownedShares),
    permissions: AssociationManagementPermissions(
      canManage: _requireBool(permissions['canManage'], 'canManage'),
      canManageMembers: _requireBool(
        permissions['canManageMembers'],
        'canManageMembers',
      ),
      canManageSchedule: _requireBool(
        permissions['canManageSchedule'],
        'canManageSchedule',
      ),
      canReviewJoinRequests: _requireBool(
        permissions['canReviewJoinRequests'],
        'canReviewJoinRequests',
      ),
      canInviteMembers: _requireBool(
        permissions['canInviteMembers'],
        'canInviteMembers',
      ),
      canWithdrawShares: _requireBool(
        permissions['canWithdrawShares'],
        'canWithdrawShares',
      ),
      canCancelAssociation: _requireBool(
        permissions['canCancelAssociation'],
        'canCancelAssociation',
      ),
    ),
    privateAccess: privateAccess,
    insight: insightType == AssociationManagementInsightType.none
        ? const AssociationManagementInsight.hidden()
        : AssociationManagementInsight(
            type: insightType,
            title: titleValue,
            message: messageValue,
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

AssociationMemberRole _decodeAssociationMemberRole(String value) {
  return switch (value) {
    'OWNER' => AssociationMemberRole.owner,
    'MEMBER' => AssociationMemberRole.member,
    _ => throw FormatException('Unsupported association member role: $value'),
  };
}

AssociationMemberContributionStatus _decodeAssociationContributionStatus(
  String value,
) {
  return switch (value) {
    'NOT_STARTED' => AssociationMemberContributionStatus.notStarted,
    'DUE' => AssociationMemberContributionStatus.due,
    'PAID' => AssociationMemberContributionStatus.paid,
    'OVERDUE' => AssociationMemberContributionStatus.overdue,
    'COMPLETED' => AssociationMemberContributionStatus.completed,
    _ => throw FormatException(
      'Unsupported association contribution status: $value',
    ),
  };
}

AssociationScheduleAssignmentState _decodeScheduleAssignmentState(
  String value,
) {
  return switch (value) {
    'OWNER_RESERVED' => AssociationScheduleAssignmentState.ownerReserved,
    'ASSIGNED' => AssociationScheduleAssignmentState.assigned,
    'UNASSIGNED' => AssociationScheduleAssignmentState.unassigned,
    _ => throw FormatException(
      'Unsupported receiving schedule assignment state: $value',
    ),
  };
}

AssociationScheduleTimelineState _decodeScheduleTimelineState(String value) {
  return switch (value) {
    'UPCOMING' => AssociationScheduleTimelineState.upcoming,
    'CURRENT' => AssociationScheduleTimelineState.current,
    'COMPLETED' => AssociationScheduleTimelineState.completed,
    _ => throw FormatException(
      'Unsupported receiving schedule timeline state: $value',
    ),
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
