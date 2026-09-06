import 'dart:math' as math;

import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_invitations_widgets.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_management_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InviteMembersScreen extends ConsumerStatefulWidget {
  const InviteMembersScreen({required this.associationId, super.key});

  final String associationId;

  @override
  ConsumerState<InviteMembersScreen> createState() =>
      _InviteMembersScreenState();
}

class _InviteMembersScreenState extends ConsumerState<InviteMembersScreen> {
  final TextEditingController _usernameController = TextEditingController();

  int _requestedShares = 1;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AssociationInvitationsData> invitationsState = ref.watch(
      associationInvitationsProvider(widget.associationId),
    );

    final AssociationInvitationActionState actionState = ref.watch(
      associationInvitationActionProvider,
    );

    return invitationsState.when(
      loading: () {
        return const AssociationManagementLoadingView();
      },
      error: (Object error, StackTrace stackTrace) {
        return _buildFailureView(error);
      },
      data: (AssociationInvitationsData data) {
        if (!data.permissions.canManage) {
          return const AssociationManagementStateView(
            icon: Icons.lock_person_outlined,
            title: 'Invitation Access Required',
            message: 'Only the Jam3ete owner can access member invitations.',
          );
        }

        final int effectiveShares = data.availableShares > 0
            ? math.min(_requestedShares, data.availableShares)
            : 1;

        final bool isSending =
            actionState.isSubmitting &&
            actionState.actionType == AssociationInvitationActionType.send;

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            key: const Key('invite-members-scroll-view'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: <Widget>[
              AssociationInvitationsSummaryCard(data: data),
              const SizedBox(height: 20),

              if (!data.canSendInvitation) ...<Widget>[
                AssociationInvitationsReadOnlyBanner(
                  message: _invitationUnavailableMessage(data),
                ),
                const SizedBox(height: 20),
              ],

              AssociationInvitationFormCard(
                usernameController: _usernameController,
                requestedShares: effectiveShares,
                maximumShares: math.max(1, data.availableShares),
                enabled: data.canSendInvitation,
                isSubmitting: isSending,
                onSharesChanged: (int value) {
                  setState(() {
                    _requestedShares = value;
                  });
                },
                onSend: data.canSendInvitation
                    ? () {
                        _sendInvitation(
                          data: data,
                          requestedShares: effectiveShares,
                        );
                      }
                    : null,
              ),

              if (data.isPrivate && data.privateAccess != null) ...<Widget>[
                const SizedBox(height: 20),
                AssociationPrivateAccessCard(
                  access: data.privateAccess!,
                  onCopy: data.privateAccess!.canCopyCode
                      ? () {
                          _copyJoinCode(data.privateAccess!.joinCode);
                        }
                      : null,
                  onShare: data.privateAccess!.canShareCode
                      ? () {
                          _showSharePreview(
                            data: data,
                            joinCode: data.privateAccess!.joinCode,
                          );
                        }
                      : null,
                ),
              ],

              const SizedBox(height: 24),
              _SentInvitationsHeader(count: data.invitations.length),
              const SizedBox(height: 12),

              if (!data.hasInvitations)
                const AssociationInvitationsEmptyView()
              else
                ...data.invitations.map((
                  AssociationInvitationSummary invitation,
                ) {
                  final bool isCancelling =
                      actionState.isSubmittingFor(invitation.invitationId) &&
                      actionState.actionType ==
                          AssociationInvitationActionType.cancel;

                  final bool canCancel =
                      invitation.isPending &&
                      data.lifecycleAllowsNewInvitations &&
                      !actionState.isSubmitting;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: AssociationInvitationCard(
                      invitation: invitation,
                      canCancel: canCancel,
                      isCancelling: isCancelling,
                      onCancel: canCancel
                          ? () {
                              _confirmCancel(invitation);
                            }
                          : null,
                    ),
                  );
                }),

              const SizedBox(height: 4),
              const _InvitationTrainingNotice(),
            ],
          ),
        );
      },
    );
  }

  Future<void> _refresh() async {
    ref.invalidate(associationInvitationsProvider(widget.associationId));

    try {
      await ref.read(
        associationInvitationsProvider(widget.associationId).future,
      );
    } catch (_) {
      // The provider exposes refresh failures through AsyncValue.
    }
  }

  Future<void> _sendInvitation({
    required AssociationInvitationsData data,
    required int requestedShares,
  }) async {
    FocusScope.of(context).unfocus();

    final String username = _usernameController.text.trim();

    final AssociationInvitationActionResult? result = await ref
        .read(associationInvitationActionProvider.notifier)
        .send(
          associationId: widget.associationId,
          username: username,
          requestedShares: requestedShares,
        );

    if (!mounted) {
      return;
    }

    if (result == null) {
      _showActionFailure();
      return;
    }

    _usernameController.clear();

    setState(() {
      _requestedShares = 1;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Invitation sent to ${result.fullName}.')),
      );

    ref.read(associationInvitationActionProvider.notifier).clearFeedback();
  }

  Future<void> _confirmCancel(AssociationInvitationSummary invitation) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          key: Key('cancel-invitation-dialog-${invitation.invitationId}'),
          title: const Text('Cancel Invitation?'),
          content: Text(
            'Cancel the pending invitation sent to '
            '${invitation.fullName}?',
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('cancel-invitation-dismiss-button'),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Invitation'),
            ),
            FilledButton(
              key: const Key('cancel-invitation-confirm-button'),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Cancel Invitation'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final AssociationInvitationActionResult? result = await ref
        .read(associationInvitationActionProvider.notifier)
        .cancel(
          associationId: widget.associationId,
          invitationId: invitation.invitationId,
        );

    if (!mounted) {
      return;
    }

    if (result == null) {
      _showActionFailure();
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${result.fullName} invitation cancelled.')),
      );

    ref.read(associationInvitationActionProvider.notifier).clearFeedback();
  }

  Future<void> _copyJoinCode(String joinCode) async {
    await Clipboard.setData(ClipboardData(text: joinCode));

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Private join code copied.')),
      );
  }

  Future<void> _showSharePreview({
    required AssociationInvitationsData data,
    required String joinCode,
  }) async {
    final String shareMessage =
        'Join ${data.name} on DARRA using private code $joinCode.';

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final ThemeData theme = Theme.of(sheetContext);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Share Invitation',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Copy this invitation message and share it using any app.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  key: const Key('private-invitation-share-preview'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(shareMessage, style: theme.textTheme.bodyLarge),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('copy-invitation-message-button'),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: shareMessage),
                      );

                      if (!sheetContext.mounted) {
                        return;
                      }

                      Navigator.of(sheetContext).pop();

                      if (!mounted) {
                        return;
                      }

                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Invitation message copied.'),
                          ),
                        );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy Invitation Message'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showActionFailure() {
    final AssociationInvitationActionState actionState = ref.read(
      associationInvitationActionProvider,
    );

    final AssociationInvitationActionFailure failure =
        actionState.failure ??
        const AssociationInvitationActionFailure.unknown();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(failure.message),
          action: failure.canRetry
              ? SnackBarAction(
                  label: 'Refresh',
                  onPressed: () {
                    ref.invalidate(
                      associationInvitationsProvider(widget.associationId),
                    );
                  },
                )
              : null,
        ),
      );

    ref.read(associationInvitationActionProvider.notifier).clearFeedback();
  }

  Widget _buildFailureView(Object error) {
    final AssociationInvitationsFailure failure =
        error is AssociationInvitationsFailure
        ? error
        : const AssociationInvitationsFailure.unknown();

    final IconData icon;
    final String title;

    switch (failure.type) {
      case AssociationInvitationsFailureType.notFound:
        icon = Icons.search_off_rounded;
        title = 'Jam3ete Not Found';

      case AssociationInvitationsFailureType.permissionDenied:
        icon = Icons.lock_person_outlined;
        title = 'Invitation Access Required';

      case AssociationInvitationsFailureType.managementDisabled:
        icon = Icons.block_outlined;
        title = 'Invitations Unavailable';

      case AssociationInvitationsFailureType.inconsistentData:
        icon = Icons.sync_problem_rounded;
        title = 'Invitation Data Needs Refresh';

      case AssociationInvitationsFailureType.unavailable:
        icon = Icons.cloud_off_outlined;
        title = 'Could Not Load Invitations';

      case AssociationInvitationsFailureType.unknown:
        icon = Icons.error_outline_rounded;
        title = 'Something Went Wrong';
    }

    return AssociationManagementStateView(
      icon: icon,
      title: title,
      message: failure.message,
      onRetry: failure.canRetry
          ? () {
              ref.invalidate(
                associationInvitationsProvider(widget.associationId),
              );
            }
          : null,
    );
  }

  String _invitationUnavailableMessage(AssociationInvitationsData data) {
    if (!data.isPrivate) {
      return 'Member invitations are available only for private Jam3ete groups.';
    }

    if (data.availableShares <= 0) {
      return 'All shares are currently filled. New invitations are disabled until capacity becomes available.';
    }

    if (!data.lifecycleAllowsNewInvitations) {
      return 'New invitations and invitation cancellations are not allowed in the current Jam3ete status.';
    }

    return 'Member invitations are currently unavailable.';
  }
}

class _SentInvitationsHeader extends StatelessWidget {
  const _SentInvitationsHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'Sent Invitations',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          count == 1 ? '1 invitation' : '$count invitations',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InvitationTrainingNotice extends StatelessWidget {
  const _InvitationTrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.science_outlined, size: 22, color: colors.primary),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              'Training mode: invitations, memberships, shares, and private access codes are simulated.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
