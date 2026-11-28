import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/association_join_requests_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_join_requests_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_join_requests_widgets.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_management_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class JoinRequestsScreen extends ConsumerWidget {
  const JoinRequestsScreen({required this.associationId, super.key});

  final String associationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AssociationJoinRequestsData> requestsState = ref.watch(
      associationJoinRequestsProvider(associationId),
    );

    final AssociationJoinRequestActionState actionState = ref.watch(
      associationJoinRequestActionProvider,
    );

    return requestsState.when(
      loading: () {
        return const AssociationManagementLoadingView();
      },
      error: (Object error, StackTrace stackTrace) {
        return _buildFailureView(context: context, ref: ref, error: error);
      },
      data: (AssociationJoinRequestsData data) {
        if (!data.permissions.canReview) {
          return AssociationManagementStateView(
            icon: Icons.lock_person_outlined,
            title: context.l10n.joinRequestsAccessRequired,
            message: context.l10n.joinRequestsOwnerOnly,
          );
        }

        return RefreshIndicator(
          onRefresh: () {
            return _refresh(ref);
          },
          child: ListView(
            key: const Key('join-requests-scroll-view'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: <Widget>[
              AssociationJoinRequestsSummaryCard(data: data),
              const SizedBox(height: 20),

              if (data.isReadOnly) ...<Widget>[
                const AssociationJoinRequestsReadOnlyBanner(),
                const SizedBox(height: 20),
              ],

              if (!data.hasPendingRequests)
                AssociationJoinRequestsEmptyView(
                  onRefresh: () {
                    _refresh(ref);
                  },
                )
              else ...<Widget>[
                _RequestsSectionHeader(count: data.pendingRequestsCount),
                const SizedBox(height: 12),
                ...data.pendingRequests.map((
                  AssociationJoinRequestSummary request,
                ) {
                  final bool isProcessing = actionState.isWorkingFor(
                    request.requestId,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: AssociationJoinRequestCard(
                      request: request,
                      actionsEnabled: data.canReview && !actionState.isWorking,
                      isProcessing: isProcessing,
                      onApprove: data.canReview
                          ? () {
                              _confirmApprove(
                                context: context,
                                ref: ref,
                                request: request,
                              );
                            }
                          : null,
                      onReject: data.canReview
                          ? () {
                              _confirmReject(
                                context: context,
                                ref: ref,
                                request: request,
                              );
                            }
                          : null,
                    ),
                  );
                }),
              ],

              const SizedBox(height: 4),
              const _JoinRequestsTrainingNotice(),
            ],
          ),
        );
      },
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(associationJoinRequestsProvider(associationId));

    try {
      await ref.read(associationJoinRequestsProvider(associationId).future);
    } catch (_) {
      // The provider exposes the refreshed error through AsyncValue.
    }
  }

  Future<void> _confirmApprove({
    required BuildContext context,
    required WidgetRef ref,
    required AssociationJoinRequestSummary request,
  }) async {
    final String sharesLabel = context.l10n.sharesCountLower(
      request.requestedShares,
    );

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          key: Key('approve-join-request-dialog-${request.requestId}'),
          title: Text(context.l10n.approveJoinRequestQuestion),
          content: Text(
            context.l10n.approveJoinRequestMessage(
              request.fullName,
              request.fullName,
              sharesLabel,
            ),
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('approve-join-request-cancel-button'),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              key: const Key('approve-join-request-confirm-button'),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(context.l10n.approve),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final AssociationJoinRequestActionResult? result = await ref
        .read(associationJoinRequestActionProvider.notifier)
        .approve(associationId: associationId, requestId: request.requestId);

    if (!context.mounted) {
      return;
    }

    if (result == null) {
      _showActionFailure(context, ref);
      return;
    }

    _showApprovalSuccess(context: context, ref: ref, result: result);
  }

  Future<void> _confirmReject({
    required BuildContext context,
    required WidgetRef ref,
    required AssociationJoinRequestSummary request,
  }) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          key: Key('reject-join-request-dialog-${request.requestId}'),
          title: Text(context.l10n.rejectJoinRequestQuestion),
          content: Text(
            context.l10n.rejectJoinRequestMessage(request.fullName),
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('reject-join-request-cancel-button'),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              key: const Key('reject-join-request-confirm-button'),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(context.l10n.reject),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final AssociationJoinRequestActionResult? result = await ref
        .read(associationJoinRequestActionProvider.notifier)
        .reject(associationId: associationId, requestId: request.requestId);

    if (!context.mounted) {
      return;
    }

    if (result == null) {
      _showActionFailure(context, ref);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.applicantRejected(result.applicantName)),
        ),
      );

    ref.read(associationJoinRequestActionProvider.notifier).clearFeedback();
  }

  void _showApprovalSuccess({
    required BuildContext context,
    required WidgetRef ref,
    required AssociationJoinRequestActionResult result,
  }) {
    final int turnsNeeded = result.receivingTurnsNeeded;

    final String message = context.l10n.joinRequestApprovedTurnsNeeded(
      result.applicantName,
      turnsNeeded,
    );

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: result.canAssignReceivingTurn
            ? SnackBarAction(
                label: context.l10n.assignTurn,
                onPressed: () {
                  final String? memberId = result.approvedMemberId;

                  if (memberId == null || memberId.trim().isEmpty) {
                    return;
                  }

                  context.push(
                    AppRoutes.associationSchedule(
                      associationId,
                      memberId: memberId,
                    ),
                  );
                },
              )
            : null,
      ),
    );

    ref.read(associationJoinRequestActionProvider.notifier).clearFeedback();
  }

  void _showActionFailure(BuildContext context, WidgetRef ref) {
    final AssociationJoinRequestActionState actionState = ref.read(
      associationJoinRequestActionProvider,
    );

    final AssociationJoinRequestActionFailure failure =
        actionState.failure ?? AssociationJoinRequestActionFailure.unknown();

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(failure.message),
        action: failure.canRetry
            ? SnackBarAction(
                label: context.l10n.refresh,
                onPressed: () {
                  ref.invalidate(
                    associationJoinRequestsProvider(associationId),
                  );
                },
              )
            : null,
      ),
    );

    ref.read(associationJoinRequestActionProvider.notifier).clearFeedback();
  }

  Widget _buildFailureView({
    required BuildContext context,
    required WidgetRef ref,
    required Object error,
  }) {
    final AssociationJoinRequestsFailure failure =
        error is AssociationJoinRequestsFailure
        ? error
        : AssociationJoinRequestsFailure.unknown();

    final IconData icon;
    final String title;

    switch (failure.type) {
      case AssociationJoinRequestsFailureType.notFound:
        icon = Icons.search_off_rounded;
        title = context.l10n.jam3eteNotFoundTitle;

      case AssociationJoinRequestsFailureType.permissionDenied:
        icon = Icons.lock_person_outlined;
        title = context.l10n.joinRequestsAccessRequired;

      case AssociationJoinRequestsFailureType.managementDisabled:
        icon = Icons.block_outlined;
        title = context.l10n.joinRequestsUnavailableTitle;

      case AssociationJoinRequestsFailureType.unavailable:
        icon = Icons.cloud_off_outlined;
        title = context.l10n.couldNotLoadRequests;

      case AssociationJoinRequestsFailureType.inconsistentData:
        icon = Icons.sync_problem_rounded;
        title = context.l10n.requestDataNeedsRefresh;

      case AssociationJoinRequestsFailureType.unknown:
        icon = Icons.error_outline_rounded;
        title = context.l10n.somethingWentWrong;
    }

    return AssociationManagementStateView(
      icon: icon,
      title: title,
      message: failure.message,
      onRetry: failure.canRetry
          ? () {
              ref.invalidate(associationJoinRequestsProvider(associationId));
            }
          : null,
    );
  }
}

class _RequestsSectionHeader extends StatelessWidget {
  const _RequestsSectionHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            context.l10n.currentQueue,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          context.l10n.requestsCount(count),
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _JoinRequestsTrainingNotice extends StatelessWidget {
  const _JoinRequestsTrainingNotice();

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
              context.l10n.joinRequestsTrainingNotice,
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
