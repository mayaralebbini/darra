import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_contract_review_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_code_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_draft_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_tenant_contract_review_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_form_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_contract_review_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rentals_home_screen.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Rental categories on RNT-01, RNT-02 and RNT-06.
void main() {
  group('RNT-01 Rentals Home', () {
    testWidgets(
      'Add Contract asks what is being rented and preselects the category',
      (WidgetTester tester) async {
        final ProviderContainer container = _container(
          homeLoader: () async => _home(<RentalContractSummary>[
            _summary('c-1', 'Apartment 12 Rental'),
          ]),
        );
        final GoRouter router = GoRouter(
          initialLocation: AppRoutes.rentals,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.rentals,
              builder: (_, _) => const Scaffold(body: RentalsHomeScreen()),
              routes: <RouteBase>[
                GoRoute(
                  path: 'create',
                  builder: (BuildContext context, _) => Consumer(
                    builder: (BuildContext context, WidgetRef ref, _) {
                      final RentalContractDraft? draft = ref
                          .watch(rentalContractDraftProvider)
                          .draft;

                      return Scaffold(
                        body: Text('CREATE ${draft?.category.apiValue}'),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(_app(container, router));
        await tester.pumpAndSettle();

        await tester.tap(find.text('ADD NEW CONTRACT'));
        await tester.pumpAndSettle();

        expect(find.text('What are you renting?'), findsOneWidget);
        expect(find.text('Residential'), findsWidgets);
        expect(find.text('Commercial'), findsOneWidget);
        expect(find.text('Vehicles'), findsOneWidget);
        expect(find.text('Machinery & equipment'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('rental_category_option_VEHICLE')),
        );
        await tester.pumpAndSettle();

        expect(find.text('CREATE VEHICLE'), findsOneWidget);
      },
    );

    testWidgets('dismissing the category sheet stays on Rentals Home', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = _container(
        homeLoader: () async => _home(<RentalContractSummary>[
          _summary('c-1', 'Apartment 12 Rental'),
        ]),
      );

      await tester.pumpWidget(_homeApp(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('ADD NEW CONTRACT'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('rental_category_picker')), findsNothing);
      expect(find.text('My Rentals'), findsOneWidget);
    });

    testWidgets('shows a category chip on every contract card', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = _container(
        homeLoader: () async => _home(<RentalContractSummary>[
          _summary('c-1', 'Apartment 12 Rental'),
        ]),
      );

      await tester.pumpWidget(_homeApp(container));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(RentalContractCard),
          matching: find.byKey(const Key('rental_category_chip_RESIDENTIAL')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('rental_category_filters')), findsNothing);
    });

    testWidgets('category filter chips appear for mixed categories', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = _container(
        homeLoader: () async => _home(<RentalContractSummary>[
          _summary('c-1', 'Apartment 12 Rental'),
          _summary(
            'c-2',
            'Corolla 10 days',
            category: RentalCategory.vehicle,
            unit: RentalPricingUnit.day,
          ),
        ]),
      );

      await tester.pumpWidget(_homeApp(container));
      await tester.pumpAndSettle();

      Finder card(String title) => find.descendant(
        of: find.byType(RentalContractCard),
        matching: find.text(title),
      );

      expect(find.byKey(const Key('rental_category_filters')), findsOneWidget);
      expect(card('Apartment 12 Rental'), findsOneWidget);
      expect(card('Corolla 10 days'), findsOneWidget);

      final Finder vehicleChip = find.byKey(
        const ValueKey<String>('rental_category_filter_VEHICLE'),
      );
      await tester.ensureVisible(vehicleChip);
      await tester.tap(vehicleChip);
      await tester.pumpAndSettle();

      expect(card('Apartment 12 Rental'), findsNothing);
      expect(card('Corolla 10 days'), findsOneWidget);
      expect(find.text('Daily price'), findsOneWidget);
      expect(find.text('One payment on the start date'), findsOneWidget);
    });
  });

  group('RNT-02 Create / Edit Contract', () {
    Future<void> pumpForm(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      final GoRouter router = GoRouter(
        initialLocation: AppRoutes.rentalsCreate,
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.rentals,
            builder: (_, _) => const Scaffold(body: Text('ROOT')),
            routes: <RouteBase>[
              GoRoute(
                path: 'create',
                builder: (_, _) =>
                    const Scaffold(body: RentalContractFormScreen()),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(_app(container, router));
      await tester.pumpAndSettle();
    }

    testWidgets('residential keeps the original layout without a unit picker', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = _container();

      await pumpForm(tester, container);

      expect(find.byKey(const Key('rental_category_row')), findsOneWidget);
      expect(find.text('Property Information'), findsOneWidget);
      expect(find.text('Property Details'), findsOneWidget);
      expect(find.byKey(const Key('rental_rooms_counter')), findsOneWidget);
      expect(
        find.byKey(const Key('rental_pricing_unit_selector')),
        findsNothing,
      );
      expect(find.byKey(const Key('rental_terms_section')), findsNothing);
      expect(
        find.byKey(const Key('rental_security_deposit_input')),
        findsOneWidget,
      );
    });

    testWidgets('vehicles show vehicle sections, unit picker and terms', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = _container();

      container
          .read(rentalContractDraftProvider.notifier)
          .startNewCreateDraft(category: RentalCategory.vehicle);

      await pumpForm(tester, container);

      expect(find.text('Vehicle Information'), findsOneWidget);
      expect(find.text('Vehicle Details'), findsOneWidget);
      expect(find.text('Rental Terms'), findsOneWidget);
      expect(find.text('Pickup location'), findsOneWidget);
      expect(find.byKey(const Key('rental_rooms_counter')), findsNothing);
      expect(find.byKey(const Key('rental_property_area_input')), findsNothing);
      expect(
        find.byKey(const Key('rental_pricing_unit_selector')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('rental_attribute_plateNumber')), findsOne);

      final Finder dayUnit = find.byKey(const Key('rental_pricing_unit_DAY'));
      await tester.ensureVisible(dayUnit);
      await tester.pumpAndSettle();
      await tester.tap(dayUnit);
      await tester.pumpAndSettle();

      expect(
        container.read(rentalContractDraftProvider).draft!.pricingUnit,
        RentalPricingUnit.day,
      );
      expect(find.text('Daily price'), findsOneWidget);
    });

    testWidgets('changing the category resets category-specific values', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = _container();

      container
          .read(rentalContractDraftProvider.notifier)
          .startNewCreateDraft(category: RentalCategory.machinery);

      await pumpForm(tester, container);

      expect(find.text('Equipment Information'), findsOneWidget);
      expect(find.text('Work site'), findsOneWidget);

      await tester.tap(find.byKey(const Key('rental_category_change')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('rental_category_option_COMMERCIAL')),
      );
      await tester.pumpAndSettle();

      final RentalContractDraft draft = container
          .read(rentalContractDraftProvider)
          .draft!;

      expect(draft.category, RentalCategory.commercial);
      expect(draft.attributes, isEmpty);
      expect(find.text('Property Information'), findsOneWidget);
      expect(
        find.byKey(const Key('rental_property_area_input')),
        findsOneWidget,
      );
    });
  });

  group('RNT-06 vehicle approval', () {
    testWidgets(
      'Approve stays disabled until the renter confirms a driving license',
      (WidgetTester tester) async {
        final List<bool> confirmations = <bool>[];

        final GoRouter router = GoRouter(
          initialLocation: '/rentals/rental-car/tenant-review',
          routes: <RouteBase>[
            GoRoute(
              path: '/rentals',
              builder: (_, _) => const Scaffold(body: Text('HOME')),
              routes: <RouteBase>[
                GoRoute(
                  path: ':contractId',
                  builder: (_, _) => const Scaffold(body: Text('RNT-07')),
                  routes: <RouteBase>[
                    GoRoute(
                      path: 'tenant-review',
                      builder: (_, GoRouterState state) =>
                          RentalTenantContractReviewScreen(
                            contractId: state.pathParameters['contractId']!,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              rentalTenantContractReviewLoaderProvider.overrideWithValue(
                (String contractId) async => _vehicleReview(),
              ),
              rentalTenantContractReviewApproveExecutorProvider
                  .overrideWithValue((
                    String contractId, {
                    required int revisionNumber,
                    bool drivingLicenseConfirmed = false,
                  }) async {
                    confirmations.add(drivingLicenseConfirmed);

                    return RentalTenantContractReviewApproveResult(
                      contractId: contractId,
                      status: RentalContractStatus.approved,
                      revisionNumber: revisionNumber,
                      approvedAt: DateTime.utc(2027, 1, 5),
                    );
                  }),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Vehicles'), findsOneWidget);
        expect(find.text('Toyota'), findsOneWidget);
        expect(find.text('One payment on the start date'), findsWidgets);
        expect(find.text('Day 1–10'), findsOneWidget);

        final Finder approve = find.byKey(
          const Key('tenant-contract-review-approve-button'),
        );
        await tester.ensureVisible(approve);

        expect(
          tester.widget<FilledButton>(approve).onPressed,
          isNull,
          reason: 'Approve requires the driving-license confirmation.',
        );
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(const Key('tenant-contract-review-return-button')),
              )
              .onPressed,
          isNotNull,
          reason: 'Returning for changes never requires the confirmation.',
        );

        await tester.tap(
          find.byKey(
            const Key('tenant-contract-review-driving-license-checkbox'),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.widget<FilledButton>(approve).onPressed, isNotNull);

        await tester.tap(approve);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('tenant-contract-review-approve-confirm')),
        );
        await tester.pumpAndSettle();

        expect(confirmations, <bool>[true]);
      },
    );
  });
}

ProviderContainer _container({Future<RentalHomeData> Function()? homeLoader}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      if (homeLoader != null)
        rentalHomeLoaderProvider.overrideWithValue(homeLoader),
      rentalContractCodeExecutorProvider.overrideWithValue(
        (RentalContractCodeSubmissionRequest request) async =>
            throw UnimplementedError(),
      ),
    ],
  );

  addTearDown(container.dispose);

  return container;
}

Widget _app(ProviderContainer container, GoRouter router) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: router),
  );
}

Widget _homeApp(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(home: Scaffold(body: RentalsHomeScreen())),
  );
}

RentalHomeData _home(List<RentalContractSummary> contracts) {
  return RentalHomeData(
    summary: RentalHomeSummary(
      totalContracts: contracts.length,
      needsAttentionCount: 0,
    ),
    permissions: const RentalHomePermissions(
      canCreateContract: true,
      canSubmitContractCode: true,
    ),
    needsAttention: const <RentalNeedsAttentionItem>[],
    contracts: contracts,
  );
}

RentalContractSummary _summary(
  String id,
  String name, {
  RentalCategory category = RentalCategory.residential,
  RentalPricingUnit unit = RentalPricingUnit.month,
}) {
  final bool monthly = unit == RentalPricingUnit.month;

  return RentalContractSummary(
    contractId: id,
    displayId: 'RNT-$id',
    contractName: name,
    role: RentalContractRole.landlord,
    status: RentalContractStatus.draft,
    propertyName: '$name asset',
    otherPartyName: null,
    monthlyRent: monthly ? 450 : 35,
    paymentFrequencyMonths: monthly ? 1 : null,
    startDate: DateTime(2027, 2, 1),
    endDate: monthly ? DateTime(2028, 1, 31) : DateTime(2027, 2, 10),
    permissions: const RentalContractPermissions.none(),
    asset: RentalAssetInfo(category: category, subtype: null),
    pricing: RentalPricingInfo(
      pricingUnit: unit,
      unitPrice: monthly ? 450 : 35,
      billingEveryUnits: monthly ? 1 : null,
      securityDepositAmount: 0,
    ),
  );
}

RentalTenantContractReview _vehicleReview() {
  return RentalTenantContractReview(
    contractId: 'rental-car',
    displayId: 'RNT-CAR',
    contractName: 'Corolla 10 days',
    status: RentalContractStatus.waitingForTenantReview,
    revisionNumber: 1,
    landlord: const RentalTenantContractReviewLandlord(
      userId: 'landlord-1',
      fullName: 'Lina Haddad',
    ),
    description: 'Car rental.',
    startDate: DateTime.utc(2027, 2, 1),
    endDate: DateTime.utc(2027, 2, 10),
    monthlyRent: 35,
    paymentFrequency: null,
    pricing: const RentalPricingInfo(
      pricingUnit: RentalPricingUnit.day,
      unitPrice: 35,
      billingEveryUnits: null,
      securityDepositAmount: 150,
    ),
    requiresDrivingLicenseConfirmation: true,
    scheduledPaymentAmount: 350,
    upfront: RentalTenantContractReviewUpfront(
      received: false,
      amount: 0,
      fullMonthsCovered: 0,
      remainderAmount: 0,
      firstDeductionDate: DateTime.utc(2027, 2, 1),
    ),
    terms: 'Return with the same fuel level.',
    notes: '',
    property: const RentalTenantContractReviewProperty(
      name: 'Toyota Corolla 2022',
      type: null,
      governorate: 'Amman',
      cityArea: 'Sweifieh',
      detailedAddress: 'Owner office',
      buildingNumber: '',
      floorNumber: '',
      unitNumber: '',
      rooms: null,
      bathrooms: null,
      approximateAreaSqM: null,
      furnished: false,
      description: '',
      asset: RentalAssetInfo(
        category: RentalCategory.vehicle,
        subtype: RentalAssetSubtype.car,
        attributes: <String, Object>{
          'make': 'Toyota',
          'model': 'Corolla',
          'year': 2022,
          'plateNumber': '12-34567',
          'odometerKm': 45000,
          'transmission': 'AUTOMATIC',
        },
      ),
    ),
    schedule: <RentalTenantContractReviewScheduleItem>[
      RentalTenantContractReviewScheduleItem(
        sequence: 1,
        periodStart: DateTime.utc(2027, 2, 1),
        periodEnd: DateTime.utc(2027, 2, 10),
        scheduledDate: DateTime.utc(2027, 2, 1),
        amount: 350,
        status: 'SCHEDULED',
      ),
    ],
    revisionHistory: const <RentalTenantContractRevisionHistoryItem>[],
    permissions: const RentalTenantContractReviewPermissions(
      canApprove: true,
      canReturnWithNotes: true,
    ),
  );
}
