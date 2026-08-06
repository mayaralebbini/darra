import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:flutter/material.dart';

class Jam3eteRelationshipAction extends StatelessWidget {
  const Jam3eteRelationshipAction({
    required this.details,
    required this.relationship,
    required this.isBusy,
    required this.onRequestToJoin,
    required this.onCancelRequest,
    required this.onOpenManagement,
    required this.onAcceptInvitation,
    required this.onRejectInvitation,
    this.pendingRequestedShares,
    this.invitationDeclined = false,
    super.key,
  });

  final AssociationDetails details;
  final AssociationUserRelationship relationship;
  final int? pendingRequestedShares;
  final bool invitationDeclined;
  final bool isBusy;

  final VoidCallback onRequestToJoin;
  final VoidCallback onCancelRequest;
  final VoidCallback onOpenManagement;
  final VoidCallback onAcceptInvitation;
  final VoidCallback onRejectInvitation;

  @override
  Widget build(BuildContext context) {
    if (isBusy) {
      return const _BusyAction();
    }

    if (invitationDeclined) {
      return const _InformationAction(
        icon: Icons.mark_email_read_outlined,
        title: 'Invitation Declined',
        message:
            'You declined this Jam3ete invitation. '
            'No membership was created.',
      );
    }

    return switch (relationship) {
      AssociationUserRelationship.owner => _ManagementAction(
        roleLabel: 'You are the owner',
        onPressed: onOpenManagement,
      ),
      AssociationUserRelationship.member => const _InformationAction(
        icon: Icons.verified_user_outlined,
        title: 'Active Member',
        message:
            'You are an approved member of this Jam3ete. '
            'Management tools are available only to the owner.',
      ),
      AssociationUserRelationship.pendingRequester => _PendingRequestAction(
        requestedShares:
            pendingRequestedShares ?? details.pendingRequestedShares,
        cancellationAllowed: details.requestCancellationAllowed,
        onCancelRequest: onCancelRequest,
      ),
      AssociationUserRelationship.invited => _InvitationAction(
        onAccept: onAcceptInvitation,
        onReject: onRejectInvitation,
      ),
      AssociationUserRelationship.guest => _buildGuestAction(),
    };
  }

  Widget _buildGuestAction() {
    final bool hasNoAvailableShares =
        details.status == AssociationLifecycleStatus.full ||
        (details.status == AssociationLifecycleStatus.openForJoining &&
            details.availableShares == 0);

    if (hasNoAvailableShares) {
      return const _InformationAction(
        icon: Icons.group_off_outlined,
        title: 'No Shares Available',
        message:
            'This Jam3ete group is currently full. '
            'No join request can be submitted.',
      );
    }

    if (details.status == AssociationLifecycleStatus.openForJoining) {
      return _JoinAction(
        availableShares: details.availableShares,
        onPressed: onRequestToJoin,
      );
    }

    return _InformationAction(
      icon: details.isReadOnly
          ? Icons.lock_outline_rounded
          : Icons.info_outline_rounded,
      title: details.status.label,
      message: 'This Jam3ete group is not accepting join requests.',
    );
  }
}

class _JoinAction extends StatelessWidget {
  const _JoinAction({required this.availableShares, required this.onPressed});

  final int availableShares;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          key: const Key('select_shares_request_button'),
          onPressed: onPressed,
          icon: const Icon(Icons.group_add_outlined),
          label: const Text('Select Shares & Request to Join'),
        ),
        const SizedBox(height: 8),
        Text(
          '$availableShares share(s) currently available. '
          'Owner approval is required.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PendingRequestAction extends StatelessWidget {
  const _PendingRequestAction({
    required this.requestedShares,
    required this.cancellationAllowed,
    required this.onCancelRequest,
  });

  final int? requestedShares;
  final bool cancellationAllowed;
  final VoidCallback onCancelRequest;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('pending_join_request_action'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colors.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.hourglass_top_rounded, color: colors.primary, size: 30),
          const SizedBox(height: 10),
          Text(
            'Join Request Pending',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            requestedShares == null
                ? 'The Jam3ete owner is reviewing your request.'
                : 'Requested shares: $requestedShares',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (cancellationAllowed) ...<Widget>[
            const SizedBox(height: 14),
            TextButton.icon(
              key: const Key('cancel_join_request_button'),
              onPressed: onCancelRequest,
              icon: const Icon(Icons.close_rounded),
              label: const Text('Cancel Request'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ManagementAction extends StatelessWidget {
  const _ManagementAction({required this.roleLabel, required this.onPressed});

  final String roleLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          key: const Key('open_jam3ete_management_button'),
          onPressed: onPressed,
          icon: const Icon(Icons.dashboard_outlined),
          label: const Text('Open Management'),
        ),
        const SizedBox(height: 8),
        Text(
          roleLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _InvitationAction extends StatelessWidget {
  const _InvitationAction({required this.onAccept, required this.onReject});

  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('jam3ete_invitation_action'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.mail_outline_rounded, color: colors.primary, size: 30),
          const SizedBox(height: 10),
          Text(
            'Private Invitation',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Review the Jam3ete details before accepting '
            'or rejecting this invitation.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  key: const Key('reject_invitation_button'),
                  onPressed: onReject,
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('accept_invitation_button'),
                  onPressed: onAccept,
                  child: const Text('Accept Invitation'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InformationAction extends StatelessWidget {
  const _InformationAction({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BusyAction extends StatelessWidget {
  const _BusyAction();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 56,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
