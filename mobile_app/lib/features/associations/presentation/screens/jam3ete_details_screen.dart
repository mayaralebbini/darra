import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_details_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_details_header.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_details_stats.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_relationship_action.dart';
import 'package:darra_app/features/associations/presentation/widgets/select_shares_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class Jam3eteDetailsScreen extends ConsumerStatefulWidget {
  const Jam3eteDetailsScreen({required this.associationId, super.key});

  final String associationId;

  @override
  ConsumerState<Jam3eteDetailsScreen> createState() =>
      _Jam3eteDetailsScreenState();
}

class _Jam3eteDetailsScreenState extends ConsumerState<Jam3eteDetailsScreen> {
  AssociationUserRelationship? _relationshipOverride;
  int? _pendingRequestedShares;
  bool _isBusy = false;

  @override
  void didUpdateWidget(covariant Jam3eteDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.associationId != widget.associationId) {
      _resetLocalActionState();
    }
  }

  void _resetLocalActionState() {
    _relationshipOverride = null;
    _pendingRequestedShares = null;
    _isBusy = false;
  }

  Future<void> _refresh() async {
    _resetLocalActionState();

    setState(() {});

    ref.invalidate(associationDetailsProvider(widget.associationId));

    await ref.read(associationDetailsProvider(widget.associationId).future);
  }

  Future<void> _openSelectShares(AssociationDetails details) async {
    final int? requestedShares = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return SelectSharesSheet(
          availableShares: details.availableShares,
          monthlyContributionPerShare: details.monthlyContribution,
        );
      },
    );

    if (!mounted || requestedShares == null) {
      return;
    }

    await _submitJoinRequest(requestedShares);
  }

  Future<void> _submitJoinRequest(int requestedShares) async {
    setState(() {
      _isBusy = true;
    });

    final bool success = await ref
        .read(associationMembershipRequestActionProvider.notifier)
        .submit(
          associationId: widget.associationId,
          requestedShares: requestedShares,
          joinCode: GoRouterState.of(context).uri.queryParameters['joinCode'],
        );

    if (!mounted) {
      return;
    }

    setState(() {
      _relationshipOverride = null;
      _pendingRequestedShares = null;
      _isBusy = false;
    });

    if (!success) {
      _showMembershipRequestFailure();
      return;
    }

    _showMessage('Your join request was sent to the Jam3ete owner.');
    ref
        .read(associationMembershipRequestActionProvider.notifier)
        .clearFeedback();
  }

  Future<void> _cancelJoinRequest(AssociationDetails details) async {
    final String? requestId = details.pendingRequestId;

    if (requestId == null || requestId.trim().isEmpty) {
      _showMessage('This join request is no longer available.');
      return;
    }

    final bool confirmed = await _showConfirmation(
      title: 'Cancel Join Request?',
      message:
          'Your pending request will be cancelled. '
          'You may submit a new request later if shares '
          'remain available.',
      confirmLabel: 'Cancel Request',
      destructive: true,
    );

    if (!confirmed || !mounted) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    final bool success = await ref
        .read(associationMembershipRequestActionProvider.notifier)
        .cancel(associationId: widget.associationId, requestId: requestId);

    if (!mounted) {
      return;
    }

    setState(() {
      _relationshipOverride = null;
      _pendingRequestedShares = null;
      _isBusy = false;
    });

    if (!success) {
      _showMembershipRequestFailure();
      return;
    }

    _showMessage('Your join request was cancelled.');
    ref
        .read(associationMembershipRequestActionProvider.notifier)
        .clearFeedback();
  }

  void _showMembershipRequestFailure() {
    final AssociationMembershipRequestFailure? failure = ref
        .read(associationMembershipRequestActionProvider)
        .failure;

    _showMessage(
      failure?.message ?? 'The join request could not be processed right now.',
    );

    ref
        .read(associationMembershipRequestActionProvider.notifier)
        .clearFeedback();
  }

  Future<void> _acceptInvitation(AssociationDetails details) async {
    final String? invitationId = details.invitationId;

    if (invitationId == null || invitationId.trim().isEmpty) {
      _showMessage('This invitation is no longer available.');
      return;
    }

    final bool confirmed = await _showConfirmation(
      title: 'Accept Invitation?',
      message:
          'You will become a member of this Jam3ete. '
          'Your receiving turn will be assigned later '
          'by the Jam3ete owner.',
      confirmLabel: 'Accept Invitation',
      destructive: false,
    );

    if (!confirmed || !mounted) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    final ReceivedAssociationInvitationActionResult? result = await ref
        .read(receivedAssociationInvitationActionProvider.notifier)
        .accept(invitationId: invitationId);

    if (!mounted) {
      return;
    }

    if (result == null) {
      setState(() {
        _isBusy = false;
      });

      await _showInvitationActionFailure();
      return;
    }

    _relationshipOverride = null;
    _pendingRequestedShares = null;

    ref.invalidate(associationDetailsProvider(widget.associationId));
    ref.invalidate(associationHomeProvider);

    setState(() {
      _isBusy = false;
    });

    _showMessage(
      'Invitation accepted. You are now a member of '
      '${result.associationName}.',
    );
  }

  Future<void> _rejectInvitation(AssociationDetails details) async {
    final String? invitationId = details.invitationId;

    if (invitationId == null || invitationId.trim().isEmpty) {
      _showMessage('This invitation is no longer available.');
      return;
    }

    final bool confirmed = await _showConfirmation(
      title: 'Decline Invitation?',
      message:
          'You will not become a member of this '
          'Jam3ete group. The invitation will move '
          'to your history.',
      confirmLabel: 'Decline Invitation',
      destructive: true,
    );

    if (!confirmed || !mounted) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    final ReceivedAssociationInvitationActionResult? result = await ref
        .read(receivedAssociationInvitationActionProvider.notifier)
        .decline(invitationId: invitationId);

    if (!mounted) {
      return;
    }

    if (result == null) {
      setState(() {
        _isBusy = false;
      });

      await _showInvitationActionFailure();
      return;
    }

    _relationshipOverride = null;
    _pendingRequestedShares = null;

    ref.invalidate(associationDetailsProvider(widget.associationId));
    ref.invalidate(associationHomeProvider);

    setState(() {
      _isBusy = false;
    });

    _showMessage('Invitation declined.');
  }

  Future<void> _showInvitationActionFailure() async {
    final ReceivedAssociationInvitationActionState actionState = ref.read(
      receivedAssociationInvitationActionProvider,
    );

    final ReceivedAssociationInvitationActionFailure? failure =
        actionState.failure;

    if (failure == null) {
      _showMessage('The invitation action could not be completed.');
      return;
    }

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

  void _openManagement(AssociationDetails details) {
    context.push(AppRoutes.associationManage(details.id));
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AssociationDetails> detailsState = ref.watch(
      associationDetailsProvider(widget.associationId),
    );

    return detailsState.when(
      loading: () => const _DetailsLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        return _DetailsErrorView(
          notFound: error is AssociationDetailsNotFoundException,
          onRetry: () {
            ref.invalidate(associationDetailsProvider(widget.associationId));
          },
        );
      },
      data: (AssociationDetails details) {
        final AssociationUserRelationship relationship =
            _relationshipOverride ?? details.relationship;

        final int? pendingShares =
            _pendingRequestedShares ?? details.pendingRequestedShares;

        return Column(
          children: <Widget>[
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  key: const Key('jam3ete_details_scroll_view'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 24),
                  children: <Widget>[
                    Jam3eteDetailsHeader(details: details),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Jam3eteDetailsStats(details: details),
                    ),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _CapacitySection(details: details),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _ConditionsSection(details: details),
                    ),
                    const SizedBox(height: 16),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: _TrainingNotice(),
                    ),
                  ],
                ),
              ),
            ),
            Material(
              color: Theme.of(context).colorScheme.surface,
              elevation: 8,
              shadowColor: Colors.black.withValues(alpha: 0.12),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Jam3eteRelationshipAction(
                    details: details,
                    relationship: relationship,
                    pendingRequestedShares: pendingShares,
                    isBusy: _isBusy,
                    onRequestToJoin: () {
                      _openSelectShares(details);
                    },
                    onCancelRequest: () {
                      _cancelJoinRequest(details);
                    },
                    onOpenManagement: () {
                      _openManagement(details);
                    },
                    onAcceptInvitation: () {
                      _acceptInvitation(details);
                    },
                    onRejectInvitation: () {
                      _rejectInvitation(details);
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _showConfirmation({
    required String title,
    required String message,
    required String confirmLabel,
    required bool destructive,
  }) async {
    final bool? result = await showDialog<bool>(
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
              child: const Text('Keep'),
            ),
            destructive
                ? FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext).pop(true);
                    },
                    child: Text(confirmLabel),
                  )
                : FilledButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(true);
                    },
                    child: Text(confirmLabel),
                  ),
          ],
        );
      },
    );

    return result ?? false;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _CapacitySection extends StatelessWidget {
  const _CapacitySection({required this.details});

  final AssociationDetails details;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 1,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Capacity & Participation',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            _SummaryRow(
              icon: Icons.pie_chart_outline_rounded,
              label: 'Total shares',
              value: '${details.totalShares}',
            ),
            const SizedBox(height: 12),
            _SummaryRow(
              icon: Icons.check_circle_outline_rounded,
              label: 'Filled shares',
              value: '${details.filledShares}',
            ),
            const SizedBox(height: 12),
            _SummaryRow(
              icon: Icons.group_outlined,
              label: 'Approved members',
              value: '${details.approvedMembers}',
            ),
            const SizedBox(height: 12),
            _SummaryRow(
              icon: Icons.event_available_outlined,
              label: 'Available shares',
              value: '${details.availableShares}',
            ),
          ],
        ),
      ),
    );
  }
}

