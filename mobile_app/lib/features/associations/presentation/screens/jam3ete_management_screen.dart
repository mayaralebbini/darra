import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_management_finalization_panel.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_management_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class Jam3eteManagementScreen extends ConsumerWidget {
  const Jam3eteManagementScreen({required this.associationId, super.key});

  final String associationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AssociationManagementData> managementState = ref.watch(
      associationManagementProvider(associationId),
    );

    return managementState.when(
      loading: () {
        return const AssociationManagementLoadingView();
      },
      error: (Object error, StackTrace stackTrace) {
        return _buildFailureView(context, ref, error);
      },
      data: (AssociationManagementData data) {
        if (!data.permissions.canManage) {
          return const AssociationManagementStateView(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Management Access Required',
            message:
                'Only the Jam3ete owner can access '
                'this management area.',
          );
        }

        return RefreshIndicator(
          onRefresh: () {
            return _refresh(ref);
          },
          child: ListView(
            key: const Key('jam3ete-management-scroll-view'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: <Widget>[
              AssociationManagementSummaryCard(data: data),
              const SizedBox(height: 16),
              AssociationManagementFinalizationPanel(data: data),
              const SizedBox(height: 24),
              _ManagementHubHeader(data: data),
              const SizedBox(height: 14),
              _ManagementHubGrid(
                data: data,
                onOpenMembers: data.permissions.canOpenMembers
                    ? () {
                        context.push(_membersPath(data.associationId));
                      }
                    : null,
                onOpenSchedule: data.permissions.canOpenSchedule
                    ? () {
                        context.push(_schedulePath(data.associationId));
                      }
                    : null,
                onOpenJoinRequests: data.permissions.canOpenJoinRequests
                    ? () {
                        context.push(_joinRequestsPath(data.associationId));
                      }
                    : null,
                onOpenInvitations: data.canShareInvitation
                    ? () {
                        context.push(_invitationsPath(data.associationId));
                      }
                    : null,
              ),
              if (data.insight.isVisible) ...<Widget>[
                const SizedBox(height: 18),
                AssociationManagementInsightCard(insight: data.insight),
              ],
              const SizedBox(height: 18),
              AssociationManagementDetailsAction(
                onTap: () {
                  context.go(AppRoutes.associationDetails(data.associationId));
                },
              ),
              const SizedBox(height: 16),
              const _ManagementTrainingNotice(),
            ],
          ),
        );
      },
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(associationManagementProvider(associationId));

    try {
      await ref.read(associationManagementProvider(associationId).future);
    } catch (_) {
      // The refreshed provider exposes the failure through AsyncValue.
    }
  }

  Widget _buildFailureView(BuildContext context, WidgetRef ref, Object error) {
    final AssociationManagementLoadFailure failure =
        error is AssociationManagementLoadFailure
        ? error
        : const AssociationManagementLoadFailure.unknown();

    final IconData icon;
    final String title;

    switch (failure.type) {
      case AssociationManagementFailureType.notFound:
        icon = Icons.search_off_rounded;
        title = 'Jam3ete Not Found';

      case AssociationManagementFailureType.permissionDenied:
        icon = Icons.lock_person_outlined;
        title = 'Management Access Required';

      case AssociationManagementFailureType.managementDisabled:
        icon = Icons.block_outlined;
        title = 'Management Unavailable';

      case AssociationManagementFailureType.unavailable:
        icon = Icons.cloud_off_outlined;
        title = 'Could Not Load Management';

      case AssociationManagementFailureType.unknown:
        icon = Icons.error_outline_rounded;
        title = 'Something Went Wrong';
    }

    return AssociationManagementStateView(
      icon: icon,
      title: title,
      message: failure.message,
      onRetry: failure.canRetry
          ? () {
              ref.invalidate(associationManagementProvider(associationId));
            }
          : null,
    );
  }

  String _membersPath(String id) {
    return '/associations/$id/manage/members';
  }

  String _schedulePath(String id) {
    return '/associations/$id/manage/schedule';
  }

  String _joinRequestsPath(String id) {
    return '/associations/$id/manage/join-requests';
  }

  String _invitationsPath(String id) {
    return '/associations/$id/manage/invite';
  }
}

class _ManagementHubHeader extends StatelessWidget {
  const _ManagementHubHeader({required this.data});

  final AssociationManagementData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'Management Hub',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            data.isOwner ? 'OWNER VIEW' : 'MEMBER VIEW',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _ManagementHubGrid extends StatelessWidget {
  const _ManagementHubGrid({
    required this.data,
    required this.onOpenMembers,
    required this.onOpenSchedule,
    required this.onOpenJoinRequests,
    required this.onOpenInvitations,
  });

  final AssociationManagementData data;
  final VoidCallback? onOpenMembers;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenJoinRequests;
  final VoidCallback? onOpenInvitations;

  @override
  Widget build(BuildContext context) {
    final String joinRequestsSubtitle = data.pendingJoinRequestsCount > 0
        ? '${data.pendingJoinRequestsCount} awaiting review'
        : 'No pending requests';

    final String inviteSubtitle;

    if (data.isPrivate) {
      inviteSubtitle = data.canShareInvitation
          ? 'Share private join code'
          : 'Invitations unavailable';
    } else {
      inviteSubtitle = 'Share public Jam3ete';
    }

    return GridView.count(
      key: const Key('management-hub-grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 0.96,
      children: <Widget>[
        AssociationManagementTile(
          title: 'Members & Shares',
          subtitle: '${data.activeMembersCount} active members',
          icon: Icons.groups_outlined,
          enabled: data.permissions.canOpenMembers,
          onTap: onOpenMembers,
        ),
        AssociationManagementTile(
          title: 'Receiving Schedule',
          subtitle: 'View receiving turns',
          icon: Icons.event_repeat_rounded,
          enabled: data.permissions.canOpenSchedule,
          onTap: onOpenSchedule,
        ),
        AssociationManagementTile(
          title: 'Join Requests',
          subtitle: joinRequestsSubtitle,
          icon: Icons.person_add_alt_1_outlined,
          badgeText: data.pendingJoinRequestsCount > 0
              ? '${data.pendingJoinRequestsCount} PENDING'
              : null,
          enabled: data.permissions.canOpenJoinRequests,
          onTap: onOpenJoinRequests,
        ),
        AssociationManagementTile(
          title: 'Invite Members',
          subtitle: inviteSubtitle,
          icon: data.isPrivate ? Icons.key_outlined : Icons.share_outlined,
          emphasized: true,
          enabled: data.canShareInvitation,
          onTap: onOpenInvitations,
        ),
      ],
    );
  }
}

class _ManagementTrainingNotice extends StatelessWidget {
  const _ManagementTrainingNotice();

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
              'Training mode: all members, shares, schedules, '
              'payments, and wallet activity are simulated.',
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
