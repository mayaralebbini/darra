import 'package:darra_app/core/network/api_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/notifications_repository.dart';
import '../../domain/models/notification_models.dart';
import 'notification_unread_count_provider.dart';
import 'notifications_repository_provider.dart';

typedef NotificationsPageLoader =
    Future<DarraNotificationsPage> Function(DarraNotificationsQuery query);

typedef NotificationMarkReadLoader =
    Future<DarraNotificationReadResult> Function(String notificationId);

typedef NotificationsMarkAllReadLoader =
    Future<DarraNotificationsReadAllResult> Function();

final notificationsPageLoaderProvider = Provider<NotificationsPageLoader>((
  Ref ref,
) {
  final NotificationsRepository repository = ref.watch(
    notificationsRepositoryProvider,
  );

  return (DarraNotificationsQuery query) async {
    try {
      return await repository.getNotifications(query);
    } on ApiFailure catch (failure) {
      throw _mapNotificationsFailure(failure);
    }
  };
});

final notificationMarkReadLoaderProvider = Provider<NotificationMarkReadLoader>(
  (Ref ref) {
    final NotificationsRepository repository = ref.watch(
      notificationsRepositoryProvider,
    );

    return (String notificationId) async {
      try {
        return await repository.markRead(notificationId);
      } on ApiFailure catch (failure) {
        throw _mapNotificationsFailure(failure);
      }
    };
  },
);

final notificationsMarkAllReadLoaderProvider =
    Provider<NotificationsMarkAllReadLoader>((Ref ref) {
      final NotificationsRepository repository = ref.watch(
        notificationsRepositoryProvider,
      );

      return () async {
        try {
          return await repository.markAllRead();
        } on ApiFailure catch (failure) {
          throw _mapNotificationsFailure(failure);
        }
      };
    });

final notificationsProvider =
    AsyncNotifierProvider<NotificationsController, NotificationsViewState>(
      NotificationsController.new,
      retry: (int retryCount, Object error) => null,
    );

class NotificationsViewState {
  const NotificationsViewState({
    required this.filter,
    required this.notifications,
    required this.unreadCount,
    required this.hasMore,
    this.nextCursor,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.isMarkingAllRead = false,
    this.markingReadIds = const <String>{},
    this.contentFailure,
    this.paginationFailure,
    this.actionFailure,
  });

  final DarraNotificationFilter filter;
  final List<DarraNotificationRecord> notifications;
  final int unreadCount;
  final bool hasMore;
  final String? nextCursor;

  final bool isRefreshing;
  final bool isLoadingMore;
  final bool isMarkingAllRead;

  final Set<String> markingReadIds;

  final DarraNotificationsFailure? contentFailure;
  final DarraNotificationsFailure? paginationFailure;
  final DarraNotificationsFailure? actionFailure;

  bool get isEmpty => notifications.isEmpty;

  bool get hasUnread => unreadCount > 0;

  bool get hasPendingReadAction {
    return isMarkingAllRead || markingReadIds.isNotEmpty;
  }

  bool get canMarkAllRead {
    return unreadCount > 0 && !isMarkingAllRead && markingReadIds.isEmpty;
  }

  bool get canLoadMore {
    return hasMore &&
        !isRefreshing &&
        !isLoadingMore &&
        !hasPendingReadAction &&
        nextCursor?.trim().isNotEmpty == true;
  }

  bool get hasBlockingContentFailure {
    return contentFailure != null && notifications.isEmpty;
  }

  bool isMarkingRead(String notificationId) {
    return markingReadIds.contains(notificationId.trim());
  }

