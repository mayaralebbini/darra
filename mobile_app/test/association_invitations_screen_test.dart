import 'dart:async';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/association_invitations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildScreen({
    required ReceivedAssociationInvitationsLoader loader,
    AssociationsRepository? repository,
  }) {
    return ProviderScope(
      overrides: [
        receivedAssociationInvitationsLoaderProvider.overrideWithValue(loader),
        if (repository != null)
          associationsRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: const Scaffold(body: AssociationInvitationsScreen()),
      ),
    );
  }

  Widget buildRouterApp({
    required ReceivedAssociationInvitationsLoader loader,
  }) {
    final GoRouter router = GoRouter(
      initialLocation: '/associations/invitations',
      routes: <RouteBase>[
        GoRoute(
          path: '/associations/invitations',
          builder: (BuildContext context, GoRouterState state) {
            return const Scaffold(body: AssociationInvitationsScreen());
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
        receivedAssociationInvitationsLoaderProvider.overrideWithValue(loader),
      ],
      child: MaterialApp.router(
        theme: ThemeData(useMaterial3: true),
        routerConfig: router,
      ),
    );
  }

  testWidgets('ASC-13 displays loading before received invitations arrive', (
    WidgetTester tester,
  ) async {
    final Completer<ReceivedAssociationInvitationsData> completer =
        Completer<ReceivedAssociationInvitationsData>();

    await tester.pumpWidget(
      buildScreen(
        loader: () {
          return completer.future;
        },
      ),
    );

    await tester.pump();

    expect(
      find.byKey(const Key('received_invitations_loading')),
      findsOneWidget,
    );

    completer.complete(_invitationsData());

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('received_invitations_loading')), findsNothing);

    expect(find.text('Friends Planning Circle'), findsOneWidget);
  });

  testWidgets('ASC-13 displays pending invitation information and actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_invitationsData())),
    );

    await tester.pumpAndSettle();

    expect(find.text('Your Invitations'), findsOneWidget);

    expect(find.text('Friends Planning Circle'), findsOneWidget);

    expect(find.text('DR-4812'), findsOneWidget);

    expect(find.text('Dana Mahmoud'), findsOneWidget);

    expect(find.text('2 Shares'), findsOneWidget);

    expect(find.text('80 JOD / share'), findsOneWidget);

    expect(find.text('PENDING'), findsOneWidget);

    expect(
      find.byKey(const Key('received_invitation_view_invitation-001')),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('received_invitation_accept_invitation-001')),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('received_invitation_decline_invitation-001')),
      findsOneWidget,
    );
  });

  testWidgets('ASC-13 displays processed invitations under History', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_invitationsData())),
    );

    await tester.pumpAndSettle();

    await _openHistoryTab(tester);

    expect(find.text('Future Goals Circle'), findsOneWidget);

    expect(find.text('ACCEPTED'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Study Savings Circle'));

    expect(find.text('Study Savings Circle'), findsOneWidget);

    expect(find.text('DECLINED'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Community Friends'));

    expect(find.text('CANCELLED'), findsOneWidget);

    await _scrollUntilVisible(tester, find.text('Weekend Planning Circle'));

    expect(find.text('EXPIRED'), findsOneWidget);

    expect(
      find.byKey(const Key('received_invitation_accept_history-accepted-001')),
      findsNothing,
    );
  });

  testWidgets('ASC-13 displays empty pending state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: _successLoader(
          const ReceivedAssociationInvitationsData(
            invitations: <ReceivedAssociationInvitation>[],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No Pending Invitations'), findsOneWidget);

    expect(
      find.text(
        'You do not have any Jam3ete invitations '
        'waiting for your response.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('ASC-13 displays unavailable error and retry action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: () async {
          throw const ReceivedAssociationInvitationsFailure.unavailable();
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('received_invitations_error')), findsOneWidget);

    expect(find.text('Unable to Load Invitations'), findsOneWidget);

    expect(
      find.text('Your Jam3ete invitations are temporarily unavailable.'),
      findsOneWidget,
    );

    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets(
    'ASC-13 accepts invitation and consumes requested share capacity',
    (WidgetTester tester) async {
      final _ReceivedInvitationsTestRepository repository =
          _ReceivedInvitationsTestRepository(_invitationsData());

      await tester.pumpWidget(
        buildScreen(
          loader: repository.getReceivedInvitations,
          repository: repository,
        ),
      );

      await tester.pumpAndSettle();

      final Finder acceptInvitation = find.byKey(
        const Key('received_invitation_accept_invitation-001'),
      );

      await _scrollUntilVisible(tester, acceptInvitation);

      await tester.tap(acceptInvitation);

      await tester.pumpAndSettle();

      expect(find.text('Accept Invitation?'), findsOneWidget);

      expect(
        find.textContaining('Receiving turns will be assigned later'),
        findsOneWidget,
      );

      await tester.tap(find.text('Accept Invitation'));

      await tester.pumpAndSettle();

      expect(
        find.textContaining('Invitation accepted. You are now a member'),
        findsOneWidget,
      );

      expect(find.text('No Pending Invitations'), findsOneWidget);

      final ProviderContainer container = _containerFromScreen(tester);

      final ReceivedAssociationInvitationsData data = await container.read(
        receivedAssociationInvitationsProvider.future,
      );

      final ReceivedAssociationInvitation? invitation = data.invitationById(
        'invitation-001',
      );

      expect(invitation, isNotNull);

      expect(invitation?.status, ReceivedAssociationInvitationStatus.accepted);

      expect(invitation?.alreadyMember, isTrue);

      expect(invitation?.filledShares, 7);

      expect(invitation?.availableShares, 3);
    },
  );

  testWidgets('ASC-13 declines invitation without changing share capacity', (
    WidgetTester tester,
  ) async {
    final _ReceivedInvitationsTestRepository repository =
        _ReceivedInvitationsTestRepository(_invitationsData());

    await tester.pumpWidget(
      buildScreen(
        loader: repository.getReceivedInvitations,
        repository: repository,
      ),
    );

    await tester.pumpAndSettle();

    final Finder declineInvitation = find.byKey(
      const Key('received_invitation_decline_invitation-001'),
    );

    await _scrollUntilVisible(tester, declineInvitation);

    await tester.tap(declineInvitation);

    await tester.pumpAndSettle();

    expect(find.text('Decline Invitation?'), findsOneWidget);

    await tester.tap(find.text('Decline Invitation'));

    await tester.pumpAndSettle();

    expect(find.text('Invitation declined.'), findsOneWidget);

    final ProviderContainer container = _containerFromScreen(tester);

    final ReceivedAssociationInvitationsData data = await container.read(
      receivedAssociationInvitationsProvider.future,
    );

    final ReceivedAssociationInvitation? invitation = data.invitationById(
      'invitation-001',
    );

    expect(invitation, isNotNull);

    expect(invitation?.status, ReceivedAssociationInvitationStatus.declined);

    expect(invitation?.alreadyMember, isFalse);

    expect(invitation?.filledShares, 5);

    expect(invitation?.availableShares, 5);
  });

  testWidgets(
    'ASC-13 blocks acceptance when requested shares are no longer available',
    (WidgetTester tester) async {
      final ReceivedAssociationInvitation insufficientCapacity =
          _pendingInvitation().copyWith(
            requestedShares: 3,
            filledShares: 8,
            availableShares: 2,
          );

      final _ReceivedInvitationsTestRepository repository =
          _ReceivedInvitationsTestRepository(
            ReceivedAssociationInvitationsData(
              invitations: <ReceivedAssociationInvitation>[
                insufficientCapacity,
              ],
            ),
          );

      await tester.pumpWidget(
        buildScreen(
          loader: repository.getReceivedInvitations,
          repository: repository,
        ),
      );

      await tester.pumpAndSettle();

      final Finder acceptInvitation = find.byKey(
        const Key('received_invitation_accept_invitation-001'),
      );

      await _scrollUntilVisible(tester, acceptInvitation);

      await tester.tap(acceptInvitation);

      await tester.pumpAndSettle();

      await tester.tap(find.text('Accept Invitation'));

      await tester.pumpAndSettle();

      expect(find.text('Shares No Longer Available'), findsOneWidget);

      expect(
        find.text(
          'There are not enough available shares '
          'to accept this invitation.',
        ),
        findsOneWidget,
      );

      final ProviderContainer container = _containerFromScreen(tester);

      final ReceivedAssociationInvitationsData data = await container.read(
        receivedAssociationInvitationsProvider.future,
      );

      final ReceivedAssociationInvitation? invitation = data.invitationById(
        'invitation-001',
      );

      expect(invitation?.status, ReceivedAssociationInvitationStatus.pending);

      expect(invitation?.filledShares, 8);

      expect(invitation?.availableShares, 2);
    },
  );

  testWidgets('ASC-13 moves expired pending invitation to History', (
    WidgetTester tester,
  ) async {
    final DateTime now = DateTime.now();

    final ReceivedAssociationInvitation expiredInvitation = _pendingInvitation()
        .copyWith(expiresAt: now.subtract(const Duration(days: 1)));

    await tester.pumpWidget(
      buildScreen(
        loader: _successLoader(
          ReceivedAssociationInvitationsData(
            invitations: <ReceivedAssociationInvitation>[expiredInvitation],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No Pending Invitations'), findsOneWidget);

    await _openHistoryTab(tester);

    expect(find.text('Friends Planning Circle'), findsOneWidget);

    expect(find.text('EXPIRED'), findsOneWidget);

    expect(
      find.byKey(const Key('received_invitation_accept_invitation-001')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('received_invitation_decline_invitation-001')),
      findsNothing,
    );
  });

  testWidgets('ASC-13 hides actions when user is already a member', (
    WidgetTester tester,
  ) async {
    final ReceivedAssociationInvitation alreadyMember = _pendingInvitation()
        .copyWith(alreadyMember: true);

    await tester.pumpWidget(
      buildScreen(
        loader: _successLoader(
          ReceivedAssociationInvitationsData(
            invitations: <ReceivedAssociationInvitation>[alreadyMember],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('You are already a member of this Jam3ete.'),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('received_invitation_accept_invitation-001')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('received_invitation_decline_invitation-001')),
      findsNothing,
    );
  });

  testWidgets('ASC-13 View Details opens the invited Jam3ete details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildRouterApp(loader: _successLoader(_invitationsData())),
    );

    await tester.pumpAndSettle();

    final Finder viewDetails = find.byKey(
      const Key('received_invitation_view_invitation-001'),
    );

    await _scrollUntilVisible(tester, viewDetails);

    await tester.tap(viewDetails);

    await tester.pumpAndSettle();

    expect(
      find.text('Details destination: invitation-association-001'),
      findsOneWidget,
    );
  });
}

class _ReceivedInvitationsTestRepository implements AssociationsRepository {
  _ReceivedInvitationsTestRepository(
    ReceivedAssociationInvitationsData initialData,
  ) : _data = initialData;

  ReceivedAssociationInvitationsData _data;

  @override
  Future<ReceivedAssociationInvitationsData> getReceivedInvitations() async {
    return _data;
  }

  @override
  Future<ReceivedAssociationInvitationAcceptanceData> acceptInvitation(
    String invitationId,
  ) async {
    final ReceivedAssociationInvitation? invitation = _data.invitationById(
      invitationId,
    );

    if (invitation == null) {
      throw const ApiFailure(
        type: ApiFailureType.notFound,
        statusCode: 404,
        code: 'ASSOCIATION_INVITATION_NOT_FOUND',
        message: 'The association invitation could not be found.',
      );
    }

    if (invitation.status != ReceivedAssociationInvitationStatus.pending) {
      throw const ApiFailure(
        type: ApiFailureType.conflict,
        statusCode: 409,
        code: 'INVITATION_ALREADY_PROCESSED',
        message: 'The invitation has already been processed.',
      );
    }

    if (invitation.requestedShares > invitation.availableShares) {
      throw const ApiFailure(
        type: ApiFailureType.conflict,
        statusCode: 409,
        code: 'INSUFFICIENT_SHARE_CAPACITY',
        message:
            'There are not enough available shares to accept this invitation.',
      );
    }

    final ReceivedAssociationInvitation acceptedInvitation = invitation
        .copyWith(
          status: ReceivedAssociationInvitationStatus.accepted,
          alreadyMember: true,
          filledShares: invitation.filledShares + invitation.requestedShares,
          availableShares:
              invitation.availableShares - invitation.requestedShares,
        );

    _replaceInvitation(acceptedInvitation);

    return ReceivedAssociationInvitationAcceptanceData(
      associationId: invitation.associationId,
      invitationId: invitation.invitationId,
      memberId: 'member-test-001',
      sharesCount: invitation.requestedShares,
    );
  }

  @override
  Future<void> declineInvitation(String invitationId) async {
    final ReceivedAssociationInvitation? invitation = _data.invitationById(
      invitationId,
    );

    if (invitation == null) {
      throw const ApiFailure(
        type: ApiFailureType.notFound,
        statusCode: 404,
        code: 'ASSOCIATION_INVITATION_NOT_FOUND',
        message: 'The association invitation could not be found.',
      );
    }

    if (invitation.status != ReceivedAssociationInvitationStatus.pending) {
      throw const ApiFailure(
        type: ApiFailureType.conflict,
        statusCode: 409,
        code: 'INVITATION_ALREADY_PROCESSED',
        message: 'The invitation has already been processed.',
      );
    }

    _replaceInvitation(
      invitation.copyWith(
        status: ReceivedAssociationInvitationStatus.declined,
        alreadyMember: false,
      ),
    );
  }

  void _replaceInvitation(ReceivedAssociationInvitation updatedInvitation) {
    _data = ReceivedAssociationInvitationsData(
      invitations: _data.invitations
          .map((ReceivedAssociationInvitation invitation) {
            if (invitation.invitationId == updatedInvitation.invitationId) {
              return updatedInvitation;
            }

            return invitation;
          })
          .toList(growable: false),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

ProviderContainer _containerFromScreen(WidgetTester tester) {
  final BuildContext context = tester.element(
    find.byType(AssociationInvitationsScreen),
  );

  return ProviderScope.containerOf(context);
}

Future<void> _openHistoryTab(WidgetTester tester) async {
  final Finder historyTab = find.descendant(
    of: find.byKey(const Key('association_invitations_tabs')),
    matching: find.text('History'),
  );

  await tester.tap(historyTab);

  await tester.pumpAndSettle();
}

Future<void> _scrollUntilVisible(WidgetTester tester, Finder target) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('association_invitations_scroll_view')),
        matching: find.byType(Scrollable),
      )
      .first;

  await tester.scrollUntilVisible(target, 220, scrollable: scrollable);

  await tester.pumpAndSettle();
}

ReceivedAssociationInvitationsLoader _successLoader(
  ReceivedAssociationInvitationsData data,
) {
  return () async {
    return data;
  };
}

ReceivedAssociationInvitationsData _invitationsData() {
  final DateTime now = DateTime.now();

  return ReceivedAssociationInvitationsData(
    invitations: <ReceivedAssociationInvitation>[
      _pendingInvitation(now: now),
      ReceivedAssociationInvitation(
        invitationId: 'history-accepted-001',
        associationId: 'history-association-accepted-001',
        displayId: 'DR-2714',
        associationName: 'Future Goals Circle',
        inviterName: 'Lina Haddad',
        inviterInitials: 'LH',
        requestedShares: 1,
        monthlyContribution: 100,
        totalShares: 10,
        filledShares: 8,
        availableShares: 2,
        plannedStartDate: DateTime(now.year, now.month + 2, 1),
        sentAt: now.subtract(const Duration(days: 18)),
        expiresAt: now.subtract(const Duration(days: 11)),
        status: ReceivedAssociationInvitationStatus.accepted,
        alreadyMember: true,
      ),
      ReceivedAssociationInvitation(
        invitationId: 'history-declined-001',
        associationId: 'history-association-declined-001',
        displayId: 'DR-6359',
        associationName: 'Study Savings Circle',
        inviterName: 'Omar Khalil',
        inviterInitials: 'OK',
        requestedShares: 1,
        monthlyContribution: 60,
        totalShares: 8,
        filledShares: 4,
        availableShares: 4,
        plannedStartDate: DateTime(now.year, now.month + 4, 1),
        sentAt: now.subtract(const Duration(days: 14)),
        expiresAt: now.subtract(const Duration(days: 7)),
        status: ReceivedAssociationInvitationStatus.declined,
        alreadyMember: false,
      ),
      ReceivedAssociationInvitation(
        invitationId: 'history-cancelled-001',
        associationId: 'history-association-cancelled-001',
        displayId: 'DR-7426',
        associationName: 'Community Friends',
        inviterName: 'Sara Nasser',
        inviterInitials: 'SN',
        requestedShares: 2,
        monthlyContribution: 90,
        totalShares: 10,
        filledShares: 6,
        availableShares: 4,
        plannedStartDate: DateTime(now.year, now.month + 3, 1),
        sentAt: now.subtract(const Duration(days: 11)),
        expiresAt: now.subtract(const Duration(days: 4)),
        status: ReceivedAssociationInvitationStatus.cancelled,
        alreadyMember: false,
      ),
      ReceivedAssociationInvitation(
        invitationId: 'history-expired-001',
        associationId: 'history-association-expired-001',
        displayId: 'DR-8531',
        associationName: 'Weekend Planning Circle',
        inviterName: 'Yousef Ahmad',
        inviterInitials: 'YA',
        requestedShares: 1,
        monthlyContribution: 75,
        totalShares: 6,
        filledShares: 3,
        availableShares: 3,
        plannedStartDate: DateTime(now.year, now.month + 5, 1),
        sentAt: now.subtract(const Duration(days: 10)),
        expiresAt: now.subtract(const Duration(days: 3)),
        status: ReceivedAssociationInvitationStatus.expired,
        alreadyMember: false,
      ),
    ],
  );
}

ReceivedAssociationInvitation _pendingInvitation({DateTime? now}) {
  final DateTime effectiveNow = now ?? DateTime.now();

  return ReceivedAssociationInvitation(
    invitationId: 'invitation-001',
    associationId: 'invitation-association-001',
    displayId: 'DR-4812',
    associationName: 'Friends Planning Circle',
    inviterName: 'Dana Mahmoud',
    inviterInitials: 'DM',
    requestedShares: 2,
    monthlyContribution: 80,
    totalShares: 10,
    filledShares: 5,
    availableShares: 5,
    plannedStartDate: DateTime(effectiveNow.year, effectiveNow.month + 3, 1),
    sentAt: effectiveNow.subtract(const Duration(days: 2)),
    expiresAt: effectiveNow.add(const Duration(days: 5)),
    status: ReceivedAssociationInvitationStatus.pending,
    alreadyMember: false,
  );
}
