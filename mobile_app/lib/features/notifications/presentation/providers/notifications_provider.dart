import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/notification_models.dart';
import 'notification_unread_count_provider.dart';

typedef NotificationsPageLoader =
    Future<DarraNotificationsPage> Function(DarraNotificationsQuery query);

typedef NotificationMarkReadLoader =
    Future<DarraNotificationReadResult> Function(String notificationId);

typedef NotificationsMarkAllReadLoader =
    Future<DarraNotificationsReadAllResult> Function();

final _notificationsMockStoreProvider = Provider<_NotificationsMockStore>((
  ref,
) {
  return _NotificationsMockStore(now: DateTime.now());
});

final notificationsPageLoaderProvider = Provider<NotificationsPageLoader>((
  ref,
) {
  final _NotificationsMockStore store = ref.watch(
    _notificationsMockStoreProvider,
  );

  return store.loadPage;
});

final notificationMarkReadLoaderProvider = Provider<NotificationMarkReadLoader>(
  (ref) {
    final _NotificationsMockStore store = ref.watch(
      _notificationsMockStoreProvider,
    );

    return store.markRead;
  },
);

final notificationsMarkAllReadLoaderProvider =
    Provider<NotificationsMarkAllReadLoader>((ref) {
      final _NotificationsMockStore store = ref.watch(
        _notificationsMockStoreProvider,
      );

      return store.markAllRead;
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

class _NotificationsMockStore {
  _NotificationsMockStore({required DateTime now})
    : _records = List<DarraNotificationRecord>.of(_buildMockNotifications(now));

  final List<DarraNotificationRecord> _records;

  Future<DarraNotificationsPage> loadPage(DarraNotificationsQuery query) async {
    await Future<void>.delayed(const Duration(milliseconds: 260));

    if (!query.isConsistent) {
      throw DarraNotificationsFailure.inconsistentResponse();
    }

    final List<DarraNotificationRecord> filtered =
        _records
            .where((DarraNotificationRecord notification) {
              return query.filter.matches(notification.module);
            })
            .toList(growable: false)
          ..sort((DarraNotificationRecord left, DarraNotificationRecord right) {
            return right.createdAt.compareTo(left.createdAt);
          });

    final int offset = _parseCursor(query.cursor);

    if (offset > filtered.length) {
      throw DarraNotificationsFailure.inconsistentResponse();
    }

    final int requestedEnd = offset + query.limit;

    final int end = requestedEnd > filtered.length
        ? filtered.length
        : requestedEnd;

    final List<DarraNotificationRecord> pageItems = filtered.sublist(
      offset,
      end,
    );

    final bool hasMore = end < filtered.length;

    return DarraNotificationsPage(
      notifications: List<DarraNotificationRecord>.unmodifiable(pageItems),
      unreadCount: _globalUnreadCount,
      hasMore: hasMore,
      nextCursor: hasMore ? 'offset:$end' : null,
    );
  }

  Future<DarraNotificationReadResult> markRead(String notificationId) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));

    final String normalizedId = notificationId.trim();

    final int index = _records.indexWhere((
      DarraNotificationRecord notification,
    ) {
      return notification.normalizedNotificationId == normalizedId;
    });

    if (index < 0) {
      throw DarraNotificationsFailure.unavailable();
    }

    final DarraNotificationRecord current = _records[index];

    if (current.isRead) {
      return DarraNotificationReadResult(
        notificationId: current.notificationId,
        readAt: current.readAt!,
        unreadCount: _globalUnreadCount,
      );
    }

    final DateTime readAt = _notBefore(DateTime.now(), current.createdAt);

    _records[index] = current.copyWith(readAt: readAt);

    return DarraNotificationReadResult(
      notificationId: current.notificationId,
      readAt: readAt,
      unreadCount: _globalUnreadCount,
    );
  }

  Future<DarraNotificationsReadAllResult> markAllRead() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final DateTime now = DateTime.now();

    for (int index = 0; index < _records.length; index++) {
      final DarraNotificationRecord notification = _records[index];

      if (notification.isRead) {
        continue;
      }

      _records[index] = notification.copyWith(
        readAt: _notBefore(now, notification.createdAt),
      );
    }

    return DarraNotificationsReadAllResult(
      readAt: now,
      unreadCount: _globalUnreadCount,
    );
  }

  int get _globalUnreadCount {
    return _records.where((DarraNotificationRecord notification) {
      return notification.isUnread;
    }).length;
  }
}