  NotificationsViewState copyWith({
    DarraNotificationFilter? filter,
    List<DarraNotificationRecord>? notifications,
    int? unreadCount,
    bool? hasMore,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? isMarkingAllRead,
    Set<String>? markingReadIds,
    DarraNotificationsFailure? contentFailure,
    bool clearContentFailure = false,
    DarraNotificationsFailure? paginationFailure,
    bool clearPaginationFailure = false,
    DarraNotificationsFailure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return NotificationsViewState(
      filter: filter ?? this.filter,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isMarkingAllRead: isMarkingAllRead ?? this.isMarkingAllRead,
      markingReadIds: markingReadIds ?? this.markingReadIds,
      contentFailure: clearContentFailure
          ? null
          : contentFailure ?? this.contentFailure,
      paginationFailure: clearPaginationFailure
          ? null
          : paginationFailure ?? this.paginationFailure,
      actionFailure: clearActionFailure
          ? null
          : actionFailure ?? this.actionFailure,
    );
  }
}

class NotificationsController extends AsyncNotifier<NotificationsViewState> {
  @override
  Future<NotificationsViewState> build() async {
    final NotificationsPageLoader loader = ref.watch(
      notificationsPageLoaderProvider,
    );

    try {
      final DarraNotificationsPage page = await loader(
        const DarraNotificationsQuery(filter: DarraNotificationFilter.all),
      );

      _validatePage(page);

      _synchronizeUnreadCount(page.unreadCount);

      return NotificationsViewState(
        filter: DarraNotificationFilter.all,
        notifications: List<DarraNotificationRecord>.unmodifiable(
          page.notifications,
        ),
        unreadCount: page.unreadCount,
        hasMore: page.hasMore,
        nextCursor: page.nextCursor,
      );
    } on DarraNotificationsFailure catch (failure) {
      if (_shouldHideProtectedNotificationData(failure)) {
        _setAuthoritativeUnreadCount(0);
      }

      rethrow;
    } catch (_) {
      throw DarraNotificationsFailure.unknown();
    }
  }

  Future<void> applyFilter(DarraNotificationFilter filter) async {
    final NotificationsViewState? current = _currentValue;

    if (current == null ||
        current.hasPendingReadAction ||
        current.filter == filter) {
      return;
    }

    state = AsyncData<NotificationsViewState>(
      current.copyWith(
        filter: filter,
        notifications: const <DarraNotificationRecord>[],
        hasMore: false,
        clearNextCursor: true,
        isRefreshing: true,
        isLoadingMore: false,
        clearContentFailure: true,
        clearPaginationFailure: true,
        clearActionFailure: true,
      ),
    );

    await _reloadFirstPage(filter);
  }

  Future<void> refresh() async {
    final NotificationsViewState? current = _currentValue;

    if (current == null) {
      ref.invalidateSelf();
      return;
    }

    if (current.hasPendingReadAction) {
      return;
    }

    state = AsyncData<NotificationsViewState>(
      current.copyWith(
        isRefreshing: true,
        isLoadingMore: false,
        clearContentFailure: true,
        clearPaginationFailure: true,
        clearActionFailure: true,
      ),
    );

    await _reloadFirstPage(current.filter, preserveCurrentItemsOnFailure: true);
  }

  Future<void> retryContent() async {
    final NotificationsViewState? current = _currentValue;

    if (current == null) {
      ref.invalidateSelf();
      return;
    }

    if (current.hasPendingReadAction) {
      return;
    }

    state = AsyncData<NotificationsViewState>(
      current.copyWith(
        isRefreshing: true,
        clearContentFailure: true,
        clearPaginationFailure: true,
        clearActionFailure: true,
      ),
    );

    await _reloadFirstPage(current.filter);
  }

