import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_management_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildScreen({
    required AssociationManagementLoader loader,
    String associationId = 'owner-association-001',
  }) {
    return ProviderScope(
      overrides: [
        associationManagementLoaderProvider.overrideWithValue(loader),
      ],
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: Jam3eteManagementScreen(associationId: associationId),
        ),
      ),
    );
  }

  Widget buildRouterApp({required AssociationManagementLoader loader}) {
    final GoRouter router = GoRouter(
      initialLocation: '/associations/owner-association-001/manage',
      routes: <RouteBase>[
        GoRoute(
          path: '/associations/:associationId/manage',
          builder: (BuildContext context, GoRouterState state) {
            return Scaffold(
              body: Jam3eteManagementScreen(
                associationId: state.pathParameters['associationId']!,
              ),
            );
          },
        ),
        GoRoute(
          path: '/associations/:associationId',
          builder: (BuildContext context, GoRouterState state) {
            return Scaffold(
              body: Center(
                child: Text(
                  'Details destination: '
                  '${state.pathParameters['associationId']}',
                ),
              ),
            );
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        associationManagementLoaderProvider.overrideWithValue(loader),
      ],
      child: MaterialApp.router(
        theme: ThemeData(useMaterial3: true),
        routerConfig: router,
      ),
    );
  }

  testWidgets('ASC-08 displays the owner management dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_managementData())),
    );

    await tester.pumpAndSettle();

    expect(find.text('Family Circle'), findsOneWidget);
    expect(find.text('JAM3ETE ID: DR-9921'), findsOneWidget);
    expect(find.text('OPEN FOR JOINING'), findsOneWidget);

    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('3 shares available'), findsOneWidget);

    // The hub header is visible before scrolling down into the grid.
    expect(find.text('Management Hub'), findsOneWidget);
    expect(find.text('OWNER VIEW'), findsOneWidget);

    final Finder managementScrollable = find
        .descendant(
          of: find.byKey(const Key('jam3ete-management-scroll-view')),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.scrollUntilVisible(
      find.text('5 active members'),
      250,
      scrollable: managementScrollable,
    );

    await tester.pumpAndSettle();

    expect(find.text('5 active members'), findsOneWidget);
    expect(find.text('Members & Shares'), findsOneWidget);
    expect(find.text('Receiving Schedule'), findsOneWidget);
    expect(find.text('Join Requests'), findsOneWidget);
    expect(find.text('Invite Members'), findsOneWidget);
    expect(find.text('3 PENDING'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('3 join requests need your review'),
      300,
      scrollable: managementScrollable,
    );

    await tester.pumpAndSettle();

    expect(find.text('3 join requests need your review'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('View Jam3ete Details'),
      300,
      scrollable: managementScrollable,
    );

    await tester.pumpAndSettle();

    expect(find.text('View Jam3ete Details'), findsOneWidget);
  });

  testWidgets('ASC-08 disables unavailable private invitations', (
    WidgetTester tester,
  ) async {
    final AssociationManagementData data = _managementData(
      privateJoinCodeAvailable: false,
      privateInvitationsAvailable: false,
    );

    await tester.pumpWidget(buildScreen(loader: _successLoader(data)));

    await tester.pumpAndSettle();

    await _scrollManagementDown(tester);

    expect(find.text('Invitations unavailable'), findsOneWidget);

    final InkWell inviteTile = tester.widget<InkWell>(
      find.byKey(const Key('management-invite-members-tile')),
    );

    expect(inviteTile.onTap, isNull);
  });

  testWidgets('ASC-08 disables invitation management for a public Jam3ete', (
    WidgetTester tester,
  ) async {
    final AssociationManagementData data = _managementData(
      visibility: AssociationVisibility.public,
    );

    await tester.pumpWidget(buildScreen(loader: _successLoader(data)));

    await tester.pumpAndSettle();

    await _scrollManagementDown(tester);

    expect(find.text('Share public Jam3ete'), findsOneWidget);

    final InkWell inviteTile = tester.widget<InkWell>(
      find.byKey(const Key('management-invite-members-tile')),
    );

    expect(inviteTile.onTap, isNull);
  });

  testWidgets('ASC-08 blocks management when canManage is false', (
    WidgetTester tester,
  ) async {
    final AssociationManagementData data = _managementData(canManage: false);

    await tester.pumpWidget(buildScreen(loader: _successLoader(data)));

    await tester.pumpAndSettle();

    expect(find.text('Management Access Required'), findsOneWidget);

    expect(
      find.text(
        'Only the Jam3ete owner can access '
        'this management area.',
      ),
      findsOneWidget,
    );

    expect(find.text('Management Hub'), findsNothing);
  });

  testWidgets('ASC-08 displays permission-denied failure', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader:
            ({
              required String associationId,
              required Jam3eteCreationResult? createdResult,
            }) async {
              throw const AssociationManagementLoadFailure.permissionDenied();
            },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Management Access Required'), findsOneWidget);

    expect(find.byKey(const Key('management-retry-button')), findsNothing);
  });

  testWidgets('ASC-08 retries a temporary loading failure', (
    WidgetTester tester,
  ) async {
    int loadCount = 0;

    Future<AssociationManagementData> loader({
      required String associationId,
      required Jam3eteCreationResult? createdResult,
    }) async {
      loadCount++;

      if (loadCount == 1) {
        throw const AssociationManagementLoadFailure.unavailable();
      }

      return _managementData();
    }

    await tester.pumpWidget(buildScreen(loader: loader));

    await tester.pumpAndSettle();

    expect(find.text('Could Not Load Management'), findsOneWidget);

    expect(find.byKey(const Key('management-retry-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('management-retry-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(loadCount, 2);
    expect(find.text('Family Circle'), findsOneWidget);
    expect(find.text('Management Hub'), findsOneWidget);
  });

  testWidgets('ASC-08 opens the existing details route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildRouterApp(loader: _successLoader(_managementData())),
    );

    await tester.pumpAndSettle();

    final Finder detailsButton = find.byKey(
      const Key('view-jam3ete-details-button'),
    );

    final Finder managementScrollable = find
        .descendant(
          of: find.byKey(const Key('jam3ete-management-scroll-view')),
          matching: find.byType(Scrollable),
        )
        .first;

    await tester.scrollUntilVisible(
      detailsButton,
      300,
      scrollable: managementScrollable,
    );

    await tester.pumpAndSettle();

    await tester.tap(detailsButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Details destination: owner-association-001'),
      findsOneWidget,
    );
  });
}

Future<void> _scrollManagementDown(WidgetTester tester) async {
  await tester.drag(
    find.byKey(const Key('jam3ete-management-scroll-view')),
    const Offset(0, -600),
  );

  await tester.pumpAndSettle();
}

AssociationManagementLoader _successLoader(AssociationManagementData data) {
  return ({
    required String associationId,
    required Jam3eteCreationResult? createdResult,
  }) async {
    return data;
  };
}

AssociationManagementData _managementData({
  AssociationVisibility visibility = AssociationVisibility.private,
  bool canManage = true,
  bool canInviteMembers = true,
  bool privateJoinCodeAvailable = true,
  bool privateInvitationsAvailable = true,
}) {
  return AssociationManagementData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    name: 'Family Circle',
    visibility: visibility,
    status: AssociationLifecycleStatus.openForJoining,
    totalShares: 10,
    filledShares: 7,
    availableShares: 3,
    activeMembersCount: 5,
    pendingJoinRequestsCount: 3,
    startDate: DateTime(2026, 10, 5),
    receivingDay: 5,
    permissions: AssociationManagementPermissions(
      canManage: canManage,
      canManageMembers: true,
      canManageSchedule: true,
      canReviewJoinRequests: true,
      canInviteMembers: canInviteMembers,
    ),
    privateAccess: visibility == AssociationVisibility.private
        ? AssociationManagementPrivateAccess(
            joinCodeAvailable: privateJoinCodeAvailable,
            invitationsAvailable: privateInvitationsAvailable,
          )
        : null,
    insight: const AssociationManagementInsight(
      type: AssociationManagementInsightType.pendingJoinRequests,
      title: '3 join requests need your review',
      message:
          'Review them before the planned start date '
          'to keep your Jam3ete on schedule.',
    ),
  );
}
