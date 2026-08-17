import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/notifications/domain/models/notification_models.dart';
import 'package:darra_app/features/notifications/presentation/providers/notification_unread_count_provider.dart';
import 'package:darra_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:darra_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('MOB-12 protected-data hardening', () {
    test(
      'initial authentication failure clears any preexisting unread badge',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            notificationsPageLoaderProvider.overrideWithValue((
              DarraNotificationsQuery query,
            ) async {
              throw DarraNotificationsFailure.authenticationRequired();
            }),
          ],
        );
        addTearDown(container.dispose);

        container
            .read(notificationUnreadCountProvider.notifier)
            .setAuthoritativeCount(7);

        await expectLater(
          container.read(notificationsProvider.future),
          throwsA(
            isA<DarraNotificationsFailure>().having(
              (DarraNotificationsFailure failure) => failure.type,
              'type',
              DarraNotificationsFailureType.authenticationRequired,
            ),
          ),
        );

        expect(container.read(notificationUnreadCountProvider), 0);
      },
    );

    test(
      'refresh authentication failure hides loaded rows and clears badge',
      () async {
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
                      createdAt: DateTime(2026, 8, 17, 8),
                    ),
                  ],
                  unreadCount: 3,
                  hasMore: false,
                );
              }

              throw DarraNotificationsFailure.authenticationRequired();
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);
        expect(container.read(notificationUnreadCountProvider), 3);

        await container.read(notificationsProvider.notifier).refresh();

        final AsyncValue<NotificationsViewState> asyncState = container.read(
          notificationsProvider,
        );

        expect(asyncState.hasError, isTrue);
        expect(
          asyncState.error,
          isA<DarraNotificationsFailure>().having(
            (DarraNotificationsFailure failure) => failure.type,
            'type',
            DarraNotificationsFailureType.authenticationRequired,
          ),
        );
        expect(container.read(notificationUnreadCountProvider), 0);
      },
    );

    test(
      'loadMore forbidden failure hides loaded rows and clears badge',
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
                      id: 'notification-1',
                      createdAt: DateTime(2026, 8, 17, 8),
                    ),
                  ],
                  unreadCount: 2,
                  hasMore: true,
                  nextCursor: 'cursor-2',
                );
              }

              throw DarraNotificationsFailure.forbidden();
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);

        await container.read(notificationsProvider.notifier).loadMore();

        final AsyncValue<NotificationsViewState> asyncState = container.read(
          notificationsProvider,
        );

        expect(asyncState.hasError, isTrue);
        expect(
          asyncState.error,
          isA<DarraNotificationsFailure>().having(
            (DarraNotificationsFailure failure) => failure.type,
            'type',
            DarraNotificationsFailureType.forbidden,
          ),
        );
        expect(container.read(notificationUnreadCountProvider), 0);
      },
    );

    test(
      'markRead authentication failure does not restore protected row or badge',
      () async {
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
                unreadCount: 1,
                hasMore: false,
              );
            }),
            notificationMarkReadLoaderProvider.overrideWithValue((
              String notificationId,
            ) async {
              throw DarraNotificationsFailure.authenticationRequired();
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);

        await container
            .read(notificationsProvider.notifier)
            .markRead('notification-1');

        final AsyncValue<NotificationsViewState> asyncState = container.read(
          notificationsProvider,
        );

        expect(asyncState.hasError, isTrue);
        expect(
          asyncState.error,
          isA<DarraNotificationsFailure>().having(
            (DarraNotificationsFailure failure) => failure.type,
            'type',
            DarraNotificationsFailureType.authenticationRequired,
          ),
        );
        expect(container.read(notificationUnreadCountProvider), 0);
      },
    );

    test(
      'markAllRead forbidden failure does not restore protected rows or badge',
      () async {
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
                unreadCount: 4,
                hasMore: false,
              );
            }),
            notificationsMarkAllReadLoaderProvider.overrideWithValue(() async {
              throw DarraNotificationsFailure.forbidden();
            }),
          ],
        );
        addTearDown(container.dispose);

        await container.read(notificationsProvider.future);

        await container.read(notificationsProvider.notifier).markAllRead();

        final AsyncValue<NotificationsViewState> asyncState = container.read(
          notificationsProvider,
        );

        expect(asyncState.hasError, isTrue);
        expect(
          asyncState.error,
          isA<DarraNotificationsFailure>().having(
            (DarraNotificationsFailure failure) => failure.type,
            'type',
            DarraNotificationsFailureType.forbidden,
          ),
        );
        expect(container.read(notificationUnreadCountProvider), 0);
      },
    );

    testWidgets(
      'unread target does not navigate after authentication failure while marking read',
      (WidgetTester tester) async {
        final GoRouter router = GoRouter(
          initialLocation: AppRoutes.notifications,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.notifications,
              builder: (BuildContext context, GoRouterState state) {
                return const Scaffold(body: NotificationsScreen());
              },
            ),
            GoRoute(
              path: AppRoutes.walletPaymentDetailsPattern,
              builder: (BuildContext context, GoRouterState state) {
                return const Scaffold(
                  body: Text('Protected Payment Destination'),
                );
              },
            ),
          ],
        );
        addTearDown(router.dispose);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            notificationsPageLoaderProvider.overrideWithValue((
              DarraNotificationsQuery query,
            ) async {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'notification-payment',
                    module: DarraNotificationModule.wallet,
                    type: DarraNotificationType.paymentReceived,
                    createdAt: DateTime(2026, 8, 17, 8),
                    target: const PaymentDetailsNotificationTarget(
                      paymentId: 'wallet-payment-2000',
                      available: true,
                    ),
                  ),
                ],
                unreadCount: 1,
                hasMore: false,
              );
            }),
            notificationMarkReadLoaderProvider.overrideWithValue((
              String notificationId,
            ) async {
              throw DarraNotificationsFailure.authenticationRequired();
            }),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );

        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('notification-row-notification-payment')),
        );
        await tester.pumpAndSettle();

        final AsyncValue<NotificationsViewState> asyncState = container.read(
          notificationsProvider,
        );

        expect(asyncState.hasError, isTrue);
        expect(
          asyncState.error,
          isA<DarraNotificationsFailure>().having(
            (DarraNotificationsFailure failure) => failure.type,
            'type',
            DarraNotificationsFailureType.authenticationRequired,
          ),
        );
        expect(container.read(notificationUnreadCountProvider), 0);
        expect(find.text('Protected Payment Destination'), findsNothing);
      },
    );
  });
}

DarraNotificationRecord _notification({
  required String id,
  required DateTime createdAt,
  DarraNotificationModule module = DarraNotificationModule.jam3ete,
  DarraNotificationType type = DarraNotificationType.associationUpdate,
  DarraNotificationTarget? target,
}) {
  return DarraNotificationRecord(
    notificationId: id,
    module: module,
    type: type,
    title: 'Notification $id',
    message: 'Notification message for $id.',
    createdAt: createdAt,
    target: target,
  );
}