  Future<void> loadMore() async {
    final NotificationsViewState? current = _currentValue;

    if (current == null || !current.canLoadMore) {
      return;
    }

    final String cursor = current.nextCursor!.trim();

    state = AsyncData<NotificationsViewState>(
      current.copyWith(
        isLoadingMore: true,
        clearPaginationFailure: true,
        clearActionFailure: true,
      ),
    );

    try {
      final NotificationsPageLoader loader = ref.read(
        notificationsPageLoaderProvider,
      );

      final DarraNotificationsPage page = await loader(
        DarraNotificationsQuery(filter: current.filter, cursor: cursor),
      );

      _validatePage(page);

      final List<DarraNotificationRecord> combined = <DarraNotificationRecord>[
        ...current.notifications,
        ...page.notifications,
      ];

      _validateCombinedNotifications(combined);

      final NotificationsViewState latest = _currentValue ?? current;

      state = AsyncData<NotificationsViewState>(
        latest.copyWith(
          notifications: List<DarraNotificationRecord>.unmodifiable(combined),
          unreadCount: page.unreadCount,
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          clearNextCursor: !page.hasMore,
          isLoadingMore: false,
          clearPaginationFailure: true,
        ),
      );

      _synchronizeUnreadCount(page.unreadCount);
    } on DarraNotificationsFailure catch (failure) {
      if (_shouldHideProtectedNotificationData(failure)) {
        _setProtectedFailure(failure);
        return;
      }

      final NotificationsViewState latest = _currentValue ?? current;

      state = AsyncData<NotificationsViewState>(
        latest.copyWith(isLoadingMore: false, paginationFailure: failure),
      );
    } catch (_) {
      final NotificationsViewState latest = _currentValue ?? current;

      state = AsyncData<NotificationsViewState>(
        latest.copyWith(
          isLoadingMore: false,
          paginationFailure: DarraNotificationsFailure.unknown(),
        ),
      );
    }
  }

  Future<void> retryLoadMore() async {
    await loadMore();
  }

  Future<bool> markRead(String notificationId) async {
    final NotificationsViewState? current = _currentValue;
    final String normalizedId = notificationId.trim();

    if (current == null ||
        normalizedId.isEmpty ||
        current.hasPendingReadAction) {
      return false;
    }

    final int notificationIndex = current.notifications.indexWhere((
      DarraNotificationRecord notification,
    ) {
      return notification.normalizedNotificationId == normalizedId;
    });

    if (notificationIndex < 0) {
      return false;
    }

    final DarraNotificationRecord original =
        current.notifications[notificationIndex];

    if (original.isRead) {
      return true;
    }

    final int previousUnreadCount = current.unreadCount;

    final DateTime optimisticReadAt = _notBefore(
      DateTime.now(),
      original.createdAt,
    );

    final List<DarraNotificationRecord> optimisticNotifications =
        List<DarraNotificationRecord>.of(current.notifications);

    optimisticNotifications[notificationIndex] = original.copyWith(
      readAt: optimisticReadAt,
    );

    final Set<String> markingIds = <String>{
      ...current.markingReadIds,
      normalizedId,
    };

    final int optimisticUnreadCount = previousUnreadCount > 0
        ? previousUnreadCount - 1
        : 0;

    state = AsyncData<NotificationsViewState>(
      current.copyWith(
        notifications: List<DarraNotificationRecord>.unmodifiable(
          optimisticNotifications,
        ),
        unreadCount: optimisticUnreadCount,
        markingReadIds: Set<String>.unmodifiable(markingIds),
        clearActionFailure: true,
      ),
    );

    ref.read(notificationUnreadCountProvider.notifier).markOneRead();

    try {
      final NotificationMarkReadLoader loader = ref.read(
        notificationMarkReadLoaderProvider,
      );

      final DarraNotificationReadResult result = await loader(normalizedId);

      _validateReadResult(
        requestedNotificationId: normalizedId,
        original: original,
        result: result,
      );

      final NotificationsViewState latest = _currentValue ?? current;

      final List<DarraNotificationRecord> updated = latest.notifications
          .map((DarraNotificationRecord notification) {
            if (notification.normalizedNotificationId != normalizedId) {
              return notification;
            }

            return notification.copyWith(readAt: result.readAt);
          })
          .toList(growable: false);

      final Set<String> updatedMarkingIds = <String>{...latest.markingReadIds}
        ..remove(normalizedId);

      state = AsyncData<NotificationsViewState>(
        latest.copyWith(
          notifications: List<DarraNotificationRecord>.unmodifiable(updated),
          unreadCount: result.unreadCount,
          markingReadIds: Set<String>.unmodifiable(updatedMarkingIds),
          clearActionFailure: true,
        ),
      );

      _setAuthoritativeUnreadCount(result.unreadCount);
      return true;
    } on DarraNotificationsFailure catch (failure) {
      if (_shouldHideProtectedNotificationData(failure)) {
        _setProtectedFailure(failure);
        return false;
      }

      _rollbackMarkRead(
        notificationId: normalizedId,
        original: original,
        previousUnreadCount: previousUnreadCount,
        failure: failure,
      );
      return true;
    } catch (_) {
      _rollbackMarkRead(
        notificationId: normalizedId,
        original: original,
        previousUnreadCount: previousUnreadCount,
        failure: DarraNotificationsFailure.unknown(),
      );
      return true;
    }
  }

