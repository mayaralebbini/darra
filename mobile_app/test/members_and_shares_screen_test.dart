import 'dart:async';

import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/members_and_shares_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildScreen({
    required AssociationMembersLoader loader,
    String associationId = 'owner-association-001',
  }) {
    return ProviderScope(
      overrides: [
        associationMembersLoaderProvider.overrideWithValue(loader),
        associationMemberSharesUpdaterProvider.overrideWithValue(
          _testUpdateMemberShares,
        ),
        associationMemberRemoverProvider.overrideWithValue(_testRemoveMember),
      ],
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: MembersAndSharesScreen(associationId: associationId),
        ),
      ),
    );
  }

  Widget buildRouterApp({required AssociationMembersLoader loader}) {
    final GoRouter router = GoRouter(
      initialLocation: '/associations/owner-association-001/manage/members',
      routes: <RouteBase>[
        GoRoute(
          path: '/associations/:associationId/manage',
          builder: (BuildContext context, GoRouterState state) {
            return Scaffold(
              body: Center(
                child: Text(
                  'Management destination: '
                  '${state.pathParameters['associationId']}',
                ),
              ),
            );
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'members',
              builder: (BuildContext context, GoRouterState state) {
                return Scaffold(
                  body: MembersAndSharesScreen(
                    associationId: state.pathParameters['associationId']!,
                  ),
                );
              },
            ),
            GoRoute(
              path: 'invite',
              builder: (BuildContext context, GoRouterState state) {
                return Scaffold(
                  body: Center(
                    child: Text(
                      'Invite destination: '
                      '${state.pathParameters['associationId']}',
                    ),
                  ),
                );
              },
            ),
            GoRoute(
              path: 'schedule',
              builder: (BuildContext context, GoRouterState state) {
                final String memberId =
                    state.uri.queryParameters['memberId'] ?? 'none';

                return Scaffold(
                  body: Center(child: Text('Schedule destination: $memberId')),
                );
              },
            ),
          ],
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        associationMembersLoaderProvider.overrideWithValue(loader),
        associationMemberSharesUpdaterProvider.overrideWithValue(
          _testUpdateMemberShares,
        ),
        associationMemberRemoverProvider.overrideWithValue(_testRemoveMember),
      ],
      child: MaterialApp.router(
        theme: ThemeData(useMaterial3: true),
        routerConfig: router,
      ),
    );
  }

  testWidgets('ASC-09 displays loading before member data arrives', (
    WidgetTester tester,
  ) async {
    final Completer<AssociationMembersData> completer =
        Completer<AssociationMembersData>();

    await tester.pumpWidget(
      buildScreen(
        loader:
            ({
              required String associationId,
              required Jam3eteCreationResult? createdResult,
            }) {
              return completer.future;
            },
      ),
    );

    await tester.pump();

    expect(find.byKey(const Key('members-loading-view')), findsOneWidget);

    completer.complete(_membersData());

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('members-loading-view')), findsNothing);

    expect(find.text('7 / 10'), findsOneWidget);
  });

  testWidgets('ASC-09 displays members, shares, turns, and owner role', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_membersData())),
    );

    await tester.pumpAndSettle();

    expect(find.text('Members & Shares'), findsOneWidget);
    expect(find.text('Owner management'), findsOneWidget);

    expect(
      find.descendant(
        of: find.byKey(const Key('members-total-members-card')),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );

    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('3 shares available'), findsOneWidget);

    expect(find.text('Current User'), findsOneWidget);
    expect(find.text('Omar Al-Zoubi'), findsOneWidget);
    expect(find.text('OWNER'), findsOneWidget);
    expect(find.text('TURNS 2, 6'), findsOneWidget);

    await _scrollUntilVisible(
      tester,
      find.byKey(const Key('member-card-member-sami-001')),
    );

    expect(find.text('1 OF 2 TURNS ASSIGNED'), findsOneWidget);

    await _scrollUntilVisible(
      tester,
      find.byKey(const Key('member-card-member-lina-001')),
    );

    expect(find.text('Lina Haddad'), findsOneWidget);
    expect(find.text('UNASSIGNED'), findsOneWidget);

    expect(find.byKey(const Key('members-training-notice')), findsOneWidget);
  });

  testWidgets('ASC-09 changes the selected directory sort', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_membersData())),
    );

    await tester.pumpAndSettle();

    expect(find.text('Sort: Turn'), findsOneWidget);

    await tester.tap(find.byKey(const Key('members-sort-button')));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Member Name'));

    await tester.pumpAndSettle();

    expect(find.text('Sort: Name'), findsOneWidget);
  });

  test('ASC-09 sorting by receiving turn keeps unassigned members last', () {
    final List<AssociationMemberSummary> sortedMembers = _membersData()
        .sortedMembers(AssociationMembersSort.receivingTurn);

    expect(
      sortedMembers
          .map((AssociationMemberSummary member) {
            return member.fullName;
          })
          .toList(growable: false),
      <String>[
        'Current User',
        'Omar Al-Zoubi',
        'Rana Khalil',
        'Sami Jaber',
        'Lina Haddad',
      ],
    );
  });

  testWidgets('ASC-09 blocks users without management permission', (
    WidgetTester tester,
  ) async {
    final AssociationMembersData data = _membersData(canManage: false);

    await tester.pumpWidget(buildScreen(loader: _successLoader(data)));

    await tester.pumpAndSettle();

    expect(find.text('Members Management Access Required'), findsOneWidget);

    expect(
      find.text(
        'Only the Jam3ete owner can manage '
        'members and shares.',
      ),
      findsOneWidget,
    );

    expect(find.byKey(const Key('members-directory-header')), findsNothing);
  });

  testWidgets('ASC-09 retries a temporary loading failure', (
    WidgetTester tester,
  ) async {
    int loadCount = 0;

    Future<AssociationMembersData> loader({
      required String associationId,
      required Jam3eteCreationResult? createdResult,
    }) async {
      loadCount++;

      if (loadCount == 1) {
        throw const AssociationMembersFailure.unavailable();
      }

      return _membersData();
    }

    await tester.pumpWidget(buildScreen(loader: loader));

    await tester.pumpAndSettle();

    expect(find.text('Could Not Load Members'), findsOneWidget);

    expect(find.byKey(const Key('members-retry-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('members-retry-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(loadCount, 2);
    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('Current User'), findsOneWidget);
  });

  testWidgets('ASC-09 adjusts member shares and updates capacity', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_membersData())),
    );

    await tester.pumpAndSettle();

    final Finder ranaActionsButton = find.byKey(
      const Key('member-actions-button-member-rana-001'),
    );

    await _scrollUntilVisible(tester, ranaActionsButton);

    await tester.tap(ranaActionsButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('adjust-member-shares-action')));

    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('adjust-member-shares-dialog')),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('member-shares-field')), '2');

    await tester.tap(find.byKey(const Key('save-adjust-shares-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Member shares updated to 2 shares.'), findsOneWidget);

    await _scrollBackToStats(tester);

    expect(find.text('8 / 10'), findsOneWidget);
    expect(find.text('2 shares available'), findsOneWidget);
  });

  testWidgets('ASC-09 removes a member and releases their share', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_membersData())),
    );

    await tester.pumpAndSettle();

    final Finder linaActionsButton = find.byKey(
      const Key('member-actions-button-member-lina-001'),
    );

    await _scrollUntilVisible(tester, linaActionsButton);

    await tester.tap(linaActionsButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('remove-member-action')));

    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('remove-member-confirmation-dialog')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('confirm-remove-member-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Lina Haddad'), findsNothing);

    await _scrollBackToStats(tester);

    expect(find.text('6 / 10'), findsOneWidget);
    expect(find.text('4 shares available'), findsOneWidget);

    expect(
      find.descendant(
        of: find.byKey(const Key('members-total-members-card')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ASC-09 never offers removal for the owner', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_membersData())),
    );

    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('member-actions-button-member-owner-001')),
    );

    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('adjust-member-shares-action')),
      findsOneWidget,
    );

    expect(find.byKey(const Key('assign-member-turns-action')), findsOneWidget);

    expect(find.byKey(const Key('remove-member-action')), findsNothing);
  });

  testWidgets('ASC-09 becomes read-only after Jam3ete starts', (
    WidgetTester tester,
  ) async {
    final AssociationMembersData data = _membersData(
      status: AssociationLifecycleStatus.active,
    );

    await tester.pumpWidget(buildScreen(loader: _successLoader(data)));

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('members-read-only-banner')), findsOneWidget);

    expect(find.text('Active Jam3ete'), findsOneWidget);

    expect(
      find.byKey(const Key('member-actions-button-member-owner-001')),
      findsNothing,
    );

    final IconButton inviteButton = tester.widget<IconButton>(
      find.byKey(const Key('invite-members-button')),
    );

    expect(inviteButton.onPressed, isNull);
  });

  testWidgets('ASC-09 opens ASC-12 invitation route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildRouterApp(loader: _successLoader(_membersData())),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('invite-members-button')));

    await tester.pumpAndSettle();

    expect(
      find.text('Invite destination: owner-association-001'),
      findsOneWidget,
    );
  });

  testWidgets('ASC-09 opens ASC-10 for the selected member', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildRouterApp(loader: _successLoader(_membersData())),
    );

    await tester.pumpAndSettle();

    final Finder omarActionsButton = find.byKey(
      const Key('member-actions-button-member-omar-001'),
    );

    await _scrollUntilVisible(tester, omarActionsButton);

    await tester.tap(omarActionsButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('assign-member-turns-action')));

    await tester.pumpAndSettle();

    expect(find.text('Schedule destination: member-omar-001'), findsOneWidget);
  });
}

