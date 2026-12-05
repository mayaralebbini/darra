import 'dart:async';

import 'dart:typed_data';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/features/rentals/data/rental_attachments_repository.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_draft_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_submission_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('RNT-03 Review Contract UI', () {
    testWidgets(
      'RNT-03 Create Mode displays complete approved review content',
      (WidgetTester tester) async {
        final ProviderContainer container = _createContainer();

        _seedValidCreateDraft(container);

        final GoRouter router = _buildReviewRouter(
          initialLocation: '/rentals/create/review',
        );

        addTearDown(router.dispose);

        await tester.pumpWidget(
          _buildApp(container: container, router: router),
        );

        await tester.pumpAndSettle();

        // ------------------------------------------------------------
        // Header / Contract Info
        // ------------------------------------------------------------
        expect(find.text('FINAL REVIEW'), findsOneWidget);

        expect(find.text('Training Apartment Lease'), findsOneWidget);

        expect(find.text('Contract Info'), findsOneWidget);

        expect(find.text('SAVE & GENERATE CODE'), findsOneWidget);

        expect(find.text('EDIT DETAILS'), findsOneWidget);

        // RNT-03 is review-only.
        expect(find.byType(TextField), findsNothing);

        expect(find.byType(TextFormField), findsNothing);

        // ------------------------------------------------------------
        // Contract Description
        // ------------------------------------------------------------
        await tester.scrollUntilVisible(
          find.text('Contract Description'),
          250,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.pumpAndSettle();

        expect(find.text('Contract Description'), findsOneWidget);

        expect(find.text('Training rental contract.'), findsOneWidget);

        // ------------------------------------------------------------
        // Terms
        // ------------------------------------------------------------
        await tester.scrollUntilVisible(
          find.text('Terms'),
          250,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.pumpAndSettle();

        expect(find.text('Terms'), findsOneWidget);

        expect(find.text('Synthetic contract terms.'), findsOneWidget);

        // ------------------------------------------------------------
        // Landlord Notes
        // ------------------------------------------------------------
        await tester.scrollUntilVisible(
          find.text('Landlord Notes'),
          250,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.pumpAndSettle();

        expect(find.text('Landlord Notes'), findsOneWidget);

        expect(find.text('Landlord training notes.'), findsOneWidget);

        // ------------------------------------------------------------
        // Property
        // ------------------------------------------------------------
        await tester.scrollUntilVisible(
          find.text('Property'),
          250,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.pumpAndSettle();

        expect(find.text('Property'), findsOneWidget);

        expect(find.text('Training Apartment'), findsWidgets);

        expect(find.text('Amman'), findsWidgets);

        expect(find.text('Khalda'), findsWidgets);

        // ------------------------------------------------------------
        // Payment Configuration
        // ------------------------------------------------------------
        await tester.scrollUntilVisible(
          find.text('Payment Configuration'),
          250,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.pumpAndSettle();

        expect(find.text('Payment Configuration'), findsOneWidget);

        expect(find.textContaining('450'), findsWidgets);

        // ------------------------------------------------------------
        // Schedule Preview
        // ------------------------------------------------------------
        await tester.scrollUntilVisible(
          find.text('Schedule Preview'),
          250,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.pumpAndSettle();

        expect(find.text('Schedule Preview'), findsOneWidget);

        // Unapproved fields/rules must never appear.
        expect(find.text('Security Deposit'), findsNothing);

        expect(find.text('Late Grace Period'), findsNothing);

        // First version is English-only.
        expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
      },
    );

    testWidgets(
      'RNT-03 handles direct access without a local contract draft safely',
      (WidgetTester tester) async {
        final ProviderContainer container = _createContainer();

        final GoRouter router = _buildReviewRouter(
          initialLocation: '/rentals/create/review',
        );

        addTearDown(router.dispose);

        await tester.pumpWidget(
          _buildApp(container: container, router: router),
        );

        await tester.pumpAndSettle();

        expect(find.text('Contract review is not available.'), findsOneWidget);

        expect(find.text('SAVE & GENERATE CODE'), findsNothing);

        expect(find.text('RESUBMIT TO TENANT'), findsNothing);
      },
    );

    testWidgets(
      'RNT-03 rejects an edit-review route when the local draft is Create Mode',
      (WidgetTester tester) async {
        final ProviderContainer container = _createContainer();

        _seedValidCreateDraft(container);

        final GoRouter router = _buildReviewRouter(
          initialLocation: '/rentals/rental-contract-returned-001/edit/review',
        );

        addTearDown(router.dispose);

        await tester.pumpWidget(
          _buildApp(container: container, router: router),
        );

        await tester.pumpAndSettle();

        expect(find.text('Review context changed.'), findsOneWidget);

        expect(find.text('RESUBMIT TO TENANT'), findsNothing);
      },
    );

    testWidgets(
      'RNT-03 successful Create navigates to RNT-04 and clears the local draft',
      (WidgetTester tester) async {
        final ProviderContainer container = _createContainer(
          createExecutor: _successfulCreateExecutor,
        );

        _seedValidCreateDraft(container);

        final GoRouter router = _buildReviewRouter(
          initialLocation: '/rentals/create/review',
        );

        addTearDown(router.dispose);

        await tester.pumpWidget(
          _buildApp(container: container, router: router),
        );

        await tester.pumpAndSettle();

        final Finder submitButton = find.text('SAVE & GENERATE CODE');

        expect(submitButton, findsOneWidget);

        await tester.ensureVisible(submitButton);

        await tester.pumpAndSettle();

        await tester.tap(submitButton);

        await tester.pumpAndSettle();

        expect(find.text('TEST RNT-04'), findsOneWidget);

        expect(container.read(rentalContractDraftProvider).draft, isNull);
      },
    );

    testWidgets(
      'RNT-03 retryable Create failure preserves the complete draft',
      (WidgetTester tester) async {
        Future<RentalContractCreateResult> executor(
          RentalContractCreateRequest request, {
          required String idempotencyKey,
        }) async {
          throw const RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.network,
            message: 'Synthetic network interruption.',
            stableCode: 'NETWORK_ERROR',
          );
        }

        final ProviderContainer container = _createContainer(
          createExecutor: executor,
        );

        _seedValidCreateDraft(container, upfrontAmount: 1000);

        final RentalContractDraft originalDraft = container
            .read(rentalContractDraftProvider)
            .draft!;

        expect(originalDraft.paymentPreview.remainderAmount, 100);

        final GoRouter router = _buildReviewRouter(
          initialLocation: '/rentals/create/review',
        );

        addTearDown(router.dispose);

        await tester.pumpWidget(
          _buildApp(container: container, router: router),
        );

        await tester.pumpAndSettle();

        final Finder submitButton = find.text('SAVE & GENERATE CODE');

        await tester.ensureVisible(submitButton);

        await tester.pumpAndSettle();

        await tester.tap(submitButton);

        await tester.pumpAndSettle();

        final RentalContractDraft? preservedDraft = container
            .read(rentalContractDraftProvider)
            .draft;

        expect(preservedDraft, isNotNull);

        expect(preservedDraft!.contractName, 'Training Apartment Lease');

        expect(preservedDraft.paymentPreview.remainderAmount, 100);

        expect(find.text('FINAL REVIEW'), findsOneWidget);

        expect(find.text('TEST RNT-04'), findsNothing);
      },
    );
  });

  group('RNT-03 Review Snapshot', () {
    test(
      'RNT-03 builds a complete monthly schedule preview using PREVIEW state only',
      () {
        final RentalContractDraft draft = _validCreateDraft();

        final RentalContractReviewSnapshot snapshot =
            RentalContractReviewSnapshot.fromDraft(draft);

        expect(snapshot.mode, RentalContractReviewMode.create);

        expect(snapshot.canSubmit, isTrue);

        expect(
          snapshot.schedulePreview.state,
          RentalSchedulePreviewState.available,
        );

        expect(snapshot.schedulePreview.items, hasLength(12));

        expect(snapshot.schedulePreview.items.first.sequence, 1);

        expect(
          snapshot.schedulePreview.items.first.periodStart,
          DateTime(2026, 9, 1),
        );

        expect(
          snapshot.schedulePreview.items.first.periodEnd,
          DateTime(2026, 9, 30),
        );

        expect(snapshot.schedulePreview.items.last.sequence, 12);

        expect(
          snapshot.schedulePreview.items.last.periodStart,
          DateTime(2027, 8, 1),
        );

        expect(
          snapshot.schedulePreview.items.last.periodEnd,
          DateTime(2027, 8, 31),
        );

        for (final RentalSchedulePreviewItem item
            in snapshot.schedulePreview.items) {
          expect(item.displayStatus, 'PREVIEW');

          expect(item.amount, 450);
        }
      },
    );

    test('RNT-03 defers month-end schedule ambiguity to the backend', () {
      final RentalContractDraft draft = _validCreateDraft(
        startDate: DateTime(2027, 1, 31),
        endDate: DateTime(2028, 1, 30),
      );

      final RentalContractReviewSnapshot snapshot =
          RentalContractReviewSnapshot.fromDraft(draft);

      expect(snapshot.canSubmit, isTrue);

      expect(
        snapshot.schedulePreview.state,
        RentalSchedulePreviewState.requiresBackendConfirmation,
      );

      expect(
        snapshot.schedulePreview.firstDeductionDate,
        DateTime(2027, 1, 31),
      );

      expect(snapshot.schedulePreview.items, isEmpty);
    });

    test(
      'RNT-03 does not fabricate schedule allocation for an upfront remainder',
      () {
        final RentalContractDraft draft = _validCreateDraft(
          upfrontAmount: 1000,
        );

        final RentalContractReviewSnapshot snapshot =
            RentalContractReviewSnapshot.fromDraft(draft);

        expect(draft.paymentPreview.fullMonthsCovered, 2);

        expect(draft.paymentPreview.remainderAmount, 100);

        expect(
          snapshot.schedulePreview.state,
          RentalSchedulePreviewState.unavailableUpfrontRemainder,
        );

        expect(snapshot.schedulePreview.items, isEmpty);

        // The remainder is an open business decision.
        // It must not make Flutter invent an allocation rule.
        expect(snapshot.canSubmit, isTrue);
      },
    );

    test(
      'RNT-03 computes scheduled payment amount from approved frequency',
      () {
        final RentalContractDraft draft = _validCreateDraft(
          paymentFrequency: RentalPaymentFrequency.everyThreeMonths,
        );

        expect(draft.monthlyRent, 450);

        expect(draft.scheduledPaymentAmount, 1350);

        expect(draft.paymentPreview.scheduledPaymentAmount, 1350);
      },
    );
  });

  group('RNT-03 API request boundaries', () {
    test('Create request contains approved editable data only', () {
      final RentalContractDraft draft = _validCreateDraft(upfrontAmount: 900);

      final RentalContractCreateRequest request =
          RentalContractCreateRequest.fromDraft(draft);

      final Map<String, dynamic> json = request.toJson();

      expect(json['contractName'], 'Training Apartment Lease');

      expect(json['monthlyRent'], 450);

      expect(json['paymentFrequencyMonths'], 1);

      expect(json['description'], 'Training rental contract.');

      expect(json['terms'], 'Synthetic contract terms.');

      expect(json['notes'], 'Landlord training notes.');

      expect(json['upfront'], isA<Map<String, dynamic>>());

      expect(json['property'], isA<Map<String, dynamic>>());

      final Map<String, dynamic> upfront =
          json['upfront'] as Map<String, dynamic>;

      expect(upfront['received'], isTrue);

      expect(upfront['amount'], 900);

      final Map<String, dynamic> property =
          json['property'] as Map<String, dynamic>;

      expect(property['name'], 'Training Apartment');

      expect(property['type'], 'APARTMENT');

      expect(property['governorate'], 'Amman');

      expect(property['cityArea'], 'Khalda');

      expect(property['rooms'], 3);

      expect(property['bathrooms'], 2);

      expect(property['approximateAreaSqM'], 130);

      // These values are backend/session responsibilities.
      expect(json.containsKey('landlordId'), isFalse);

      expect(json.containsKey('tenantId'), isFalse);

      expect(json.containsKey('status'), isFalse);

      expect(json.containsKey('contractCode'), isFalse);

      expect(json.containsKey('appLink'), isFalse);

      expect(json.containsKey('schedule'), isFalse);

      expect(json.containsKey('idempotencyKey'), isFalse);
    });

    test(
      'Resubmit request preserves contract identity and expected revision',
      () {
        final RentalContractDraft draft = _validEditDraft();

        final RentalContractResubmitRequest request =
            RentalContractResubmitRequest.fromDraft(draft);

        final Map<String, dynamic> json = request.toJson();

        expect(request.contractId, 'rental-contract-returned-001');

        expect(json['expectedRevisionNumber'], 2);

        expect(json['contractName'], 'Returned Training Apartment Lease');

        expect(json['monthlyRent'], 450);

        expect(json['paymentFrequencyMonths'], 1);

        // contractId belongs to the URL path, not the JSON body.
        expect(json.containsKey('contractId'), isFalse);

        // The tenant is already linked by backend state.
        expect(json.containsKey('tenantId'), isFalse);

        expect(json.containsKey('landlordId'), isFalse);

        expect(json.containsKey('status'), isFalse);

        expect(json.containsKey('contractCode'), isFalse);
      },
    );
  });

  group('RNT-03 conflicts and retry rules', () {
    test(
      'Revision and state conflicts require authoritative backend refresh',
      () {
        const RentalContractSubmissionFailure revisionConflict =
            RentalContractSubmissionFailure(
              type: RentalContractSubmissionFailureType.revisionConflict,
              message: 'The contract changed while you were reviewing it.',
              stableCode: 'RENTAL_REVISION_CONFLICT',
            );

        const RentalContractSubmissionFailure stateConflict =
            RentalContractSubmissionFailure(
              type: RentalContractSubmissionFailureType.stateConflict,
              message:
                  'The latest contract state no longer allows this action.',
              stableCode: 'RENTAL_CONTRACT_STATE_CONFLICT',
            );

        expect(revisionConflict.requiresAuthoritativeRefresh, isTrue);

        expect(stateConflict.requiresAuthoritativeRefresh, isTrue);

        expect(revisionConflict.isRetryable, isFalse);

        expect(stateConflict.isRetryable, isFalse);
      },
    );

    test('Network and unavailable failures are retryable', () {
      const RentalContractSubmissionFailure networkFailure =
          RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.network,
            message: 'Check your connection and try again.',
            stableCode: 'NETWORK_ERROR',
          );

      const RentalContractSubmissionFailure unavailableFailure =
          RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.unavailable,
            message: 'The service is temporarily unavailable.',
            stableCode: 'RENTAL_CONTRACT_UNAVAILABLE',
          );

      expect(networkFailure.isRetryable, isTrue);

      expect(unavailableFailure.isRetryable, isTrue);

      expect(networkFailure.requiresAuthoritativeRefresh, isFalse);
    });

    test(
      'RNT-03 blocks duplicate Create submission while request is in progress',
      () async {
        final Completer<void> gate = Completer<void>();

        int executorCalls = 0;

        Future<RentalContractCreateResult> executor(
          RentalContractCreateRequest request, {
          required String idempotencyKey,
        }) async {
          executorCalls += 1;

          await gate.future;

          throw const RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.network,
            message: 'Synthetic network interruption.',
            stableCode: 'NETWORK_ERROR',
          );
        }

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractCreateExecutorProvider.overrideWithValue(executor),
          ],
        );

        addTearDown(container.dispose);

        final RentalContractDraft draft = _validCreateDraft();

        final notifier = container.read(
          rentalContractSubmissionProvider.notifier,
        );

        final Future<RentalContractCreateResult?> firstSubmission = notifier
            .create(draft);

        await Future<void>.delayed(Duration.zero);

        final Future<RentalContractCreateResult?> secondSubmission = notifier
            .create(draft);

        expect(executorCalls, 1);

        expect(await secondSubmission, isNull);

        gate.complete();

        expect(await firstSubmission, isNull);

        expect(executorCalls, 1);
      },
    );

    test(
      'RNT-03 retry of identical unresolved Create request reuses Idempotency-Key',
      () async {
        final List<String> idempotencyKeys = <String>[];

        Future<RentalContractCreateResult> executor(
          RentalContractCreateRequest request, {
          required String idempotencyKey,
        }) async {
          idempotencyKeys.add(idempotencyKey);

          throw const RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.network,
            message: 'Synthetic network interruption.',
            stableCode: 'NETWORK_ERROR',
          );
        }

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractCreateExecutorProvider.overrideWithValue(executor),
          ],
        );

        addTearDown(container.dispose);

        final notifier = container.read(
          rentalContractSubmissionProvider.notifier,
        );

        final RentalContractDraft draft = _validCreateDraft();

        final RentalContractCreateResult? firstResult = await notifier.create(
          draft,
        );

        expect(firstResult, isNull);

        expect(idempotencyKeys, hasLength(1));

        final String originalKey = idempotencyKeys.first;

        final RentalContractCreateResult? retryResult = await notifier.create(
          draft,
        );

        expect(retryResult, isNull);

        expect(idempotencyKeys, hasLength(2));

        expect(idempotencyKeys[1], originalKey);
      },
    );

    test(
      'RNT-03 retry after clearFeedback reuses the unresolved Idempotency-Key',
      () async {
        final List<String> idempotencyKeys = <String>[];

        Future<RentalContractCreateResult> executor(
          RentalContractCreateRequest request, {
          required String idempotencyKey,
        }) async {
          idempotencyKeys.add(idempotencyKey);

          throw const RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.network,
            message: 'Synthetic network interruption.',
            stableCode: 'NETWORK_ERROR',
          );
        }

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractCreateExecutorProvider.overrideWithValue(executor),
          ],
        );

        addTearDown(container.dispose);

        final notifier = container.read(
          rentalContractSubmissionProvider.notifier,
        );

        final RentalContractDraft draft = _validCreateDraft();

        await notifier.create(draft);

        expect(idempotencyKeys, hasLength(1));

        final String originalKey = idempotencyKeys.first;

        notifier.clearFeedback();

        expect(container.read(rentalContractSubmissionProvider).isIdle, isTrue);

        await notifier.create(draft);

        expect(idempotencyKeys, hasLength(2));

        expect(idempotencyKeys[1], originalKey);
      },
    );

    test(
      'RNT-03 delegates month-end schedule authority to the backend',
      () async {
        bool executorCalled = false;

        Future<RentalContractCreateResult> executor(
          RentalContractCreateRequest request, {
          required String idempotencyKey,
        }) async {
          executorCalled = true;

          expect(request.startDate, DateTime(2027, 1, 31));

          expect(request.endDate, DateTime(2028, 1, 30));

          throw const RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.unavailable,
            message: 'The backend could not calculate this schedule safely.',
            stableCode: 'RENTAL_CONTRACT_UNAVAILABLE',
          );
        }

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractCreateExecutorProvider.overrideWithValue(executor),
          ],
        );

        addTearDown(container.dispose);

        final notifier = container.read(
          rentalContractSubmissionProvider.notifier,
        );

        final RentalContractDraft draft = _validCreateDraft(
          startDate: DateTime(2027, 1, 31),
          endDate: DateTime(2028, 1, 30),
        );

        final RentalContractCreateResult? result = await notifier.create(draft);

        expect(executorCalled, isTrue);

        expect(result, isNull);

        final RentalContractSubmissionState submissionState = container.read(
          rentalContractSubmissionProvider,
        );

        expect(submissionState.hasFailure, isTrue);

        expect(
          submissionState.failure?.type,
          RentalContractSubmissionFailureType.unavailable,
        );

        expect(submissionState.canRetry, isTrue);
      },
    );

    test(
      'RNT-03 changed Create payload receives a new Idempotency-Key',
      () async {
        final List<String> idempotencyKeys = <String>[];

        Future<RentalContractCreateResult> executor(
          RentalContractCreateRequest request, {
          required String idempotencyKey,
        }) async {
          idempotencyKeys.add(idempotencyKey);

          throw const RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.network,
            message: 'Synthetic network interruption.',
            stableCode: 'NETWORK_ERROR',
          );
        }

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractCreateExecutorProvider.overrideWithValue(executor),
          ],
        );

        addTearDown(container.dispose);

        final notifier = container.read(
          rentalContractSubmissionProvider.notifier,
        );

        final RentalContractDraft firstDraft = _validCreateDraft(
          monthlyRent: 450,
        );

        final RentalContractDraft changedDraft = _validCreateDraft(
          monthlyRent: 500,
        );

        await notifier.create(firstDraft);

        await notifier.create(changedDraft);

        expect(idempotencyKeys, hasLength(2));

        expect(idempotencyKeys[1], isNot(idempotencyKeys[0]));
      },
    );

    testWidgets(
      'RNT-03 Create saves once, then uploads selected images to that contract',
      (WidgetTester tester) async {
        int createCalls = 0;

        Future<RentalContractCreateResult> createExecutor(
          RentalContractCreateRequest request, {
          required String idempotencyKey,
        }) {
          createCalls += 1;
          return _successfulCreateExecutor(
            request,
            idempotencyKey: idempotencyKey,
          );
        }

        final _RecordingAttachmentsRepository attachments =
            _RecordingAttachmentsRepository()..failFirstUpload = true;

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractCreateExecutorProvider.overrideWithValue(
              createExecutor,
            ),
            rentalAttachmentsRepositoryProvider.overrideWithValue(attachments),
          ],
        );
        addTearDown(container.dispose);

        _seedValidCreateDraft(container);

        container
            .read(rentalContractAttachmentsDraftProvider.notifier)
            .addPicked(<PickedContractImageFile>[
              PickedContractImageFile(bytes: _png(1), name: 'page-1.png'),
              PickedContractImageFile(bytes: _png(2), name: 'page-2.png'),
            ]);

        final GoRouter router = _buildReviewRouter(
          initialLocation: '/rentals/create/review',
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          _buildApp(container: container, router: router),
        );
        await tester.pumpAndSettle();

        // The review step shows the selected pages before saving.
        await tester.scrollUntilVisible(
          find.text('2 of 5 pages attached'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('2 of 5 pages attached'), findsOneWidget);

        final Finder submitButton = find.text('SAVE & GENERATE CODE');
        await tester.ensureVisible(submitButton);
        await tester.pumpAndSettle();
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.text('TEST RNT-04'), findsOneWidget);
        expect(createCalls, 1);
        expect(
          container.read(rentalContractAttachmentsDraftProvider).items,
          isEmpty,
        );

        RentalContractAttachmentUploadBatch batch = container.read(
          rentalContractAttachmentUploadsProvider,
        )['rental-contract-created-test']!;

        expect(attachments.contractIds.toSet(), <String>{
          'rental-contract-created-test',
        });
        expect(batch.hasFailures, isTrue);

        // Retrying never re-creates the contract.
        unawaited(
          container
              .read(rentalContractAttachmentUploadsProvider.notifier)
              .retry('rental-contract-created-test'),
        );
        await tester.pumpAndSettle();

        batch = container.read(
          rentalContractAttachmentUploadsProvider,
        )['rental-contract-created-test']!;

        expect(batch.isComplete, isTrue);
        expect(createCalls, 1);
        expect(attachments.keys.toSet(), hasLength(2));
      },
    );

    test('RNT-03 Resubmit sends the exact ordered image set', () async {
      RentalContractResubmitRequest? captured;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalContractResubmitExecutorProvider.overrideWithValue((
            RentalContractResubmitRequest request, {
            required String idempotencyKey,
          }) async {
            captured = request;
            throw const RentalContractSubmissionFailure(
              type: RentalContractSubmissionFailureType.revisionConflict,
              message: 'A newer contract revision is already available.',
              stableCode: 'RENTAL_REVISION_CONFLICT',
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(
        rentalContractSubmissionProvider.notifier,
      );

      await notifier.resubmit(
        _validEditDraft(),
        attachmentIds: <String>['page-b', 'page-a'],
      );

      expect(captured!.attachmentIds, <String>['page-b', 'page-a']);
      expect(captured!.toJson()['attachmentIds'], <String>['page-b', 'page-a']);

      notifier.reset();
      await notifier.resubmit(_validEditDraft());

      // Older behaviour: omitted means "keep the returned revision's pages".
      expect(captured!.toJson().containsKey('attachmentIds'), isFalse);
    });

    test(
      'RNT-03 Resubmit sends latest known revision and contract ID',
      () async {
        RentalContractResubmitRequest? capturedRequest;
        String? capturedIdempotencyKey;

        Future<RentalContractResubmitResult> executor(
          RentalContractResubmitRequest request, {
          required String idempotencyKey,
        }) async {
          capturedRequest = request;
          capturedIdempotencyKey = idempotencyKey;

          throw const RentalContractSubmissionFailure(
            type: RentalContractSubmissionFailureType.revisionConflict,
            message: 'A newer contract revision is already available.',
            stableCode: 'RENTAL_REVISION_CONFLICT',
          );
        }

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractResubmitExecutorProvider.overrideWithValue(executor),
          ],
        );

        addTearDown(container.dispose);

        final notifier = container.read(
          rentalContractSubmissionProvider.notifier,
        );

        final RentalContractDraft draft = _validEditDraft();

        final RentalContractResubmitResult? result = await notifier.resubmit(
          draft,
        );

        expect(result, isNull);

        expect(capturedRequest, isNotNull);

        expect(capturedRequest!.contractId, 'rental-contract-returned-001');

        expect(capturedRequest!.expectedRevisionNumber, 2);

        expect(capturedIdempotencyKey, isNotNull);

        expect(capturedIdempotencyKey!.trim(), isNotEmpty);
      },
    );
  });
}

