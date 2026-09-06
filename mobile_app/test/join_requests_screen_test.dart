import 'dart:async';

import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_join_requests_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_join_requests_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/join_requests_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildScreen({
    required AssociationJoinRequestsLoader loader,
    AssociationManagementData? management,
    _JoinRequestsTestBackend? actionBackend,
    String associationId = 'owner-association-001',
  }) {
    final AssociationManagementData effectiveManagement =
        management ?? _managementData();

    return ProviderScope(
      overrides: [
        associationManagementLoaderProvider.overrideWithValue(
          _managementLoader(effectiveManagement),
        ),
        associationJoinRequestsLoaderProvider.overrideWithValue(loader),
        if (actionBackend != null)
          associationJoinRequestActionProvider.overrideWith(
            () => _TestAssociationJoinRequestActionNotifier(actionBackend),
          ),
      ],
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(body: JoinRequestsScreen(associationId: associationId)),
      ),
    );
  }

  Widget buildRouterApp({
    required AssociationJoinRequestsLoader loader,
    _JoinRequestsTestBackend? actionBackend,
  }) {
    final GoRouter router = GoRouter(
      initialLocation:
          '/associations/owner-association-001/manage/join-requests',
      routes: <RouteBase>[
        GoRoute(
          path: '/associations/:associationId/manage',
          builder: (BuildContext context, GoRouterState state) {
            return const Scaffold(
              body: Center(child: Text('Management destination')),
            );
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'join-requests',
              builder: (BuildContext context, GoRouterState state) {
                return Scaffold(
                  body: JoinRequestsScreen(
                    associationId: state.pathParameters['associationId']!,
                  ),
                );
              },
            ),
            GoRoute(
              path: 'schedule',
              builder: (BuildContext context, GoRouterState state) {
                final String associationId =
                    state.pathParameters['associationId']!;

                final String? memberId = state.uri.queryParameters['memberId'];

                return Scaffold(
                  body: Center(
                    child: Text(
                      'Schedule destination: '
                      '$associationId / $memberId',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        associationManagementLoaderProvider.overrideWithValue(
          _managementLoader(_managementData()),
        ),
        associationJoinRequestsLoaderProvider.overrideWithValue(loader),
        if (actionBackend != null)
          associationJoinRequestActionProvider.overrideWith(
            () => _TestAssociationJoinRequestActionNotifier(actionBackend),
          ),
      ],
      child: MaterialApp.router(
        theme: ThemeData(useMaterial3: true),
        routerConfig: router,
      ),
    );
  }

  testWidgets('ASC-11 displays loading before join requests arrive', (
    WidgetTester tester,
  ) async {
    final Completer<AssociationJoinRequestsData> completer =
        Completer<AssociationJoinRequestsData>();

    await tester.pumpWidget(
      buildScreen(
        loader: ({required String associationId}) {
          return completer.future;
        },
      ),
    );

    await tester.pump();

    expect(find.text('Pending Requests'), findsNothing);

    completer.complete(_joinRequestsData());

    await tester.pumpAndSettle();

    expect(find.text('Pending Requests'), findsOneWidget);
  });

  testWidgets('ASC-11 displays pending queue, sources, and available shares', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_joinRequestsData())),
    );

    await tester.pumpAndSettle();

    expect(find.text('Pending Requests'), findsOneWidget);

    expect(find.text('3 PENDING'), findsOneWidget);

    expect(
      find.byKey(const Key('join-requests-available-shares')),
      findsOneWidget,
    );

    expect(find.text('Farah Nasser'), findsOneWidget);

    expect(find.text('PUBLIC'), findsAtLeastNWidgets(1));

    expect(
      find.byKey(const Key('approve-join-request-join-request-farah-001')),
      findsOneWidget,
    );

    await _scrollJoinRequestsUntilVisible(
      tester,
      find.byKey(const Key('approve-join-request-join-request-yousef-001')),
    );

    expect(find.text('Yousef Odeh'), findsOneWidget);

    expect(find.text('PRIVATE CODE'), findsOneWidget);

    await _scrollJoinRequestsUntilVisible(
      tester,
      find.byKey(const Key('approve-join-request-join-request-ahmad-001')),
    );

    expect(find.text('Ahmad Al-Saadi'), findsOneWidget);

    expect(
      find.byKey(const Key('approve-join-request-join-request-ahmad-001')),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('reject-join-request-join-request-ahmad-001')),
      findsOneWidget,
    );
  });

  testWidgets('ASC-11 shows an empty queue correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: _successLoader(
          _joinRequestsData(requests: const <AssociationJoinRequestSummary>[]),
        ),
        management: _managementData(pendingJoinRequestsCount: 0),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('join-requests-empty-view')), findsOneWidget);

    expect(find.text('No Pending Requests'), findsOneWidget);

    expect(
      find.text(
        'Your queue is clear. '
        'New join requests will appear here.',
      ),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('join-requests-empty-refresh-button')),
      findsOneWidget,
    );
  });

  testWidgets('ASC-11 becomes read-only after Jam3ete starts', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        management: _managementData(status: AssociationLifecycleStatus.active),
        loader: _successLoader(
          _joinRequestsData(status: AssociationLifecycleStatus.active),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('join-requests-read-only-banner')),
      findsOneWidget,
    );

    expect(find.text('Read-only'), findsOneWidget);

    expect(
      find.byKey(const Key('approve-join-request-join-request-farah-001')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('reject-join-request-join-request-farah-001')),
      findsNothing,
    );

    expect(find.text('Farah Nasser'), findsOneWidget);
  });

  testWidgets('ASC-11 displays permission-denied state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: ({required String associationId}) async {
          throw const AssociationJoinRequestsFailure.permissionDenied();
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Join Requests Access Required'), findsOneWidget);

    expect(
      find.text('Only the Jam3ete owner can review join requests.'),
      findsOneWidget,
    );

    expect(find.text('Pending Requests'), findsNothing);
  });

  testWidgets('ASC-11 approves a request and updates queue and capacity', (
    WidgetTester tester,
  ) async {
    final _JoinRequestsTestBackend backend = _JoinRequestsTestBackend(
      _joinRequestsData(),
    );

    await tester.pumpWidget(
      buildScreen(loader: backend.load, actionBackend: backend),
    );

    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('approve-join-request-join-request-farah-001')),
    );

    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const Key('approve-join-request-dialog-join-request-farah-001'),
      ),
      findsOneWidget,
    );

    expect(find.text('Approve Join Request?'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('approve-join-request-confirm-button')),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Farah Nasser'), findsNothing);

    expect(find.text('2 PENDING'), findsOneWidget);

    expect(
      find.textContaining('Farah Nasser approved successfully.'),
      findsOneWidget,
    );

    expect(find.text('Assign Turn'), findsOneWidget);

    final Text availableShares = tester.widget<Text>(
      find.byKey(const Key('join-requests-available-shares')),
    );

    expect(availableShares.data, '2');
  });

  testWidgets('ASC-11 rejects a request without changing share capacity', (
    WidgetTester tester,
  ) async {
    final _JoinRequestsTestBackend backend = _JoinRequestsTestBackend(
      _joinRequestsData(),
    );

    await tester.pumpWidget(
      buildScreen(loader: backend.load, actionBackend: backend),
    );

    await tester.pumpAndSettle();

    final Finder rejectAhmad = find.byKey(
      const Key('reject-join-request-join-request-ahmad-001'),
    );

    await _scrollJoinRequestsUntilVisible(tester, rejectAhmad);

    await tester.tap(rejectAhmad);

    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const Key('reject-join-request-dialog-join-request-ahmad-001'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('reject-join-request-confirm-button')),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Ahmad Al-Saadi was rejected.'), findsOneWidget);

    final BuildContext screenContext = tester.element(
      find.byType(JoinRequestsScreen),
    );

    final ProviderContainer container = ProviderScope.containerOf(
      screenContext,
    );

    final AssociationJoinRequestsData updatedData = await container.read(
      associationJoinRequestsProvider('owner-association-001').future,
    );

    expect(updatedData.pendingRequestsCount, 2);

    expect(updatedData.availableShares, 3);

    expect(updatedData.requestById('join-request-ahmad-001'), isNull);
  });

  testWidgets('ASC-11 blocks approval when share capacity is insufficient', (
    WidgetTester tester,
  ) async {
    final _JoinRequestsTestBackend backend = _JoinRequestsTestBackend(
      _joinRequestsData(filledShares: 9, availableShares: 1),
    );

    await tester.pumpWidget(
      buildScreen(
        management: _managementData(filledShares: 9, availableShares: 1),
        loader: backend.load,
        actionBackend: backend,
      ),
    );

    await tester.pumpAndSettle();

    final Finder approveYousef = find.byKey(
      const Key('approve-join-request-join-request-yousef-001'),
    );

    await _scrollJoinRequestsUntilVisible(tester, approveYousef);

    await tester.tap(approveYousef);

    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('approve-join-request-confirm-button')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('approve-join-request-confirm-button')),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text('There are not enough available shares for this request.'),
      findsOneWidget,
    );

    final BuildContext screenContext = tester.element(
      find.byType(JoinRequestsScreen),
    );

    final ProviderContainer container = ProviderScope.containerOf(
      screenContext,
    );

    final AssociationJoinRequestsData unchangedData = await container.read(
      associationJoinRequestsProvider('owner-association-001').future,
    );

    expect(unchangedData.pendingRequestsCount, 3);

    expect(unchangedData.availableShares, 1);

    expect(
      unchangedData.requestById('join-request-yousef-001')?.status,
      AssociationJoinRequestStatus.pending,
    );
  });

  testWidgets('ASC-11 Assign Turn action opens ASC-10 for approved member', (
    WidgetTester tester,
  ) async {
    final _JoinRequestsTestBackend backend = _JoinRequestsTestBackend(
      _joinRequestsData(),
    );

    await tester.pumpWidget(
      buildRouterApp(loader: backend.load, actionBackend: backend),
    );

    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('approve-join-request-join-request-farah-001')),
    );

    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('approve-join-request-confirm-button')),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Assign Turn'), findsOneWidget);

    await tester.tap(find.text('Assign Turn'));

    await tester.pumpAndSettle();

    expect(
      find.text(
        'Schedule destination: '
        'owner-association-001 / member-farah-001',
      ),
      findsOneWidget,
    );
  });
}

