import 'dart:async';

import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/association_schedule_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_schedule_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/receiving_schedule_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildScreen({
    required AssociationScheduleLoader loader,
    AssociationScheduleSaver? saver,
    String associationId = 'owner-association-001',
    String? memberId,
  }) {
    return ProviderScope(
      overrides: [
        associationScheduleLoaderProvider.overrideWithValue(loader),
        if (saver != null)
          associationScheduleSaverProvider.overrideWithValue(saver),
      ],
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: ReceivingScheduleScreen(
            associationId: associationId,
            memberId: memberId,
          ),
        ),
      ),
    );
  }

  Widget buildRouterApp({required AssociationScheduleLoader loader}) {
    final GoRouter router = GoRouter(
      initialLocation:
          '/associations/owner-association-001/manage/schedule'
          '?memberId=member-sami-001',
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
              path: 'schedule',
              builder: (BuildContext context, GoRouterState state) {
                return Scaffold(
                  body: ReceivingScheduleScreen(
                    associationId: state.pathParameters['associationId']!,
                    memberId: state.uri.queryParameters['memberId'],
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );

    return ProviderScope(
      overrides: [associationScheduleLoaderProvider.overrideWithValue(loader)],
      child: MaterialApp.router(
        theme: ThemeData(useMaterial3: true),
        routerConfig: router,
      ),
    );
  }

  testWidgets('ASC-10 displays loading before schedule data arrives', (
    WidgetTester tester,
  ) async {
    final Completer<AssociationScheduleData> completer =
        Completer<AssociationScheduleData>();

    await tester.pumpWidget(
      buildScreen(
        loader: ({required String associationId}) {
          return completer.future;
        },
      ),
    );

    await tester.pump();

    expect(find.byKey(const Key('schedule-loading-view')), findsOneWidget);

    completer.complete(_scheduleData());

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('schedule-loading-view')), findsNothing);

    expect(find.text('Receiving Schedule'), findsOneWidget);
  });

  testWidgets('ASC-10 displays schedule summary and receiving turns', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_scheduleData())),
    );

    await tester.pumpAndSettle();

    expect(find.text('Receiving Schedule'), findsOneWidget);

    expect(
      find.text('Assign one receiving turn for every share'),
      findsOneWidget,
    );

    expect(find.text('5 / 10'), findsAtLeastNWidgets(1));

    expect(find.text('Owner Reserved'), findsOneWidget);
    expect(find.text('Current User'), findsOneWidget);

    expect(find.byKey(const Key('schedule-turn-card-1')), findsOneWidget);

    await _scrollScheduleUntilVisible(
      tester,
      find.byKey(const Key('schedule-turn-card-10')),
    );

    expect(find.byKey(const Key('schedule-turn-card-10')), findsOneWidget);

    await _scrollScheduleUntilVisible(
      tester,
      find.byKey(const Key('schedule-training-notice')),
    );

    expect(find.byKey(const Key('schedule-training-notice')), findsOneWidget);
  });

  testWidgets('ASC-10 focuses the member selected from ASC-09', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: _successLoader(_scheduleData()),
        memberId: 'member-sami-001',
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('schedule-focus-banner')), findsOneWidget);

    expect(
      find.text('Sami Jaber needs 1 more receiving turn.'),
      findsOneWidget,
    );

    await _scrollScheduleUntilVisible(
      tester,
      find.byKey(const Key('schedule-turn-card-4')),
    );

    final Container turnCard = tester.widget<Container>(
      find
          .descendant(
            of: find.byKey(const Key('schedule-turn-card-4')),
            matching: find.byType(Container),
          )
          .at(2),
    );

    expect(turnCard.decoration, isNotNull);
  });

  testWidgets('ASC-10 protects the owner reserved receiving turn', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_scheduleData())),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('schedule-turn-assign-1')), findsNothing);

    expect(find.byKey(const Key('schedule-turn-change-1')), findsNothing);

    expect(find.byKey(const Key('schedule-turn-clear-1')), findsNothing);

    expect(
      find.text(
        'This turn was reserved during Jam3ete creation '
        'and cannot be changed.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('ASC-10 assigns an eligible member and marks draft dirty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_scheduleData())),
    );

    await tester.pumpAndSettle();

    final Finder assignTurnFive = find.byKey(
      const Key('schedule-turn-assign-5'),
    );

    await _scrollScheduleUntilVisible(tester, assignTurnFive);

    await tester.tap(assignTurnFive);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('schedule-assignment-sheet')), findsOneWidget);

    expect(find.text('Sami Jaber'), findsOneWidget);
    expect(find.text('Lina Haddad'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('schedule-member-option-member-lina-001')),
    );

    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('schedule-turn-card-5')),
        matching: find.text('Lina Haddad'),
      ),
      findsOneWidget,
    );

    expect(find.text('You have unsaved schedule changes.'), findsOneWidget);

    final FilledButton saveButton = tester.widget<FilledButton>(
      find.byKey(const Key('schedule-save-button')),
    );

    expect(saveButton.onPressed, isNotNull);
  });

  testWidgets('ASC-10 clears an assigned receiving turn', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_scheduleData())),
    );

    await tester.pumpAndSettle();

    final Finder clearTurnFour = find.byKey(const Key('schedule-turn-clear-4'));

    await _scrollScheduleUntilVisible(tester, clearTurnFour);

    await tester.tap(clearTurnFour);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('schedule-turn-card-4')),
        matching: find.text('No member assigned'),
      ),
      findsOneWidget,
    );

    expect(find.text('You have unsaved schedule changes.'), findsOneWidget);
  });

  testWidgets('ASC-10 becomes read-only after Jam3ete starts', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: _successLoader(
          _scheduleData(status: AssociationLifecycleStatus.active),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('schedule-read-only-banner')), findsOneWidget);

    expect(find.text('Schedule Locked'), findsOneWidget);

    expect(find.byKey(const Key('schedule-save-bar')), findsNothing);

    expect(find.byKey(const Key('schedule-turn-change-2')), findsNothing);

    expect(find.byKey(const Key('schedule-turn-clear-2')), findsNothing);
  });

  testWidgets('ASC-10 displays permission-denied failure', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: ({required String associationId}) async {
          throw const AssociationScheduleFailure(
            type: AssociationScheduleFailureType.permissionDenied,
            message: 'You are not allowed to manage the receiving schedule.',
          );
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Schedule Management Access Required'), findsOneWidget);

    expect(find.byKey(const Key('schedule-retry-button')), findsNothing);
  });

  testWidgets('ASC-10 retries a temporary loading failure', (
    WidgetTester tester,
  ) async {
    int loadCount = 0;

    Future<AssociationScheduleData> loader({
      required String associationId,
    }) async {
      loadCount++;

      if (loadCount == 1) {
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.unavailable,
          message: 'The receiving schedule is temporarily unavailable.',
        );
      }

      return _scheduleData();
    }

    await tester.pumpWidget(buildScreen(loader: loader));

    await tester.pumpAndSettle();

    expect(find.text('Could Not Load Schedule'), findsOneWidget);

    expect(find.byKey(const Key('schedule-retry-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('schedule-retry-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(loadCount, 2);
    expect(find.text('Receiving Turns'), findsOneWidget);
  });

  testWidgets('ASC-10 saves schedule changes successfully', (
    WidgetTester tester,
  ) async {
    AssociationScheduleData serverData = _scheduleData();

    Future<AssociationScheduleData> loader({
      required String associationId,
    }) async {
      return serverData;
    }

    Future<AssociationScheduleData> saver({
      required AssociationScheduleData currentData,
      required AssociationScheduleSaveRequest request,
    }) async {
      serverData = _applySaveRequest(
        currentData: currentData,
        request: request,
      );

      return serverData;
    }

    await tester.pumpWidget(buildScreen(loader: loader, saver: saver));

    await tester.pumpAndSettle();

    final Finder assignTurnFive = find.byKey(
      const Key('schedule-turn-assign-5'),
    );

    await _scrollScheduleUntilVisible(tester, assignTurnFive);

    await tester.tap(assignTurnFive);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('schedule-member-option-member-lina-001')),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('schedule-save-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Receiving schedule saved successfully.'), findsOneWidget);

    expect(serverData.version, 2);

    expect(
      serverData.turns.firstWhere((AssociationScheduleTurn turn) {
        return turn.turnNumber == 5;
      }).memberId,
      'member-lina-001',
    );
  });

  testWidgets('ASC-10 warns before leaving with unsaved changes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildRouterApp(loader: _successLoader(_scheduleData())),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('Sami Jaber needs 1 more receiving turn.'),
      findsOneWidget,
    );

    final Finder assignTurnFive = find.byKey(
      const Key('schedule-turn-assign-5'),
    );

    await _scrollScheduleUntilVisible(tester, assignTurnFive);

    await tester.tap(assignTurnFive);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('schedule-member-option-member-lina-001')),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('schedule-back-button')));

    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('schedule-discard-changes-dialog')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('schedule-keep-editing-button')));

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('receiving-schedule-screen')), findsOneWidget);

    await tester.tap(find.byKey(const Key('schedule-back-button')));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('schedule-discard-button')));

    await tester.pumpAndSettle();

    expect(
      find.text('Management destination: owner-association-001'),
      findsOneWidget,
    );
  });
}

