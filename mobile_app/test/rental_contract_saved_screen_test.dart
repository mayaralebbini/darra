import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_share_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_saved_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RNT-04 RentalContractSavedScreen', () {
    testWidgets('shows the authoritative contract result returned by RNT-03', (
      WidgetTester tester,
    ) async {
      final RentalContractCreateResult result = _buildCreateResult();

      await tester.pumpWidget(_buildTestApp(result: result));

      expect(find.text('Contract Saved'), findsOneWidget);
      expect(find.text('Apartment 12 Rental'), findsOneWidget);
      expect(find.text('RNT-1001'), findsOneWidget);
      expect(find.text('DRAFT'), findsOneWidget);

      expect(find.byKey(const Key('contract-code-value')), findsOneWidget);
      expect(find.text('DAR-982-KAX'), findsOneWidget);

      expect(find.byKey(const Key('application-link-value')), findsOneWidget);
      expect(
        find.text('https://darra.example/rentals/join/982kax'),
        findsOneWidget,
      );

      expect(
        find.textContaining('The tenant will not see contract details'),
        findsOneWidget,
      );

      expect(find.textContaining('digital signature'), findsNothing);
    });

    testWidgets(
      'copies the backend Contract Code without generating a new value',
      (WidgetTester tester) async {
        String? copiedText;

        await tester.pumpWidget(
          _buildTestApp(
            result: _buildCreateResult(),
            clipboardExecutor: (String text) async {
              copiedText = text;
            },
          ),
        );

        await tester.tap(find.byKey(const Key('copy-contract-code-button')));
        await tester.pumpAndSettle();

        expect(copiedText, 'DAR-982-KAX');
        expect(find.text('Contract Code copied.'), findsOneWidget);
      },
    );

    testWidgets(
      'copies the authoritative application link returned by RNT-03',
      (WidgetTester tester) async {
        String? copiedText;

        await tester.pumpWidget(
          _buildTestApp(
            result: _buildCreateResult(),
            clipboardExecutor: (String text) async {
              copiedText = text;
            },
          ),
        );

        final Finder copyLinkButton = find.byKey(
          const Key('copy-application-link-button'),
        );

        await tester.ensureVisible(copyLinkButton);
        await tester.pumpAndSettle();

        await tester.tap(copyLinkButton);
        await tester.pumpAndSettle();

        expect(copiedText, 'https://darra.example/rentals/join/982kax');
        expect(find.text('Application link copied.'), findsOneWidget);
      },
    );

    testWidgets(
      'shares only the saved contract result and approved verification guidance',
      (WidgetTester tester) async {
        RentalContractSharePayload? capturedPayload;

        await tester.pumpWidget(
          _buildTestApp(
            result: _buildCreateResult(),
            nativeShareExecutor: (RentalContractSharePayload payload) async {
              capturedPayload = payload;
            },
          ),
        );

        final Finder shareButton = find.byKey(
          const Key('share-contract-button'),
        );

        await tester.ensureVisible(shareButton);
        await tester.pumpAndSettle();

        await tester.tap(shareButton);
        await tester.pumpAndSettle();
        await tester.pumpAndSettle();

        expect(capturedPayload, isNotNull);

        expect(capturedPayload!.text, contains('Apartment 12 Rental'));
        expect(capturedPayload!.text, contains('RNT-1001'));
        expect(capturedPayload!.text, contains('DAR-982-KAX'));
        expect(
          capturedPayload!.text,
          contains('https://darra.example/rentals/join/982kax'),
        );
        expect(
          capturedPayload!.text,
          contains(
            'Contract details remain hidden until the landlord '
            'approves the tenant username.',
          ),
        );

        expect(
          capturedPayload!.text.toLowerCase(),
          isNot(contains('digital signature')),
        );
      },
    );

    testWidgets(
      'does not allow Contract Code copying when backend marks it unavailable',
      (WidgetTester tester) async {
        RentalContractSharePayload? capturedPayload;

        final RentalContractCreateResult result = _buildCreateResult(
          codeAvailable: false,
          contractCode: '',
        );

        await tester.pumpWidget(
          _buildTestApp(
            result: result,
            nativeShareExecutor: (RentalContractSharePayload payload) async {
              capturedPayload = payload;
            },
          ),
        );

        expect(find.text('CODE UNAVAILABLE'), findsOneWidget);

        expect(
          find.textContaining('The Contract Code is unavailable.'),
          findsOneWidget,
        );

        final IconButton copyButton = tester.widget<IconButton>(
          find.byKey(const Key('copy-contract-code-button')),
        );

        expect(copyButton.onPressed, isNull);

        expect(
          find.textContaining(
            'The tenant cannot begin code-based verification',
          ),
          findsOneWidget,
        );

        final Finder shareButton = find.byKey(
          const Key('share-contract-button'),
        );

        await tester.ensureVisible(shareButton);
        await tester.pumpAndSettle();

        await tester.tap(shareButton);
        await tester.pumpAndSettle();

        expect(capturedPayload, isNotNull);

        expect(
          capturedPayload!.text,
          contains(
            'Use the application link in DARRA to begin the tenant '
            'verification process.',
          ),
        );

        expect(capturedPayload!.text, isNot(contains('Contract Code:')));

        expect(
          capturedPayload!.text,
          isNot(contains('Use the Contract Code in DARRA to request access')),
        );
      },
    );
    testWidgets(
      'shows a safe recovery state when no successful Create result exists',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: RentalContractSavedScreen()),
          ),
        );

        expect(find.text('Contract Result Not Available'), findsOneWidget);

        expect(
          find.textContaining(
            'The saved contract result is no longer available',
          ),
          findsOneWidget,
        );

        expect(
          find.byKey(const Key('missing-result-rentals-home-button')),
          findsOneWidget,
        );

        expect(find.text('DAR-982-KAX'), findsNothing);
      },
    );
  });
}

