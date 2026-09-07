import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/domain/models/join_by_code_models.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';

typedef FakeInvitationsLoader =
    Future<AssociationInvitationsData> Function(String associationId);

class FakeAssociationsRepository implements AssociationsRepository {
  FakeAssociationsRepository({
    List<PublicAssociationSummary>? publicAssociations,
    Map<String, AssociationDetails>? detailsById,
    this._invitations,
    this.invitationsLoader,
  }) : _publicAssociations =
           publicAssociations ?? buildPublicAssociationFixtures(),
       _detailsById = Map<String, AssociationDetails>.from(
         detailsById ?? buildAssociationDetailsFixtures(),
       );

  final List<PublicAssociationSummary> _publicAssociations;
  final Map<String, AssociationDetails> _detailsById;

  final FakeInvitationsLoader? invitationsLoader;

  AssociationInvitationsData? _invitations;

  @override
  Future<List<PublicAssociationSummary>> getPublicAssociations() async {
    return List<PublicAssociationSummary>.unmodifiable(_publicAssociations);
  }

  @override
  Future<AssociationDetails> getAssociationDetails(String associationId) async {
    final AssociationDetails? details = _detailsById[associationId];

    if (details == null) {
      throw const ApiFailure(
        type: ApiFailureType.notFound,
        statusCode: 404,
        code: 'ASSOCIATION_NOT_FOUND',
        message: 'The requested Jam3ete could not be found.',
      );
    }

    return details;
  }

  @override
  Future<void> submitJoinRequest({
    required String associationId,
    required int requestedShares,
    String? joinCode,
  }) async {
    final AssociationDetails current = await getAssociationDetails(
      associationId,
    );

    _detailsById[associationId] = AssociationDetails(
      id: current.id,
      name: current.name,
      ownerName: current.ownerName,
      visibility: current.visibility,
      status: current.status,
      relationship: AssociationUserRelationship.pendingRequester,
      monthlyContribution: current.monthlyContribution,
      monthlyReceivingAmount: current.monthlyReceivingAmount,
      totalShares: current.totalShares,
      filledShares: current.filledShares,
      approvedMembers: current.approvedMembers,
      durationMonths: current.durationMonths,
      startDate: current.startDate,
      description: current.description,
      conditions: current.conditions,
      pendingRequestId: 'join-request-test-001',
      pendingRequestedShares: requestedShares,
      requestCancellationAllowed: true,
    );
  }

  @override
  Future<JoinCodeValidationResult> validateJoinCode(String code) async {
    final String normalized = JoinCodeRules.normalize(code);

    return switch (normalized) {
      'JAM123' => JoinCodeValidationResult.valid(
        preview: JoinCodePreview(
          associationId: 'private-association-001',
          name: 'Private Growth Circle',
          ownerName: 'Rana Khalil',
          monthlyContribution: 120,
          totalShares: 10,
          filledShares: 6,
          startDate: DateTime(2030, 1, 1),
        ),
      ),

      'ABC999' => const JoinCodeValidationResult.invalid(),

      'EXP123' => const JoinCodeValidationResult.expired(),

      'USED01' => const JoinCodeValidationResult.alreadyUsed(),

      'ERR500' => throw const ApiFailure(
        type: ApiFailureType.server,
        statusCode: 500,
        code: 'JOIN_CODE_VALIDATION_FAILED',
        message:
            'Unable to validate the code right now. '
            'Please try again.',
      ),

      _ => const JoinCodeValidationResult.invalid(),
    };
  }

  @override
  Future<AssociationInvitationsData> getManagementInvitations(
    String associationId,
  ) async {
    final AssociationInvitationsData? cached = _invitations;

    if (cached != null) {
      return cached;
    }

    final FakeInvitationsLoader? loader = invitationsLoader;

    if (loader == null) {
      throw StateError('No fake invitation data was configured.');
    }

    final AssociationInvitationsData loaded = await loader(associationId);

    _invitations = loaded;

    return loaded;
  }

  @override
  Future<AssociationInvitationSummary> sendInvitation({
    required String associationId,
    required String username,
    required int requestedShares,
  }) async {
    final AssociationInvitationsData current = await getManagementInvitations(
      associationId,
    );

    if (username == 'omar.alzoubi') {
      throw const ApiFailure(
        type: ApiFailureType.conflict,
        statusCode: 409,
        code: 'USER_ALREADY_ASSOCIATION_MEMBER',
        message: 'This user is already a member of this Jam3ete.',
      );
    }

    final String fullName = switch (username) {
      'john.smith' => 'John Smith',
      _ => username,
    };

    final String initials = fullName
        .split(RegExp(r'\s+'))
        .where((String value) => value.isNotEmpty)
        .take(2)
        .map((String value) => value[0].toUpperCase())
        .join();

    final AssociationInvitationSummary invitation =
        AssociationInvitationSummary(
          invitationId: 'invitation-${username.replaceAll('.', '-')}-test',
          userId: 'user-${username.replaceAll('.', '-')}-test',
          username: username,
          fullName: fullName,
          initials: initials.isEmpty ? 'DU' : initials,
          requestedShares: requestedShares,
          sentAt: DateTime(2026, 9, 7),
          status: AssociationInvitationStatus.pending,
        );

    _invitations = current.copyWith(
      invitations: <AssociationInvitationSummary>[
        ...current.invitations,
        invitation,
      ],
    );

    return invitation;
  }