class _JoinRequestsTestBackend {
  _JoinRequestsTestBackend(this.data);

  AssociationJoinRequestsData data;

  Future<AssociationJoinRequestsData> load({
    required String associationId,
  }) async {
    return data;
  }
}

class _TestAssociationJoinRequestActionNotifier
    extends AssociationJoinRequestActionNotifier {
  _TestAssociationJoinRequestActionNotifier(this.backend);

  final _JoinRequestsTestBackend backend;

  @override
  Future<AssociationJoinRequestActionResult?> approve({
    required String associationId,
    required String requestId,
  }) async {
    if (state.isWorking) {
      return null;
    }

    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.working,
      requestId: requestId,
      actionType: AssociationJoinRequestActionType.approve,
    );

    final AssociationJoinRequestSummary? request = backend.data.requestById(
      requestId,
    );

    if (request == null || !request.isPending) {
      _setTestFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        failure: const AssociationJoinRequestActionFailure.notFound(),
      );

      return null;
    }

    if (request.requestedShares > backend.data.availableShares) {
      _setTestFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        failure:
            const AssociationJoinRequestActionFailure.insufficientCapacity(),
      );

      return null;
    }

    backend.data = backend.data.copyWith(
      filledShares: backend.data.filledShares + request.requestedShares,
      availableShares: backend.data.availableShares - request.requestedShares,
      requests: backend.data.requests
          .where(
            (AssociationJoinRequestSummary item) => item.requestId != requestId,
          )
          .toList(growable: false),
    );

    ref.invalidate(associationJoinRequestsProvider(associationId));

    final String approvedMemberId = requestId == 'join-request-farah-001'
        ? 'member-farah-001'
        : 'member-${request.userId}';

    final AssociationJoinRequestActionResult result =
        AssociationJoinRequestActionResult(
          associationId: associationId,
          requestId: requestId,
          actionType: AssociationJoinRequestActionType.approve,
          applicantName: request.fullName,
          requestedShares: request.requestedShares,
          approvedMemberId: approvedMemberId,
          receivingTurnsNeeded: request.requestedShares,
        );

    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.success,
      requestId: requestId,
      actionType: AssociationJoinRequestActionType.approve,
      result: result,
    );

    return result;
  }

  @override
  Future<AssociationJoinRequestActionResult?> reject({
    required String associationId,
    required String requestId,
  }) async {
    if (state.isWorking) {
      return null;
    }

    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.working,
      requestId: requestId,
      actionType: AssociationJoinRequestActionType.reject,
    );

    final AssociationJoinRequestSummary? request = backend.data.requestById(
      requestId,
    );

    if (request == null || !request.isPending) {
      _setTestFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.reject,
        failure: const AssociationJoinRequestActionFailure.notFound(),
      );

      return null;
    }

    backend.data = backend.data.copyWith(
      requests: backend.data.requests
          .where(
            (AssociationJoinRequestSummary item) => item.requestId != requestId,
          )
          .toList(growable: false),
    );

    ref.invalidate(associationJoinRequestsProvider(associationId));

    final AssociationJoinRequestActionResult result =
        AssociationJoinRequestActionResult(
          associationId: associationId,
          requestId: requestId,
          actionType: AssociationJoinRequestActionType.reject,
          applicantName: request.fullName,
          requestedShares: request.requestedShares,
        );

    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.success,
      requestId: requestId,
      actionType: AssociationJoinRequestActionType.reject,
      result: result,
    );

    return result;
  }

  void _setTestFailure({
    required String requestId,
    required AssociationJoinRequestActionType actionType,
    required AssociationJoinRequestActionFailure failure,
  }) {
    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.failure,
      requestId: requestId,
      actionType: actionType,
      failure: failure,
    );
  }
}

