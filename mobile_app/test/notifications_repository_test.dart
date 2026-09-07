import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/notifications/data/notifications_repository.dart';
import 'package:darra_app/features/notifications/domain/models/notification_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationsRepository', () {
    test(
      'GET notifications sends approved filter, limit, and cursor',
      () async {
        late RequestOptions capturedRequest;

        final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest:
                (RequestOptions options, RequestInterceptorHandler handler) {
                  capturedRequest = options;

                  handler.resolve(
                    Response<Object?>(
                      requestOptions: options,
                      statusCode: 200,
                      data: _pageEnvelope(),
                    ),
                  );
                },
          ),
        );

        addTearDown(() => dio.close(force: true));

        final NotificationsRepository repository = DioNotificationsRepository(
          ApiClient(dio),
        );

        final DarraNotificationsPage page = await repository.getNotifications(
          const DarraNotificationsQuery(
            filter: DarraNotificationFilter.rentals,
            cursor: 'opaque-cursor',
          ),
        );

        expect(capturedRequest.method, 'GET');
        expect(capturedRequest.path, 'notifications');
        expect(capturedRequest.queryParameters, {
          'limit': 20,
          'module': 'RENTALS',
          'cursor': 'opaque-cursor',
        });

        expect(page.notifications, hasLength(1));
        expect(page.unreadCount, 3);
      },
    );

    test('GET all notifications omits module and cursor', () async {
      late RequestOptions capturedRequest;

      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                capturedRequest = options;

                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: _pageEnvelope(),
                  ),
                );
              },
        ),
      );

      addTearDown(() => dio.close(force: true));

      final NotificationsRepository repository = DioNotificationsRepository(
        ApiClient(dio),
      );

      await repository.getNotifications(
        const DarraNotificationsQuery(filter: DarraNotificationFilter.all),
      );

      expect(capturedRequest.queryParameters, {'limit': 20});
    });

    test('PATCH notification read decodes authoritative result', () async {
      late RequestOptions capturedRequest;

      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                capturedRequest = options;

                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'success': true,
                      'code': 'NOTIFICATION_MARKED_READ',
                      'message': 'Notification marked as read.',
                      'data': {
                        'notificationId': 'notification-1',
                        'readAt': '2026-09-02T10:00:00.000Z',
                        'unreadCount': 2,
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() => dio.close(force: true));

      final NotificationsRepository repository = DioNotificationsRepository(
        ApiClient(dio),
      );

      final DarraNotificationReadResult result = await repository.markRead(
        'notification-1',
      );

      expect(capturedRequest.method, 'PATCH');
      expect(capturedRequest.path, 'notifications/notification-1/read');

      expect(result.notificationId, 'notification-1');
      expect(result.unreadCount, 2);
    });

    test('PATCH read-all decodes authoritative result', () async {
      late RequestOptions capturedRequest;

      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                capturedRequest = options;

                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'success': true,
                      'code': 'ALL_NOTIFICATIONS_MARKED_READ',
                      'message': 'All notifications marked as read.',
                      'data': {
                        'readAt': '2026-09-02T10:00:00.000Z',
                        'unreadCount': 0,
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() => dio.close(force: true));

      final NotificationsRepository repository = DioNotificationsRepository(
        ApiClient(dio),
      );

      final DarraNotificationsReadAllResult result = await repository
          .markAllRead();

      expect(capturedRequest.method, 'PATCH');
      expect(capturedRequest.path, 'notifications/read-all');
      expect(result.unreadCount, 0);
    });

    test('decodes typed notification target', () async {
      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: _pageEnvelope(
                      target: {
                        'type': 'RENTAL_TERMINATION_REVIEW',
                        'available': true,
                        'contractId': 'contract-1',
                        'requestId': 'request-1',
                      },
                    ),
                  ),
                );
              },
        ),
      );

      addTearDown(() => dio.close(force: true));

      final NotificationsRepository repository = DioNotificationsRepository(
        ApiClient(dio),
      );

      final DarraNotificationsPage page = await repository.getNotifications(
        const DarraNotificationsQuery(filter: DarraNotificationFilter.all),
      );

      expect(
        page.notifications.single.target,
        isA<RentalTerminationReviewNotificationTarget>(),
      );

      final RentalTerminationReviewNotificationTarget target =
          page.notifications.single.target!
              as RentalTerminationReviewNotificationTarget;

      expect(target.contractId, 'contract-1');
      expect(target.requestId, 'request-1');
      expect(target.available, isTrue);
    });

    test('rejects malformed authoritative notification payload', () async {
      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'success': true,
                      'code': 'NOTIFICATIONS_RETRIEVED',
                      'message': 'Notifications retrieved successfully.',
                      'data': {
                        'notifications': [
                          {
                            'notificationId': 'notification-1',
                            'module': 'UNKNOWN',
                            'type': 'SYSTEM_UPDATE',
                            'title': 'Bad notification',
                            'message': 'Invalid module.',
                            'createdAt': '2026-09-02T09:00:00.000Z',
                            'readAt': null,
                            'target': null,
                          },
                        ],
                        'unreadCount': 1,
                        'hasMore': false,
                        'nextCursor': null,
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() => dio.close(force: true));

      final NotificationsRepository repository = DioNotificationsRepository(
        ApiClient(dio),
      );

      await expectLater(
        repository.getNotifications(
          const DarraNotificationsQuery(filter: DarraNotificationFilter.all),
        ),
        throwsA(
          isA<ApiFailure>().having(
            (ApiFailure failure) => failure.type,
            'type',
            ApiFailureType.invalidResponse,
          ),
        ),
      );
    });

    test('decodes association join-request target identities', () async {
      final Dio dio = Dio(
        BaseOptions(baseUrl: 'http://localhost/api/'),
      );

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (
                RequestOptions options,
                RequestInterceptorHandler handler,
              ) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: _pageEnvelope(
                      target: <String, dynamic>{
                        'type': 'ASSOCIATION_JOIN_REQUEST',
                        'available': true,
                        'associationId': 'association-1',
                        'requestId': 'request-1',
                      },
                    ),
                  ),
                );
              },
        ),
      );

      addTearDown(() => dio.close(force: true));

      final NotificationsRepository repository =
          DioNotificationsRepository(ApiClient(dio));

      final DarraNotificationsPage page =
          await repository.getNotifications(
            const DarraNotificationsQuery(
              filter: DarraNotificationFilter.all,
            ),
          );

      final DarraNotificationTarget? rawTarget =
          page.notifications.single.target;

      expect(
        rawTarget,
        isA<AssociationJoinRequestNotificationTarget>(),
      );

      final AssociationJoinRequestNotificationTarget target =
          rawTarget! as AssociationJoinRequestNotificationTarget;

      expect(target.associationId, 'association-1');
      expect(target.requestId, 'request-1');
      expect(target.available, isTrue);
      expect(target.isConsistent, isTrue);
    });
  });
}

Map<String, dynamic> _pageEnvelope({Map<String, dynamic>? target}) {
  return {
    'success': true,
    'code': 'NOTIFICATIONS_RETRIEVED',
    'message': 'Notifications retrieved successfully.',
    'data': {
      'notifications': [
        {
          'notificationId': 'notification-1',
          'module': 'RENTALS',
          'type': 'RENTAL_UPDATE',
          'title': 'Rental Updated',
          'message': 'A rental contract was updated.',
          'createdAt': '2026-09-02T09:00:00.000Z',
          'readAt': null,
          'target': target,
        },
      ],
      'unreadCount': 3,
      'hasMore': false,
      'nextCursor': null,
    },
  };
}