Future<AssociationMembersData> _testUpdateMemberShares({
  required AssociationMembersData currentData,
  required String memberId,
  required int sharesCount,
}) async {
  final int memberIndex = currentData.members.indexWhere(
    (AssociationMemberSummary member) => member.memberId == memberId,
  );

  if (memberIndex < 0) {
    throw const AssociationMemberActionFailure.conflict();
  }

  final AssociationMemberSummary member = currentData.members[memberIndex];

  if (!currentData.canAdjustSharesFor(member)) {
    throw const AssociationMemberActionFailure.forbidden();
  }

  if (member.isOwner && sharesCount < 1) {
    throw const AssociationMemberActionFailure.ownerMinimumShare();
  }

  if (sharesCount < 1) {
    throw const AssociationMemberActionFailure.invalidShareCount();
  }

  final int shareDifference = sharesCount - member.sharesCount;

  if (shareDifference > currentData.availableShares) {
    throw const AssociationMemberActionFailure.insufficientCapacity();
  }

  final AssociationMemberSummary updatedMember = AssociationMemberSummary(
    memberId: member.memberId,
    fullName: member.fullName,
    initials: member.initials,
    avatarUrl: member.avatarUrl,
    role: member.role,
    sharesCount: sharesCount,
    receivingTurns: member.sortedReceivingTurns
        .take(sharesCount)
        .toList(growable: false),
    contributionStatus: member.contributionStatus,
    permissions: member.permissions,
  );

  final List<AssociationMemberSummary> members =
      List<AssociationMemberSummary>.of(currentData.members);
  members[memberIndex] = updatedMember;

  final int filledShares = currentData.filledShares + shareDifference;

  return AssociationMembersData(
    associationId: currentData.associationId,
    displayId: currentData.displayId,
    status: currentData.status,
    totalMembers: currentData.totalMembers,
    totalShares: currentData.totalShares,
    filledShares: filledShares,
    availableShares: currentData.totalShares - filledShares,
    permissions: currentData.permissions,
    members: List<AssociationMemberSummary>.unmodifiable(members),
  );
}

