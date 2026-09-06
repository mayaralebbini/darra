import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_edit_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_draft_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_edit_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('RNT-02 Create Mode displays approved contract form content', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = _createContainer();
    final GoRouter router = _buildFormRouter(
      initialLocation: AppRoutes.rentalsCreate,
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(_buildApp(container: container, router: router));

    await tester.pumpAndSettle();

    expect(find.text('Create Rental Contract'), findsOneWidget);

    expect(find.text('Contract Information'), findsOneWidget);

    expect(find.text('Property Information'), findsOneWidget);

    expect(find.text('Property Details'), findsOneWidget);

    expect(find.text('Payment Configuration'), findsOneWidget);

    expect(find.text('Payment Preview'), findsOneWidget);

    expect(find.text('Review Contract'), findsOneWidget);

    expect(find.byKey(const Key('rental_contract_name_input')), findsOneWidget);

    expect(
      find.byKey(const Key('rental_detailed_address_input')),
      findsOneWidget,
    );

    expect(find.byKey(const Key('rental_rooms_counter')), findsOneWidget);

    expect(find.byKey(const Key('rental_bathrooms_counter')), findsOneWidget);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets(
    'RNT-02 blocks Review Contract when required fields are invalid',
    (WidgetTester tester) async {
      final ProviderContainer container = _createContainer();
      final GoRouter router = _buildFormRouter(
        initialLocation: AppRoutes.rentalsCreate,
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(container: container, router: router));

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('rental_review_contract_button')));

      await tester.pump();

      expect(
        find.byKey(const Key('rental_contract_validation_summary')),
        findsOneWidget,
      );

      expect(find.text('Contract name is required.'), findsOneWidget);

      expect(
        container.read(rentalContractDraftProvider).validationRequested,
        isTrue,
      );

      expect(
        container.read(rentalContractDraftProvider).canProceedToReview,
        isFalse,
      );

      expect(find.text('TEST RNT-03 CREATE'), findsNothing);
    },
  );

  testWidgets('RNT-02 shows exact upfront month coverage without remainder', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = _createContainer();

    _seedValidCreateDraft(
      container,
      paymentFrequency: RentalPaymentFrequency.everyThreeMonths,
      upfrontAmount: 900,
    );

    final GoRouter router = _buildFormRouter(
      initialLocation: AppRoutes.rentalsCreate,
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(_buildApp(container: container, router: router));

    await tester.pumpAndSettle();

    expect(find.text('1350 JOD'), findsOneWidget);

    expect(find.text('900 JOD'), findsOneWidget);

    expect(
      find.byKey(const Key('rental_upfront_exact_coverage')),
      findsOneWidget,
    );

    expect(find.text('Covers 2 full months of rent.'), findsOneWidget);

    expect(
      find.byKey(const Key('rental_upfront_remainder_warning')),
      findsNothing,
    );
  });

  testWidgets(
    'RNT-02 detects upfront remainder without inventing payment behavior',
    (WidgetTester tester) async {
      final ProviderContainer container = _createContainer();

      _seedValidCreateDraft(container, upfrontAmount: 1000);

      final GoRouter router = _buildFormRouter(
        initialLocation: AppRoutes.rentalsCreate,
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(container: container, router: router));

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('rental_upfront_remainder_warning')),
        findsOneWidget,
      );

      expect(find.textContaining('100 JOD remaining'), findsOneWidget);

      expect(
        find.textContaining('not assumed in the mobile app'),
        findsOneWidget,
      );

      final RentalPaymentPreview preview = container
          .read(rentalContractDraftProvider)
          .draft!
          .paymentPreview;

      expect(preview.fullMonthsCovered, 2);

      expect(preview.remainderAmount, 100);
    },
  );

  testWidgets(
    'RNT-02 Create Mode opens RNT-03 review only with a valid draft',
    (WidgetTester tester) async {
      final ProviderContainer container = _createContainer();

      _seedValidCreateDraft(container);

      final GoRouter router = _buildFormRouter(
        initialLocation: AppRoutes.rentalsCreate,
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(container: container, router: router));

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('rental_review_contract_button')));

      await tester.pumpAndSettle();

      expect(find.text('TEST RNT-03 CREATE'), findsOneWidget);

      final RentalContractDraft? draft = container
          .read(rentalContractDraftProvider)
          .draft;

      expect(draft, isNotNull);
      expect(draft!.isCreateMode, isTrue);
      expect(draft.canProceedToReview, isTrue);
    },
  );

  testWidgets(
    'RNT-02 preserves create draft when returning from RNT-03 review',
    (WidgetTester tester) async {
      final ProviderContainer container = _createContainer();

      _seedValidCreateDraft(container);

      final GoRouter router = _buildFormRouter(
        initialLocation: AppRoutes.rentalsCreate,
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(container: container, router: router));

      await tester.pumpAndSettle();

      final Finder contractNameInput = find.byKey(
        const Key('rental_contract_name_input'),
      );

      await tester.enterText(contractNameInput, 'Updated Training Lease');

      await tester.pump();

      expect(
        container.read(rentalContractDraftProvider).draft?.contractName,
        'Updated Training Lease',
      );

      await tester.tap(find.byKey(const Key('rental_review_contract_button')));

      await tester.pumpAndSettle();

      expect(find.text('TEST RNT-03 CREATE'), findsOneWidget);

      router.pop();

      await tester.pumpAndSettle();

      final TextFormField contractNameField = tester.widget<TextFormField>(
        find.byKey(const Key('rental_contract_name_input')),
      );

      expect(contractNameField.controller?.text, 'Updated Training Lease');

      expect(
        container.read(rentalContractDraftProvider).draft?.contractName,
        'Updated Training Lease',
      );
    },
  );

  testWidgets(
    'RNT-02 Edit Mode loads authoritative revision and tenant return notes',
    (WidgetTester tester) async {
      Future<RentalContractEditData> loader(String contractId) async {
        return _validEditData(contractId: contractId);
      }

      final ProviderContainer container = _createContainer(editLoader: loader);

      final GoRouter router = _buildFormRouter(
        initialLocation: AppRoutes.rentalEdit('rental-contract-returned-001'),
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(container: container, router: router));

      expect(
        find.byKey(const Key('rental_contract_edit_loading')),
        findsOneWidget,
      );

      await tester.pumpAndSettle();

      expect(find.text('Update Rental Contract'), findsOneWidget);

      expect(
        find.byKey(const Key('rental_tenant_return_notes')),
        findsOneWidget,
      );

      expect(
        find.text('Please correct the property floor information.'),
        findsOneWidget,
      );

      expect(find.text('Read-only • Revision 2'), findsOneWidget);

      final TextFormField contractNameField = tester.widget<TextFormField>(
        find.byKey(const Key('rental_contract_name_input')),
      );

      expect(
        contractNameField.controller?.text,
        'Returned Training Apartment Lease',
      );

      final RentalContractDraft? draft = container
          .read(rentalContractDraftProvider)
          .draft;

      expect(draft, isNotNull);
      expect(draft!.isEditMode, isTrue);

      expect(draft.contractId, 'rental-contract-returned-001');

      expect(draft.revisionNumber, 2);

      expect(draft.sourceStatus, RentalContractStatus.returnedWithNotes);

      expect(
        draft.latestTenantReturn?.notes,
        'Please correct the property floor information.',
      );
    },
  );

  testWidgets(
    'RNT-02 Edit Mode opens RNT-03 edit review with preserved revision',
    (WidgetTester tester) async {
      Future<RentalContractEditData> loader(String contractId) async {
        return _validEditData(contractId: contractId);
      }

      final ProviderContainer container = _createContainer(editLoader: loader);

      final GoRouter router = _buildFormRouter(
        initialLocation: AppRoutes.rentalEdit('rental-contract-returned-001'),
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(container: container, router: router));

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('rental_review_contract_button')));

      await tester.pumpAndSettle();

      expect(find.text('TEST RNT-03 EDIT'), findsOneWidget);

      expect(find.text('rental-contract-returned-001'), findsOneWidget);

      final RentalContractDraft? draft = container
          .read(rentalContractDraftProvider)
          .draft;

      expect(draft, isNotNull);
      expect(draft!.isEditMode, isTrue);
      expect(draft.revisionNumber, 2);
      expect(draft.canProceedToReview, isTrue);
    },
  );

  testWidgets('RNT-02 shows non-retryable edit authorization failure safely', (
    WidgetTester tester,
  ) async {
    Future<RentalContractEditData> loader(String contractId) async {
      throw const RentalContractEditFailure(
        type: RentalContractEditFailureType.forbidden,
        message: 'You do not have permission to edit this contract.',
      );
    }

    final ProviderContainer container = _createContainer(editLoader: loader);

    final GoRouter router = _buildFormRouter(
      initialLocation: AppRoutes.rentalEdit('rental-edit-forbidden'),
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(_buildApp(container: container, router: router));

    await tester.pumpAndSettle();

    expect(find.text('Unable to Edit Contract'), findsOneWidget);

    expect(
      find.text('You do not have permission to edit this contract.'),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('rental_contract_edit_retry_button')),
      findsNothing,
    );

    expect(
      find.byKey(const Key('rental_contract_edit_back_button')),
      findsOneWidget,
    );
  });

  testWidgets('RNT-02 retries a retryable edit load failure', (
    WidgetTester tester,
  ) async {
    int attempts = 0;

    Future<RentalContractEditData> loader(String contractId) async {
      attempts += 1;

      if (attempts == 1) {
        throw const RentalContractEditFailure(
          type: RentalContractEditFailureType.network,
          message: 'Check your connection and try loading the contract again.',
        );
      }

      return _validEditData(contractId: contractId);
    }

    final ProviderContainer container = _createContainer(editLoader: loader);

    final GoRouter router = _buildFormRouter(
      initialLocation: AppRoutes.rentalEdit('retry-contract'),
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(_buildApp(container: container, router: router));

    await tester.pumpAndSettle();

    expect(attempts, 1);

    expect(
      find.byKey(const Key('rental_contract_edit_retry_button')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('rental_contract_edit_retry_button')),
    );

    await tester.pumpAndSettle();

    expect(attempts, 2);

    expect(find.text('Update Rental Contract'), findsOneWidget);

    expect(find.text('Unable to Edit Contract'), findsNothing);
  });

  testWidgets(
    'RNT-02 protects unsaved create changes before leaving the screen',
    (WidgetTester tester) async {
      final ProviderContainer container = _createContainer();

      _seedValidCreateDraft(container, markAsBaseline: true);

      final GoRouter router = _buildFormRouter(
        initialLocation: AppRoutes.rentalsCreate,
      );

      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(container: container, router: router));

      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('rental_contract_name_input')),
        'Unsaved Contract Name',
      );

      await tester.pump();

      expect(
        container.read(rentalContractDraftProvider).hasUnsavedChanges,
        isTrue,
      );

      await tester.binding.handlePopRoute();

      await tester.pumpAndSettle();

      expect(find.text('Discard Changes?'), findsOneWidget);

      expect(find.text('Discard unsaved contract changes?'), findsOneWidget);

      await tester.tap(find.text('Keep Editing'));

      await tester.pumpAndSettle();

      expect(find.text('Create Rental Contract'), findsOneWidget);

      expect(find.text('Discard Changes?'), findsNothing);

      await tester.binding.handlePopRoute();

      await tester.pumpAndSettle();

      expect(find.text('Discard Changes?'), findsOneWidget);

      await tester.tap(find.text('Discard'));

      await tester.pumpAndSettle();

      expect(find.text('TEST RENTALS ROOT'), findsOneWidget);
    },
  );

  test(
    'RNT-02 edit provider rejects data returned for another contract',
    () async {
      Future<RentalContractEditData> loader(String contractId) async {
        return _validEditData(contractId: 'different-contract');
      }

      final ProviderContainer container = _createContainer(editLoader: loader);

      await expectLater(
        container.read(rentalContractEditProvider('expected-contract').future),
        throwsA(
          isA<RentalContractEditFailure>()
              .having(
                (RentalContractEditFailure failure) => failure.type,
                'type',
                RentalContractEditFailureType.inconsistentData,
              )
              .having(
                (RentalContractEditFailure failure) => failure.message,
                'message',
                contains('different contract'),
              ),
        ),
      );
    },
  );

  test('RNT-02 edit data rejects stale tenant-return revision mismatch', () {
    final RentalContractEditData data = _validEditData(
      contractId: 'revision-contract',
      revisionNumber: 3,
      tenantReturnRevisionNumber: 2,
    );

    final List<String> errors = data.validate();

    expect(
      errors,
      contains('Tenant return revision does not match the editable revision.'),
    );

    expect(data.isValid, isFalse);

    expect(
      () => data.toDraft(),
      throwsA(isA<RentalContractEditDataException>()),
    );
  });
}

