import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/join_by_code_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_associations_repository.dart';

void main() {
  Widget buildScreen() {
    final FakeAssociationsRepository repository = FakeAssociationsRepository();

    return ProviderScope(
      overrides: [associationsRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: Scaffold(body: JoinByCodeScreen())),
    );
  }

  Future<void> validateCode(WidgetTester tester, String code) async {
    final Finder codeInput = find.byKey(const Key('join_code_input'));

    final Finder validateButton = find.byKey(
      const Key('validate_join_code_button'),
    );

    await tester.enterText(codeInput, code);
    await tester.pump();

    await tester.ensureVisible(validateButton);
    await tester.tap(validateButton);
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 650));

    await tester.pumpAndSettle();
  }

  testWidgets(
    'ASC-04 validates a correct code and displays the Jam3ete preview',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildScreen());

      expect(find.text('Join a Private Jam3ete'), findsOneWidget);

      expect(find.byKey(const Key('join_code_preview_card')), findsNothing);

      await validateCode(tester, 'jam123');

      expect(find.byKey(const Key('join_code_preview_card')), findsOneWidget);

      expect(find.text('Private Growth Circle'), findsOneWidget);

      expect(find.text('Owner: Rana Khalil'), findsOneWidget);

      expect(find.text('120 JOD'), findsOneWidget);

      expect(find.text('6 / 10'), findsOneWidget);

      expect(
        find.byKey(const Key('view_join_code_jam3ete_details_button')),
        findsOneWidget,
      );
    },
  );

  testWidgets('ASC-04 displays invalid-code feedback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await validateCode(tester, 'ABC999');

    expect(find.text('Invalid Code'), findsOneWidget);

    expect(
      find.text('This code is invalid. Check the code and try again.'),
      findsOneWidget,
    );

    expect(find.byKey(const Key('join_code_preview_card')), findsNothing);
  });

  testWidgets('ASC-04 displays expired-code feedback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await validateCode(tester, 'EXP123');

    expect(find.text('Code Expired'), findsOneWidget);

    expect(
      find.text('This code has expired. Ask the Jam3ete owner for a new code.'),
      findsOneWidget,
    );
  });

  testWidgets('ASC-04 displays already-used-code feedback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await validateCode(tester, 'USED01');

    expect(find.text('Code Already Used'), findsOneWidget);

    expect(
      find.text('This code has already been used and cannot be used again.'),
      findsOneWidget,
    );
  });

  testWidgets('ASC-04 displays API error feedback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await validateCode(tester, 'ERR500');

    expect(find.byKey(const Key('join_code_api_error')), findsOneWidget);

    expect(find.text('Validation Unavailable'), findsOneWidget);

    expect(
      find.text('Unable to validate the code right now. Please try again.'),
      findsOneWidget,
    );

    expect(find.text('Try Again'), findsOneWidget);
  });
}
