import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_home_screen.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_group_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildHomeScreen() {
    return ProviderScope(
      overrides: [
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

    await tester.pump(const Duration(milliseconds: 400));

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

    await tester.pump(const Duration(milliseconds: 400));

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
}

Future<ReceivedAssociationInvitationsData> _emptyInvitationsLoader() async {
  return const ReceivedAssociationInvitationsData(
    invitations: <ReceivedAssociationInvitation>[],
  );
}
