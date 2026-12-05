import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rental categories: client mirror of the backend calculator / registry,
/// draft validation and request bodies (backend stays authoritative).
void main() {
  group('short-term calculator mirror (matches backend examples)', () {
    test('10-day car rental at 35 JOD/day is one payment of 350', () {
      final RentalShortTermPreview preview = RentalShortTermPreview.calculate(
        unit: RentalPricingUnit.day,
        startDate: DateTime(2027, 2, 1),
        endDate: DateTime(2027, 2, 10),
        unitPrice: 35,
        billingEveryUnits: null,
      )!;

      expect(preview.totalDays, 10);
      expect(preview.totalCents, 35000);
      expect(preview.singlePayment, isTrue);
      expect(preview.installmentCents, <int>[35000]);
    });

    test('17-day weekly rental at 120 JOD/week totals 291.43', () {
      final RentalShortTermPreview preview = RentalShortTermPreview.calculate(
        unit: RentalPricingUnit.week,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 17),
        unitPrice: 120,
        billingEveryUnits: null,
      )!;

      expect(preview.totalCents, 29143);
      expect(preview.installmentCents, <int>[29143]);
    });

    test('46 days weekly billed every 2 weeks puts the leftover last', () {
      final RentalShortTermPreview preview = RentalShortTermPreview.calculate(
        unit: RentalPricingUnit.week,
        startDate: DateTime(2027, 3, 1),
        endDate: DateTime(2027, 4, 15),
        unitPrice: 1200,
        billingEveryUnits: 2,
      )!;

      expect(preview.totalCents, 788571);
      expect(preview.installmentCents, <int>[240000, 240000, 240000, 68571]);
      expect(preview.installmentDays, <int>[14, 14, 14, 4]);
      expect(
        preview.installmentCents.reduce((int a, int b) => a + b),
        preview.totalCents,
      );
    });

    test('requires a billing option only for multi-payment contracts', () {
      expect(
        RentalShortTermPreview.calculate(
          unit: RentalPricingUnit.day,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 2, 15),
          unitPrice: 30,
          billingEveryUnits: null,
        ),
        isNull,
      );
    });

    test('enforces DAY 1-90 and WEEK 7-366 day limits', () {
      expect(
        RentalShortTermPreview.calculate(
          unit: RentalPricingUnit.day,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 4, 1),
          unitPrice: 30,
          billingEveryUnits: 30,
        ),
        isNull,
      );
      expect(
        RentalShortTermPreview.calculate(
          unit: RentalPricingUnit.week,
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 6),
          unitPrice: 30,
          billingEveryUnits: null,
        ),
        isNull,
      );
    });

    test('upfront coverage counts whole installments only', () {
      final RentalShortTermPreview preview = RentalShortTermPreview.calculate(
        unit: RentalPricingUnit.week,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2027, 1, 9),
        unitPrice: 100,
        billingEveryUnits: 2,
      )!;

      expect(preview.installmentsCoveredBy(40000), 2);
      expect(preview.installmentsCoveredBy(30000), isNull);
      expect(preview.installmentsCoveredBy(0), 0);
    });
  });

  group('registry mirror', () {
    test('defines pricing units per category and subtype', () {
      expect(
        RentalCategoryRegistry.pricingUnits(
          RentalCategory.residential,
          RentalAssetSubtype.apartment,
        ),
        <RentalPricingUnit>[RentalPricingUnit.month],
      );
      expect(
        RentalCategoryRegistry.pricingUnits(
          RentalCategory.residential,
          RentalAssetSubtype.chaletFarm,
        ),
        RentalPricingUnit.values,
      );
      expect(
        RentalPricingRules.billingOptions(
          RentalCategory.commercial,
          RentalPricingUnit.month,
        ),
        <int>[1, 3, 6, 12],
      );
    });

    test('validates required, ranged and conditional attributes', () {
      final DateTime now = DateTime(2026, 12, 5);

      expect(
        RentalCategoryRegistry.validate(
          RentalCategory.vehicle,
          RentalAssetSubtype.car,
          <String, Object>{
            'make': 'Kia',
            'model': 'Picanto',
            'plateNumber': '10-1',
            'odometerKm': 1,
            'year': 2028,
          },
          now: now,
        ).keys,
        <String>['year'],
      );

      expect(
        RentalCategoryRegistry.validate(
          RentalCategory.machinery,
          RentalAssetSubtype.excavator,
          <String, Object>{
            'make': 'Hyundai',
            'model': 'R220',
            'operatorIncluded': true,
            'operatorCostIncluded': false,
          },
          now: now,
        ).keys,
        <String>['operatorDailyCost'],
      );
    });

    test('prunes values that no longer apply', () {
      expect(
        RentalCategoryRegistry.prune(
          RentalCategory.commercial,
          RentalAssetSubtype.warehouse,
          <String, Object>{'frontageWidthM': 4, 'permittedActivity': 'X'},
        ),
        <String, Object>{'permittedActivity': 'X'},
      );
      expect(
        RentalCategoryRegistry.prune(
          RentalCategory.machinery,
          RentalAssetSubtype.loader,
          <String, Object>{
            'operatorIncluded': false,
            'operatorCostIncluded': true,
          },
        ),
        <String, Object>{'operatorIncluded': false},
      );
    });

    test('defaults required switches so the UI matches the payload', () {
      expect(
        RentalCategoryRegistry.withDefaults(
          RentalCategory.machinery,
          null,
          <String, Object>{'operatorIncluded': true},
        ),
        <String, Object>{
          'operatorIncluded': true,
          'operatorCostIncluded': true,
        },
      );
    });
  });

  group('draft validation per category', () {
    RentalContractDraft carDraft() {
      return RentalContractDraft.create(
        category: RentalCategory.vehicle,
      ).copyWith(
        contractName: 'Corolla',
        startDate: DateTime(2027, 2, 1),
        endDate: DateTime(2027, 2, 10),
        pricingUnit: RentalPricingUnit.day,
        monthlyRent: 35.0,
        subtype: RentalAssetSubtype.car,
        propertyName: 'Toyota Corolla',
        governorate: 'Amman',
        cityArea: 'Sweifieh',
        detailedAddress: 'Owner office',
        attributes: <String, Object>{
          'make': 'Toyota',
          'model': 'Corolla',
          'year': 2022,
          'plateNumber': '12-34567',
          'odometerKm': 45000,
        },
      );
    }

    test('a vehicle DAY draft needs no rooms, area or monthly frequency', () {
      final RentalContractDraft draft = carDraft();

      expect(draft.validateForReview(now: DateTime(2026, 12, 5)).isValid, true);
      expect(draft.paymentPreview.totalAmount, 350);
      expect(draft.paymentPreview.singlePayment, isTrue);
    });

    test('reports missing vehicle attributes inline', () {
      final RentalContractDraft draft = carDraft().copyWith(
        attributes: <String, Object>{'make': 'Toyota'},
      );

      final RentalContractDraftValidation validation = draft.validateForReview(
        now: DateTime(2026, 12, 5),
      );

      expect(validation.isValid, isFalse);
      expect(validation.attributeErrorFor('plateNumber'), isNotNull);
      expect(validation.attributeErrorFor('model'), isNotNull);
    });

    test('rejects a partial upfront credit on DAY contracts', () {
      final RentalContractDraft draft = carDraft().copyWith(
        upfrontReceived: true,
        upfrontAmount: 100.0,
      );

      expect(
        draft
            .validateForReview(now: DateTime(2026, 12, 5))
            .errorFor(RentalContractDraftField.upfrontAmount),
        isNotNull,
      );
    });

    test('a one-day DAY contract may start and end on the same day', () {
      final RentalContractDraft draft = carDraft().copyWith(
        endDate: DateTime(2027, 2, 1),
      );

      expect(draft.validateForReview(now: DateTime(2026, 12, 5)).isValid, true);
    });

    test('chalets accept DAY pricing without rooms or bathrooms', () {
      final RentalContractDraft draft = RentalContractDraft.create().copyWith(
        contractName: 'Dead Sea weekend',
        startDate: DateTime(2027, 1, 8),
        endDate: DateTime(2027, 1, 9),
        pricingUnit: RentalPricingUnit.day,
        monthlyRent: 120.0,
        subtype: RentalAssetSubtype.chaletFarm,
        propertyName: 'Chalet',
        governorate: 'Balqa',
        cityArea: 'Dead Sea',
        detailedAddress: 'Sweimeh',
        approximateAreaSqM: 300.0,
      );

      expect(draft.validateForReview().isValid, isTrue);
      expect(
        legacyPropertyTypeForSubtype(draft.category, draft.subtype),
        RentalPropertyType.other,
      );
    });

    test('annual billing is commercial only', () {
      final RentalContractDraft apartment = RentalContractDraft.create()
          .copyWith(paymentFrequency: RentalPaymentFrequency.annually);

      expect(
        apartment.validateForReview().errorFor(
          RentalContractDraftField.paymentFrequency,
        ),
        isNotNull,
      );

      final RentalContractDraft shop = RentalContractDraft.create(
        category: RentalCategory.commercial,
      ).copyWith(paymentFrequency: RentalPaymentFrequency.annually);

      expect(
        shop.validateForReview().errorFor(
          RentalContractDraftField.paymentFrequency,
        ),
        isNull,
      );
    });

    test('the RNT-03 preview lists DAY / WEEK periods with leftover last', () {
      final RentalContractDraft draft = carDraft().copyWith(
        startDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 2, 14),
        monthlyRent: 30.0,
        billingEveryUnits: 30,
      );

      final RentalContractReviewSnapshot snapshot =
          RentalContractReviewSnapshot.fromDraft(draft);

      expect(snapshot.schedulePreview.isAvailable, isTrue);
      expect(
        snapshot.schedulePreview.items.map(
          (RentalSchedulePreviewItem item) => item.amount,
        ),
        <double>[900, 450],
      );
      expect(
        snapshot.schedulePreview.items.last.periodEnd,
        DateTime(2027, 2, 14),
      );
    });
  });

  group('request bodies', () {
    RentalContractDraft legacyDraft() {
      return RentalContractDraft.create().copyWith(
        contractName: 'Apartment',
        startDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 12, 31),
        monthlyRent: 450.0,
        paymentFrequency: RentalPaymentFrequency.monthly,
        propertyName: 'Al Yasmeen',
        propertyType: RentalPropertyType.apartment,
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Training',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130.0,
      );
    }

    test('a plain residential monthly contract sends the legacy body', () {
      final Map<String, dynamic> json = RentalContractCreateRequest.fromDraft(
        legacyDraft(),
      ).toJson();

      expect(json.keys, <String>[
        'contractName',
        'startDate',
        'endDate',
        'monthlyRent',
        'paymentFrequencyMonths',
        'description',
        'terms',
        'notes',
        'upfront',
        'property',
      ]);
      expect((json['property'] as Map<String, dynamic>).keys, <String>[
        'name',
        'type',
        'governorate',
        'cityArea',
        'detailedAddress',
        'buildingNumber',
        'floorNumber',
        'unitNumber',
        'rooms',
        'bathrooms',
        'approximateAreaSqM',
        'furnished',
        'description',
      ]);
    });

    test('a vehicle DAY contract sends generic pricing and attributes', () {
      final RentalContractDraft draft =
          RentalContractDraft.create(category: RentalCategory.vehicle).copyWith(
            contractName: 'Corolla',
            startDate: DateTime(2027, 2, 1),
            endDate: DateTime(2027, 2, 10),
            pricingUnit: RentalPricingUnit.day,
            monthlyRent: 35.0,
            securityDepositAmount: 150.0,
            subtype: RentalAssetSubtype.car,
            propertyName: 'Toyota Corolla',
            governorate: 'Amman',
            cityArea: 'Sweifieh',
            detailedAddress: 'Owner office',
            attributes: <String, Object>{
              'make': 'Toyota',
              'model': 'Corolla',
              'year': 2022,
              'plateNumber': '12-34567',
              'odometerKm': 45000,
            },
          );

      final Map<String, dynamic> json = RentalContractCreateRequest.fromDraft(
        draft,
      ).toJson();

      expect(json.containsKey('monthlyRent'), isFalse);
      expect(json.containsKey('paymentFrequencyMonths'), isFalse);
      expect(json['category'], 'VEHICLE');
      expect(json['pricingUnit'], 'DAY');
      expect(json['unitPrice'], 35);
      expect(json.containsKey('billingEveryUnits'), isFalse);
      expect(json['securityDepositAmount'], 150);

      final Map<String, dynamic> property =
          json['property'] as Map<String, dynamic>;

      expect(property.containsKey('type'), isFalse);
      expect(property.containsKey('rooms'), isFalse);
      expect(property.containsKey('approximateAreaSqM'), isFalse);
      expect(property.containsKey('buildingNumber'), isFalse);
      expect(property['subtype'], 'CAR');
      expect((property['attributes'] as Map<String, Object>)['year'], 2022);
    });
  });

  group('lenient parsing of persisted pricing / assets', () {
    test('responses without category fields are residential monthly', () {
      final RentalPricingInfo pricing = RentalPricingInfo.fromJson(
        <String, dynamic>{'monthlyRent': 450, 'paymentFrequencyMonths': 3},
      );
      final RentalAssetInfo asset = RentalAssetInfo.fromJson(
        <String, dynamic>{},
        property: <String, dynamic>{'type': 'STUDIO'},
      );

      expect(pricing.pricingUnit, RentalPricingUnit.month);
      expect(pricing.unitPrice, 450);
      expect(pricing.billingEveryUnits, 3);
      expect(asset.category, RentalCategory.residential);
      expect(asset.subtype, RentalAssetSubtype.studio);
    });

    test(
      'DAY responses keep monthly fields null and expose the unit price',
      () {
        final RentalPricingInfo pricing =
            RentalPricingInfo.fromJson(<String, dynamic>{
              'monthlyRent': null,
              'paymentFrequencyMonths': null,
              'pricingUnit': 'DAY',
              'unitPrice': 35,
              'billingEveryUnits': null,
              'securityDepositAmount': 150,
            });

        expect(pricing.pricingUnit, RentalPricingUnit.day);
        expect(pricing.unitPrice, 35);
        expect(pricing.billingEveryUnits, isNull);
        expect(pricing.securityDepositAmount, 150);
      },
    );
  });
}