ProviderContainer _createContainer({RentalContractEditLoader? editLoader}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      if (editLoader != null)
        rentalContractEditLoaderProvider.overrideWithValue(editLoader),
    ],
  );

  addTearDown(container.dispose);

  return container;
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

GoRouter _buildFormRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.rentals,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Center(child: Text('TEST RENTALS ROOT')));
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'create',
            builder: (BuildContext context, GoRouterState state) {
              return const Scaffold(body: RentalContractFormScreen());
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'review',
                builder: (BuildContext context, GoRouterState state) {
                  return const _TestReviewScreen(title: 'TEST RNT-03 CREATE');
                },
              ),
            ],
          ),
          GoRoute(
            path: ':contractId',
            builder: (BuildContext context, GoRouterState state) {
              return _TestReviewScreen(
                title: 'TEST RNT-07',
                values: <String>[state.pathParameters['contractId'] ?? ''],
              );
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'edit',
                builder: (BuildContext context, GoRouterState state) {
                  return Scaffold(
                    body: RentalContractFormScreen(
                      contractId: state.pathParameters['contractId'],
                    ),
                  );
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: 'review',
                    builder: (BuildContext context, GoRouterState state) {
                      return _TestReviewScreen(
                        title: 'TEST RNT-03 EDIT',
                        values: <String>[
                          state.pathParameters['contractId'] ?? '',
                        ],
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
  bool markAsBaseline = false,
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

  if (markAsBaseline) {
    notifier.markCurrentAsBaseline();
  }
}

RentalContractEditData _validEditData({
  required String contractId,
  int revisionNumber = 2,
  int? tenantReturnRevisionNumber,
}) {
  return RentalContractEditData(
    contractId: contractId,
    displayId: 'RNT-TEST-001',
    status: RentalContractStatus.returnedWithNotes,
    revisionNumber: revisionNumber,
    contract: RentalContractEditContractData(
      contractName: 'Returned Training Apartment Lease',
      startDate: DateTime(2026, 9),
      endDate: DateTime(2027, 8, 31),
      monthlyRent: 450,
      paymentFrequency: RentalPaymentFrequency.monthly,
      description: 'Returned training rental contract.',
      terms: 'Synthetic contract terms.',
      notes: 'Landlord notes.',
      upfrontReceived: true,
      upfrontAmount: 900,
    ),
    property: const RentalContractEditPropertyData(
      name: 'Training Apartment',
      type: RentalPropertyType.apartment,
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
      description: 'Synthetic residential property.',
    ),
    serverPreview: const RentalContractEditServerPreview(
      scheduledPaymentAmount: 450,
      fullMonthsCovered: 2,
      remainderAmount: 0,
    ),
    latestTenantReturn: RentalTenantReturnContext(
      revisionNumber: tenantReturnRevisionNumber ?? revisionNumber,
      notes: 'Please correct the property floor information.',
      returnedAt: DateTime.utc(2026, 8, 10, 12, 10),
    ),
    permissions: const RentalContractEditPermissions(canEdit: true),
  );
}

class _TestReviewScreen extends StatelessWidget {
  const _TestReviewScreen({
    required this.title,
    this.values = const <String>[],
  });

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