  @override
  Future<void> cancelInvitation(String invitationId) async {
    final AssociationInvitationsData? current = _invitations;

    if (current == null) {
      throw StateError('No fake invitation data was loaded.');
    }

    _invitations = current.copyWith(
      invitations: current.invitations
          .map((AssociationInvitationSummary invitation) {
            if (invitation.invitationId != invitationId) {
              return invitation;
            }

            return invitation.copyWith(
              status: AssociationInvitationStatus.cancelled,
            );
          })
          .toList(growable: false),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnsupportedError('Repository operation is not used by this test.');
  }
}

List<PublicAssociationSummary> buildPublicAssociationFixtures() {
  return <PublicAssociationSummary>[
    PublicAssociationSummary(
      id: 'public-association-001',
      name: 'Future Builders',
      ownerName: 'Lina Haddad',
      status: PublicAssociationStatus.openForJoining,
      monthlyContribution: 100,
      startDate: DateTime(2030, 2, 1),
      totalShares: 10,
      filledShares: 6,
      isPublic: true,
    ),
    PublicAssociationSummary(
      id: 'public-association-002',
      name: 'Family Savings Circle',
      ownerName: 'Omar Khalil',
      status: PublicAssociationStatus.openForJoining,
      monthlyContribution: 150,
      startDate: DateTime(2030, 1, 1),
      totalShares: 12,
      filledShares: 11,
      isPublic: true,
    ),
    PublicAssociationSummary(
      id: 'public-association-003',
      name: 'Young Professionals',
      ownerName: 'Sara Nasser',
      status: PublicAssociationStatus.ready,
      monthlyContribution: 200,
      startDate: DateTime(2030, 3, 1),
      totalShares: 8,
      filledShares: 8,
      isPublic: true,
    ),
    PublicAssociationSummary(
      id: 'public-association-004',
      name: 'Community Leaders',
      ownerName: 'Yousef Ahmad',
      status: PublicAssociationStatus.full,
      monthlyContribution: 250,
      startDate: DateTime(2030, 4, 1),
      totalShares: 6,
      filledShares: 6,
      isPublic: true,
    ),
  ];
}

Map<String, AssociationDetails> buildAssociationDetailsFixtures() {
  const List<String> conditions = <String>[
    'Monthly contributions are due according to the published schedule.',
    'Receiving turns are assigned by the owner before the group starts.',
  ];

  return <String, AssociationDetails>{
    'public-association-001': AssociationDetails(
      id: 'public-association-001',
      name: 'Future Builders',
      ownerName: 'Lina Haddad',
      visibility: AssociationVisibility.public,
      status: AssociationLifecycleStatus.openForJoining,
      relationship: AssociationUserRelationship.guest,
      monthlyContribution: 100,
      monthlyReceivingAmount: 1000,
      totalShares: 10,
      filledShares: 6,
      approvedMembers: 4,
      durationMonths: 10,
      startDate: DateTime(2030, 2, 1),
      description: 'A community savings group for planned personal goals.',
      conditions: conditions,
    ),
    'public-association-003': AssociationDetails(
      id: 'public-association-003',
      name: 'Young Professionals',
      ownerName: 'Sara Nasser',
      visibility: AssociationVisibility.public,
      status: AssociationLifecycleStatus.readyToStart,
      relationship: AssociationUserRelationship.member,
      monthlyContribution: 200,
      monthlyReceivingAmount: 1600,
      totalShares: 8,
      filledShares: 8,
      approvedMembers: 6,
      durationMonths: 8,
      startDate: DateTime(2030, 3, 1),
      description: 'A training group for young professionals.',
      conditions: conditions,
    ),
    'public-association-004': AssociationDetails(
      id: 'public-association-004',
      name: 'Community Leaders',
      ownerName: 'Yousef Ahmad',
      visibility: AssociationVisibility.public,
      status: AssociationLifecycleStatus.full,
      relationship: AssociationUserRelationship.guest,
      monthlyContribution: 250,
      monthlyReceivingAmount: 1500,
      totalShares: 6,
      filledShares: 6,
      approvedMembers: 5,
      durationMonths: 6,
      startDate: DateTime(2030, 4, 1),
      description: 'A full public training group.',
      conditions: conditions,
    ),
  };
}