int _parseCursor(String? cursor) {
  if (cursor == null) {
    return 0;
  }

  final String normalized = cursor.trim();

  if (!normalized.startsWith('offset:')) {
    throw DarraNotificationsFailure.inconsistentResponse();
  }

  final int? offset = int.tryParse(normalized.substring('offset:'.length));

  if (offset == null || offset < 0) {
    throw DarraNotificationsFailure.inconsistentResponse();
  }

  return offset;
}

List<DarraNotificationRecord> _buildMockNotifications(DateTime now) {
  final List<DarraNotificationRecord> records = <DarraNotificationRecord>[
    DarraNotificationRecord(
      notificationId: 'notification-1001',
      module: DarraNotificationModule.jam3ete,
      type: DarraNotificationType.associationInvitation,
      title: 'New Jam3ete Invitation',
      message: 'Rana Khalil invited you to Family Circle.',
      createdAt: now.subtract(const Duration(hours: 2)),
      target: const AssociationInvitationsNotificationTarget(available: true),
    ),
    DarraNotificationRecord(
      notificationId: 'notification-1002',
      module: DarraNotificationModule.wallet,
      type: DarraNotificationType.paymentReceived,
      title: 'Payment Received',
      message: 'A simulated rent payment of 1,200.00 JOD was received.',
      createdAt: now.subtract(const Duration(hours: 5)),
      target: const PaymentDetailsNotificationTarget(
        paymentId: 'wallet-payment-2000',
        available: true,
      ),
    ),
    DarraNotificationRecord(
      notificationId: 'notification-1003',
      module: DarraNotificationModule.rentals,
      type: DarraNotificationType.rentalTerminationRequested,
      title: 'Termination Requested',
      message: 'A termination request for Shmeisani Studio needs your review.',
      createdAt: now.subtract(const Duration(hours: 9)),
      target: const RentalTerminationReviewNotificationTarget(
        contractId: 'rental-contract-004',
        requestId: 'rental-termination-request-001',
        available: true,
      ),
    ),
    _readNotification(
      notificationId: 'notification-1004',
      module: DarraNotificationModule.jam3ete,
      type: DarraNotificationType.associationJoinRequestApproved,
      title: 'Join Request Approved',
      message: 'Your request to join Family Circle was approved.',
      createdAt: now.subtract(const Duration(days: 1)),
      target: const AssociationDetailsNotificationTarget(
        associationId: 'association-001',
        available: true,
      ),
    ),
    _readNotification(
      notificationId: 'notification-1005',
      module: DarraNotificationModule.rentals,
      type: DarraNotificationType.rentalTenantVerification,
      title: 'Tenant Verification Required',
      message: 'A tenant verification request is waiting for your review.',
      createdAt: now.subtract(const Duration(days: 2, hours: 1)),
      target: const RentalVerificationRequestNotificationTarget(
        requestId: 'rental-link-request-001',
        available: true,
      ),
    ),
    _readNotification(
      notificationId: 'notification-1006',
      module: DarraNotificationModule.rentals,
      type: DarraNotificationType.rentalContractReview,
      title: 'Contract Review Required',
      message: 'Dabouq Home Rental is ready for your review.',
      createdAt: now.subtract(const Duration(days: 3, hours: 2)),
      target: const RentalTenantReviewNotificationTarget(
        contractId: 'rental-contract-002',
        available: true,
      ),
    ),
    _readNotification(
      notificationId: 'notification-1007',
      module: DarraNotificationModule.wallet,
      type: DarraNotificationType.transactionUpdated,
      title: 'Transaction Updated',
      message: 'A simulated wallet transaction has been updated.',
      createdAt: now.subtract(const Duration(days: 4, hours: 3)),
      target: const TransactionDetailsNotificationTarget(
        transactionId: 'wallet-transaction-1002',
        available: true,
      ),
    ),
    _readNotification(
      notificationId: 'notification-1008',
      module: DarraNotificationModule.system,
      type: DarraNotificationType.systemUpdate,
      title: 'DARRA Training Update',
      message:
          'A simulated system update is available in the training environment.',
      createdAt: now.subtract(const Duration(days: 5, hours: 4)),
    ),
  ];

  for (int index = 8; index < 26; index++) {
    final int template = index % 8;

    final DateTime createdAt = now.subtract(
      Duration(days: index - 2, hours: template + 1),
    );

    records.add(switch (template) {
      0 => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.jam3ete,
        type: DarraNotificationType.associationUpdate,
        title: 'Jam3ete Updated',
        message: 'Family Circle has a new simulated update.',
        createdAt: createdAt,
        target: const AssociationDetailsNotificationTarget(
          associationId: 'association-001',
          available: true,
        ),
      ),
      1 => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.wallet,
        type: DarraNotificationType.paymentUpdated,
        title: 'Payment Updated',
        message: 'A simulated payment record was updated.',
        createdAt: createdAt,
        target: const PaymentDetailsNotificationTarget(
          paymentId: 'wallet-payment-2000',
          available: true,
        ),
      ),
      2 => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.rentals,
        type: DarraNotificationType.rentalUpdate,
        title: 'Rental Contract Updated',
        message: 'Jubeiha Apartment Rental has a new simulated update.',
        createdAt: createdAt,
        target: const RentalDetailsNotificationTarget(
          contractId: 'rental-contract-003',
          available: true,
        ),
      ),
      3 => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.jam3ete,
        type: DarraNotificationType.associationJoinRequest,
        title: 'Join Request Received',
        message: 'A new simulated Jam3ete join request was received.',
        createdAt: createdAt,
        target: AssociationJoinRequestNotificationTarget(
          requestId: 'association-join-request-${index + 1}',
          available: index != 11,
        ),
      ),
      4 => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.wallet,
        type: DarraNotificationType.paymentDue,
        title: 'Payment Due',
        message: 'A simulated payment is due soon.',
        createdAt: createdAt,
        target: const PaymentDetailsNotificationTarget(
          paymentId: 'wallet-payment-2004',
          available: true,
        ),
      ),
      5 => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.rentals,
        type: DarraNotificationType.rentalTerminationUpdated,
        title: 'Termination Request Updated',
        message: 'A simulated rental termination request was updated.',
        createdAt: createdAt,
        target: const RentalDetailsNotificationTarget(
          contractId: 'rental-contract-004',
          available: true,
        ),
      ),
      6 => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.wallet,
        type: DarraNotificationType.transactionUpdated,
        title: 'Transaction Updated',
        message: 'A simulated wallet transaction was updated.',
        createdAt: createdAt,
        target: const TransactionDetailsNotificationTarget(
          transactionId: 'wallet-transaction-1006',
          available: true,
        ),
      ),
      _ => _readNotification(
        notificationId: 'notification-${1001 + index}',
        module: DarraNotificationModule.system,
        type: DarraNotificationType.systemUpdate,
        title: 'Training Environment Update',
        message: 'A simulated DARRA training update is available.',
        createdAt: createdAt,
      ),
    });
  }

  records.sort((DarraNotificationRecord left, DarraNotificationRecord right) {
    return right.createdAt.compareTo(left.createdAt);
  });

  return List<DarraNotificationRecord>.unmodifiable(records);
}

DarraNotificationRecord _readNotification({
  required String notificationId,
  required DarraNotificationModule module,
  required DarraNotificationType type,
  required String title,
  required String message,
  required DateTime createdAt,
  DarraNotificationTarget? target,
}) {
  return DarraNotificationRecord(
    notificationId: notificationId,
    module: module,
    type: type,
    title: title,
    message: message,
    createdAt: createdAt,
    readAt: createdAt.add(const Duration(minutes: 10)),
    target: target,
  );
}

DateTime _notBefore(DateTime value, DateTime minimum) {
  if (value.isBefore(minimum)) {
    return minimum;
  }

  return value;
}
