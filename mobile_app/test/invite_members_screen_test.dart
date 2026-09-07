import 'dart:async';

import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/invite_members_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_associations_repository.dart';

void main() {
  Widget buildScreen({
    required AssociationInvitationsLoader loader,
    AssociationManagementData? management,
    AssociationMembersData? members,
  }) {
    final AssociationManagementData effectiveManagement =
        management ?? _managementData();

    final AssociationMembersData effectiveMembers = members ?? _membersData();

    final FakeAssociationsRepository repository = FakeAssociationsRepository(
      invitationsLoader: (String associationId) {
        return loader(management: effectiveManagement);
      },
    );

    return ProviderScope(
      overrides: [
        associationsRepositoryProvider.overrideWithValue(repository),
        associationManagementLoaderProvider.overrideWithValue(
          _managementLoader(effectiveManagement),
        ),
        associationMembersLoaderProvider.overrideWithValue(
          _membersLoader(effectiveMembers),
        ),
      ],
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: const Scaffold(
          body: InviteMembersScreen(associationId: 'owner-association-001'),
        ),
      ),
    );
  }

  testWidgets('ASC-12 displays loading before invitation data arrives', (
    WidgetTester tester,
  ) async {
    final Completer<AssociationInvitationsData> completer =
        Completer<AssociationInvitationsData>();

    await tester.pumpWidget(
      buildScreen(
        loader: ({required AssociationManagementData management}) {
          return completer.future;
        },
      ),
    );

    await tester.pump();

    expect(find.byKey(const Key('invitation-form-card')), findsNothing);

    completer.complete(_invitationsData());

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('invitation-form-card')), findsOneWidget);
  });

  testWidgets(
    'ASC-12 displays summary, form, private access, and invitations',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildScreen(loader: _successLoader(_invitationsData())),
      );

      await tester.pumpAndSettle();

      expect(find.text('Invite Members'), findsOneWidget);

      expect(find.text('Family Circle'), findsOneWidget);

      expect(find.text('1 PENDING'), findsOneWidget);

      expect(
        find.byKey(const Key('invitations-available-shares')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('invitation-username-field')),
        findsOneWidget,
      );

      expect(find.byKey(const Key('send-invitation-button')), findsOneWidget);

      final Finder privateAccessCard = find.byKey(
        const Key('private-invitation-access-card'),
      );

      await _scrollInvitationsUntilVisible(tester, privateAccessCard);

      expect(privateAccessCard, findsOneWidget);

      expect(find.byKey(const Key('private-join-code')), findsOneWidget);

      expect(find.text('DR-9K2M'), findsOneWidget);

      expect(
        find.byKey(const Key('copy-private-join-code-button')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('share-private-join-code-button')),
        findsOneWidget,
      );

      final Finder mayaCancel = find.byKey(
        const Key('cancel-invitation-invitation-maya-001'),
      );

      await _scrollInvitationsUntilVisible(tester, mayaCancel);

      expect(find.text('Maya Khalil'), findsOneWidget);

      expect(find.text('@maya.khalil'), findsOneWidget);

      expect(find.text('PENDING'), findsAtLeastNWidgets(1));

      expect(mayaCancel, findsOneWidget);
    },
  );

  testWidgets('ASC-12 displays empty sent invitations state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: _successLoader(
          _invitationsData(invitations: const <AssociationInvitationSummary>[]),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final Finder emptyView = find.byKey(const Key('invitations-empty-view'));

    await _scrollInvitationsUntilVisible(tester, emptyView);

    expect(emptyView, findsOneWidget);

    expect(find.text('No Invitations Yet'), findsOneWidget);

    expect(find.text('Invitations you send will appear here.'), findsOneWidget);
  });

  testWidgets('ASC-12 becomes read-only after Jam3ete starts', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        management: _managementData(status: AssociationLifecycleStatus.active),
        loader: _successLoader(
          _invitationsData(status: AssociationLifecycleStatus.active),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('invitations-read-only-banner')),
      findsOneWidget,
    );

    final FilledButton sendButton = tester.widget<FilledButton>(
      find.byKey(const Key('send-invitation-button')),
    );

    expect(sendButton.onPressed, isNull);

    final Finder mayaCard = find.byKey(
      const Key('invitation-card-invitation-maya-001'),
    );

    await _scrollInvitationsUntilVisible(tester, mayaCard);

    expect(mayaCard, findsOneWidget);

    expect(
      find.byKey(const Key('cancel-invitation-invitation-maya-001')),
      findsNothing,
    );
  });

  testWidgets('ASC-12 displays permission-denied state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        management: _managementData(canManage: false, canInviteMembers: false),
        loader: _successLoader(
          _invitationsData(canManage: false, canInviteMembers: false),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Invitation Access Required'), findsOneWidget);

    expect(
      find.text('Only the Jam3ete owner can access member invitations.'),
      findsOneWidget,
    );

    expect(find.byKey(const Key('invitation-form-card')), findsNothing);
  });

  testWidgets('ASC-12 sends invitation without reserving available shares', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_invitationsData())),
    );

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('invitation-username-field')),
      'john.smith',
    );

    await tester.tap(find.byKey(const Key('invitation-increase-shares')));

    await tester.pump();

    expect(
      find.byKey(const Key('invitation-requested-shares-value')),
      findsOneWidget,
    );

    final Text requestedSharesText = tester.widget<Text>(
      find.byKey(const Key('invitation-requested-shares-value')),
    );

    expect(requestedSharesText.data, '2');

    await tester.tap(find.byKey(const Key('send-invitation-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Invitation sent to John Smith.'), findsOneWidget);

    final ProviderContainer container = _containerFromScreen(tester);

    final AssociationInvitationsData updatedData = await container.read(
      associationInvitationsProvider('owner-association-001').future,
    );

    expect(updatedData.pendingInvitationsCount, 2);

    expect(updatedData.availableShares, 3);

    final AssociationInvitationSummary? invitation = updatedData.invitations
        .where((AssociationInvitationSummary value) {
          return value.username == 'john.smith';
        })
        .firstOrNull;

    expect(invitation, isNotNull);

    expect(invitation?.requestedShares, 2);

    expect(invitation?.status, AssociationInvitationStatus.pending);
  });

  testWidgets('ASC-12 blocks duplicate pending invitation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_invitationsData())),
    );

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('invitation-username-field')),
      'maya.khalil',
    );

    await tester.tap(find.byKey(const Key('send-invitation-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text('This user already has a pending invitation.'),
      findsOneWidget,
    );

    final ProviderContainer container = _containerFromScreen(tester);

    final AssociationInvitationsData unchangedData = await container.read(
      associationInvitationsProvider('owner-association-001').future,
    );

    expect(unchangedData.pendingInvitationsCount, 1);

    expect(unchangedData.invitations.length, 3);
  });

  testWidgets('ASC-12 blocks invitation for an existing member', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(loader: _successLoader(_invitationsData())),
    );

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('invitation-username-field')),
      'omar.alzoubi',
    );

    await tester.tap(find.byKey(const Key('send-invitation-button')));

    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text('This user is already a member of this Jam3ete.'),
      findsOneWidget,
    );

    final ProviderContainer container = _containerFromScreen(tester);

    final AssociationInvitationsData unchangedData = await container.read(
      associationInvitationsProvider('owner-association-001').future,
    );

    expect(unchangedData.pendingInvitationsCount, 1);

    expect(unchangedData.invitations.length, 3);
  });

  testWidgets(
    'ASC-12 cancels pending invitation without changing share capacity',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildScreen(loader: _successLoader(_invitationsData())),
      );

      await tester.pumpAndSettle();

      final Finder cancelMaya = find.byKey(
        const Key('cancel-invitation-invitation-maya-001'),
      );

      await _scrollInvitationsUntilVisible(tester, cancelMaya);

      await tester.tap(cancelMaya);

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('cancel-invitation-dialog-invitation-maya-001')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('cancel-invitation-confirm-button')),
      );

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      final ProviderContainer container = _containerFromScreen(tester);

      final AssociationInvitationsData updatedData = await container.read(
        associationInvitationsProvider('owner-association-001').future,
      );

      expect(updatedData.pendingInvitationsCount, 0);

      expect(updatedData.availableShares, 3);

      expect(
        updatedData.invitationById('invitation-maya-001')?.status,
        AssociationInvitationStatus.cancelled,
      );

      expect(
        updatedData.invitationById('invitation-maya-001')?.isPending,
        isFalse,
      );
    },
  );
}

