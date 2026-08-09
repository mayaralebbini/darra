import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/received_association_invitations_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AssociationInvitationsScreen extends ConsumerStatefulWidget {
  const AssociationInvitationsScreen({super.key});

  @override
  ConsumerState<AssociationInvitationsScreen> createState() =>
      _AssociationInvitationsScreenState();
}

class _AssociationInvitationsScreenState
    extends ConsumerState<AssociationInvitationsScreen> {
  ReceivedAssociationInvitationsTab _selectedTab =
      ReceivedAssociationInvitationsTab.pending;

  Future<void> _refresh() async {
    ref.invalidate(receivedAssociationInvitationsProvider);

    await ref.read(receivedAssociationInvitationsProvider.future);
  }

  Future<void> _acceptInvitation(
    ReceivedAssociationInvitation invitation,
  ) async {
    final bool confirmed = await _showConfirmation(
      title: 'Accept Invitation?',
      message:
          'You will join ${invitation.associationName} with '
          '${invitation.requestedSharesLabel}. '
          'Receiving turns will be assigned later by the Jam3ete owner.',
      confirmLabel: 'Accept Invitation',
      destructive: false,
    );

    if (!confirmed || !mounted) {
      return;
    }

    final ReceivedAssociationInvitationActionResult? result = await ref
        .read(receivedAssociationInvitationActionProvider.notifier)
        .accept(invitationId: invitation.invitationId);

    if (!mounted) {
      return;
    }

    if (result == null) {
      _showCurrentActionFailure();
      return;
    }

    ref.invalidate(associationHomeProvider);

    _showSuccessMessage(
      message:
          'Invitation accepted. You are now a member of '
          '${result.associationName}.',
    );
  }

  Future<void> _declineInvitation(
    ReceivedAssociationInvitation invitation,
  ) async {
    final bool confirmed = await _showConfirmation(
      title: 'Decline Invitation?',
      message:
          'You will not join ${invitation.associationName}. '
          'This invitation will move to your history.',
      confirmLabel: 'Decline Invitation',
      destructive: true,
    );

    if (!confirmed || !mounted) {
      return;
    }

    final ReceivedAssociationInvitationActionResult? result = await ref
        .read(receivedAssociationInvitationActionProvider.notifier)
        .decline(invitationId: invitation.invitationId);

    if (!mounted) {
      return;
    }

    if (result == null) {
      _showCurrentActionFailure();
      return;
    }

    ref.invalidate(associationHomeProvider);

    _showSuccessMessage(message: 'Invitation declined.');
  }

  void _openDetails(ReceivedAssociationInvitation invitation) {
    if (!invitation.canViewDetails) {
      return;
    }

    context.push(AppRoutes.associationDetails(invitation.associationId));
  }

  void _showCurrentActionFailure() {
    final ReceivedAssociationInvitationActionState actionState = ref.read(
      receivedAssociationInvitationActionProvider,
    );

    final ReceivedAssociationInvitationActionFailure? failure =
        actionState.failure;

    if (failure == null) {
      _showSuccessMessage(
        message: 'The invitation action could not be completed.',
      );
      return;
    }

    _showFailureDialog(failure);
  }

  Future<void> _showFailureDialog(
    ReceivedAssociationInvitationActionFailure failure,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(failure.title),
          content: Text(failure.message),
          actions: <Widget>[
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    ref
        .read(receivedAssociationInvitationActionProvider.notifier)
        .clearFeedback();
  }

  Future<bool> _showConfirmation({
    required String title,
    required String message,
    required String confirmLabel,
    required bool destructive,
  }) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Invitation'),
            ),
            if (destructive)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: Text(confirmLabel),
              )
            else
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: Text(confirmLabel),
              ),
          ],
        );
      },
    );

    return confirmed ?? false;
  }

  void _showSuccessMessage({required String message}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ReceivedAssociationInvitationsData> invitationsState = ref
        .watch(receivedAssociationInvitationsProvider);

    final ReceivedAssociationInvitationActionState actionState = ref.watch(
      receivedAssociationInvitationActionProvider,
    );

    return Column(
      children: <Widget>[
        _InvitationsHeader(
          onBack: () {
            if (context.canPop()) {
              context.pop();
              return;
            }

            context.go(AppRoutes.associations);
          },
        ),
        Expanded(
          child: invitationsState.when(
            loading: () => const ReceivedInvitationsLoadingView(),
            error: (Object error, StackTrace stackTrace) {
              final ReceivedAssociationInvitationsFailure failure =
                  error is ReceivedAssociationInvitationsFailure
                  ? error
                  : const ReceivedAssociationInvitationsFailure.unknown();

              return ReceivedInvitationsErrorView(
                message: failure.message,
                canRetry: failure.canRetry,
                onRetry: () {
                  ref.invalidate(receivedAssociationInvitationsProvider);
                },
              );
            },
            data: (ReceivedAssociationInvitationsData data) {
              return _buildLoadedContent(data: data, actionState: actionState);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLoadedContent({
    required ReceivedAssociationInvitationsData data,
    required ReceivedAssociationInvitationActionState actionState,
  }) {
    final List<ReceivedAssociationInvitation> visibleInvitations =
        switch (_selectedTab) {
          ReceivedAssociationInvitationsTab.pending => data.pendingInvitations,
          ReceivedAssociationInvitationsTab.history => data.historyInvitations,
        };

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        key: const Key('association_invitations_scroll_view'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
        children: <Widget>[
          Text(
            'Your Invitations',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            'Review invitations sent to you and decide whether '
            'you want to join each Jam3ete.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          ReceivedInvitationsSummaryCard(
            pendingCount: data.pendingCount,
            historyCount: data.historyInvitations.length,
          ),
          const SizedBox(height: 22),
          SegmentedButton<ReceivedAssociationInvitationsTab>(
            key: const Key('association_invitations_tabs'),
            showSelectedIcon: false,
            segments: ReceivedAssociationInvitationsTab.values
                .map(
                  (ReceivedAssociationInvitationsTab tab) =>
                      ButtonSegment<ReceivedAssociationInvitationsTab>(
                        value: tab,
                        label: Text(tab.label),
                      ),
                )
                .toList(growable: false),
            selected: <ReceivedAssociationInvitationsTab>{_selectedTab},
            onSelectionChanged:
                (Set<ReceivedAssociationInvitationsTab> selection) {
                  setState(() {
                    _selectedTab = selection.first;
                  });
                },
          ),
          const SizedBox(height: 20),
          if (visibleInvitations.isEmpty)
            ReceivedInvitationsEmptyState(tab: _selectedTab)
          else
            ...visibleInvitations.map((
              ReceivedAssociationInvitation invitation,
            ) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ReceivedInvitationCard(
                  invitation: invitation,
                  isSubmitting: actionState.isSubmittingFor(
                    invitation.invitationId,
                  ),
                  onViewDetails: () {
                    _openDetails(invitation);
                  },
                  onAccept: () {
                    _acceptInvitation(invitation);
                  },
                  onDecline: () {
                    _declineInvitation(invitation);
                  },
                ),
              );
            }),
          const SizedBox(height: 10),
          const ReceivedInvitationsTrainingNotice(),
        ],
      ),
    );
  }
}

class _InvitationsHeader extends StatelessWidget {
  const _InvitationsHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      elevation: 1,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 20, 10),
          child: Row(
            children: <Widget>[
              IconButton(
                key: const Key('association_invitations_back'),
                tooltip: 'Back',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Invitations',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Jam3ete',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.mark_email_unread_outlined, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
