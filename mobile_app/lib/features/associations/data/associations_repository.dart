import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';

abstract interface class AssociationsRepository {
  Future<AssociationHomeData> getHome();

  Future<List<PublicAssociationSummary>> getPublicAssociations();

  Future<AssociationDetails> getAssociationDetails(String associationId);

  Future<Jam3eteCreationResult> createJam3ete(
    Jam3eteCreationDraft draft, {
    required String idempotencyKey,
  });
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