ProviderContainer _containerFromScreen(WidgetTester tester) {
  final BuildContext context = tester.element(find.byType(InviteMembersScreen));

  return ProviderScope.containerOf(context);
}

Future<void> _scrollInvitationsUntilVisible(
  WidgetTester tester,
  Finder target,
) async {
  final Finder scrollable = find
      .descendant(
        of: find.byKey(const Key('invite-members-scroll-view')),
        matching: find.byType(Scrollable),
      )
      .first;

  await tester.scrollUntilVisible(target, 220, scrollable: scrollable);

  await tester.pumpAndSettle();
}

AssociationInvitationsLoader _successLoader(AssociationInvitationsData data) {
  return ({required AssociationManagementData management}) async {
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

AssociationMembersLoader _membersLoader(AssociationMembersData data) {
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
  bool canManage = true,
  bool canInviteMembers = true,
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
    pendingJoinRequestsCount: 3,
    startDate: DateTime(2026, 10, 5),
    receivingDay: 5,
    permissions: AssociationManagementPermissions(
      canManage: canManage,
      canManageMembers: canManage,
      canManageSchedule: canManage,
      canReviewJoinRequests: canManage,
      canInviteMembers: canInviteMembers,
    ),
    privateAccess: const AssociationManagementPrivateAccess(
      joinCodeAvailable: true,
      invitationsAvailable: true,
    ),
    insight: const AssociationManagementInsight.hidden(),
  );
}

AssociationInvitationsData _invitationsData({
  AssociationLifecycleStatus status = AssociationLifecycleStatus.openForJoining,
  int filledShares = 7,
  int availableShares = 3,
  bool canManage = true,
  bool canInviteMembers = true,
  List<AssociationInvitationSummary>? invitations,
}) {
  return AssociationInvitationsData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    name: 'Family Circle',
    visibility: AssociationVisibility.private,
    status: status,
    totalShares: 10,
    filledShares: filledShares,
    availableShares: availableShares,
    permissions: AssociationInvitationsPermissions(
      canManage: canManage,
      canInviteMembers: canInviteMembers,
    ),
    privateAccess: const AssociationPrivateInvitationAccess(
      joinCode: 'DR-9K2M',
      canCopyCode: true,
      canShareCode: true,
    ),
    invitations:
        invitations ??
        <AssociationInvitationSummary>[
          AssociationInvitationSummary(
            invitationId: 'invitation-maya-001',
            userId: 'maya-001',
            username: 'maya.khalil',
            fullName: 'Maya Khalil',
            initials: 'MK',
            requestedShares: 1,
            sentAt: DateTime(2026, 8, 7),
            status: AssociationInvitationStatus.pending,
          ),
          AssociationInvitationSummary(
            invitationId: 'invitation-ali-001',
            userId: 'ali-001',
            username: 'ali.nasser',
            fullName: 'Ali Nasser',
            initials: 'AN',
            requestedShares: 1,
            sentAt: DateTime(2026, 8, 3),
            status: AssociationInvitationStatus.accepted,
          ),
          AssociationInvitationSummary(
            invitationId: 'invitation-sara-001',
            userId: 'sara-001',
            username: 'sara.odeh',
            fullName: 'Sara Odeh',
            initials: 'SO',
            requestedShares: 2,
            sentAt: DateTime(2026, 7, 31),
            status: AssociationInvitationStatus.declined,
          ),
        ],
  );
}

AssociationMembersData _membersData() {
  return const AssociationMembersData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    status: AssociationLifecycleStatus.openForJoining,
    totalMembers: 5,
    totalShares: 10,
    filledShares: 7,
    availableShares: 3,
    permissions: AssociationMembersPermissions(
      canManage: true,
      canManageMembers: true,
      canInviteMembers: true,
    ),
    members: <AssociationMemberSummary>[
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
    ],
  );
}