Uint8List _png(int seed) {
  return Uint8List.fromList(<int>[
    0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, seed, //
  ]);
}

class _RecordingAttachmentsRepository implements RentalAttachmentsRepository {
  final List<String> contractIds = <String>[];
  final List<String> keys = <String>[];
  bool failFirstUpload = false;
  int _uploaded = 0;

  @override
  Future<RentalContractAttachment> uploadAttachment(
    String contractId, {
    required PickedContractImage image,
    required String idempotencyKey,
    String? replaceAttachmentId,
    void Function(double progress)? onProgress,
  }) async {
    contractIds.add(contractId);
    keys.add(idempotencyKey);

    if (failFirstUpload) {
      failFirstUpload = false;
      throw const ApiFailure(
        type: ApiFailureType.network,
        code: 'NETWORK_UNAVAILABLE',
        message: 'offline',
      );
    }

    _uploaded += 1;

    return RentalContractAttachment(
      attachmentId: 'uploaded-$_uploaded',
      revisionNumber: 1,
      pageNumber: _uploaded,
      originalFilename: image.filename,
      mimeType: image.mimeType,
      sizeBytes: image.sizeBytes,
      width: 1,
      height: 1,
      uploadedAt: DateTime.utc(2026, 11, 28),
    );
  }

  @override
  Future<Uint8List> getAttachmentContent(
    String contractId,
    String attachmentId,
  ) async => _png(0);

