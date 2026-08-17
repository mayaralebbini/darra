import 'dart:async';

import 'package:darra_app/features/notifications/domain/models/notification_models.dart';
import 'package:darra_app/features/notifications/presentation/providers/notification_unread_count_provider.dart';
import 'package:darra_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('notificationsProvider', () {
    test('loads first page and synchronizes the shared unread badge', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            expect(query.filter, DarraNotificationFilter.all);
            expect(query.cursor, isNull);
            expect(query.limit, DarraNotificationsQuery.pageSize);

            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-1',
                  createdAt: DateTime(2026, 8, 17, 8),
                ),
              ],
              unreadCount: 3,
              hasMore: false,
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      final NotificationsViewState state = await container.read(
        notificationsProvider.future,
      );

      expect(state.filter, DarraNotificationFilter.all);
      expect(state.notifications, hasLength(1));
      expect(state.notifications.single.notificationId, 'notification-1');
      expect(state.unreadCount, 3);
      expect(state.hasMore, isFalse);
      expect(state.nextCursor, isNull);
      expect(state.contentFailure, isNull);
      expect(state.paginationFailure, isNull);
      expect(state.actionFailure, isNull);

      expect(container.read(notificationUnreadCountProvider), 3);
    });

    test(
      'applies module filter and keeps backend global unread count',
      () async {
        final List<DarraNotificationsQuery> queries =
            <DarraNotificationsQuery>[];

        final ProviderContainer container = ProviderContainer(
          overrides: [
            notificationsPageLoaderProvider.overrideWithValue((
              DarraNotificationsQuery query,
            ) async {
              queries.add(query);

              if (query.filter == DarraNotificationFilter.rentals) {
                return DarraNotificationsPage(
                  notifications: <DarraNotificationRecord>[
                    _notification(
                      id: 'rental-notification',
                      module: DarraNotificationModule.rentals,
                      createdAt: DateTime(2026, 8, 16, 12),
                    ),
                  ],
                  unreadCount: 5,
                  hasMore: false,
                );
              }

              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'all-notification',
                    createdAt: DateTime(2026, 8, 17, 12),
                  ),
                ],
                unreadCount: 5,
                hasMore: false,
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);

        await container
            .read(notificationsProvider.notifier)
            .applyFilter(DarraNotificationFilter.rentals);

        final NotificationsViewState state = container
            .read(notificationsProvider)
            .requireValue;

        expect(queries, hasLength(2));
        expect(queries.last.filter, DarraNotificationFilter.rentals);
        expect(state.filter, DarraNotificationFilter.rentals);
        expect(
          state.notifications.single.notificationId,
          'rental-notification',
        );

        // This is intentionally the global unread total returned by backend,
        // not the unread count only inside the Rentals filter.
        expect(state.unreadCount, 5);
        expect(container.read(notificationUnreadCountProvider), 5);
      },
    );

    test(
      'loads the next cursor page and preserves newest-first order',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            notificationsPageLoaderProvider.overrideWithValue((
              DarraNotificationsQuery query,
            ) async {
              if (query.cursor == null) {
                return DarraNotificationsPage(
                  notifications: <DarraNotificationRecord>[
                    _notification(
                      id: 'notification-newer',
                      createdAt: DateTime(2026, 8, 17, 18),
                    ),
                  ],
                  unreadCount: 3,
                  hasMore: true,
                  nextCursor: 'cursor-2',
                );
              }

              expect(query.cursor, 'cursor-2');

              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'notification-older',
                    createdAt: DateTime(2026, 8, 16, 18),
                  ),
                ],
                unreadCount: 3,
                hasMore: false,
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);

        await container.read(notificationsProvider.notifier).loadMore();

        final NotificationsViewState state = container
            .read(notificationsProvider)
            .requireValue;

        expect(
          state.notifications.map(
            (DarraNotificationRecord notification) =>
                notification.notificationId,
          ),
          <String>['notification-newer', 'notification-older'],
        );
        expect(state.hasMore, isFalse);
        expect(state.nextCursor, isNull);
        expect(state.isLoadingMore, isFalse);
        expect(state.paginationFailure, isNull);
        expect(container.read(notificationUnreadCountProvider), 3);
      },
    );

    test('rejects duplicate notifications across cursor pages', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            if (query.cursor == null) {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'duplicate-id',
                    createdAt: DateTime(2026, 8, 17, 18),
                  ),
                ],
                unreadCount: 2,
                hasMore: true,
                nextCursor: 'cursor-2',
              );
            }

            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'duplicate-id',
                  createdAt: DateTime(2026, 8, 16, 18),
                ),
              ],
              unreadCount: 2,
              hasMore: false,
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationsProvider.future);

      await container.read(notificationsProvider.notifier).loadMore();

      final NotificationsViewState state = container
          .read(notificationsProvider)
          .requireValue;

      expect(state.notifications, hasLength(1));
      expect(
        state.paginationFailure?.type,
        DarraNotificationsFailureType.inconsistentResponse,
      );
      expect(state.isLoadingMore, isFalse);
    });

    test('refresh preserves current items when refresh fails', () async {
      int requestCount = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            requestCount++;

            if (requestCount == 1) {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'notification-1',
                    createdAt: DateTime(2026, 8, 17, 12),
                  ),
                ],
                unreadCount: 1,
                hasMore: false,
              );
            }

            throw DarraNotificationsFailure.network();
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationsProvider.future);

      await container.read(notificationsProvider.notifier).refresh();

      final NotificationsViewState state = container
          .read(notificationsProvider)
          .requireValue;

      expect(state.notifications, hasLength(1));
      expect(state.notifications.single.notificationId, 'notification-1');
      expect(state.contentFailure?.type, DarraNotificationsFailureType.network);
      expect(state.isRefreshing, isFalse);
      expect(container.read(notificationUnreadCountProvider), 1);
    });

    test(
      'markRead uses backend-authoritative readAt and unread count',
      () async {
        final DateTime createdAt = DateTime(2026, 8, 17, 8);
        final DateTime backendReadAt = DateTime(2026, 8, 17, 9, 30);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            notificationsPageLoaderProvider.overrideWithValue((
              DarraNotificationsQuery query,
            ) async {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(id: 'notification-1', createdAt: createdAt),
                ],
                unreadCount: 2,
                hasMore: false,
              );
            }),
            notificationMarkReadLoaderProvider.overrideWithValue((
              String notificationId,
            ) async {
              expect(notificationId, 'notification-1');

              return DarraNotificationReadResult(
                notificationId: notificationId,
                readAt: backendReadAt,
                unreadCount: 1,
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);

        await container
            .read(notificationsProvider.notifier)
            .markRead('notification-1');

        final NotificationsViewState state = container
            .read(notificationsProvider)
            .requireValue;

        expect(state.notifications.single.isRead, isTrue);
        expect(state.notifications.single.readAt, backendReadAt);
        expect(state.unreadCount, 1);
        expect(state.markingReadIds, isEmpty);
        expect(state.actionFailure, isNull);
        expect(container.read(notificationUnreadCountProvider), 1);
      },
    );

    test('markRead rolls back item and badge when backend fails', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-1',
                  createdAt: DateTime(2026, 8, 17, 8),
                ),
              ],
              unreadCount: 2,
              hasMore: false,
            );
          }),
          notificationMarkReadLoaderProvider.overrideWithValue((
            String notificationId,
          ) async {
            throw DarraNotificationsFailure.network();
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationsProvider.future);

      await container
          .read(notificationsProvider.notifier)
          .markRead('notification-1');

      final NotificationsViewState state = container
          .read(notificationsProvider)
          .requireValue;

      expect(state.notifications.single.isUnread, isTrue);
      expect(state.notifications.single.readAt, isNull);
      expect(state.unreadCount, 2);
      expect(state.markingReadIds, isEmpty);
      expect(state.actionFailure?.type, DarraNotificationsFailureType.network);
      expect(container.read(notificationUnreadCountProvider), 2);
    });

    test(
      'markAllRead uses backend timestamp only for previously unread items',
      () async {
        final DateTime unreadCreatedAt = DateTime(2026, 8, 17, 8);
        final DateTime alreadyReadAt = DateTime(2026, 8, 16, 11);
        final DateTime backendReadAt = DateTime(2026, 8, 17, 10);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            notificationsPageLoaderProvider.overrideWithValue((
              DarraNotificationsQuery query,
            ) async {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'notification-unread',
                    createdAt: unreadCreatedAt,
                  ),
                  _notification(
                    id: 'notification-already-read',
                    createdAt: DateTime(2026, 8, 16, 10),
                    readAt: alreadyReadAt,
                  ),
                ],
                unreadCount: 2,
                hasMore: false,
              );
            }),
            notificationsMarkAllReadLoaderProvider.overrideWithValue(() async {
              return DarraNotificationsReadAllResult(
                readAt: backendReadAt,
                unreadCount: 0,
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);

        await container.read(notificationsProvider.notifier).markAllRead();

        final NotificationsViewState state = container
            .read(notificationsProvider)
            .requireValue;

        final DarraNotificationRecord newlyRead = state.notifications
            .firstWhere(
              (DarraNotificationRecord notification) =>
                  notification.notificationId == 'notification-unread',
            );

        final DarraNotificationRecord previouslyRead = state.notifications
            .firstWhere(
              (DarraNotificationRecord notification) =>
                  notification.notificationId == 'notification-already-read',
            );

        expect(newlyRead.readAt, backendReadAt);
        expect(previouslyRead.readAt, alreadyReadAt);
        expect(state.unreadCount, 0);
        expect(state.isMarkingAllRead, isFalse);
        expect(state.actionFailure, isNull);
        expect(container.read(notificationUnreadCountProvider), 0);
      },
    );

    test('markAllRead rolls back list and badge when backend fails', () async {
      final DateTime alreadyReadAt = DateTime(2026, 8, 16, 11);

      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-unread',
                  createdAt: DateTime(2026, 8, 17, 8),
                ),
                _notification(
                  id: 'notification-read',
                  createdAt: DateTime(2026, 8, 16, 10),
                  readAt: alreadyReadAt,
                ),
              ],
              unreadCount: 3,
              hasMore: false,
            );
          }),
          notificationsMarkAllReadLoaderProvider.overrideWithValue(() async {
            throw DarraNotificationsFailure.server();
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationsProvider.future);

      await container.read(notificationsProvider.notifier).markAllRead();

      final NotificationsViewState state = container
          .read(notificationsProvider)
          .requireValue;

      expect(state.notifications.first.isUnread, isTrue);
      expect(state.notifications.first.readAt, isNull);
      expect(state.notifications.last.readAt, alreadyReadAt);
      expect(state.unreadCount, 3);
      expect(state.isMarkingAllRead, isFalse);
      expect(state.actionFailure?.type, DarraNotificationsFailureType.server);
      expect(container.read(notificationUnreadCountProvider), 3);
    });

    test('blocks refresh while a markRead mutation is still pending', () async {
      final Completer<DarraNotificationReadResult> markReadCompleter =
          Completer<DarraNotificationReadResult>();

      int pageLoadCount = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            pageLoadCount++;

            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-1',
                  createdAt: DateTime(2026, 8, 17, 8),
                ),
              ],
              unreadCount: 1,
              hasMore: false,
            );
          }),
          notificationMarkReadLoaderProvider.overrideWithValue((
            String notificationId,
          ) {
            return markReadCompleter.future;
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationsProvider.future);

      final Future<void> markReadFuture = container
          .read(notificationsProvider.notifier)
          .markRead('notification-1');

      await Future<void>.delayed(Duration.zero);

      final NotificationsViewState pendingState = container
          .read(notificationsProvider)
          .requireValue;

      expect(pendingState.hasPendingReadAction, isTrue);
      expect(pendingState.markingReadIds, contains('notification-1'));

      await container.read(notificationsProvider.notifier).refresh();

      // Initial load only. Refresh must be ignored while read mutation is pending.
      expect(pageLoadCount, 1);

      markReadCompleter.complete(
        DarraNotificationReadResult(
          notificationId: 'notification-1',
          readAt: DateTime(2026, 8, 17, 9),
          unreadCount: 0,
        ),
      );

      await markReadFuture;

      final NotificationsViewState finalState = container
          .read(notificationsProvider)
          .requireValue;

      expect(finalState.hasPendingReadAction, isFalse);
      expect(finalState.notifications.single.isRead, isTrue);
      expect(finalState.unreadCount, 0);
    });

    test('rejects inconsistent initial backend page', () async {
      final DateTime createdAt = DateTime(2026, 8, 17, 8);

      final ProviderContainer container = ProviderContainer(
        overrides: [
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(id: 'duplicate-id', createdAt: createdAt),
                _notification(
                  id: 'duplicate-id',
                  createdAt: createdAt.subtract(const Duration(minutes: 1)),
                ),
              ],
              unreadCount: 2,
              hasMore: false,
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(notificationsProvider.future),
        throwsA(
          isA<DarraNotificationsFailure>().having(
            (DarraNotificationsFailure failure) => failure.type,
            'type',
            DarraNotificationsFailureType.inconsistentResponse,
          ),
        ),
      );
    });
  });
}

DarraNotificationRecord _notification({
  required String id,
  required DateTime createdAt,
  DarraNotificationModule module = DarraNotificationModule.jam3ete,
  DarraNotificationType type = DarraNotificationType.associationUpdate,
  DateTime? readAt,
  DarraNotificationTarget? target,
}) {
  return DarraNotificationRecord(
    notificationId: id,
    module: module,
    type: type,
    title: 'Notification $id',
    message: 'Notification message for $id.',
    createdAt: createdAt,
    readAt: readAt,
    target: target,
  );
}
