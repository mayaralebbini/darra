import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';

class AssociationMockCatalog {
  const AssociationMockCatalog._();

  static List<PublicAssociationSummary> publicSummaries(DateTime now) {
    return _buildSeeds(now)
        .where((_AssociationMockSeed seed) => seed.showInPublicDirectory)
        .map((_AssociationMockSeed seed) => seed.toPublicSummary())
        .toList(growable: false);
  }

  static AssociationDetails? detailsById(String associationId, DateTime now) {
    for (final _AssociationMockSeed seed in _buildSeeds(now)) {
      if (seed.id == associationId) {
        return seed.toDetails();
      }
    }

    return null;
  }

  static List<_AssociationMockSeed> _buildSeeds(DateTime now) {
    DateTime futureMonth(int monthsAhead) {
      return DateTime(now.year, now.month + monthsAhead, 1);
    }

    const List<String> standardConditions = <String>[
      'Monthly contributions are due according to the published schedule.',
      'Receiving turns are assigned by the owner before the group starts.',
      'A registered mock payment card is required before activation.',
      'Withdrawal is available only before the official start date.',
    ];

    return <_AssociationMockSeed>[
      _AssociationMockSeed(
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
        startDate: futureMonth(2),
        description:
            'A community savings group for members who '
            'want to build consistent saving habits and '
            'support planned personal goals.',
        conditions: standardConditions,
        showInPublicDirectory: true,
      ),
      _AssociationMockSeed(
        id: 'public-association-002',
        name: 'Family Savings Circle',
        ownerName: 'Omar Khalil',
        visibility: AssociationVisibility.public,
        status: AssociationLifecycleStatus.openForJoining,
        relationship: AssociationUserRelationship.pendingRequester,
        monthlyContribution: 150,
        monthlyReceivingAmount: 1800,
        totalShares: 12,
        filledShares: 11,
        approvedMembers: 8,
        durationMonths: 12,
        startDate: futureMonth(1),
        description:
            'A public training group focused on organized '
            'family saving goals and predictable monthly '
            'contributions.',
        conditions: standardConditions,
        showInPublicDirectory: true,
        pendingRequestId: 'join-request-002',
        pendingRequestedShares: 1,
        requestCancellationAllowed: true,
      ),
      _AssociationMockSeed(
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
        startDate: futureMonth(3),
        description:
            'A completed-capacity training group for '
            'professionals preparing for shared saving '
            'cycles.',
        conditions: standardConditions,
        showInPublicDirectory: true,
      ),
      _AssociationMockSeed(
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
        startDate: futureMonth(4),
        description:
            'A full public training group designed around '
            'short, structured saving cycles.',
        conditions: standardConditions,
        showInPublicDirectory: true,
      ),
      _AssociationMockSeed(
        id: 'public-association-005',
        name: 'Career Growth Circle',
        ownerName: 'Noor Saleh',
        visibility: AssociationVisibility.public,
        status: AssociationLifecycleStatus.active,
        relationship: AssociationUserRelationship.member,
        monthlyContribution: 300,
        monthlyReceivingAmount: 3000,
        totalShares: 10,
        filledShares: 10,
        approvedMembers: 7,
        durationMonths: 10,
        startDate: DateTime(now.year, now.month - 1, 1),
        description:
            'An active simulated group supporting '
            'career-development saving goals.',
        conditions: standardConditions,
        showInPublicDirectory: true,
      ),

      _AssociationMockSeed(
        id: 'private-code-association-001',
        name: 'Private Growth Circle',
        ownerName: 'Rana Khalil',
        visibility: AssociationVisibility.private,
        status: AssociationLifecycleStatus.openForJoining,
        relationship: AssociationUserRelationship.guest,
        monthlyContribution: 120,
        monthlyReceivingAmount: 1200,
        totalShares: 10,
        filledShares: 6,
        approvedMembers: 5,
        durationMonths: 10,
        startDate: futureMonth(2),
        description:
            'A private training Jam3ete group available only '
            'through a valid single-use invitation code.',
        conditions: standardConditions,
      ),

      _AssociationMockSeed(
        id: 'owner-association-001',
        name: 'Family Circle',
        ownerName: 'Current User',
        visibility: AssociationVisibility.private,
        status: AssociationLifecycleStatus.openForJoining,
        relationship: AssociationUserRelationship.owner,
        monthlyContribution: 120,
        monthlyReceivingAmount: 1200,
        totalShares: 10,
        filledShares: 7,
        approvedMembers: 5,
        durationMonths: 10,
        startDate: futureMonth(2),
        description:
            'A private training group created and managed '
            'by the current user.',
        conditions: standardConditions,
      ),
      _AssociationMockSeed(
        id: 'invitation-association-001',
        name: 'Friends Planning Circle',
        ownerName: 'Dana Mahmoud',
        visibility: AssociationVisibility.private,
        status: AssociationLifecycleStatus.openForJoining,
        relationship: AssociationUserRelationship.invited,
        monthlyContribution: 80,
        monthlyReceivingAmount: 800,
        totalShares: 10,
        filledShares: 5,
        approvedMembers: 4,
        durationMonths: 10,
        startDate: futureMonth(3),
        description:
            'A private simulated Jam3ete group shared '
            'through an approved invitation.',
        conditions: standardConditions,
        invitationId: 'invitation-001',
      ),
    ];
  }
}