Future<AssociationMembersData> _testRemoveMember({
  required AssociationMembersData currentData,
  required String memberId,
}) async {
  final int memberIndex = currentData.members.indexWhere(
    (AssociationMemberSummary member) => member.memberId == memberId,
  );

  if (memberIndex < 0) {
    throw const AssociationMemberActionFailure.conflict();
  }

  final AssociationMemberSummary member = currentData.members[memberIndex];

  if (!currentData.canRemoveMember(member)) {
    throw const AssociationMemberActionFailure.forbidden();
  }

  final List<AssociationMemberSummary> members =
      List<AssociationMemberSummary>.of(currentData.members)
        ..removeAt(memberIndex);

  final int filledShares = currentData.filledShares - member.sharesCount;

  return AssociationMembersData(
    associationId: currentData.associationId,
    displayId: currentData.displayId,
    status: currentData.status,
    totalMembers: currentData.totalMembers - 1,
    totalShares: currentData.totalShares,
    filledShares: filledShares,
    availableShares: currentData.totalShares - filledShares,
    permissions: currentData.permissions,
    members: List<AssociationMemberSummary>.unmodifiable(members),
  );
}

Future<void> _scrollUntilVisible(WidgetTester tester, Finder target) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('members-and-shares-scroll-view')),
        matching: find.byType(Scrollable),
      )
      .first;

  await tester.scrollUntilVisible(target, 250, scrollable: scrollable);

  await tester.pumpAndSettle();
}

