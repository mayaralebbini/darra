import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/notifications/domain/models/notification_models.dart';
import 'package:darra_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<NotificationsViewState> notificationsAsync = ref.watch(
      notificationsProvider,
    );

    return notificationsAsync.when(
      loading: () => const _NotificationsLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final DarraNotificationsFailure failure =
            error is DarraNotificationsFailure
            ? error
            : DarraNotificationsFailure.unknown();

        return _NotificationsBlockingErrorView(
          failure: failure,
          onRetry: failure.canRetry
              ? () {
                  ref.invalidate(notificationsProvider);
                }
              : null,
          onSignIn:
              failure.type ==
                  DarraNotificationsFailureType.authenticationRequired
              ? () {
                  context.go(AppRoutes.login);
                }
              : null,
        );
      },
      data: (NotificationsViewState state) {
        return _NotificationsContent(state: state);
      },
    );
  }
}

class _NotificationsContent extends ConsumerWidget {
  const _NotificationsContent({required this.state});

  final NotificationsViewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Map<String, List<DarraNotificationRecord>> groupedNotifications =
        _groupNotifications(state.notifications);

    return RefreshIndicator(
      onRefresh: () {
        return ref.read(notificationsProvider.notifier).refresh();
      },
      child: ListView(
        key: const Key('notifications-content'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: <Widget>[
          _NotificationsHeader(
            unreadCount: state.unreadCount,
            canMarkAllRead: state.canMarkAllRead,
            isMarkingAllRead: state.isMarkingAllRead,
            onMarkAllRead: () {
              _markAllRead(context, ref);
            },
          ),
          const SizedBox(height: 18),
          _NotificationFilters(
            selectedFilter: state.filter,
            enabled: !state.hasPendingReadAction && !state.isRefreshing,
            onSelected: (DarraNotificationFilter filter) {
              ref.read(notificationsProvider.notifier).applyFilter(filter);
            },
          ),
          if (state.isRefreshing) ...<Widget>[
            const SizedBox(height: 12),
            const LinearProgressIndicator(
              key: Key('notifications-refresh-progress'),
              minHeight: 2,
            ),
          ],
          if (state.contentFailure != null &&
              state.notifications.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            _InlineFailureCard(
              key: const Key('notifications-content-warning'),
              failure: state.contentFailure!,
              onRetry: state.contentFailure!.canRetry
                  ? () {
                      ref.read(notificationsProvider.notifier).retryContent();
                    }
                  : null,
            ),
          ],
          const SizedBox(height: 18),
          if (state.notifications.isEmpty)
            _NotificationsEmptyState(
              filter: state.filter,
              failure: state.contentFailure,
              onRetry: state.contentFailure?.canRetry == true
                  ? () {
                      ref.read(notificationsProvider.notifier).retryContent();
                    }
                  : null,
            )
          else
            ..._buildGroups(
              context: context,
              ref: ref,
              groupedNotifications: groupedNotifications,
            ),
          if (state.paginationFailure != null) ...<Widget>[
            const SizedBox(height: 16),
            _InlineFailureCard(
              key: const Key('notifications-pagination-error'),
              failure: state.paginationFailure!,
              onRetry: state.paginationFailure!.canRetry
                  ? () {
                      ref.read(notificationsProvider.notifier).retryLoadMore();
                    }
                  : null,
            ),
          ],
          if (state.hasMore) ...<Widget>[
            const SizedBox(height: 18),
            Center(
              child: FilledButton.tonalIcon(
                key: const Key('notifications-load-more'),
                onPressed: state.canLoadMore
                    ? () {
                        ref.read(notificationsProvider.notifier).loadMore();
                      }
                    : null,
                icon: state.isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.expand_more_rounded),
                label: Text(
                  state.isLoadingMore
                      ? context.l10n.loading
                      : context.l10n.loadMore,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildGroups({
    required BuildContext context,
    required WidgetRef ref,
    required Map<String, List<DarraNotificationRecord>> groupedNotifications,
  }) {
    final List<Widget> widgets = <Widget>[];

    for (final MapEntry<String, List<DarraNotificationRecord>> entry
        in groupedNotifications.entries) {
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: 22));
      }

      widgets.add(
        Text(
          entry.key.toUpperCase(),
          key: Key('notifications-group-${_keySafe(entry.key)}'),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: L10n.tracking(0.8),
          ),
        ),
      );

      widgets.add(const SizedBox(height: 8));

      widgets.add(
        DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          child: Column(
            children: <Widget>[
              for (int index = 0; index < entry.value.length; index++)
                _NotificationTile(
                  notification: entry.value[index],
                  showDivider: index != entry.value.length - 1,
                  isMarkingRead: state.isMarkingRead(
                    entry.value[index].normalizedNotificationId,
                  ),
                  onTap: () {
                    _handleNotificationTap(
                      context: context,
                      ref: ref,
                      notification: entry.value[index],
                    );
                  },
                ),
            ],
          ),
        ),
      );
    }

    return widgets;
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    if (!state.canMarkAllRead) {
      return;
    }

    final int previousUnreadCount = state.unreadCount;

    await ref.read(notificationsProvider.notifier).markAllRead();

    if (!context.mounted) {
      return;
    }

    final NotificationsViewState? latest = _currentState(ref);

    if (latest == null) {
      return;
    }

    final DarraNotificationsFailure? failure = latest.actionFailure;

    if (failure != null) {
      _showMessage(context, failure.message);
      ref.read(notificationsProvider.notifier).clearActionFailure();
      return;
    }

    if (previousUnreadCount > 0 && latest.unreadCount == 0) {
      _showMessage(context, context.l10n.notificationsAllMarkedRead);
    }
  }

  Future<void> _handleNotificationTap({
    required BuildContext context,
    required WidgetRef ref,
    required DarraNotificationRecord notification,
  }) async {
    if (notification.isUnread && !state.hasPendingReadAction) {
      final bool canContinueNavigation = await ref
          .read(notificationsProvider.notifier)
          .markRead(notification.normalizedNotificationId);

      if (!context.mounted || !canContinueNavigation) {
        return;
      }

      final NotificationsViewState? latest = _currentState(ref);

      if (latest == null) {
        return;
      }

      if (latest.actionFailure != null) {
        _showMessage(context, latest.actionFailure!.message);
        ref.read(notificationsProvider.notifier).clearActionFailure();
      }
    }

    if (!context.mounted) {
      return;
    }

    final DarraNotificationTarget? target = notification.target;

    if (target == null) {
      return;
    }

    if (!notification.canOpenTarget) {
      _showMessage(context, context.l10n.notificationTargetUnavailable);
      return;
    }

    final String? route = _routeForNotification(notification);

    if (route == null) {
      _showMessage(context, context.l10n.notificationTargetUnavailable);
      return;
    }

    context.push(route);
  }

  NotificationsViewState? _currentState(WidgetRef ref) {
    final AsyncValue<NotificationsViewState> value = ref.read(
      notificationsProvider,
    );

    return switch (value) {
      AsyncData<NotificationsViewState>(:final value) => value,
      _ => null,
    };
  }
}

class _NotificationsHeader extends StatelessWidget {
  const _NotificationsHeader({
    required this.unreadCount,
    required this.canMarkAllRead,
    required this.isMarkingAllRead,
    required this.onMarkAllRead,
  });

  final int unreadCount;
  final bool canMarkAllRead;
  final bool isMarkingAllRead;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.l10n.stayUpdated,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: L10n.tracking(1.0),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.inbox,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.notificationsUnreadCount(unreadCount),
                key: const Key('notifications-unread-count'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          key: const Key('notifications-mark-all-read'),
          onPressed: canMarkAllRead ? onMarkAllRead : null,
          icon: isMarkingAllRead
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.done_all_rounded),
          label: Text(context.l10n.markAllRead),
        ),
      ],
    );
  }
}