  Future<void> markAllRead() async {
    final NotificationsViewState? current = _currentValue;

    if (current == null || !current.canMarkAllRead) {
      return;
    }

    final List<DarraNotificationRecord> previousNotifications =
        current.notifications;

    final Set<String> previouslyUnreadIds = previousNotifications
        .where((DarraNotificationRecord notification) => notification.isUnread)
        .map(
          (DarraNotificationRecord notification) =>
              notification.normalizedNotificationId,
        )
        .toSet();

    final int previousUnreadCount = current.unreadCount;
    final DateTime optimisticReadAt = DateTime.now();

    final List<DarraNotificationRecord> optimisticNotifications = current
        .notifications
        .map((DarraNotificationRecord notification) {
          if (notification.isRead) {
            return notification;
          }

          return notification.copyWith(
            readAt: _notBefore(optimisticReadAt, notification.createdAt),
          );
        })
        .toList(growable: false);

    state = AsyncData<NotificationsViewState>(
      current.copyWith(
        notifications: List<DarraNotificationRecord>.unmodifiable(
          optimisticNotifications,
        ),
        unreadCount: 0,
        isMarkingAllRead: true,
        clearActionFailure: true,
      ),
    );

    ref.read(notificationUnreadCountProvider.notifier).markAllRead();

    try {
      final NotificationsMarkAllReadLoader loader = ref.read(
        notificationsMarkAllReadLoaderProvider,
      );

      final DarraNotificationsReadAllResult result = await loader();

      _validateReadAllResult(result, notifications: previousNotifications);

      final NotificationsViewState latest = _currentValue ?? current;

      final List<DarraNotificationRecord> updated = latest.notifications
          .map((DarraNotificationRecord notification) {
            if (!previouslyUnreadIds.contains(
              notification.normalizedNotificationId,
            )) {
              return notification;
            }

            return notification.copyWith(readAt: result.readAt);
          })
          .toList(growable: false);

      state = AsyncData<NotificationsViewState>(
        latest.copyWith(
          notifications: List<DarraNotificationRecord>.unmodifiable(updated),
          unreadCount: result.unreadCount,
          isMarkingAllRead: false,
          clearActionFailure: true,
        ),
      );

      _setAuthoritativeUnreadCount(result.unreadCount);
    } on DarraNotificationsFailure catch (failure) {
      if (_shouldHideProtectedNotificationData(failure)) {
        _setProtectedFailure(failure);
        return;
      }

      state = AsyncData<NotificationsViewState>(
        current.copyWith(
          notifications: previousNotifications,
          unreadCount: previousUnreadCount,
          isMarkingAllRead: false,
          actionFailure: failure,
        ),
      );

      _setAuthoritativeUnreadCount(previousUnreadCount);
    } catch (_) {
      state = AsyncData<NotificationsViewState>(
        current.copyWith(
          notifications: previousNotifications,
          unreadCount: previousUnreadCount,
          isMarkingAllRead: false,
          actionFailure: DarraNotificationsFailure.unknown(),
        ),
      );

      _setAuthoritativeUnreadCount(previousUnreadCount);
    }
  }

