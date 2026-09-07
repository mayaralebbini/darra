import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_group_card.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_pending_action_card.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_quick_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class Jam3eteHomeScreen extends ConsumerStatefulWidget {
  const Jam3eteHomeScreen({super.key});

  @override
  ConsumerState<Jam3eteHomeScreen> createState() =>
      _Jam3eteHomeScreenState();
}

class _Jam3eteHomeScreenState
    extends ConsumerState<Jam3eteHomeScreen> {
  AssociationHomeTab _selectedTab =
      AssociationHomeTab.created;

  Future<void> _refresh() async {
    ref.invalidate(associationHomeProvider);
    await ref.read(associationHomeProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AssociationHomeData> homeState =
        ref.watch(associationHomeProvider);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          20,
          22,
          20,
          36,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _HeroSection(),
            const SizedBox(height: 28),
            _QuickActions(
              invitationCount: homeState.when(
                data: (AssociationHomeData data) =>
                    data.invitationCount,
                loading: () => 0,
                error: (_, _) => 0,
              ),
            ),
            const SizedBox(height: 30),
            homeState.when(
              loading: () => const _LoadingContent(),
              error: (_, _) => _ErrorContent(
                onRetry: () {
                  ref.invalidate(associationHomeProvider);
                },
              ),
              data: _buildLoadedContent,
            ),
            const SizedBox(height: 24),
            const _TrainingNotice(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedContent(AssociationHomeData data) {
    final List<AssociationGroupSummary> selectedGroups =
        data.groupsFor(_selectedTab);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SummaryCounts(data: data),
        const SizedBox(height: 28),
        Text(
          'My Jam3ete Groups',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 14),
        SegmentedButton<AssociationHomeTab>(
          showSelectedIcon: false,
          segments: AssociationHomeTab.values
              .map(
                (AssociationHomeTab tab) =>
                    ButtonSegment<AssociationHomeTab>(
                  value: tab,
                  label: Text(tab.label),
                ),
              )
              .toList(),
          selected: <AssociationHomeTab>{
            _selectedTab,
          },
          onSelectionChanged:
              (Set<AssociationHomeTab> selection) {
            setState(() {
              _selectedTab = selection.first;
            });
          },
        ),
        const SizedBox(height: 18),
        if (selectedGroups.isEmpty)
          _EmptyTabState(tab: _selectedTab)
        else
          ...selectedGroups.map(
            (AssociationGroupSummary group) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Jam3eteGroupCard(
                group: group,
                onTap: () {
                  final String route =
                      group.role == AssociationRole.owner
                          ? AppRoutes.associationManage(
                              group.id,
                            )
                          : AppRoutes.associationDetails(
                              group.id,
                            );

                  context.push(route);
                },
              ),
            ),
          ),
        if (data.pendingActions.isNotEmpty) ...<Widget>[
          const SizedBox(height: 20),
          Text(
            'Needs Attention',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 14),
          ...data.pendingActions.map(
            (AssociationPendingAction action) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Jam3etePendingActionCard(
                action: action,
                onReview: () {
                  final String route =
                      action.type ==
                              AssociationPendingActionType
                                  .invitation
                          ? AppRoutes.associationsInvitations
                          : AppRoutes.associationManagementJoinRequests(
                              action.associationId,
                            );

                  context.push(route);
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0x0D000666),
            Color(0x1A000666),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'SOCIAL SAVINGS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Community Pools',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Manage your Jam3ete groups, contributions, '
                  'members, and receiving cycles with clear '
                  'simulated tracking.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.groups_2_outlined,
              color: theme.colorScheme.primary,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.invitationCount,
  });

  final int invitationCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Quick Actions',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: <Widget>[
            Jam3eteQuickAction(
              label: 'Browse Public',
              icon: Icons.explore_outlined,
              onTap: () {
                context.push(
                  AppRoutes.associationsPublic,
                );
              },
            ),
            Jam3eteQuickAction(
              label: 'Join by Code',
              icon: Icons.key_outlined,
              onTap: () {
                context.push(
                  AppRoutes.associationsJoinCode,
                );
              },
            ),
            Jam3eteQuickAction(
              label: 'Create Jam3ete',
              icon: Icons.add_circle_outline,
              onTap: () {
                context.push(
                  AppRoutes.associationsCreate,
                );
              },
            ),
            Jam3eteQuickAction(
              label: 'Invitations',
              icon: Icons.mail_outline,
              badgeCount: invitationCount,
              onTap: () {
                context.push(
                  AppRoutes.associationsInvitations,
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryCounts extends StatelessWidget {
  const _SummaryCounts({
    required this.data,
  });

  final AssociationHomeData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _CountCard(
            label: 'Created',
            count: data.createdCount,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _CountCard(
            label: 'Joined',
            count: data.joinedCount,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _CountCard(
            label: 'Pending',
            count: data.pendingCount,
          ),
        ),
      ],
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.label,
    required this.count,
  });

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTabState extends StatelessWidget {
  const _EmptyTabState({
    required this.tab,
  });

  final AssociationHomeTab tab;

  @override
  Widget build(BuildContext context) {
    final String message = switch (tab) {
      AssociationHomeTab.created =>
        'You have not created any Jam3ete groups yet.',
      AssociationHomeTab.joined =>
        'You have not joined any Jam3ete groups yet.',
      AssociationHomeTab.pending =>
        'You have no pending Jam3ete requests.',
    };

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.inbox_outlined,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List<Widget>.generate(
        3,
        (int index) => Container(
          height: index == 0 ? 78 : 190,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors =
        Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.cloud_off_outlined,
            color: colors.onErrorContainer,
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            'We could not load your Jam3ete information.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onErrorContainer,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Training mode — all Jam3ete activity is simulated.',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context)
                .colorScheme
                .onSurfaceVariant,
          ),
    );
  }
}