class _ConditionsSection extends StatelessWidget {
  const _ConditionsSection({required this.details});

  final AssociationDetails details;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 1,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Conditions & Description',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              details.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            ...details.conditions.map((String condition) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 20,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        condition,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Icon(icon, color: colors.primary, size: 21),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.science_outlined, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Training mode: all shares, contributions, '
              'balances, and transfers are simulated.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsLoadingView extends StatelessWidget {
  const _DetailsLoadingView();

  @override
  Widget build(BuildContext context) {
    final Color placeholderColor = Theme.of(
      context,
    ).colorScheme.surfaceContainerHigh;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Container(
          height: 250,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.25,
          children: List<Widget>.generate(4, (_) {
            return Container(
              decoration: BoxDecoration(
                color: placeholderColor,
                borderRadius: BorderRadius.circular(17),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Container(
          height: 190,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ],
    );
  }
}

class _DetailsErrorView extends StatelessWidget {
  const _DetailsErrorView({required this.notFound, required this.onRetry});

  final bool notFound;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(28),
      children: <Widget>[
        const SizedBox(height: 90),
        Icon(
          notFound ? Icons.search_off_rounded : Icons.cloud_off_outlined,
          size: 58,
          color: notFound ? colors.primary : colors.error,
        ),
        const SizedBox(height: 18),
        Text(
          notFound
              ? 'This Jam3ete group could not be found.'
              : 'We could not load this information.',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          notFound
              ? 'It may no longer be available.'
              : 'Check your connection and try again.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (!notFound) ...<Widget>[
          const SizedBox(height: 20),
          Center(
            child: FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ),
        ],
      ],
    );
  }
}