class _NotificationFilters extends StatelessWidget {
  const _NotificationFilters({
    required this.selectedFilter,
    required this.enabled,
    required this.onSelected,
  });

  final DarraNotificationFilter selectedFilter;
  final bool enabled;
  final ValueChanged<DarraNotificationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        key: const Key('notifications-filters'),
        scrollDirection: Axis.horizontal,
        itemCount: DarraNotificationFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final DarraNotificationFilter filter =
              DarraNotificationFilter.values[index];

          return ChoiceChip(
            key: Key('notifications-filter-${filter.name}'),
            label: Text(filter.displayLabel),
            selected: selectedFilter == filter,
            onSelected: enabled
                ? (bool selected) {
                    if (selected) {
                      onSelected(filter);
                    }
                  }
                : null,
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.showDivider,
    required this.isMarkingRead,
    required this.onTap,
  });

  final DarraNotificationRecord notification;
  final bool showDivider;
  final bool isMarkingRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool unread = notification.isUnread;
    final _NotificationVisual visual = _visualForNotification(
      notification,
      colors,
    );

    return InkWell(
      key: Key('notification-row-${notification.normalizedNotificationId}'),
      onTap: isMarkingRead ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: visual.backgroundColor,
              ),
              child: Icon(visual.icon, color: visual.foregroundColor, size: 23),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Container(
                padding: EdgeInsets.only(bottom: showDivider ? 14 : 16),
                decoration: BoxDecoration(
                  border: showDivider
                      ? Border(
                          bottom: BorderSide(
                            color: colors.outlineVariant.withValues(
                              alpha: 0.65,
                            ),
                          ),
                        )
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  notification.normalizedTitle,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: unread
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: unread
                                            ? colors.onSurface
                                            : colors.onSurfaceVariant,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _formatNotificationTime(notification.createdAt),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            notification.normalizedMessage,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: unread
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                ),
                          ),
                          if (notification.target != null) ...<Widget>[
                            const SizedBox(height: 8),
                            Row(
                              children: <Widget>[
                                Icon(
                                  notification.canOpenTarget
                                      ? Icons.arrow_forward_rounded
                                      : Icons.link_off_rounded,
                                  size: 16,
                                  color: notification.canOpenTarget
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  notification.canOpenTarget
                                      ? context.l10n.viewDetails
                                      : context.l10n.targetUnavailable,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: notification.canOpenTarget
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: isMarkingRead
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : AnimatedContainer(
                              key: Key(
                                'notification-unread-${notification.normalizedNotificationId}',
                              ),
                              duration: const Duration(milliseconds: 180),
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: unread
                                    ? colors.primary
                                    : Colors.transparent,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsEmptyState extends StatelessWidget {
  const _NotificationsEmptyState({
    required this.filter,
    required this.failure,
    required this.onRetry,
  });

  final DarraNotificationFilter filter;
  final DarraNotificationsFailure? failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (failure != null) {
      return _InlineFailureCard(
        key: const Key('notifications-empty-error'),
        failure: failure!,
        onRetry: onRetry,
      );
    }

    final ColorScheme colors = Theme.of(context).colorScheme;

    return Padding(
      key: const Key('notifications-empty-state'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Column(
        children: <Widget>[
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primaryContainer.withValues(alpha: 0.45),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 54,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            context.l10n.notificationsEmptyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            filter == DarraNotificationFilter.all
                ? context.l10n.notificationsEmptyAll
                : context.l10n.notificationsEmptyFilter(filter.displayLabel),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _InlineFailureCard extends StatelessWidget {
  const _InlineFailureCard({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final DarraNotificationsFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.info_outline_rounded, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              failure.message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onErrorContainer),
            ),
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(width: 8),
            TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ],
      ),
    );
  }
}

class _NotificationsBlockingErrorView extends StatelessWidget {
  const _NotificationsBlockingErrorView({
    required this.failure,
    required this.onRetry,
    required this.onSignIn,
  });

  final DarraNotificationsFailure failure;
  final VoidCallback? onRetry;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    final (String title, IconData icon) = switch (failure.type) {
      DarraNotificationsFailureType.authenticationRequired => (
        context.l10n.sessionRequired,
        Icons.lock_outline_rounded,
      ),
      DarraNotificationsFailureType.forbidden => (
        context.l10n.accessRestricted,
        Icons.shield_outlined,
      ),
      DarraNotificationsFailureType.network => (
        context.l10n.connectionProblem,
        Icons.wifi_off_rounded,
      ),
      _ => (
        context.l10n.notificationsUnavailable,
        Icons.notifications_off_outlined,
      ),
    };

    return ListView(
      key: const Key('notifications-blocking-error'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(28, 90, 28, 40),
      children: <Widget>[
        Icon(icon, size: 64, color: colors.primary),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          failure.message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        if (onRetry != null)
          FilledButton.icon(
            key: const Key('notifications-retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(context.l10n.tryAgain),
          ),
        if (onSignIn != null)
          FilledButton(
            key: const Key('notifications-sign-in'),
            onPressed: onSignIn,
            child: Text(context.l10n.signIn),
          ),
      ],
    );
  }
}

class _NotificationsLoadingView extends StatelessWidget {
  const _NotificationsLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('notifications-loading'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: <Widget>[
        Container(
          width: 120,
          height: 22,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 190,
          height: 16,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: List<Widget>.generate(
            4,
            (int index) => Expanded(
              child: Container(
                height: 38,
                margin: EdgeInsetsDirectional.only(end: index == 3 ? 0 : 8),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        for (int index = 0; index < 6; index++) ...<Widget>[
          Container(
            height: 94,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _NotificationVisual {
  const _NotificationVisual({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
}

_NotificationVisual _visualForNotification(
  DarraNotificationRecord notification,
  ColorScheme colors,
) {
  return switch (notification.module) {
    DarraNotificationModule.jam3ete => _NotificationVisual(
      icon: notification.type == DarraNotificationType.associationInvitation
          ? Icons.group_add_outlined
          : Icons.groups_2_outlined,
      backgroundColor: colors.primaryContainer.withValues(alpha: 0.58),
      foregroundColor: colors.primary,
    ),
    DarraNotificationModule.rentals => _NotificationVisual(
      icon:
          notification.type == DarraNotificationType.rentalTerminationRequested
          ? Icons.warning_amber_rounded
          : Icons.home_work_outlined,
      backgroundColor:
          notification.type == DarraNotificationType.rentalTerminationRequested
          ? colors.errorContainer.withValues(alpha: 0.62)
          : colors.secondaryContainer.withValues(alpha: 0.62),
      foregroundColor:
          notification.type == DarraNotificationType.rentalTerminationRequested
          ? colors.error
          : colors.onSecondaryContainer,
    ),
    DarraNotificationModule.wallet => _NotificationVisual(
      icon:
          notification.type == DarraNotificationType.paymentReceived ||
              notification.type == DarraNotificationType.paymentDue ||
              notification.type == DarraNotificationType.paymentUpdated
          ? Icons.receipt_long_outlined
          : Icons.account_balance_wallet_outlined,
      backgroundColor: colors.tertiaryContainer.withValues(alpha: 0.54),
      foregroundColor: colors.onTertiaryContainer,
    ),
    DarraNotificationModule.system => _NotificationVisual(
      icon: Icons.info_outline_rounded,
      backgroundColor: colors.surfaceContainerHighest,
      foregroundColor: colors.onSurfaceVariant,
    ),
  };
}

String? _routeForNotification(DarraNotificationRecord notification) {
  final DarraNotificationTarget? target = notification.target;

  if (target == null) {
    return null;
  }

  return switch (target) {
    AssociationDetailsNotificationTarget(:final associationId) =>
      AppRoutes.associationDetails(associationId),
    AssociationInvitationsNotificationTarget() =>
      AppRoutes.associationsInvitations,
    AssociationJoinRequestNotificationTarget(:final associationId) =>
      switch (notification.type) {
        DarraNotificationType.associationJoinRequest =>
          AppRoutes.associationManagementJoinRequests(associationId),
        DarraNotificationType.associationJoinRequestApproved =>
          AppRoutes.associationDetails(associationId),
        _ => null,
      },
    RentalDetailsNotificationTarget(:final contractId) =>
      AppRoutes.rentalDetails(contractId),
    RentalVerificationRequestNotificationTarget(:final requestId) =>
      AppRoutes.rentalVerificationRequest(requestId),
    RentalTenantReviewNotificationTarget(:final contractId) =>
      AppRoutes.rentalTenantReview(contractId),
    RentalTerminationReviewNotificationTarget(
      :final contractId,
      :final requestId,
    ) =>
      AppRoutes.rentalTerminationReview(contractId, requestId),
    PaymentDetailsNotificationTarget(:final paymentId) =>
      AppRoutes.walletPaymentDetails(paymentId),
    TransactionDetailsNotificationTarget(:final transactionId) =>
      AppRoutes.walletTransactionDetails(transactionId),
  };
}

Map<String, List<DarraNotificationRecord>> _groupNotifications(
  List<DarraNotificationRecord> notifications,
) {
  final Map<String, List<DarraNotificationRecord>> groups =
      <String, List<DarraNotificationRecord>>{};

  for (final DarraNotificationRecord notification in notifications) {
    final String label = _groupLabel(notification.createdAt);

    groups.putIfAbsent(label, () => <DarraNotificationRecord>[]);

    groups[label]!.add(notification);
  }

  return groups;
}

String _groupLabel(DateTime value) {
  final DateTime localValue = value.toLocal();
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime notificationDate = DateTime(
    localValue.year,
    localValue.month,
    localValue.day,
  );

  final int dayDifference = today.difference(notificationDate).inDays;

  if (dayDifference == 0) {
    return L10n.current.today;
  }

  if (dayDifference == 1) {
    return L10n.current.yesterday;
  }

  return L10n.current.dateMonthDayYear(
    _monthName(localValue.month),
    localValue.day,
    localValue.year,
  );
}

String _formatNotificationTime(DateTime value) {
  final DateTime localValue = value.toLocal();
  final DateTime now = DateTime.now();
  final Duration difference = now.difference(localValue);

  if (!difference.isNegative && difference.inMinutes < 1) {
    return L10n.current.now;
  }

  if (!difference.isNegative && difference.inHours < 1) {
    return L10n.current.minutesAgo(difference.inMinutes);
  }

  if (!difference.isNegative && difference.inHours < 24) {
    return L10n.current.hoursAgo(difference.inHours);
  }

  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime notificationDate = DateTime(
    localValue.year,
    localValue.month,
    localValue.day,
  );

  if (today.difference(notificationDate).inDays == 1) {
    return L10n.current.yesterday;
  }

  return L10n.current.dateMonthDay(
    _monthName(localValue.month),
    localValue.day,
  );
}

String _monthName(int month) {
  final List<String> months = L10n.monthShortNames;

  if (month < 1 || month > 12) {
    return '';
  }

  return months[month - 1];
}

String _keySafe(String value) {
  return value
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