  @override
  Future<void> deleteAttachment(String contractId, String attachmentId) =>
      throw UnimplementedError();

  @override
  Future<RentalContractAttachmentList> listAttachments(
    String contractId, {
    int? revisionNumber,
  }) => throw UnimplementedError();

  @override
  Future<void> reorderAttachments(
    String contractId,
    List<String> attachmentIds,
  ) => throw UnimplementedError();
}

ProviderContainer _createContainer({
  RentalContractCreateExecutor? createExecutor,
  RentalContractResubmitExecutor? resubmitExecutor,
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      if (createExecutor != null)
        rentalContractCreateExecutorProvider.overrideWithValue(createExecutor),
      if (resubmitExecutor != null)
        rentalContractResubmitExecutorProvider.overrideWithValue(
          resubmitExecutor,
        ),
    ],
  );

  addTearDown(container.dispose);

  return container;
}

Future<RentalContractCreateResult> _successfulCreateExecutor(
  RentalContractCreateRequest request, {
  required String idempotencyKey,
}) async {
  return RentalContractCreateResult(
    contractId: 'rental-contract-created-test',
    displayId: 'RNT-TEST-CREATED',
    contractName: request.contractName,
    status: RentalContractStatus.draft,
    revisionNumber: 1,
    monthlyRent: request.monthlyRent,
    paymentFrequencyMonths: request.paymentFrequencyMonths,
    scheduledPaymentAmount:
        request.monthlyRent! * request.paymentFrequencyMonths!,
    startDate: DateTime(
      request.startDate.year,
      request.startDate.month,
      request.startDate.day,
    ),
    endDate: DateTime(
      request.endDate.year,
      request.endDate.month,
      request.endDate.day,
    ),
    upfront: RentalAuthoritativeUpfrontResult(
      received: request.upfront.received,
      amount: request.upfront.amount,
      fullMonthsCovered: request.upfront.received
          ? request.upfront.amount ~/ request.monthlyRent!
          : 0,
      remainderAmount: request.upfront.received
          ? request.upfront.amount % request.monthlyRent!
          : 0,
      firstDeductionDate: request.startDate,
    ),
    schedule: const <RentalAuthoritativeScheduleItem>[],
    share: const RentalContractShareResult(
      appLink: 'https://example.invalid/rentals/join',
      contractCode: 'ABC123',
      codeAvailable: true,
    ),
    createdAt: DateTime.utc(2026, 9, 6, 12),
  );
}