  void clearActionFailure() {
    final NotificationsViewState? current = _currentValue;

    if (current == null || current.actionFailure == null) {
      return;
    }

    state = AsyncData<NotificationsViewState>(
      current.copyWith(clearActionFailure: true),
    );
  }

  Future<void> _reloadFirstPage(
    DarraNotificationFilter filter, {
    bool preserveCurrentItemsOnFailure = false,
  }) async {
    final NotificationsViewState? beforeLoad = _currentValue;

    if (beforeLoad == null) {
      return;
    }

    try {
      final NotificationsPageLoader loader = ref.read(
        notificationsPageLoaderProvider,
      );

      final DarraNotificationsPage page = await loader(
        DarraNotificationsQuery(filter: filter),
      );

      _validatePage(page);

      final NotificationsViewState latest = _currentValue ?? beforeLoad;

      state = AsyncData<NotificationsViewState>(
        latest.copyWith(
          filter: filter,
          notifications: List<DarraNotificationRecord>.unmodifiable(
            page.notifications,
          ),
          unreadCount: page.unreadCount,
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          clearNextCursor: !page.hasMore,
          isRefreshing: false,
          isLoadingMore: false,
          clearContentFailure: true,
          clearPaginationFailure: true,
          clearActionFailure: true,
        ),
      );

      _synchronizeUnreadCount(page.unreadCount);
    } on DarraNotificationsFailure catch (failure) {
      _setFirstPageFailure(
        beforeLoad: beforeLoad,
        filter: filter,
        failure: failure,
        preserveCurrentItemsOnFailure: preserveCurrentItemsOnFailure,
      );
    } catch (_) {
      _setFirstPageFailure(
        beforeLoad: beforeLoad,
        filter: filter,
        failure: DarraNotificationsFailure.unknown(),
        preserveCurrentItemsOnFailure: preserveCurrentItemsOnFailure,
      );
    }
  }

  void _setFirstPageFailure({
    required NotificationsViewState beforeLoad,
    required DarraNotificationFilter filter,
    required DarraNotificationsFailure failure,
    required bool preserveCurrentItemsOnFailure,
  }) {
    if (_shouldHideProtectedNotificationData(failure)) {
      _setProtectedFailure(failure);
      return;
    }

    final NotificationsViewState latest = _currentValue ?? beforeLoad;

    state = AsyncData<NotificationsViewState>(
      latest.copyWith(
        filter: filter,
        notifications: preserveCurrentItemsOnFailure
            ? beforeLoad.notifications
            : const <DarraNotificationRecord>[],
        unreadCount: beforeLoad.unreadCount,
        hasMore: preserveCurrentItemsOnFailure ? beforeLoad.hasMore : false,
        nextCursor: preserveCurrentItemsOnFailure
            ? beforeLoad.nextCursor
            : null,
        clearNextCursor: !preserveCurrentItemsOnFailure,
        isRefreshing: false,
        isLoadingMore: false,
        contentFailure: failure,
        clearPaginationFailure: true,
        clearActionFailure: true,
      ),
    );
  }

  void _rollbackMarkRead({
    required String notificationId,
    required DarraNotificationRecord original,
    required int previousUnreadCount,
    required DarraNotificationsFailure failure,
  }) {
    final NotificationsViewState? latest = _currentValue;

    if (latest == null) {
      _setAuthoritativeUnreadCount(previousUnreadCount);
      return;
    }

    final List<DarraNotificationRecord> rolledBack = latest.notifications
        .map((DarraNotificationRecord notification) {
          if (notification.normalizedNotificationId != notificationId) {
            return notification;
          }

          return original;
        })
        .toList(growable: false);

    final Set<String> updatedMarkingIds = <String>{...latest.markingReadIds}
      ..remove(notificationId);

    state = AsyncData<NotificationsViewState>(
      latest.copyWith(
        notifications: List<DarraNotificationRecord>.unmodifiable(rolledBack),
        unreadCount: previousUnreadCount,
        markingReadIds: Set<String>.unmodifiable(updatedMarkingIds),
        actionFailure: failure,
      ),
    );

    _setAuthoritativeUnreadCount(previousUnreadCount);
  }