Future<void> _scrollJoinRequestsUntilVisible(
  WidgetTester tester,
  Finder target,
) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('join-requests-scroll-view')),
        matching: find.byType(Scrollable),
      )
      .first;

  await tester.scrollUntilVisible(target, 220, scrollable: scrollable);

  await tester.pumpAndSettle();
}

AssociationJoinRequestsLoader _successLoader(AssociationJoinRequestsData data) {
  return ({required String associationId}) async {
    return data;
  };
}

AssociationManagementLoader _managementLoader(AssociationManagementData data) {
  return ({
    required String associationId,
    required Jam3eteCreationResult? createdResult,
  }) async {
    return data;
  };
}

AssociationManagementData _managementData({
  AssociationLifecycleStatus status = AssociationLifecycleStatus.openForJoining,
  int filledShares = 7,
  int availableShares = 3,
  int pendingJoinRequestsCount = 3,
  bool canManage = true,
  bool canReviewJoinRequests = true,
}) {
  return AssociationManagementData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    name: 'Family Circle',
    visibility: AssociationVisibility.private,
    status: status,
    totalShares: 10,
    filledShares: filledShares,
    availableShares: availableShares,
    activeMembersCount: 5,
    pendingJoinRequestsCount: pendingJoinRequestsCount,
    startDate: DateTime(2026, 10, 5),
    receivingDay: 5,
    permissions: AssociationManagementPermissions(
      canManage: canManage,
      canManageMembers: canManage,
      canManageSchedule: canManage,
      canReviewJoinRequests: canReviewJoinRequests,
      canInviteMembers: canManage,
    ),
    privateAccess: const AssociationManagementPrivateAccess(
      joinCodeAvailable: true,
      invitationsAvailable: true,
    ),
    insight: const AssociationManagementInsight.hidden(),
  );
}

