import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DioAssociationsRepository', () {
    test('GET users/me/associations decodes authoritative home data', () async {
      late RequestOptions capturedRequest;

      final Dio dio = _successDio(
        data: <String, dynamic>{
          'createdGroups': <Object?>[
            <String, dynamic>{
              'id': 'association-full',
              'name': 'Full Circle',
              'role': 'OWNER',
              'status': 'FULL',
              'monthlyContribution': 125,
              'startDate': '2030-01-15T00:00:00.000Z',
              'filledShares': 4,
              'totalShares': 4,
            },
          ],
          'joinedGroups': <Object?>[
            <String, dynamic>{
              'id': 'association-ready',
              'name': 'Ready Circle',
              'role': 'MEMBER',
              'status': 'READY_TO_START',
              'monthlyContribution': 200,
              'startDate': '2030-02-15T00:00:00.000Z',
              'filledShares': 5,
              'totalShares': 5,
            },
          ],
          'pendingGroups': <Object?>[
            <String, dynamic>{
              'id': 'association-pending',
              'name': 'Pending Circle',
              'role': 'REQUESTER',
              'status': 'PENDING',
              'monthlyContribution': 75,
              'startDate': '2030-03-15T00:00:00.000Z',
              'filledShares': 2,
              'totalShares': 6,
              'pendingRequestId': 'request-001',
              'requestedShares': 2,
            },
          ],
          'pendingActions': <Object?>[
            <String, dynamic>{
              'id': 'invitation-001',
              'type': 'INVITATION',
              'associationId': 'association-private',
              'title': 'Private Circle',
              'description': 'Rana invited you to join with 1 share.',
            },
          ],
        },
        onRequest: (RequestOptions options) {
          capturedRequest = options;
        },
      );

      addTearDown(() => dio.close(force: true));

      final AssociationsRepository repository = DioAssociationsRepository(
        ApiClient(dio),
      );

      final AssociationHomeData data = await repository.getHome();

      expect(capturedRequest.method, 'GET');
      expect(capturedRequest.path, 'users/me/associations');

      expect(data.createdGroups, hasLength(1));
      expect(data.createdGroups.single.status, AssociationStatus.full);
      expect(data.createdGroups.single.startDateLabel, 'January 2030');

      expect(data.joinedGroups.single.status, AssociationStatus.ready);
      expect(data.joinedGroups.single.nextActionLabel, 'View schedule');

      expect(data.pendingGroups.single.role, AssociationRole.requester);
      expect(data.pendingGroups.single.status, AssociationStatus.pending);
      expect(data.pendingGroups.single.startDateLabel, 'Pending approval');
      expect(data.pendingGroups.single.nextActionLabel, 'View request');

      expect(data.invitationCount, 1);
      expect(
        data.pendingActions.single.type,
        AssociationPendingActionType.invitation,
      );
      expect(data.pendingActions.single.associationId, 'association-private');
    });

    test(
      'GET associations decodes only supported public directory states',
      () async {
        late RequestOptions capturedRequest;

        final Dio dio = _successDio(
          code: 'PUBLIC_ASSOCIATIONS_RETRIEVED',
          data: <String, dynamic>{
            'associations': <Object?>[
              <String, dynamic>{
                'id': 'public-001',
                'name': 'Public Circle',
                'ownerName': 'Synthetic Owner',
                'visibility': 'PUBLIC',
                'status': 'FULL',
                'monthlyContribution': 175,
                'startDate': '2030-04-01T00:00:00.000Z',
                'totalShares': 8,
                'filledShares': 8,
                'availableShares': 0,
              },
            ],
          },
          onRequest: (RequestOptions options) {
            capturedRequest = options;
          },
        );

        addTearDown(() => dio.close(force: true));

        final List<PublicAssociationSummary> associations =
            await DioAssociationsRepository(
              ApiClient(dio),
            ).getPublicAssociations();

        expect(capturedRequest.method, 'GET');
        expect(capturedRequest.path, 'associations');
        expect(capturedRequest.queryParameters, <String, dynamic>{
          'visibility': 'PUBLIC',
        });
        expect(associations, hasLength(1));
        expect(associations.single.status, PublicAssociationStatus.full);
        expect(associations.single.availableShares, 0);
        expect(associations.single.isPublic, isTrue);
      },
    );

    test(
      'GET association details decodes authoritative relationship and counts',
      () async {
        late RequestOptions capturedRequest;

        final Dio dio = _successDio(
          code: 'ASSOCIATION_RETRIEVED',
          data: <String, dynamic>{
            'id': 'association-001',
            'displayId': 'DR-1001',
            'name': 'Details Circle',
            'visibility': 'PUBLIC',
            'status': 'OPEN_FOR_JOINING',
            'owner': <String, dynamic>{
              'id': 'owner-001',
              'fullName': 'Synthetic Owner',
            },
            'monthlyReceivingAmount': 1000,
            'monthlyContribution': 250,
            'totalShares': 4,
            'filledShares': 2,
            'availableShares': 2,
            'approvedMembers': 2,
            'monthlyCycles': 4,
            'startDate': '2030-05-01T00:00:00.000Z',
            'ownerReceivingTurn': 3,
            'description': 'Synthetic details description.',
            'conditions': 'First condition\nSecond condition',
            'relationship': 'PENDING_REQUESTER',
            'membership': null,
            'pendingJoinRequest': <String, dynamic>{
              'requestId': 'request-001',
              'requestedShares': 2,
              'source': 'PUBLIC_LISTING',
              'status': 'PENDING',
              'createdAt': '2026-09-06T00:00:00.000Z',
            },
            'invitation': null,
            'permissions': <String, dynamic>{
              'canRequestToJoin': false,
              'canCancelJoinRequest': true,
              'canOpenManagement': false,
              'canAcceptInvitation': false,
              'canRejectInvitation': false,
            },
            'createdAt': '2026-09-06T00:00:00.000Z',
            'updatedAt': '2026-09-06T00:00:00.000Z',
          },
          onRequest: (RequestOptions options) {
            capturedRequest = options;
          },
        );

        addTearDown(() => dio.close(force: true));

        final AssociationDetails details = await DioAssociationsRepository(
          ApiClient(dio),
        ).getAssociationDetails(' association-001 ');

        expect(capturedRequest.method, 'GET');
        expect(capturedRequest.path, 'associations/association-001');
        expect(
          details.relationship,
          AssociationUserRelationship.pendingRequester,
        );
        expect(details.approvedMembers, 2);
        expect(details.pendingRequestId, 'request-001');
        expect(details.pendingRequestedShares, 2);
        expect(details.requestCancellationAllowed, isTrue);
        expect(details.conditions, <String>[
          'First condition',
          'Second condition',
        ]);
      },
    );

    test(
      'POST associations sends the approved draft and Idempotency-Key',
      () async {
        late RequestOptions capturedRequest;

        final Dio dio = _successDio(
          code: 'ASSOCIATION_CREATED',
          statusCode: 201,
          data: <String, dynamic>{
            'associationId': 'created-001',
            'displayId': 'DR-9001',
            'name': 'Private Builders',
            'visibility': 'PRIVATE',
            'status': 'OPEN_FOR_JOINING',
            'monthlyReceivingAmount': 1200,
            'monthlyContributionPerShare': 300,
            'totalShares': 4,
            'monthlyCycles': 4,
            'filledShares': 1,
            'availableShares': 3,
            'ownerReceivingTurn': 3,
            'startDate': '2030-06-01',
            'createdAt': '2026-09-06T05:00:00.000Z',
            'privateAccess': <String, dynamic>{
              'joinCode': 'ABC123',
              'joinCodeAvailable': true,
              'invitationsAvailable': true,
            },
          },
          onRequest: (RequestOptions options) {
            capturedRequest = options;
          },
        );

        addTearDown(() => dio.close(force: true));

        final Jam3eteCreationDraft draft = Jam3eteCreationDraft(
          name: ' Private Builders ',
          type: Jam3eteCreationType.privateGroup,
          monthlyReceivingAmount: 1200,
          totalShares: 4,
          startDate: DateTime(2030, 6, 1),
          ownerReceivingTurn: 3,
          description: ' Synthetic description for testing. ',
          conditions: ' Synthetic conditions for testing. ',
        );

        final result = await DioAssociationsRepository(
          ApiClient(dio),
        ).createJam3ete(draft, idempotencyKey: ' create-key-001 ');

        expect(capturedRequest.method, 'POST');
        expect(capturedRequest.path, 'associations');
        expect(capturedRequest.headers['Idempotency-Key'], 'create-key-001');
        expect(capturedRequest.data, <String, dynamic>{
          'name': 'Private Builders',
          'visibility': 'PRIVATE',
          'monthlyReceivingAmount': 1200.0,
          'totalShares': 4,
          'startDate': '2030-06-01',
          'ownerReceivingTurn': 3,
          'description': 'Synthetic description for testing.',
          'conditions': 'Synthetic conditions for testing.',
        });

        expect(result.associationId, 'created-001');
        expect(result.displayId, 'DR-9001');
        expect(result.isPrivate, isTrue);
        expect(result.joinCode, 'ABC123');
        expect(result.monthlyContributionPerShare, 300);
      },
    );

    test(
      'rejects duplicate created/joined home records as invalid API data',
      () async {
        final Map<String, dynamic> duplicateGroup = <String, dynamic>{
          'id': 'duplicate-001',
          'name': 'Duplicate Circle',
          'role': 'OWNER',
          'status': 'OPEN_FOR_JOINING',
          'monthlyContribution': 100,
          'startDate': '2030-01-01T00:00:00.000Z',
          'filledShares': 1,
          'totalShares': 4,
        };

        final Dio dio = _successDio(
          data: <String, dynamic>{
            'createdGroups': <Object?>[duplicateGroup],
            'joinedGroups': <Object?>[
              <String, dynamic>{...duplicateGroup, 'role': 'MEMBER'},
            ],
            'pendingGroups': <Object?>[],
            'pendingActions': <Object?>[],
          },
        );

        addTearDown(() => dio.close(force: true));

        await expectLater(
          DioAssociationsRepository(ApiClient(dio)).getHome(),
          throwsA(
            isA<ApiFailure>().having(
              (ApiFailure failure) => failure.type,
              'type',
              ApiFailureType.invalidResponse,
            ),
          ),
        );
      },
    );

    test(
      'rejects details without approved member count as invalid API data',
      () async {
        final Dio dio = _successDio(
          code: 'ASSOCIATION_RETRIEVED',
          data: <String, dynamic>{
            'id': 'association-001',
            'name': 'Malformed Circle',
            'visibility': 'PUBLIC',
            'status': 'OPEN_FOR_JOINING',
            'owner': <String, dynamic>{'fullName': 'Owner'},
            'monthlyReceivingAmount': 1000,
            'monthlyContribution': 250,
            'totalShares': 4,
            'filledShares': 1,
            'monthlyCycles': 4,
            'startDate': '2030-05-01T00:00:00.000Z',
            'description': 'Description',
            'conditions': 'Conditions',
            'relationship': 'GUEST',
            'pendingJoinRequest': null,
            'invitation': null,
            'permissions': <String, dynamic>{'canCancelJoinRequest': false},
          },
        );

        addTearDown(() => dio.close(force: true));

        await expectLater(
          DioAssociationsRepository(
            ApiClient(dio),
          ).getAssociationDetails('association-001'),
          throwsA(
            isA<ApiFailure>().having(
              (ApiFailure failure) => failure.type,
              'type',
              ApiFailureType.invalidResponse,
            ),
          ),
        );
      },
    );
  });
}

Dio _successDio({
  String code = 'USER_ASSOCIATIONS_RETRIEVED',
  String message = 'Request completed successfully.',
  int statusCode = 200,
  required Object? data,
  void Function(RequestOptions options)? onRequest,
}) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        onRequest?.call(options);

        handler.resolve(
          Response<Object?>(
            requestOptions: options,
            statusCode: statusCode,
            data: <String, dynamic>{
              'success': true,
              'code': code,
              'message': message,
              'data': data,
            },
          ),
        );
      },
    ),
  );

  return dio;
}