Future<void> _scrollScheduleUntilVisible(
  WidgetTester tester,
  Finder target,
) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('receiving-schedule-scroll-view')),
        matching: find.byType(Scrollable),
      )
      .first;

  await tester.scrollUntilVisible(target, 250, scrollable: scrollable);

  await tester.pumpAndSettle();
}

AssociationScheduleLoader _successLoader(AssociationScheduleData data) {
  return ({required String associationId}) async {
    return data;
  };
}

AssociationScheduleData _scheduleData({
  AssociationLifecycleStatus status = AssociationLifecycleStatus.openForJoining,
  bool canManage = true,
  bool canManageSchedule = true,
}) {
  final List<AssociationScheduleMemberOption> members = _scheduleMembers();

  final Map<int, AssociationScheduleMemberOption> assignedMembers =
      <int, AssociationScheduleMemberOption>{
        1: members[0],
        2: members[1],
        3: members[2],
        4: members[3],
        6: members[1],
      };

  final List<AssociationScheduleTurn> turns =
      List<AssociationScheduleTurn>.generate(10, (int index) {
        final int turnNumber = index + 1;

        final AssociationScheduleMemberOption? member =
            assignedMembers[turnNumber];

        if (member == null) {
          return AssociationScheduleTurn(
            turnNumber: turnNumber,
            scheduledDate: _turnDate(turnNumber),
            assignmentState: AssociationScheduleAssignmentState.unassigned,
            timelineState: AssociationScheduleTimelineState.upcoming,
          );
        }

        return AssociationScheduleTurn(
          turnNumber: turnNumber,
          scheduledDate: _turnDate(turnNumber),
          assignmentState: turnNumber == 1
              ? AssociationScheduleAssignmentState.ownerReserved
              : AssociationScheduleAssignmentState.assigned,
          timelineState: AssociationScheduleTimelineState.upcoming,
          memberId: member.memberId,
          memberName: member.fullName,
          memberInitials: member.initials,
          memberAvatarUrl: member.avatarUrl,
          memberRole: member.role,
        );
      }, growable: false);

  return AssociationScheduleData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    status: status,
    totalShares: 10,
    startDate: DateTime(2026, 10, 5),
    receivingDay: 5,
    version: 1,
    permissions: AssociationSchedulePermissions(
      canManage: canManage,
      canManageSchedule: canManageSchedule,
    ),
    turns: turns,
    members: members,
  );
}