AssociationJoinRequestsData _joinRequestsData({
  AssociationLifecycleStatus status = AssociationLifecycleStatus.openForJoining,
  int filledShares = 7,
  int availableShares = 3,
  List<AssociationJoinRequestSummary>? requests,
}) {
  return AssociationJoinRequestsData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    status: status,
    totalShares: 10,
    filledShares: filledShares,
    availableShares: availableShares,
    permissions: const AssociationJoinRequestPermissions(
      canManage: true,
      canReviewJoinRequests: true,
    ),
    requests:
        requests ??
        <AssociationJoinRequestSummary>[
          AssociationJoinRequestSummary(
            requestId: 'join-request-farah-001',
            userId: 'farah-001',
            fullName: 'Farah Nasser',
            initials: 'FN',
            requestedShares: 1,
            requestedAt: DateTime(2026, 8, 7),
            source: AssociationJoinRequestSource.publicListing,
            status: AssociationJoinRequestStatus.pending,
          ),
          AssociationJoinRequestSummary(
            requestId: 'join-request-yousef-001',
            userId: 'yousef-001',
            fullName: 'Yousef Odeh',
            initials: 'YO',
            requestedShares: 2,
            requestedAt: DateTime(2026, 8, 8),
            source: AssociationJoinRequestSource.privateCode,
            status: AssociationJoinRequestStatus.pending,
          ),
          AssociationJoinRequestSummary(
            requestId: 'join-request-ahmad-001',
            userId: 'ahmad-001',
            fullName: 'Ahmad Al-Saadi',
            initials: 'AA',
            requestedShares: 1,
            requestedAt: DateTime(2026, 8, 9),
            source: AssociationJoinRequestSource.publicListing,
            status: AssociationJoinRequestStatus.pending,
          ),
        ],
  );
}
