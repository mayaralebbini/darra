import 'package:darra_app/app.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'DARRA opens Splash then Login when no remembered session exists',
    (WidgetTester tester) async {
      final _EmptyAuthSessionStorage storage = _EmptyAuthSessionStorage();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authSessionStorageProvider.overrideWithValue(storage)],
          child: const DarraApp(),
        ),
      );

      // Allow the animated Splash to start and session restoration
      // to begin. The logo must remain visible during startup.
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.bySemanticsLabel('DARRA logo'), findsOneWidget);

      // The Splash contains a continuously repeating pulse animation,
      // therefore pumpAndSettle() must not be used here.
      // Advance enough time for session resolution and the 300 ms
      // exit animation, then process the router navigation.
      await tester.pump(const Duration(milliseconds: 1200));

      await tester.pump();

      expect(storage.readCalls, 1);

      expect(find.text('Welcome back'), findsOneWidget);
    },
  );
}

class _EmptyAuthSessionStorage implements AuthSessionStorage {
  int readCalls = 0;
  int writeCalls = 0;
  int clearCalls = 0;

  @override
  Future<PersistedAuthSession?> readSession() async {
    readCalls += 1;

    return null;
  }

  @override
  Future<void> writeSession(PersistedAuthSession session) async {
    writeCalls += 1;
  }

  @override
  Future<void> clearSession() async {
    clearCalls += 1;
  }
}
