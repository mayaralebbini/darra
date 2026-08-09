import 'package:darra_app/features/associations/data/mock/association_mock_catalog.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final associationDetailsProvider = FutureProvider.autoDispose
    .family<AssociationDetails, String>((ref, String associationId) async {
      // Temporary simulated data.
      //
      // Replace this catalog call with:
      // AssociationRepository.getAssociationDetails(associationId)
      // after GET /api/associations/:id is implemented.
      await Future<void>.delayed(const Duration(milliseconds: 400));

      final AssociationDetails? catalogDetails =
          AssociationMockCatalog.detailsById(associationId, DateTime.now());

      if (catalogDetails == null) {
        throw const AssociationDetailsNotFoundException();
      }

      final ReceivedAssociationInvitationsData? receivedInvitations = ref.watch(
        receivedAssociationInvitationsStoreProvider,
      );

      if (receivedInvitations == null) {
        return catalogDetails;
      }

      final ReceivedAssociationInvitation? invitation =
          _findInvitationForAssociation(receivedInvitations, associationId);

      if (invitation == null) {
        return catalogDetails;
      }

      return _synchronizeWithInvitation(
        details: catalogDetails,
        invitation: invitation,
      );
    });

ReceivedAssociationInvitation? _findInvitationForAssociation(
  ReceivedAssociationInvitationsData data,
  String associationId,
) {
  for (final ReceivedAssociationInvitation invitation in data.invitations) {
    if (invitation.associationId == associationId) {
      return invitation;
    }
  }

  return null;
}

AssociationDetails _synchronizeWithInvitation({
  required AssociationDetails details,
  required ReceivedAssociationInvitation invitation,
}) {
  final AssociationUserRelationship relationship;

  final String? invitationId;

  final int filledShares;

  final int approvedMembers;

  switch (invitation.status) {
    case ReceivedAssociationInvitationStatus.pending:
      if (invitation.isExpired) {
        relationship = AssociationUserRelationship.guest;
        invitationId = null;
        filledShares = details.filledShares;
        approvedMembers = details.approvedMembers;
      } else if (invitation.alreadyMember) {
        relationship = AssociationUserRelationship.member;
        invitationId = null;
        filledShares = invitation.filledShares;
        approvedMembers = details.approvedMembers + 1;
      } else {
        relationship = AssociationUserRelationship.invited;
        invitationId = invitation.invitationId;
        filledShares = invitation.filledShares;
        approvedMembers = details.approvedMembers;
      }

    case ReceivedAssociationInvitationStatus.accepted:
      relationship = AssociationUserRelationship.member;
      invitationId = null;
      filledShares = invitation.filledShares;
      approvedMembers =
          details.relationship == AssociationUserRelationship.member
          ? details.approvedMembers
          : details.approvedMembers + 1;

    case ReceivedAssociationInvitationStatus.declined:
    case ReceivedAssociationInvitationStatus.cancelled:
    case ReceivedAssociationInvitationStatus.expired:
      relationship = AssociationUserRelationship.guest;
      invitationId = null;
      filledShares = invitation.filledShares;
      approvedMembers = details.approvedMembers;
  }

  return AssociationDetails(
    id: details.id,
    name: details.name,
    ownerName: details.ownerName,
    visibility: details.visibility,
    status: details.status,
    relationship: relationship,
    monthlyContribution: details.monthlyContribution,
    monthlyReceivingAmount: details.monthlyReceivingAmount,
    totalShares: details.totalShares,
    filledShares: filledShares,
    approvedMembers: approvedMembers,
    durationMonths: details.durationMonths,
    startDate: details.startDate,
    description: details.description,
    conditions: details.conditions,
    pendingRequestId: details.pendingRequestId,
    pendingRequestedShares: details.pendingRequestedShares,
    invitationId: invitationId,
    requestCancellationAllowed: details.requestCancellationAllowed,
  );
}
