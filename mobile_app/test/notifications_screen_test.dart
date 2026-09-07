import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/notifications/domain/models/notification_models.dart';
import 'package:darra_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:darra_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('NotificationsScreen', () {
    testWidgets(
      'renders inbox, unread count, filters, rows, and no inline Accept action',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _testApp(
            pageLoader: (DarraNotificationsQuery query) async {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'notification-1',
                    title: 'New Jam3ete Invitation',
                    message: 'Rana Khalil invited you to Family Circle.',
                    createdAt: DateTime(2026, 8, 17, 8),
                    target: const AssociationInvitationsNotificationTarget(
                      available: true,
                    ),
                  ),
                  _notification(
                    id: 'notification-2',
                    module: DarraNotificationModule.wallet,
                    type: DarraNotificationType.paymentReceived,
                    title: 'Payment Received',
                    message:
                        'A simulated rent payment of 1,200.00 JOD was received.',
                    createdAt: DateTime(2026, 8, 17, 7),
                    readAt: DateTime(2026, 8, 17, 7, 10),
                    target: const PaymentDetailsNotificationTarget(
                      paymentId: 'wallet-payment-2000',
                      available: true,
                    ),
                  ),
                ],
                unreadCount: 1,
                hasMore: false,
              );
            },
          ),
        );

        await tester.pumpAndSettle();

        expect(find.byKey(const Key('notifications-content')), findsOneWidget);
        expect(find.text('Inbox'), findsOneWidget);
        expect(find.text('1 unread notification'), findsOneWidget);

        expect(
          find.byKey(const Key('notifications-filter-all')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('notifications-filter-jam3ete')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('notifications-filter-rentals')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('notifications-filter-wallet')),
          findsOneWidget,
        );

        expect(find.text('New Jam3ete Invitation'), findsOneWidget);
        expect(find.text('Payment Received'), findsOneWidget);
        expect(find.text('Accept'), findsNothing);
        expect(find.textContaining("Jam'iya"), findsNothing);
        expect(find.textContaining('real payment'), findsNothing);
      },
    );

    testWidgets('mark all read updates UI and shows success message', (
      WidgetTester tester,
    ) async {
      final DateTime createdAt = DateTime(2026, 8, 17, 8);

      await tester.pumpWidget(
        _testApp(
          pageLoader: (DarraNotificationsQuery query) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(id: 'notification-1', createdAt: createdAt),
              ],
              unreadCount: 1,
              hasMore: false,
            );
          },
          markAllReadLoader: () async {
            return DarraNotificationsReadAllResult(
              readAt: DateTime(2026, 8, 17, 9),
              unreadCount: 0,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('notifications-mark-all-read')));
      await tester.pumpAndSettle();

      expect(find.text('0 unread notifications'), findsOneWidget);
      expect(find.text('All notifications marked as read.'), findsOneWidget);
    });

    testWidgets('selecting Rentals filter reloads filtered content', (
      WidgetTester tester,
    ) async {
      final List<DarraNotificationsQuery> queries = <DarraNotificationsQuery>[];

      await tester.pumpWidget(
        _testApp(
          pageLoader: (DarraNotificationsQuery query) async {
            queries.add(query);

            if (query.filter == DarraNotificationFilter.rentals) {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'rental-notification',
                    module: DarraNotificationModule.rentals,
                    type: DarraNotificationType.rentalUpdate,
                    title: 'Rental Contract Updated',
                    message: 'A rental contract was updated.',
                    createdAt: DateTime(2026, 8, 17, 7),
                    readAt: DateTime(2026, 8, 17, 7, 5),
                  ),
                ],
                unreadCount: 0,
                hasMore: false,
              );
            }

            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'jam3ete-notification',
                  title: 'Jam3ete Updated',
                  message: 'Family Circle was updated.',
                  createdAt: DateTime(2026, 8, 17, 8),
                  readAt: DateTime(2026, 8, 17, 8, 5),
                ),
              ],
              unreadCount: 0,
              hasMore: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('notifications-filter-rentals')));
      await tester.pumpAndSettle();

      expect(queries, hasLength(2));
      expect(queries.last.filter, DarraNotificationFilter.rentals);
      expect(find.text('Rental Contract Updated'), findsOneWidget);
      expect(find.text('Jam3ete Updated'), findsNothing);
    });

    testWidgets('renders the approved empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          pageLoader: (DarraNotificationsQuery query) async {
            return const DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[],
              unreadCount: 0,
              hasMore: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('notifications-empty-state')),
        findsOneWidget,
      );
      expect(find.text('You have no notifications.'), findsOneWidget);
    });

    testWidgets('network failure exposes retry and can recover', (
      WidgetTester tester,
    ) async {
      int requestCount = 0;

      await tester.pumpWidget(
        _testApp(
          pageLoader: (DarraNotificationsQuery query) async {
            requestCount++;

            if (requestCount == 1) {
              throw DarraNotificationsFailure.network();
            }

            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-recovered',
                  title: 'Recovered Notification',
                  message: 'Notifications loaded successfully.',
                  createdAt: DateTime(2026, 8, 17, 8),
                  readAt: DateTime(2026, 8, 17, 8, 5),
                ),
              ],
              unreadCount: 0,
              hasMore: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Connection Problem'), findsOneWidget);
      expect(find.byKey(const Key('notifications-retry')), findsOneWidget);

      await tester.tap(find.byKey(const Key('notifications-retry')));
      await tester.pumpAndSettle();

      expect(find.text('Recovered Notification'), findsOneWidget);
      expect(find.text('Connection Problem'), findsNothing);
      expect(requestCount, 2);
    });

    testWidgets('authentication failure hides inbox and offers Sign In', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          pageLoader: (DarraNotificationsQuery query) async {
            throw DarraNotificationsFailure.authenticationRequired();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Session Required'), findsOneWidget);
      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('notifications-sign-in')), findsOneWidget);
      expect(find.byKey(const Key('notifications-content')), findsNothing);
    });

    testWidgets('tapping unread notification marks it read', (
      WidgetTester tester,
    ) async {
      final DateTime createdAt = DateTime(2026, 8, 17, 8);
      final DateTime backendReadAt = DateTime(2026, 8, 17, 9);

      await tester.pumpWidget(
        _testApp(
          pageLoader: (DarraNotificationsQuery query) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-unread',
                  title: 'Unread Notification',
                  message: 'Tap to mark this notification as read.',
                  createdAt: createdAt,
                ),
              ],
              unreadCount: 1,
              hasMore: false,
            );
          },
          markReadLoader: (String notificationId) async {
            return DarraNotificationReadResult(
              notificationId: notificationId,
              readAt: backendReadAt,
              unreadCount: 0,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('notification-row-notification-unread')),
      );
      await tester.pumpAndSettle();

      expect(find.text('0 unread notifications'), findsOneWidget);
    });

    testWidgets('unavailable target shows safe message and does not navigate', (
      WidgetTester tester,
    ) async {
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
              return const Scaffold(body: Text('Payment Destination'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _testApp(
          router: router,
          pageLoader: (DarraNotificationsQuery query) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-unavailable',
                  module: DarraNotificationModule.wallet,
                  type: DarraNotificationType.paymentUpdated,
                  title: 'Unavailable Payment',
                  message: 'This target is no longer available.',
                  createdAt: DateTime(2026, 8, 17, 8),
                  readAt: DateTime(2026, 8, 17, 8, 5),
                  target: const PaymentDetailsNotificationTarget(
                    paymentId: 'wallet-payment-2000',
                    available: false,
                  ),
                ),
              ],
              unreadCount: 0,
              hasMore: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('notification-row-notification-unavailable')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('This notification target is no longer available.'),
        findsOneWidget,
      );
      expect(find.text('Payment Destination'), findsNothing);
    });

    testWidgets('payment target opens approved MOB-11 route', (
      WidgetTester tester,
    ) async {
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
              return Scaffold(
                body: Text('Payment ${state.pathParameters['paymentId']}'),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _testApp(
          router: router,
          pageLoader: (DarraNotificationsQuery query) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                _notification(
                  id: 'notification-payment',
                  module: DarraNotificationModule.wallet,
                  type: DarraNotificationType.paymentReceived,
                  title: 'Payment Received',
                  message: 'Open the related payment.',
                  createdAt: DateTime(2026, 8, 17, 8),
                  readAt: DateTime(2026, 8, 17, 8, 5),
                  target: const PaymentDetailsNotificationTarget(
                    paymentId: 'wallet-payment-2000',
                    available: true,
                  ),
                ),
              ],
              unreadCount: 0,
              hasMore: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('notification-row-notification-payment')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment wallet-payment-2000'), findsOneWidget);
    });

    testWidgets(
      'join-request notification opens approved ASC-11 management route',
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
              path: '/associations/:associationId/manage/join-requests',
              builder: (BuildContext context, GoRouterState state) {
                return Scaffold(
                  body: Text(
                    'Join Requests ${state.pathParameters['associationId']}',
                  ),
                );
              },
            ),
          ],
        );

        addTearDown(router.dispose);

        await tester.pumpWidget(
          _testApp(
            router: router,
            pageLoader: (DarraNotificationsQuery query) async {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'notification-join-request',
                    type: DarraNotificationType.associationJoinRequest,
                    title: 'New Join Request',
                    message: 'A user requested to join your Jam3ete.',
                    createdAt: DateTime(2026, 9, 7, 10),
                    readAt: DateTime(2026, 9, 7, 10, 1),
                    target: const AssociationJoinRequestNotificationTarget(
                      associationId: 'association-1',
                      requestId: 'request-1',
                      available: true,
                    ),
                  ),
                ],
                unreadCount: 0,
                hasMore: false,
              );
            },
          ),
        );

        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            const Key('notification-row-notification-join-request'),
          ),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Join Requests association-1'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'approved join-request notification opens association details',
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
              path: '/associations/:associationId',
              builder: (BuildContext context, GoRouterState state) {
                return Scaffold(
                  body: Text(
                    'Association ${state.pathParameters['associationId']}',
                  ),
                );
              },
            ),
          ],
        );

        addTearDown(router.dispose);

        await tester.pumpWidget(
          _testApp(
            router: router,
            pageLoader: (DarraNotificationsQuery query) async {
              return DarraNotificationsPage(
                notifications: <DarraNotificationRecord>[
                  _notification(
                    id: 'notification-join-approved',
                    type:
                        DarraNotificationType.associationJoinRequestApproved,
                    title: 'Join Request Approved',
                    message: 'Your Jam3ete join request was approved.',
                    createdAt: DateTime(2026, 9, 7, 10),
                    readAt: DateTime(2026, 9, 7, 10, 1),
                    target: const AssociationJoinRequestNotificationTarget(
                      associationId: 'association-1',
                      requestId: 'request-1',
                      available: true,
                    ),
                  ),
                ],
                unreadCount: 0,
                hasMore: false,
              );
            },
          ),
        );

        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            const Key('notification-row-notification-join-approved'),
          ),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Association association-1'),
          findsOneWidget,
        );
      },
    );
  });
}

