import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_home_screen.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_group_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildHomeScreen() {
    return ProviderScope(
      overrides: [
        associationHomeProvider.overrideWith((Ref ref) async => _homeData()),
        receivedAssociationInvitationsLoaderProvider.overrideWithValue(
          _emptyInvitationsLoader,
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: Jam3eteHomeScreen())),
    );
  }

  testWidgets('ASC-01 displays approved English-only Jam3ete content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildHomeScreen());

    await tester.pumpAndSettle();

    expect(find.text('My Jam3ete Groups'), findsOneWidget);

    expect(find.text('Created'), findsWidgets);
    expect(find.text('Joined'), findsWidgets);
    expect(find.text('Pending'), findsWidgets);

    expect(find.text('Browse Public'), findsOneWidget);
    expect(find.text('Join by Code'), findsOneWidget);
    expect(find.text('Create Jam3ete'), findsOneWidget);
    expect(find.text('Invitations'), findsOneWidget);

    expect(find.text('Family Circle'), findsWidgets);
    expect(find.text('Neighborhood Circle'), findsOneWidget);

    expect(find.text('Needs Attention'), findsOneWidget);

    expect(find.text("Jam'iya"), findsNothing);
    expect(find.text('Associations Home'), findsNothing);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets('ASC-01 changes between Created and Joined tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildHomeScreen());

    await tester.pumpAndSettle();

    Finder groupCardTitle(String title) {
      return find.descendant(
        of: find.byType(Jam3eteGroupCard),
        matching: find.text(title),
      );
    }

    expect(groupCardTitle('Family Circle'), findsOneWidget);

    expect(groupCardTitle('Colleagues Circle'), findsNothing);

    final Finder joinedTab = find.text('Joined').last;

    await tester.ensureVisible(joinedTab);
    await tester.pumpAndSettle();

    await tester.tap(joinedTab);
    await tester.pumpAndSettle();

    expect(groupCardTitle('Family Circle'), findsNothing);

    expect(groupCardTitle('Colleagues Circle'), findsOneWidget);
  });

  testWidgets(
    'ASC-01 owner join-request action opens ASC-11 for its association',
    (WidgetTester tester) async {
      final GoRouter router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (BuildContext context, GoRouterState state) {
              return const Scaffold(body: Jam3eteHomeScreen());
            },
          ),
          GoRoute(
            path: '/associations/:associationId/manage/join-requests',
            builder: (BuildContext context, GoRouterState state) {
              return Scaffold(
                body: Text(
                  'Join Requests '
                  '${state.pathParameters['associationId']}',
                ),
              );
            },
          ),
        ],
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            associationHomeProvider.overrideWith(
              (Ref ref) async => _homeData(),
            ),
            receivedAssociationInvitationsLoaderProvider.overrideWithValue(
              _emptyInvitationsLoader,
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pumpAndSettle();

      final Finder reviewButton = find.widgetWithText(FilledButton, 'Review');

      expect(reviewButton, findsOneWidget);

      await tester.ensureVisible(reviewButton);
      await tester.pumpAndSettle();

      await tester.tap(reviewButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Join Requests association-neighborhood'),
        findsOneWidget,
      );
    },
  );
}

AssociationHomeData _homeData() {
  return const AssociationHomeData(
    createdGroups: <AssociationGroupSummary>[
      AssociationGroupSummary(
        id: 'association-family',
        name: 'Family Circle',
        role: AssociationRole.owner,
        status: AssociationStatus.open,
        monthlyContribution: 120,
        startDateLabel: 'November 2026',
        filledShares: 7,
        totalShares: 10,
        nextActionLabel: 'Manage group',
      ),
    ],
    joinedGroups: <AssociationGroupSummary>[
      AssociationGroupSummary(
        id: 'association-colleagues',
        name: 'Colleagues Circle',
        role: AssociationRole.member,
        status: AssociationStatus.active,
        monthlyContribution: 100,
        startDateLabel: 'October 2026',
        filledShares: 10,
        totalShares: 10,
        nextActionLabel: 'View schedule',
      ),
    ],
    pendingGroups: <AssociationGroupSummary>[],
    pendingActions: <AssociationPendingAction>[
      AssociationPendingAction(
        id: 'join-request-neighborhood',
        associationId: 'association-neighborhood',
        type: AssociationPendingActionType.joinRequest,
        title: 'Neighborhood Circle',
        description: 'A membership request requires your review.',
      ),
    ],
  );
}

Future<ReceivedAssociationInvitationsData> _emptyInvitationsLoader() async {
  return const ReceivedAssociationInvitationsData(
    invitations: <ReceivedAssociationInvitation>[],
  );
}
