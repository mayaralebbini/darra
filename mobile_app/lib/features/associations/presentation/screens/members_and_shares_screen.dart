import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_members_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MembersAndSharesScreen extends ConsumerStatefulWidget {
  const MembersAndSharesScreen({required this.associationId, super.key});

  final String associationId;

  @override
  ConsumerState<MembersAndSharesScreen> createState() {
    return _MembersAndSharesScreenState();
  }
}

class _MembersAndSharesScreenState
    extends ConsumerState<MembersAndSharesScreen> {
  AssociationMembersSort _sort = AssociationMembersSort.receivingTurn;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AssociationMembersData> membersState = ref.watch(
      associationMembersProvider(widget.associationId),
    );

    final AssociationMemberActionState actionState = ref.watch(
      associationMemberActionProvider,
    );

    _listenToActionFeedback();

    final bool canInvite = membersState.asData?.value.canInviteMembers ?? false;
    return Column(
      key: const Key('members-and-shares-screen'),
      children: <Widget>[
        _MembersPageHeader(
          associationId: widget.associationId,
          canInvite: canInvite,
          onBack: _openManagement,
          onInvite: canInvite ? _openInvitations : null,
        ),
        Expanded(
          child: membersState.when(
            loading: () {
              return const AssociationMembersLoadingView();
            },
            error: (Object error, StackTrace stackTrace) {
              return _buildFailureView(error);
            },
            data: (AssociationMembersData data) {
              if (!data.permissions.canOpenMembers) {
                return AssociationMembersStateView(
                  icon: Icons.lock_person_outlined,
                  title: context.l10n.membersManagementAccessRequired,
                  message: context.l10n.membersOwnerOnly,
                );
              }

              return _buildMembersContent(data: data, actionState: actionState);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMembersContent({
    required AssociationMembersData data,
    required AssociationMemberActionState actionState,
  }) {
    final List<AssociationMemberSummary> sortedMembers = data.sortedMembers(
      _sort,
    );

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        key: const Key('members-and-shares-scroll-view'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          AssociationMembersStatsSection(data: data),
          if (data.isReadOnly) ...<Widget>[
            const SizedBox(height: 16),
            AssociationMembersReadOnlyBanner(status: data.status),
          ],
          const SizedBox(height: 26),
          AssociationMembersDirectoryHeader(
            sort: _sort,
            onSortChanged: (AssociationMembersSort value) {
              setState(() {
                _sort = value;
              });
            },
          ),
          const SizedBox(height: 13),
          ...sortedMembers.map((AssociationMemberSummary member) {
            final bool canAdjustShares = data.canAdjustSharesFor(member);

            final bool canAssignTurns = data.canAssignTurnsFor(member);

            final bool canRemoveMember = data.canRemoveMember(member);

            final bool hasManagementAction =
                canAdjustShares || canAssignTurns || canRemoveMember;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AssociationMemberCard(
                member: member,
                isSubmitting: actionState.isSubmittingFor(member.memberId),
                onTap: () {
                  _showMemberDetails(member);
                },
                onOpenActions: hasManagementAction
                    ? () {
                        _showMemberActions(data: data, member: member);
                      }
                    : null,
              ),
            );
          }),
          const SizedBox(height: 10),
          const AssociationMembersTrainingNotice(),
        ],
      ),
    );
  }

  Widget _buildFailureView(Object error) {
    final AssociationMembersFailure failure = error is AssociationMembersFailure
        ? error
        : AssociationMembersFailure.unknown();

    final IconData icon;
    final String title;

    switch (failure.type) {
      case AssociationMembersFailureType.notFound:
        icon = Icons.search_off_rounded;
        title = context.l10n.jam3eteNotFoundTitle;

      case AssociationMembersFailureType.permissionDenied:
        icon = Icons.lock_person_outlined;
        title = context.l10n.membersManagementAccessRequired;

      case AssociationMembersFailureType.managementDisabled:
        icon = Icons.block_outlined;
        title = context.l10n.membersManagementUnavailableTitle;

      case AssociationMembersFailureType.inconsistentData:
        icon = Icons.rule_folder_outlined;
        title = context.l10n.memberDataUnavailableTitle;

      case AssociationMembersFailureType.unavailable:
        icon = Icons.cloud_off_outlined;
        title = context.l10n.couldNotLoadMembers;

      case AssociationMembersFailureType.unknown:
        icon = Icons.error_outline_rounded;
        title = context.l10n.somethingWentWrong;
    }

    return AssociationMembersStateView(
      icon: icon,
      title: title,
      message: failure.message,
      onRetry: failure.canRetry
          ? () {
              ref.invalidate(associationMembersProvider(widget.associationId));
            }
          : null,
    );
  }

  void _listenToActionFeedback() {
    ref.listen<AssociationMemberActionState>(associationMemberActionProvider, (
      AssociationMemberActionState? previous,
      AssociationMemberActionState next,
    ) {
      if (next.isSuccess &&
          previous?.status != AssociationMemberActionStatus.success) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }

          final String message =
              next.successMessage ?? context.l10n.memberInformationUpdated;

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(message),
                behavior: SnackBarBehavior.floating,
              ),
            );

          ref.read(associationMemberActionProvider.notifier).clearFeedback();
        });

        return;
      }

      if (next.hasFailure &&
          previous?.status != AssociationMemberActionStatus.failure) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }

          final AssociationMemberActionFailure failure =
              next.failure ?? AssociationMemberActionFailure.unknown();

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  context.l10n.titleWithMessage(failure.title, failure.message),
                ),
                behavior: SnackBarBehavior.floating,
                action: failure.canRetry
                    ? SnackBarAction(
                        label: context.l10n.dismiss,
                        onPressed: () {},
                      )
                    : null,
              ),
            );

          ref.read(associationMemberActionProvider.notifier).clearFeedback();
        });
      }
    });
  }

  Future<void> _showMemberDetails(AssociationMemberSummary member) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return AssociationMemberDetailsSheet(member: member);
      },
    );
  }

  Future<void> _showMemberActions({
    required AssociationMembersData data,
    required AssociationMemberSummary member,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return AssociationMemberActionsSheet(
          member: member,
          canAdjustShares: data.canAdjustSharesFor(member),
          canAssignTurns: data.canAssignTurnsFor(member),
          canRemoveMember: data.canRemoveMember(member),
          onAdjustShares: () {
            _showAdjustSharesDialog(data: data, member: member);
          },
          onAssignTurns: () {
            _openReceivingSchedule(member.memberId);
          },
          onRemoveMember: () {
            _showRemoveMemberDialog(member);
          },
        );
      },
    );
  }

  Future<void> _showAdjustSharesDialog({
    required AssociationMembersData data,
    required AssociationMemberSummary member,
  }) async {
    final int maximumShares = member.sharesCount + data.availableShares;

    final int? sharesCount = await showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        return AdjustMemberSharesDialog(
          member: member,
          maximumShares: maximumShares,
        );
      },
    );

    if (!mounted || sharesCount == null || sharesCount == member.sharesCount) {
      return;
    }

    await ref
        .read(associationMemberActionProvider.notifier)
        .adjustShares(
          associationId: widget.associationId,
          memberId: member.memberId,
          sharesCount: sharesCount,
        );
  }

  Future<void> _showRemoveMemberDialog(AssociationMemberSummary member) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return RemoveAssociationMemberDialog(member: member);
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    await ref
        .read(associationMemberActionProvider.notifier)
        .removeMember(
          associationId: widget.associationId,
          memberId: member.memberId,
        );
  }

  Future<void> _refresh() async {
    ref
        .read(associationMembersStoreProvider.notifier)
        .remove(widget.associationId);

    ref.read(associationMemberActionProvider.notifier).reset();

    ref.invalidate(associationMembersProvider(widget.associationId));

    try {
      await ref.read(associationMembersProvider(widget.associationId).future);
    } catch (_) {
      // The refreshed provider exposes its failure through AsyncValue.
    }
  }

  void _openManagement() {
    context.go(AppRoutes.associationManage(widget.associationId));
  }

  void _openInvitations() {
    context.push('/associations/${widget.associationId}/manage/invite');
  }

  void _openReceivingSchedule(String memberId) {
    final String encodedMemberId = Uri.encodeComponent(memberId);

    context.push(
      '/associations/${widget.associationId}'
      '/manage/schedule?memberId=$encodedMemberId',
    );
  }
}

class _MembersPageHeader extends StatelessWidget {
  const _MembersPageHeader({
    required this.associationId,
    required this.canInvite,
    required this.onBack,
    required this.onInvite,
  });

  final String associationId;
  final bool canInvite;
  final VoidCallback onBack;
  final VoidCallback? onInvite;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Row(
        children: <Widget>[
          IconButton.filledTonal(
            key: const Key('members-back-button'),
            tooltip: context.l10n.backToManagement,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Text(
                  context.l10n.membersAndShares,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.ownerManagement,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton.filledTonal(
            key: const Key('invite-members-button'),
            tooltip: canInvite
                ? context.l10n.inviteMembersLower
                : context.l10n.invitationsCurrentlyUnavailable,
            onPressed: onInvite,
            icon: Icon(
              Icons.person_add_alt_1_rounded,
              color: canInvite ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