  void _setProtectedFailure(DarraNotificationsFailure failure) {
    _setAuthoritativeUnreadCount(0);
    state = AsyncError<NotificationsViewState>(failure, StackTrace.current);
  }

  void _synchronizeUnreadCount(int unreadCount) {
    ref
        .read(notificationUnreadCountProvider.notifier)
        .setAuthoritativeCount(unreadCount);
  }

  void _setAuthoritativeUnreadCount(int unreadCount) {
    ref
        .read(notificationUnreadCountProvider.notifier)
        .setAuthoritativeCount(unreadCount);
  }

  NotificationsViewState? get _currentValue {
    return switch (state) {
      AsyncData<NotificationsViewState>(:final value) => value,
      _ => null,
    };
  }
}

bool _shouldHideProtectedNotificationData(DarraNotificationsFailure failure) {
  return switch (failure.type) {
    DarraNotificationsFailureType.authenticationRequired ||
    DarraNotificationsFailureType.forbidden => true,
    _ => false,
  };
}

void _validatePage(DarraNotificationsPage page) {
  if (!page.isConsistent) {
    throw DarraNotificationsFailure.inconsistentResponse();
  }
}

void _validateCombinedNotifications(
  List<DarraNotificationRecord> notifications,
) {
  final Set<String> ids = <String>{};

  for (int index = 0; index < notifications.length; index++) {
    final DarraNotificationRecord notification = notifications[index];

    if (!notification.isConsistent) {
      throw DarraNotificationsFailure.inconsistentResponse();
    }

    if (!ids.add(notification.normalizedNotificationId)) {
      throw DarraNotificationsFailure.inconsistentResponse();
    }

    if (index > 0 &&
        notification.createdAt.isAfter(notifications[index - 1].createdAt)) {
      throw DarraNotificationsFailure.inconsistentResponse();
    }
  }
}

void _validateReadResult({
  required String requestedNotificationId,
  required DarraNotificationRecord original,
  required DarraNotificationReadResult result,
}) {
  if (!result.isConsistent) {
    throw DarraNotificationsFailure.inconsistentResponse();
  }

  if (result.notificationId.trim() != requestedNotificationId) {
    throw DarraNotificationsFailure.inconsistentResponse();
  }

  if (result.readAt.isBefore(original.createdAt)) {
    throw DarraNotificationsFailure.inconsistentResponse();
  }
}

void _validateReadAllResult(
  DarraNotificationsReadAllResult result, {
  required List<DarraNotificationRecord> notifications,
}) {
  if (!result.isConsistent) {
    throw DarraNotificationsFailure.inconsistentResponse();
  }

  for (final DarraNotificationRecord notification in notifications) {
    if (notification.isRead) {
      continue;
    }

    if (result.readAt.isBefore(notification.createdAt)) {
      throw DarraNotificationsFailure.inconsistentResponse();
    }
  }
}

DateTime _notBefore(DateTime value, DateTime minimum) {
  if (value.isBefore(minimum)) {
    return minimum;
  }

  return value;
}

DarraNotificationsFailure _mapNotificationsFailure(ApiFailure failure) {
  return switch (failure.type) {
    ApiFailureType.authenticationRequired =>
      DarraNotificationsFailure.authenticationRequired(),

    ApiFailureType.forbidden => DarraNotificationsFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout => DarraNotificationsFailure.network(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited ||
    ApiFailureType.notFound => DarraNotificationsFailure.unavailable(),

    ApiFailureType.server => DarraNotificationsFailure.server(),

    ApiFailureType.validation ||
    ApiFailureType.conflict ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse =>
      DarraNotificationsFailure.inconsistentResponse(),

    ApiFailureType.cancelled ||
    ApiFailureType.unknown => DarraNotificationsFailure.unknown(),
  };
}