Future<void> _scrollBackToStats(WidgetTester tester) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('members-and-shares-scroll-view')),
        matching: find.byType(Scrollable),
      )
      .first;

  await tester.scrollUntilVisible(
    find.byKey(const Key('members-total-members-card')),
    -300,
    scrollable: scrollable,
  );

  await tester.pumpAndSettle();
}

AssociationMembersLoader _successLoader(AssociationMembersData data) {
  return ({
    required String associationId,
    required Jam3eteCreationResult? createdResult,
  }) async {
    return data;
  };
}

AssociationMembersData _membersData({
  AssociationLifecycleStatus status = AssociationLifecycleStatus.openForJoining,
  bool canManage = true,
  bool canManageMembers = true,
  bool canInviteMembers = true,
}) {
  final List<AssociationMemberSummary> members = _associationMembers();

  final int filledShares = members.fold<int>(0, (
    int total,
    AssociationMemberSummary member,
  ) {
    return total + member.sharesCount;
  });

  const int totalShares = 10;

  return AssociationMembersData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    status: status,
    totalMembers: members.length,
    totalShares: totalShares,
    filledShares: filledShares,
    availableShares: totalShares - filledShares,
    permissions: AssociationMembersPermissions(
      canManage: canManage,
      canManageMembers: canManageMembers,
      canInviteMembers: canInviteMembers,
    ),
    members: members,
  );
}

List<AssociationMemberSummary> _associationMembers() {
  return const <AssociationMemberSummary>[
    AssociationMemberSummary(
      memberId: 'member-owner-001',
      fullName: 'Current User',
      initials: 'CU',
      role: AssociationMemberRole.owner,
      sharesCount: 1,
      receivingTurns: <int>[1],
      contributionStatus: AssociationMemberContributionStatus.notStarted,
      permissions: AssociationMemberActionPermissions(
        canAdjustShares: true,
        canAssignTurns: true,
        canRemoveMember: false,
      ),
    ),
    AssociationMemberSummary(
      memberId: 'member-omar-001',
      fullName: 'Omar Al-Zoubi',
      initials: 'OA',
      role: AssociationMemberRole.member,
      sharesCount: 2,
      receivingTurns: <int>[2, 6],
      contributionStatus: AssociationMemberContributionStatus.notStarted,
      permissions: AssociationMemberActionPermissions(
        canAdjustShares: true,
        canAssignTurns: true,
        canRemoveMember: true,
      ),
    ),
    AssociationMemberSummary(
      memberId: 'member-rana-001',
      fullName: 'Rana Khalil',
      initials: 'RK',
      role: AssociationMemberRole.member,
      sharesCount: 1,
      receivingTurns: <int>[3],
      contributionStatus: AssociationMemberContributionStatus.notStarted,
      permissions: AssociationMemberActionPermissions(
        canAdjustShares: true,
        canAssignTurns: true,
        canRemoveMember: true,
      ),
    ),
    AssociationMemberSummary(
      memberId: 'member-sami-001',
      fullName: 'Sami Jaber',
      initials: 'SJ',
      role: AssociationMemberRole.member,
      sharesCount: 2,
      receivingTurns: <int>[4],
      contributionStatus: AssociationMemberContributionStatus.notStarted,
      permissions: AssociationMemberActionPermissions(
        canAdjustShares: true,
        canAssignTurns: true,
        canRemoveMember: true,
      ),
    ),
    AssociationMemberSummary(
      memberId: 'member-lina-001',
      fullName: 'Lina Haddad',
      initials: 'LH',
      role: AssociationMemberRole.member,
      sharesCount: 1,
      receivingTurns: <int>[],
      contributionStatus: AssociationMemberContributionStatus.notStarted,
      permissions: AssociationMemberActionPermissions(
        canAdjustShares: true,
        canAssignTurns: true,
        canRemoveMember: true,
      ),
    ),
  ];
}
