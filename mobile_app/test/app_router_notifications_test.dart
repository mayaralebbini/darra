import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/notifications/domain/models/notification_models.dart';
import 'package:darra_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:darra_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:darra_app/shared/navigation/darra_app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('real app router opens MOB-12 Notifications screen', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.notifications);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeSummaryProvider.overrideWith((ref) async {
            return const HomeSummary(
              displayName: 'Demo User',
              activeJam3eteCycles: 2,
              rentalPaymentsDueSoon: 1,
              unreadNotifications: 2,
            );
          }),
          notificationsPageLoaderProvider.overrideWithValue((
            DarraNotificationsQuery query,
          ) async {
            return DarraNotificationsPage(
              notifications: <DarraNotificationRecord>[
                DarraNotificationRecord(
                  notificationId: 'notification-router-1',
                  module: DarraNotificationModule.wallet,
                  type: DarraNotificationType.paymentReceived,
                  title: 'Payment Received',
                  message: 'A simulated payment notification is available.',
                  createdAt: DateTime(2026, 8, 17, 8),
                  target: const PaymentDetailsNotificationTarget(
                    paymentId: 'wallet-payment-2000',
                    available: true,
                  ),
                ),
              ],
              unreadCount: 2,
              hasMore: false,
            );
          }),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(DarraAppShell), findsOneWidget);
    expect(find.byType(NotificationsScreen), findsOneWidget);

    expect(find.text('Notifications'), findsWidgets);
    expect(find.text('Inbox'), findsOneWidget);
    expect(find.text('2 unread notifications'), findsOneWidget);
    expect(find.text('Payment Received'), findsOneWidget);

    expect(
      find.text('The Notifications screen is pending implementation.'),
      findsNothing,
    );
    expect(find.text('Alerts'), findsNothing);
    expect(find.text('Page Not Found'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