Widget _testApp({
  required NotificationsPageLoader pageLoader,
  NotificationMarkReadLoader? markReadLoader,
  NotificationsMarkAllReadLoader? markAllReadLoader,
  GoRouter? router,
}) {
  final NotificationMarkReadLoader effectiveMarkReadLoader =
      markReadLoader ??
      (String notificationId) async {
        return DarraNotificationReadResult(
          notificationId: notificationId,
          readAt: DateTime.now(),
          unreadCount: 0,
        );
      };

  final NotificationsMarkAllReadLoader effectiveMarkAllReadLoader =
      markAllReadLoader ??
      () async {
        return DarraNotificationsReadAllResult(
          readAt: DateTime.now(),
          unreadCount: 0,
        );
      };

  return ProviderScope(
    overrides: [
      notificationsPageLoaderProvider.overrideWithValue(pageLoader),
      notificationMarkReadLoaderProvider.overrideWithValue(
        effectiveMarkReadLoader,
      ),
      notificationsMarkAllReadLoaderProvider.overrideWithValue(
        effectiveMarkAllReadLoader,
      ),
    ],
    child: router == null
        ? const MaterialApp(home: Scaffold(body: NotificationsScreen()))
        : MaterialApp.router(routerConfig: router),
  );
}

DarraNotificationRecord _notification({
  required String id,
  required DateTime createdAt,
  String? title,
  String? message,
  DarraNotificationModule module = DarraNotificationModule.jam3ete,
  DarraNotificationType type = DarraNotificationType.associationUpdate,
  DateTime? readAt,
  DarraNotificationTarget? target,
}) {
  return DarraNotificationRecord(
    notificationId: id,
    module: module,
    type: type,
    title: title ?? 'Notification $id',
    message: message ?? 'Notification message for $id.',
    createdAt: createdAt,
    readAt: readAt,
    target: target,
  );
}