Widget _buildTestApp({
  required RentalContractCreateResult result,
  RentalContractClipboardExecutor? clipboardExecutor,
  RentalContractNativeShareExecutor? nativeShareExecutor,
}) {
  return ProviderScope(
    overrides: [
      if (clipboardExecutor != null)
        rentalContractClipboardExecutorProvider.overrideWithValue(
          clipboardExecutor,
        ),
      if (nativeShareExecutor != null)
        rentalContractNativeShareExecutorProvider.overrideWithValue(
          nativeShareExecutor,
        ),
    ],
    child: MaterialApp(home: RentalContractSavedScreen(result: result)),
  );
}

RentalContractCreateResult _buildCreateResult({
  bool codeAvailable = true,
  String contractCode = 'DAR-982-KAX',
}) {
  return RentalContractCreateResult(
    contractId: 'rental-contract-1001',
    displayId: 'RNT-1001',
    contractName: 'Apartment 12 Rental',
    status: RentalContractStatus.draft,
    revisionNumber: 1,
    monthlyRent: 300,
    paymentFrequencyMonths: 1,
    scheduledPaymentAmount: 300,
    startDate: DateTime(2026, 9, 1),
    endDate: DateTime(2027, 8, 31),
    upfront: RentalAuthoritativeUpfrontResult(
      received: false,
      amount: 0,
      fullMonthsCovered: 0,
      remainderAmount: 0,
      firstDeductionDate: DateTime(2026, 9, 1),
    ),
    schedule: <RentalAuthoritativeScheduleItem>[
      RentalAuthoritativeScheduleItem(
        sequence: 1,
        periodStart: DateTime(2026, 9, 1),
        periodEnd: DateTime(2026, 9, 30),
        scheduledDate: DateTime(2026, 9, 1),
        amount: 300,
        status: 'SCHEDULED',
      ),
    ],
    share: RentalContractShareResult(
      appLink: 'https://darra.example/rentals/join/982kax',
      contractCode: contractCode,
      codeAvailable: codeAvailable,
    ),
    createdAt: DateTime.utc(2026, 8, 11, 20, 30),
  );
}