Widget _buildApp({
  required ProviderContainer container,
  required GoRouter router,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: router),
  );
}

GoRouter _buildReviewRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/rentals',
        builder: (BuildContext context, GoRouterState state) {
          return const _TestDestination(title: 'TEST RENTALS HOME');
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'create',
            builder: (BuildContext context, GoRouterState state) {
              return const _TestDestination(title: 'TEST RNT-02 CREATE');
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'review',
                builder: (BuildContext context, GoRouterState state) {
                  return const RentalContractReviewScreen();
                },
              ),
              GoRoute(
                path: 'success',
                builder: (BuildContext context, GoRouterState state) {
                  return const _TestDestination(title: 'TEST RNT-04');
                },
              ),
            ],
          ),
          GoRoute(
            path: ':contractId',
            builder: (BuildContext context, GoRouterState state) {
              return _TestDestination(
                title: 'TEST RNT-07',
                values: <String>[state.pathParameters['contractId'] ?? ''],
              );
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'edit',
                builder: (BuildContext context, GoRouterState state) {
                  return _TestDestination(
                    title: 'TEST RNT-02 EDIT',
                    values: <String>[state.pathParameters['contractId'] ?? ''],
                  );
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: 'review',
                    builder: (BuildContext context, GoRouterState state) {
                      return RentalContractReviewScreen(
                        contractId: state.pathParameters['contractId'],
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

void _seedValidCreateDraft(
  ProviderContainer container, {
  RentalPaymentFrequency paymentFrequency = RentalPaymentFrequency.monthly,
  double? upfrontAmount,
}) {
  final RentalContractDraftNotifier notifier = container.read(
    rentalContractDraftProvider.notifier,
  );

  notifier.startNewCreateDraft();

  notifier.updateContractName('Training Apartment Lease');

  notifier.updateStartDate(DateTime(2026, 9));

  notifier.updateEndDate(DateTime(2027, 8, 31));

  notifier.updateMonthlyRent(450);

  notifier.updatePaymentFrequency(paymentFrequency);

  notifier.updateDescription('Training rental contract.');

  notifier.updateTerms('Synthetic contract terms.');

  notifier.updateNotes('Landlord training notes.');

  notifier.updatePropertyName('Training Apartment');

  notifier.updatePropertyType(RentalPropertyType.apartment);

  notifier.updateGovernorate('Amman');

  notifier.updateCityArea('Khalda');

  notifier.updateDetailedAddress('Training address in Khalda, Amman.');

  notifier.updateBuildingNumber('12');

  notifier.updateFloorNumber('3');

  notifier.updateUnitNumber('12');

  notifier.updateRooms(3);

  notifier.updateBathrooms(2);

  notifier.updateApproximateAreaSqM(130);

  notifier.updateFurnished(false);

  notifier.updatePropertyDescription('Synthetic residential property.');

  if (upfrontAmount != null) {
    notifier.updateUpfrontReceived(true);

    notifier.updateUpfrontAmount(upfrontAmount);
  } else {
    notifier.updateUpfrontReceived(false);
  }
}

RentalContractDraft _validCreateDraft({
  double monthlyRent = 450,
  RentalPaymentFrequency paymentFrequency = RentalPaymentFrequency.monthly,
  double? upfrontAmount,
  DateTime? startDate,
  DateTime? endDate,
}) {
  return RentalContractDraft(
    mode: RentalContractDraftMode.create,
    contractName: 'Training Apartment Lease',
    startDate: startDate ?? DateTime(2026, 9, 1),
    endDate: endDate ?? DateTime(2027, 8, 31),
    monthlyRent: monthlyRent,
    paymentFrequency: paymentFrequency,
    description: 'Training rental contract.',
    terms: 'Synthetic contract terms.',
    notes: 'Landlord training notes.',
    propertyName: 'Training Apartment',
    propertyType: RentalPropertyType.apartment,
    governorate: 'Amman',
    cityArea: 'Khalda',
    detailedAddress: 'Training address in Khalda, Amman.',
    buildingNumber: '12',
    floorNumber: '3',
    unitNumber: '12',
    rooms: 3,
    bathrooms: 2,
    approximateAreaSqM: 130,
    furnished: false,
    propertyDescription: 'Synthetic residential property.',
    upfrontReceived: upfrontAmount != null,
    upfrontAmount: upfrontAmount,
  );
}

RentalContractDraft _validEditDraft() {
  return RentalContractDraft.edit(
    contractId: 'rental-contract-returned-001',
    displayId: 'RNT-TEST-001',
    sourceStatus: RentalContractStatus.returnedWithNotes,
    revisionNumber: 2,
    contractName: 'Returned Training Apartment Lease',
    startDate: DateTime(2026, 9, 1),
    endDate: DateTime(2027, 8, 31),
    monthlyRent: 450,
    paymentFrequency: RentalPaymentFrequency.monthly,
    description: 'Returned training rental contract.',
    terms: 'Synthetic contract terms.',
    notes: 'Landlord notes.',
    propertyName: 'Training Apartment',
    propertyType: RentalPropertyType.apartment,
    governorate: 'Amman',
    cityArea: 'Khalda',
    detailedAddress: 'Training address in Khalda, Amman.',
    buildingNumber: '12',
    floorNumber: '3',
    unitNumber: '12',
    rooms: 3,
    bathrooms: 2,
    approximateAreaSqM: 130,
    furnished: false,
    propertyDescription: 'Synthetic residential property.',
    upfrontReceived: true,
    upfrontAmount: 900,
    latestTenantReturn: RentalTenantReturnContext(
      revisionNumber: 2,
      notes: 'Please correct the property floor information.',
      returnedAt: DateTime(2026, 8, 10, 12, 10),
    ),
  );
}

class _TestDestination extends StatelessWidget {
  const _TestDestination({required this.title, this.values = const <String>[]});

  final String title;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(title),
            for (final String value in values) Text(value),
          ],
        ),
      ),
    );
  }
}