class _AssociationMockSeed {
  const _AssociationMockSeed({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.visibility,
    required this.status,
    required this.relationship,
    required this.monthlyContribution,
    required this.monthlyReceivingAmount,
    required this.totalShares,
    required this.filledShares,
    required this.approvedMembers,
    required this.durationMonths,
    required this.startDate,
    required this.description,
    required this.conditions,
    this.showInPublicDirectory = false,
    this.pendingRequestId,
    this.pendingRequestedShares,
    this.invitationId,
    this.requestCancellationAllowed = true,
  });

  final String id;
  final String name;
  final String ownerName;

  final AssociationVisibility visibility;
  final AssociationLifecycleStatus status;
  final AssociationUserRelationship relationship;

  final double monthlyContribution;
  final double monthlyReceivingAmount;

  final int totalShares;
  final int filledShares;
  final int approvedMembers;
  final int durationMonths;

  final DateTime startDate;
  final String description;
  final List<String> conditions;

  final bool showInPublicDirectory;
  final String? pendingRequestId;
  final int? pendingRequestedShares;
  final String? invitationId;
  final bool requestCancellationAllowed;

  PublicAssociationSummary toPublicSummary() {
    final PublicAssociationStatus publicStatus = switch (status) {
      AssociationLifecycleStatus.openForJoining =>
        PublicAssociationStatus.openForJoining,
      AssociationLifecycleStatus.full => PublicAssociationStatus.full,
      AssociationLifecycleStatus.readyToStart => PublicAssociationStatus.ready,
      AssociationLifecycleStatus.active => PublicAssociationStatus.active,
      _ => throw StateError('Unsupported public directory status: $status'),
    };

    return PublicAssociationSummary(
      id: id,
      name: name,
      ownerName: ownerName,
      status: publicStatus,
      monthlyContribution: monthlyContribution,
      startDate: startDate,
      totalShares: totalShares,
      filledShares: filledShares,
      isPublic: visibility == AssociationVisibility.public,
    );
  }

  AssociationDetails toDetails() {
    return AssociationDetails(
      id: id,
      name: name,
      ownerName: ownerName,
      visibility: visibility,
      status: status,
      relationship: relationship,
      monthlyContribution: monthlyContribution,
      monthlyReceivingAmount: monthlyReceivingAmount,
      totalShares: totalShares,
      filledShares: filledShares,
      approvedMembers: approvedMembers,
      durationMonths: durationMonths,
      startDate: startDate,
      description: description,
      conditions: conditions,
      pendingRequestId: pendingRequestId,
      pendingRequestedShares: pendingRequestedShares,
      invitationId: invitationId,
      requestCancellationAllowed: requestCancellationAllowed,
    );
  }
}
