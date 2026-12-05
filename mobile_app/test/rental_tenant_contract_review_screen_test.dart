import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/features/rentals/data/rental_attachments_repository.dart';
import 'dart:typed_data';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_contract_review_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_contract_review_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_contract_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget buildScreen({
    RentalTenantContractReviewLoader? loader,
    RentalTenantContractReviewApproveExecutor? approveExecutor,
    RentalTenantContractReviewReturnExecutor? returnExecutor,
    RentalAttachmentsRepository? attachmentsRepository,
  }) {
    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    return ProviderScope(
      overrides: [
        rentalTenantContractReviewLoaderProvider.overrideWithValue(
          loader ?? _defaultLoader,
        ),
        if (approveExecutor != null)
          rentalTenantContractReviewApproveExecutorProvider.overrideWithValue(
            approveExecutor,
          ),
        if (returnExecutor != null)
          rentalTenantContractReviewReturnExecutorProvider.overrideWithValue(
            returnExecutor,
          ),
        if (attachmentsRepository != null)
          rentalAttachmentsRepositoryProvider.overrideWithValue(
            attachmentsRepository,
          ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets(
    'RNT-06 shows attached contract images and keeps review state after viewing',
    (WidgetTester tester) async {
      final _FakeAttachmentsRepository repository =
          _FakeAttachmentsRepository();

      await tester.pumpWidget(
        buildScreen(
          attachmentsRepository: repository,
          loader: (String contractId) async => _buildReview(
            attachments: <RentalContractAttachment>[
              _page('page-a', 1),
              _page('page-b', 2),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Expand the schedule first: this review state must survive viewing.
      final Finder toggle = find.byKey(
        const Key('tenant-contract-review-toggle-schedule'),
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.text('SHOW LESS'), findsOneWidget);

      final Finder gallery = find.byKey(
        const Key('rental_contract_attachments_gallery'),
      );
      await tester.ensureVisible(gallery);
      expect(find.text('Attached Contract Images'), findsOneWidget);
      expect(find.text('2 of 5 pages attached'), findsOneWidget);
      expect(
        find.textContaining(
          'Viewing the images does not approve the contract.',
        ),
        findsOneWidget,
      );
      expect(repository.requested, <String>[
        'rental-contract-002/page-a',
        'rental-contract-002/page-b',
      ]);

      await tester.tap(
        find.byKey(const Key('rental_contract_attachment_page-b')).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Page 2 of 2'), findsOneWidget);

      await tester.tap(find.byKey(const Key('rental_attachment_viewer_close')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('rental_attachment_viewer')), findsNothing);
      expect(find.text('SHOW LESS'), findsOneWidget);
      expect(
        find.byKey(const Key('tenant-contract-review-approve-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets('RNT-06 displays authoritative pending contract review safely', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await tester.pumpAndSettle();

    expect(find.text('Contract Review'), findsOneWidget);

    expect(find.text('Pending Tenant Review'), findsOneWidget);

    expect(find.text('Revision 2'), findsWidgets);

    expect(find.text('Lina Haddad'), findsOneWidget);

    expect(find.text('Dabouq Home Rental'), findsOneWidget);

    expect(find.text('RNT-1002'), findsOneWidget);

    expect(find.text('Dabouq Residence'), findsOneWidget);

    expect(find.text('JOD 550.00'), findsWidgets);

    expect(find.text('JOD 1650.00'), findsWidgets);

    expect(find.text('Payment Schedule'), findsOneWidget);

    expect(find.text('Terms & Notes'), findsOneWidget);

    expect(find.text('Revision History'), findsOneWidget);

    expect(
      find.byKey(const Key('tenant-contract-review-approve-button')),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('tenant-contract-review-return-button')),
      findsOneWidget,
    );

    expect(find.text('PREMIUM UNIT'), findsNothing);

    expect(find.text('Security Deposit'), findsNothing);

    expect(find.text('Grace Period'), findsNothing);

    expect(find.text('Property Photo'), findsNothing);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets(
    'RNT-06 initially shows three schedule rows and can expand full schedule',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildScreen());

      await tester.pumpAndSettle();

      final Finder toggleButton = find.byKey(
        const Key('tenant-contract-review-toggle-schedule'),
      );

      expect(toggleButton, findsOneWidget);

      await tester.ensureVisible(toggleButton);

      expect(find.text('VIEW FULL SCHEDULE (4)'), findsOneWidget);

      await tester.tap(toggleButton);

      await tester.pumpAndSettle();

      expect(find.text('SHOW LESS'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('tenant-contract-review-toggle-schedule')),
      );

      await tester.pumpAndSettle();

      expect(find.text('VIEW FULL SCHEDULE (4)'), findsOneWidget);
    },
  );

  testWidgets('RNT-06 approves after exact confirmation and opens RNT-07', (
    WidgetTester tester,
  ) async {
    int approveCallCount = 0;
    int? capturedRevision;

    await tester.pumpWidget(
      buildScreen(
        approveExecutor:
            (
              String contractId, {
              required int revisionNumber,
              bool drivingLicenseConfirmed = false,
            }) async {
              approveCallCount++;
              capturedRevision = revisionNumber;

              expect(contractId, 'rental-contract-002');

              return RentalTenantContractReviewApproveResult(
                contractId: contractId,
                status: RentalContractStatus.approved,
                revisionNumber: revisionNumber,
                approvedAt: DateTime.utc(2026, 8, 12, 9),
              );
            },
      ),
    );

    await tester.pumpAndSettle();

    final Finder approveButton = find.byKey(
      const Key('tenant-contract-review-approve-button'),
    );

    await tester.ensureVisible(approveButton);

    await tester.tap(approveButton);

    await tester.pumpAndSettle();

    expect(
      find.text('Approve this contract and its simulated payment schedule?'),
      findsOneWidget,
    );

    expect(approveCallCount, 0);

    await tester.tap(
      find.byKey(const Key('tenant-contract-review-approve-confirm')),
    );

    await tester.pumpAndSettle();

    expect(approveCallCount, 1);
    expect(capturedRevision, 2);

    expect(find.text('TEST RNT-07'), findsOneWidget);

    expect(find.text('rental-contract-002'), findsOneWidget);
  });

  testWidgets(
    'RNT-06 Return With Notes requires notes, normalizes them, and returns Home',
    (WidgetTester tester) async {
      int returnCallCount = 0;
      String? capturedNotes;
      int? capturedRevision;

      await tester.pumpWidget(
        buildScreen(
          returnExecutor:
              (
                String contractId, {
                required int revisionNumber,
                required String notes,
              }) async {
                returnCallCount++;
                capturedNotes = notes;
                capturedRevision = revisionNumber;

                expect(contractId, 'rental-contract-002');

                return RentalTenantContractReviewReturnResult(
                  contractId: contractId,
                  status: RentalContractStatus.returnedWithNotes,
                  revisionNumber: revisionNumber,
                  returnedAt: DateTime.utc(2026, 8, 12, 9, 15),
                );
              },
        ),
      );

      await tester.pumpAndSettle();

      final Finder returnButton = find.byKey(
        const Key('tenant-contract-review-return-button'),
      );

      await tester.ensureVisible(returnButton);

      await tester.tap(returnButton);

      await tester.pumpAndSettle();

      expect(find.text('What should the landlord change?'), findsOneWidget);

      final Finder confirmButton = find.byKey(
        const Key('tenant-contract-review-return-confirm'),
      );

      FilledButton filledButton = tester.widget<FilledButton>(confirmButton);

      expect(filledButton.onPressed, isNull);

      final Finder notesField = find.byKey(
        const Key('tenant-contract-review-return-notes'),
      );

      await tester.enterText(notesField, '   ');

      await tester.pump();

      filledButton = tester.widget<FilledButton>(confirmButton);

      expect(filledButton.onPressed, isNull);

      await tester.enterText(
        notesField,
        '  Please correct the unit information.  ',
      );

      await tester.pump();

      filledButton = tester.widget<FilledButton>(confirmButton);

      expect(filledButton.onPressed, isNotNull);

      await tester.tap(confirmButton);

      await tester.pumpAndSettle();

      expect(returnCallCount, 1);
      expect(capturedRevision, 2);

      expect(capturedNotes, 'Please correct the unit information.');

      expect(find.text('TEST RENTALS HOME'), findsOneWidget);
    },
  );

  testWidgets('RNT-06 approved review is read-only and exposes Open Contract', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: (String contractId) async {
          return _buildReview(status: RentalContractStatus.approved);
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('APPROVED — contract review completed'), findsOneWidget);

    expect(
      find.byKey(const Key('tenant-contract-review-approve-button')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('tenant-contract-review-return-button')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('tenant-contract-review-open-contract-button')),
      findsOneWidget,
    );

    final Finder openButton = find.byKey(
      const Key('tenant-contract-review-open-contract-button'),
    );

    await tester.ensureVisible(openButton);

    await tester.tap(openButton);

    await tester.pumpAndSettle();

    expect(find.text('TEST RNT-07'), findsOneWidget);
  });

  testWidgets(
    'RNT-06 returned review is read-only while waiting for landlord revision',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildScreen(
          loader: (String contractId) async {
            return _buildReview(status: RentalContractStatus.returnedWithNotes);
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('RETURNED WITH NOTES — waiting for landlord revision'),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('tenant-contract-review-approve-button')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('tenant-contract-review-return-button')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('tenant-contract-review-open-contract-button')),
        findsNothing,
      );

      expect(
        find.byKey(const Key('tenant-contract-review-return-home-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets('RNT-06 hides protected contract data when access is denied', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: (String contractId) async {
          throw RentalTenantContractReviewFailure.permissionDenied();
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Access Not Available'), findsOneWidget);

    expect(
      find.text('You do not have access to this contract review.'),
      findsOneWidget,
    );

    expect(find.text('Dabouq Home Rental'), findsNothing);

    expect(find.text('Dabouq Residence'), findsNothing);

    expect(find.text('Lina Haddad'), findsNothing);

    expect(
      find.byKey(const Key('tenant-contract-review-approve-button')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('tenant-contract-review-return-button')),
      findsNothing,
    );
  });
  testWidgets('RNT-06 hides protected data when the session has expired', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildScreen(
        loader: (String contractId) async {
          throw RentalTenantContractReviewFailure.authenticationRequired();
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Session Required'), findsOneWidget);

    expect(
      find.text('Your session has expired. Please sign in again.'),
      findsOneWidget,
    );

    expect(find.text('Dabouq Home Rental'), findsNothing);
    expect(find.text('Dabouq Residence'), findsNothing);
    expect(find.text('Lina Haddad'), findsNothing);

    expect(
      find.byKey(const Key('tenant-contract-review-approve-button')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('tenant-contract-review-return-button')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('tenant-contract-review-retry-button')),
      findsNothing,
    );
  });

  testWidgets(
    'RNT-06 reloads and displays newer revision after revision conflict',
    (WidgetTester tester) async {
      int loadCallCount = 0;
      int approveCallCount = 0;

      await tester.pumpWidget(
        buildScreen(
          loader: (String contractId) async {
            loadCallCount++;

            if (loadCallCount == 1) {
              return _buildReview(revisionNumber: 2);
            }

            return _buildReview(revisionNumber: 3);
          },
          approveExecutor:
              (
                String contractId, {
                required int revisionNumber,
                bool drivingLicenseConfirmed = false,
              }) async {
                approveCallCount++;

                throw RentalTenantContractReviewFailure.revisionConflict();
              },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Revision 2'), findsWidgets);

      final Finder approveButton = find.byKey(
        const Key('tenant-contract-review-approve-button'),
      );

      await tester.ensureVisible(approveButton);

      await tester.tap(approveButton);

      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('tenant-contract-review-approve-confirm')),
      );

      await tester.pumpAndSettle();

      expect(approveCallCount, 1);
      expect(loadCallCount, 2);

      expect(find.text('Revision 3'), findsWidgets);

      expect(
        find.text(
          'A newer contract revision is available. '
          'Review the latest version.',
        ),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('tenant-contract-review-approve-button')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('tenant-contract-review-return-button')),
        findsOneWidget,
      );
    },
  );
}

Future<RentalTenantContractReview> _defaultLoader(String contractId) async {
  expect(contractId, 'rental-contract-002');

  return _buildReview();
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/rentals/rental-contract-002/tenant-review',
    routes: <RouteBase>[
      GoRoute(
        path: '/rentals',
        builder: (BuildContext context, GoRouterState state) {
          return const _TestDestination(title: 'TEST RENTALS HOME');
        },
        routes: <RouteBase>[
          GoRoute(
            path: ':contractId',
            builder: (BuildContext context, GoRouterState state) {
              return _TestDestination(
                title: 'TEST RNT-07',
                value: state.pathParameters['contractId'],
              );
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'tenant-review',
                builder: (BuildContext context, GoRouterState state) {
                  return RentalTenantContractReviewScreen(
                    contractId: state.pathParameters['contractId'] ?? '',
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _TestDestination extends StatelessWidget {
  const _TestDestination({required this.title, this.value});

  final String title;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[Text(title), if (value != null) Text(value!)],
        ),
      ),
    );
  }
}

RentalTenantContractReview _buildReview({
  RentalContractStatus status = RentalContractStatus.waitingForTenantReview,
  int revisionNumber = 2,
  List<RentalContractAttachment> attachments =
      const <RentalContractAttachment>[],
}) {
  final RentalTenantContractReviewPermissions permissions =
      status == RentalContractStatus.waitingForTenantReview
      ? const RentalTenantContractReviewPermissions(
          canApprove: true,
          canReturnWithNotes: true,
        )
      : const RentalTenantContractReviewPermissions.readOnly();

  return RentalTenantContractReview(
    contractId: 'rental-contract-002',
    displayId: 'RNT-1002',
    contractName: 'Dabouq Home Rental',
    status: status,
    revisionNumber: revisionNumber,
    landlord: const RentalTenantContractReviewLandlord(
      userId: 'user-landlord-002',
      fullName: 'Lina Haddad',
    ),
    description:
        'Synthetic rental contract used for the DARRA training project.',
    startDate: DateTime.utc(2026, 10, 1),
    endDate: DateTime.utc(2027, 9, 30),
    monthlyRent: 550,
    paymentFrequency: RentalPaymentFrequency.everyThreeMonths,
    scheduledPaymentAmount: 1650,
    upfront: RentalTenantContractReviewUpfront(
      received: false,
      amount: 0,
      fullMonthsCovered: 0,
      remainderAmount: 0,
      firstDeductionDate: DateTime.utc(2026, 10, 1),
    ),
    terms:
        'Simulated rent follows the authoritative payment schedule shown '
        'in DARRA.',
    notes:
        'This revision was updated after the tenant feedback on the '
        'previous review.',
    property: const RentalTenantContractReviewProperty(
      name: 'Dabouq Residence',
      type: RentalPropertyType.house,
      governorate: 'Amman',
      cityArea: 'Dabouq',
      detailedAddress: 'Training address in Dabouq',
      buildingNumber: '24',
      floorNumber: '1',
      unitNumber: 'A',
      rooms: 4,
      bathrooms: 3,
      approximateAreaSqM: 220,
      furnished: false,
      description:
          'Synthetic residential property used only for DARRA training.',
    ),
    schedule: <RentalTenantContractReviewScheduleItem>[
      RentalTenantContractReviewScheduleItem(
        sequence: 1,
        periodStart: DateTime.utc(2026, 10, 1),
        periodEnd: DateTime.utc(2026, 12, 31),
        scheduledDate: DateTime.utc(2026, 10, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalTenantContractReviewScheduleItem(
        sequence: 2,
        periodStart: DateTime.utc(2027, 1, 1),
        periodEnd: DateTime.utc(2027, 3, 31),
        scheduledDate: DateTime.utc(2027, 1, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalTenantContractReviewScheduleItem(
        sequence: 3,
        periodStart: DateTime.utc(2027, 4, 1),
        periodEnd: DateTime.utc(2027, 6, 30),
        scheduledDate: DateTime.utc(2027, 4, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalTenantContractReviewScheduleItem(
        sequence: 4,
        periodStart: DateTime.utc(2027, 7, 1),
        periodEnd: DateTime.utc(2027, 9, 30),
        scheduledDate: DateTime.utc(2027, 7, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
    ],
    revisionHistory: <RentalTenantContractRevisionHistoryItem>[
      RentalTenantContractRevisionHistoryItem(
        revisionNumber: 1,
        submittedAt: DateTime.utc(2026, 8, 10, 8),
        tenantDecision: RentalTenantContractRevisionDecision.returnedWithNotes,
        tenantNotes: 'Please clarify the property floor and unit information.',
        decidedAt: DateTime.utc(2026, 8, 10, 9, 30),
      ),
    ],
    permissions: permissions,
    attachments: attachments,
  );
}

class _FakeAttachmentsRepository implements RentalAttachmentsRepository {
  final List<String> requested = <String>[];

  @override
  Future<Uint8List> getAttachmentContent(
    String contractId,
    String attachmentId,
  ) async {
    requested.add('$contractId/$attachmentId');
    return Uint8List.fromList(<int>[0x89, 0x50, 0x4e, 0x47]);
  }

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

  @override
  Future<RentalContractAttachment> uploadAttachment(
    String contractId, {
    required PickedContractImage image,
    required String idempotencyKey,
    String? replaceAttachmentId,
    void Function(double progress)? onProgress,
  }) => throw UnimplementedError();
}

RentalContractAttachment _page(String id, int page) {
  return RentalContractAttachment(
    attachmentId: id,
    revisionNumber: 2,
    pageNumber: page,
    originalFilename: 'page-$page.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: 1000,
    width: 1200,
    height: 1600,
    uploadedAt: DateTime.utc(2026, 8, 10),
  );
}
