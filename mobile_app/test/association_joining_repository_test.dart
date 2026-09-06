import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/domain/models/association_join_requests_models.dart';
import 'package:darra_app/features/associations/domain/models/join_by_code_models.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DioAssociationsRepository joining and invitations', () {
    test('validates a private code through the backend', () async {
      late RequestOptions captured;
      final Dio dio = _dioFor((RequestOptions request) {
        captured = request;

        return <String, dynamic>{
          'codeStatus': 'VALID',
          'associationId': 'association-001',
          'name': 'Private Circle',
          'ownerName': 'Rana Khalil',
          'monthlyContribution': 125,
          'totalShares': 6,
          'filledShares': 2,
          'availableShares': 4,
          'startDate': '2030-02-01',
        };
      });

      addTearDown(() => dio.close(force: true));

      final JoinCodeValidationResult result = await DioAssociationsRepository(
        ApiClient(dio),
      ).validateJoinCode(' ab12cd ');

      expect(captured.method, 'POST');
      expect(captured.path, 'associations/join-codes/validate');
      expect(captured.data, <String, dynamic>{'code': 'AB12CD'});
      expect(result.isValid, isTrue);
      expect(result.preview?.associationId, 'association-001');
      expect(result.preview?.availableShares, 4);
    });

    test(
      'submits a code-based join request without creating membership',
      () async {
        late RequestOptions captured;
        final Dio dio = _dioFor((RequestOptions request) {
          captured = request;

          return <String, dynamic>{
            'associationId': 'association-001',
            'requestId': 'request-001',
            'requestStatus': 'PENDING',
            'source': 'PRIVATE_CODE',
            'requestedShares': 2,
            'requestedAt': '2026-09-06T08:00:00.000Z',
          };
        }, statusCode: 201);

        addTearDown(() => dio.close(force: true));

        await DioAssociationsRepository(ApiClient(dio)).submitJoinRequest(
          associationId: 'association-001',
          requestedShares: 2,
          joinCode: ' ab12cd ',
        );

        expect(captured.method, 'POST');
        expect(captured.path, 'associations/association-001/join-requests');
        expect(captured.data, <String, dynamic>{
          'requestedShares': 2,
          'joinCode': 'AB12CD',
        });
      },
    );

    test(
      'decodes authoritative owner join requests and approval data',
      () async {
        int call = 0;
        final Dio dio = _dioFor((RequestOptions request) {
          call += 1;

          if (call == 1) {
            expect(request.method, 'GET');
            expect(
              request.path,
              'associations/association-001/management/join-requests',
            );

            return <String, dynamic>{
              'associationId': 'association-001',
              'displayId': 'DR-1001',
              'name': 'Owner Circle',
              'status': 'OPEN_FOR_JOINING',
              'totalShares': 5,
              'filledShares': 2,
              'availableShares': 3,
              'pendingRequestsCount': 1,
              'permissions': <String, dynamic>{
                'canManage': true,
                'canReviewJoinRequests': true,
              },
              'requests': <Object?>[
                <String, dynamic>{
                  'requestId': 'request-001',
                  'userId': 'user-002',
                  'username': 'farah.nasser',
                  'fullName': 'Farah Nasser',
                  'initials': 'FN',
                  'source': 'PRIVATE_CODE',
                  'requestedShares': 2,
                  'requestedAt': '2026-09-06T08:00:00.000Z',
                  'status': 'PENDING',
                },
              ],
            };
          }

          expect(request.method, 'PATCH');
          expect(request.path, 'association-join-requests/request-001/approve');

          return <String, dynamic>{
            'associationId': 'association-001',
            'requestId': 'request-001',
            'requestStatus': 'APPROVED',
            'member': <String, dynamic>{
              'memberId': 'member-002',
              'userId': 'user-002',
              'fullName': 'Farah Nasser',
              'initials': 'FN',
              'role': 'MEMBER',
              'sharesCount': 2,
              'receivingTurns': <Object?>[],
            },
            'totalShares': 5,
            'filledShares': 4,
            'availableShares': 1,
            'pendingRequestsCount': 0,
          };
        });

        addTearDown(() => dio.close(force: true));

        final DioAssociationsRepository repository = DioAssociationsRepository(
          ApiClient(dio),
        );

        final AssociationJoinRequestsData requests = await repository
            .getManagementJoinRequests('association-001');
        final AssociationJoinRequestApprovalData approval = await repository
            .approveJoinRequest('request-001');

        expect(requests.requests, hasLength(1));
        expect(
          requests.requests.single.source,
          AssociationJoinRequestSource.privateCode,
        );
        expect(approval.memberId, 'member-002');
        expect(approval.sharesCount, 2);
      },
    );

    test('decodes owner invitation management and send response', () async {
      int call = 0;
      final Dio dio = _dioFor((RequestOptions request) {
        call += 1;

        if (call == 1) {
          return <String, dynamic>{
            'associationId': 'association-001',
            'displayId': 'DR-1001',
            'name': 'Private Circle',
            'visibility': 'PRIVATE',
            'status': 'OPEN_FOR_JOINING',
            'totalShares': 6,
            'filledShares': 2,
            'availableShares': 4,
            'permissions': <String, dynamic>{
              'canManage': true,
              'canInviteMembers': true,
            },
            'privateAccess': <String, dynamic>{
              'joinCode': 'AB12CD',
              'canCopyCode': true,
              'canShareCode': true,
            },
            'invitations': <Object?>[],
          };
        }

        expect(request.method, 'POST');
        expect(
          request.path,
          'associations/association-001/management/invitations',
        );

        return <String, dynamic>{
          'associationId': 'association-001',
          'availableShares': 4,
          'invitation': <String, dynamic>{
            'invitationId': 'invitation-001',
            'userId': 'user-002',
            'username': 'farah.nasser',
            'fullName': 'Farah Nasser',
            'initials': 'FN',
            'requestedShares': 2,
            'sentAt': '2026-09-06T08:00:00.000Z',
            'status': 'PENDING',
          },
        };
      });

      addTearDown(() => dio.close(force: true));

      final DioAssociationsRepository repository = DioAssociationsRepository(
        ApiClient(dio),
      );

      final AssociationInvitationsData data = await repository
          .getManagementInvitations('association-001');
      final AssociationInvitationSummary invitation = await repository
          .sendInvitation(
            associationId: 'association-001',
            username: ' @Farah.Nasser ',
            requestedShares: 2,
          );

      expect(data.canSendInvitation, isTrue);
      expect(data.privateAccess?.joinCode, 'AB12CD');
      expect(invitation.username, 'farah.nasser');
      expect(invitation.status, AssociationInvitationStatus.pending);
    });

    test(
      'uses backend invitation permissions for the received inbox',
      () async {
        final Dio dio = _dioFor((RequestOptions request) {
          expect(request.method, 'GET');
          expect(request.path, 'users/me/association-invitations');

          return <String, dynamic>{
            'invitations': <Object?>[
              <String, dynamic>{
                'invitationId': 'invitation-001',
                'associationId': 'association-001',
                'displayId': 'DR-1001',
                'associationName': 'Private Circle',
                'inviter': <String, dynamic>{
                  'fullName': 'Rana Khalil',
                  'initials': 'RK',
                },
                'requestedShares': 3,
                'monthlyContribution': 125,
                'totalShares': 6,
                'filledShares': 5,
                'availableShares': 1,
                'plannedStartDate': '2030-02-01',
                'sentAt': '2026-09-06T08:00:00.000Z',
                'expiresAt': null,
                'status': 'PENDING',
                'alreadyMember': false,
                'permissions': <String, dynamic>{
                  'canViewDetails': true,
                  'canAccept': false,
                  'canDecline': true,
                },
              },
            ],
          };
        });

        addTearDown(() => dio.close(force: true));

        final ReceivedAssociationInvitationsData data =
            await DioAssociationsRepository(
              ApiClient(dio),
            ).getReceivedInvitations();

        final ReceivedAssociationInvitation invitation =
            data.invitations.single;

        expect(invitation.canViewDetails, isTrue);
        expect(invitation.canAccept, isFalse);
        expect(invitation.canDecline, isTrue);
      },
    );
  });
}

Dio _dioFor(
  Object? Function(RequestOptions request) dataForRequest, {
  int statusCode = 200,
}) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions request, RequestInterceptorHandler handler) {
        handler.resolve(
          Response<Object?>(
            requestOptions: request,
            statusCode: statusCode,
            data: <String, dynamic>{
              'success': true,
              'code': 'TEST_SUCCESS',
              'message': 'Test request completed.',
              'data': dataForRequest(request),
            },
          ),
        );
      },
    ),
  );

  return dio;
}