List<AssociationScheduleMemberOption> _scheduleMembers() {
  return const <AssociationScheduleMemberOption>[
    AssociationScheduleMemberOption(
      memberId: 'member-owner-001',
      fullName: 'Current User',
      initials: 'CU',
      role: AssociationMemberRole.owner,
      sharesCount: 1,
      assignedTurnsCount: 1,
    ),
    AssociationScheduleMemberOption(
      memberId: 'member-omar-001',
      fullName: 'Omar Al-Zoubi',
      initials: 'OA',
      role: AssociationMemberRole.member,
      sharesCount: 2,
      assignedTurnsCount: 2,
    ),
    AssociationScheduleMemberOption(
      memberId: 'member-rana-001',
      fullName: 'Rana Khalil',
      initials: 'RK',
      role: AssociationMemberRole.member,
      sharesCount: 1,
      assignedTurnsCount: 1,
    ),
    AssociationScheduleMemberOption(
      memberId: 'member-sami-001',
      fullName: 'Sami Jaber',
      initials: 'SJ',
      role: AssociationMemberRole.member,
      sharesCount: 2,
      assignedTurnsCount: 1,
    ),
    AssociationScheduleMemberOption(
      memberId: 'member-lina-001',
      fullName: 'Lina Haddad',
      initials: 'LH',
      role: AssociationMemberRole.member,
      sharesCount: 1,
      assignedTurnsCount: 0,
    ),
  ];
}

DateTime _turnDate(int turnNumber) {
  return DateTime(2026, 9 + turnNumber, 5);
}

AssociationScheduleData _applySaveRequest({
  required AssociationScheduleData currentData,
  required AssociationScheduleSaveRequest request,
}) {
  final List<AssociationScheduleTurn> updatedTurns = currentData.turns
      .map((AssociationScheduleTurn turn) {
        final AssociationScheduleTurnAssignmentInput input = request.assignments
            .firstWhere((AssociationScheduleTurnAssignmentInput value) {
              return value.turnNumber == turn.turnNumber;
            });

        if (turn.isOwnerReserved) {
          return turn;
        }

        if (!input.isAssigned) {
          return turn.clearAssignment();
        }

        final AssociationScheduleMemberOption? member = currentData.memberById(
          input.memberId!,
        );

        if (member == null) {
          return turn;
        }

        return turn.assignTo(member);
      })
      .toList(growable: false);

  AssociationScheduleData updatedData = currentData.copyWith(
    version: currentData.version + 1,
    turns: List<AssociationScheduleTurn>.unmodifiable(updatedTurns),
  );

  final List<AssociationScheduleMemberOption> updatedMembers = updatedData
      .members
      .map((AssociationScheduleMemberOption member) {
        return member.copyWith(
          assignedTurnsCount: updatedData.assignedTurnsForMember(
            member.memberId,
          ),
        );
      })
      .toList(growable: false);

  updatedData = updatedData.copyWith(
    members: List<AssociationScheduleMemberOption>.unmodifiable(updatedMembers),
  );

  return updatedData;
}
