import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RNT-07 Rental Contract Details Provider', () {
    test(
      'loads an authoritative APPROVED contract without locally promoting it to ACTIVE',
      () async {
        final RentalContractDetails authoritativeDetails =
            _authoritativeContractDetails(approved: true);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              expect(contractId, 'rental-contract-002');
              return authoritativeDetails;
            }),
          ],
        );
        addTearDown(container.dispose);

        final RentalContractDetails details = await container.read(
          rentalContractDetailsProvider('rental-contract-002').future,
        );

        expect(details.contractId, 'rental-contract-002');
        expect(details.displayId, 'RNT-1002');
        expect(details.contractName, 'Dabouq Home Rental');
        expect(details.role, RentalContractRole.tenant);

        expect(details.status, RentalContractStatus.approved);
        expect(details.isApproved, isTrue);
        expect(details.isActive, isFalse);

        expect(details.revisionNumber, 2);
        expect(details.landlord.fullName, 'Lina Haddad');
        expect(details.tenant, isNotNull);

        expect(details.payment, isNotNull);
        expect(details.payment!.monthlyRent, 550);
        expect(details.payment!.paymentFrequency?.months, 3);
        expect(details.payment!.scheduledPaymentAmount, 1650);

        expect(details.payment!.upfront.received, isFalse);
        expect(details.payment!.upfront.amount, 0);
        expect(details.payment!.upfront.fullMonthsCovered, 0);
        expect(details.payment!.upfront.remainderAmount, 0);
      },
    );

    test(
      'does not fabricate persisted payment data before contract agreement',
      () async {
        final RentalContractDetails authoritativeDetails =
            _authoritativeContractDetails(approved: false);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async => authoritativeDetails),
          ],
        );
        addTearDown(container.dispose);

        final RentalContractDetails details = await container.read(
          rentalContractDetailsProvider('rental-contract-002').future,
        );

        expect(details.status, RentalContractStatus.waitingForTenantReview);
        expect(details.payment, isNull);
        expect(details.hasPaymentConfiguration, isFalse);
      },
    );

    test(
      'latest payments returns at most six records and keeps newest-first ordering',
      () async {
        final RentalContractDetailsPayments authoritativePayments =
            _authoritativePayments();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              expect(contractId, 'rental-contract-002');
              return authoritativePayments;
            }),
          ],
        );
        addTearDown(container.dispose);

        final RentalContractDetailsPayments result = await container.read(
          rentalContractDetailsPaymentsProvider('rental-contract-002').future,
        );

        expect(result.contractId, 'rental-contract-002');
        expect(result.payments, isNotEmpty);
        expect(result.payments.length, lessThanOrEqualTo(6));

        for (int index = 1; index < result.payments.length; index += 1) {
          final RentalContractDetailsPaymentRecord previous =
              result.payments[index - 1];
          final RentalContractDetailsPaymentRecord current =
              result.payments[index];

          expect(
            current.scheduledDate.isAfter(previous.scheduledDate),
            isFalse,
            reason: 'Latest payment records must remain newest-first.',
          );
        }

        for (final RentalContractDetailsPaymentRecord payment
            in result.payments) {
          expect(payment.paymentId.trim(), isNotEmpty);
          expect(payment.paymentNumber.trim(), isNotEmpty);
          expect(payment.sequence, greaterThan(0));
          expect(payment.amount, greaterThan(0));
          expect(payment.status, RentalContractDetailsPaymentStatus.scheduled);
          expect(payment.paidAt, isNull);
        }
      },
    );

    test(
      'a Payments section failure does not discard successful main contract details',
      () async {
        final RentalContractDetails authoritativeDetails =
            _authoritativeContractDetails(approved: true);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async => authoritativeDetails),
            rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalContractDetailsFailure.network();
            }),
          ],
        );
        addTearDown(container.dispose);

        final RentalContractDetails details = await container.read(
          rentalContractDetailsProvider('rental-contract-002').future,
        );
        expect(details.contractId, 'rental-contract-002');

        await expectLater(
          container.read(
            rentalContractDetailsPaymentsProvider('rental-contract-002').future,
          ),
          throwsA(
            isA<RentalContractDetailsFailure>().having(
              (RentalContractDetailsFailure failure) => failure.type,
              'type',
              RentalContractDetailsFailureType.network,
            ),
          ),
        );

        final RentalContractDetails stillAvailable = await container.read(
          rentalContractDetailsProvider('rental-contract-002').future,
        );
        expect(stillAvailable.contractId, 'rental-contract-002');
      },
    );

    test(
      'a History section failure does not discard successful main contract details',
      () async {
        final RentalContractDetails authoritativeDetails =
            _authoritativeContractDetails(approved: true);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async => authoritativeDetails),
            rentalContractDetailsHistoryLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalContractDetailsFailure.unavailable();
            }),
          ],
        );
        addTearDown(container.dispose);

        final RentalContractDetails details = await container.read(
          rentalContractDetailsProvider('rental-contract-002').future,
        );
        expect(details.contractId, 'rental-contract-002');

        await expectLater(
          container.read(
            rentalContractDetailsHistoryProvider('rental-contract-002').future,
          ),
          throwsA(
            isA<RentalContractDetailsFailure>().having(
              (RentalContractDetailsFailure failure) => failure.type,
              'type',
              RentalContractDetailsFailureType.unavailable,
            ),
          ),
        );

        final RentalContractDetails stillAvailable = await container.read(
          rentalContractDetailsProvider('rental-contract-002').future,
        );
        expect(stillAvailable.contractId, 'rental-contract-002');
      },
    );

    test(
      'history is returned newest-first and keeps safe user-visible events',
      () async {
        final RentalContractDetailsHistory authoritativeHistory =
            _authoritativeHistory();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsHistoryLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              expect(contractId, 'rental-contract-002');
              return authoritativeHistory;
            }),
          ],
        );
        addTearDown(container.dispose);

        final RentalContractDetailsHistory history = await container.read(
          rentalContractDetailsHistoryProvider('rental-contract-002').future,
        );

        expect(history.contractId, 'rental-contract-002');
        expect(history.items, isNotEmpty);

        for (int index = 1; index < history.items.length; index += 1) {
          final RentalContractDetailsHistoryItem previous =
              history.items[index - 1];
          final RentalContractDetailsHistoryItem current = history.items[index];

          expect(
            current.occurredAt.isAfter(previous.occurredAt),
            isFalse,
            reason: 'Contract history must remain newest-first.',
          );
        }

        expect(
          history.items.any(
            (RentalContractDetailsHistoryItem item) =>
                item.kind == RentalContractDetailsHistoryKind.contractCreated,
          ),
          isTrue,
        );

        expect(
          history.items.any(
            (RentalContractDetailsHistoryItem item) =>
                item.kind == RentalContractDetailsHistoryKind.tenantReview &&
                item.title == 'Contract Approved',
          ),
          isTrue,
        );

        for (final RentalContractDetailsHistoryItem item in history.items) {
          expect(item.title.trim(), isNotEmpty);
          expect(item.description.trim(), isNotEmpty);
        }
      },
    );

    test(
      'unknown contract is returned as a protected not-found failure',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              expect(contractId, 'missing-rental-contract');
              throw RentalContractDetailsFailure.notFound();
            }),
          ],
        );
        addTearDown(container.dispose);

        await expectLater(
          container.read(
            rentalContractDetailsProvider('missing-rental-contract').future,
          ),
          throwsA(
            isA<RentalContractDetailsFailure>()
                .having(
                  (RentalContractDetailsFailure failure) => failure.type,
                  'type',
                  RentalContractDetailsFailureType.notFound,
                )
                .having(
                  (RentalContractDetailsFailure failure) =>
                      failure.shouldHideProtectedData,
                  'shouldHideProtectedData',
                  isTrue,
                )
                .having(
                  (RentalContractDetailsFailure failure) => failure.canRetry,
                  'canRetry',
                  isFalse,
                ),
          ),
        );
      },
    );
    test(
      'authentication-required is protected and does not expose normal Retry',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalContractDetailsFailure.authenticationRequired();
            }),
          ],
        );

        addTearDown(container.dispose);

        await expectLater(
          container.read(
            rentalContractDetailsProvider('rental-contract-002').future,
          ),
          throwsA(
            isA<RentalContractDetailsFailure>()
                .having(
                  (RentalContractDetailsFailure failure) => failure.type,
                  'type',
                  RentalContractDetailsFailureType.authenticationRequired,
                )
                .having(
                  (RentalContractDetailsFailure failure) => failure.message,
                  'message',
                  'Your session has expired. Please sign in again.',
                )
                .having(
                  (RentalContractDetailsFailure failure) =>
                      failure.shouldHideProtectedData,
                  'shouldHideProtectedData',
                  isTrue,
                )
                .having(
                  (RentalContractDetailsFailure failure) => failure.canRetry,
                  'canRetry',
                  isFalse,
                ),
          ),
        );
      },
    );

    test('rejects more than six payment records from the latest-payments '
        'boundary', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
            String contractId,
          ) async {
            final DateTime baseDate = DateTime(2026, 7, 1);

            return RentalContractDetailsPayments(
              contractId: contractId,
              payments: List<RentalContractDetailsPaymentRecord>.generate(7, (
                int index,
              ) {
                final DateTime scheduledDate = baseDate.subtract(
                  Duration(days: index * 30),
                );

                return RentalContractDetailsPaymentRecord(
                  paymentId: 'payment-${index + 1}',
                  paymentNumber:
                      'RNT-TEST-P${(index + 1).toString().padLeft(3, '0')}',
                  sequence: index + 1,
                  periodStart: scheduledDate,
                  periodEnd: scheduledDate.add(const Duration(days: 29)),
                  scheduledDate: scheduledDate,
                  amount: 550,
                  status: RentalContractDetailsPaymentStatus.scheduled,
                  transactionId: null,
                );
              }, growable: false),
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(
          rentalContractDetailsPaymentsProvider('rental-contract-002').future,
        ),
        throwsA(
          isA<RentalContractDetailsFailure>().having(
            (RentalContractDetailsFailure failure) => failure.type,
            'type',
            RentalContractDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('DUE payment status is supported by the RNT-07 domain contract', () {
      expect(
        RentalContractDetailsPaymentStatus.fromApiValue('DUE'),
        RentalContractDetailsPaymentStatus.due,
      );
      expect(RentalContractDetailsPaymentStatus.due.apiValue, 'DUE');
      expect(RentalContractDetailsPaymentStatus.due.label, 'Due');
    });

    test(
      'rejects a latest-payment record with a blank user-facing payment number',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              final DateTime scheduledDate = DateTime(2026, 8, 1);

              return RentalContractDetailsPayments(
                contractId: contractId,
                payments: <RentalContractDetailsPaymentRecord>[
                  RentalContractDetailsPaymentRecord(
                    paymentId: 'payment-001',
                    paymentNumber: '   ',
                    sequence: 1,
                    periodStart: scheduledDate,
                    periodEnd: DateTime(2026, 8, 31),
                    scheduledDate: scheduledDate,
                    amount: 550,
                    status: RentalContractDetailsPaymentStatus.scheduled,
                    transactionId: null,
                  ),
                ],
              );
            }),
          ],
        );

        addTearDown(container.dispose);

        await expectLater(
          container.read(
            rentalContractDetailsPaymentsProvider('rental-contract-002').future,
          ),
          throwsA(
            isA<RentalContractDetailsFailure>().having(
              (RentalContractDetailsFailure failure) => failure.type,
              'type',
              RentalContractDetailsFailureType.inconsistentResponse,
            ),
          ),
        );
      },
    );

    test('rejects paidAt when the payment status is not PAID', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
            String contractId,
          ) async {
            final DateTime scheduledDate = DateTime(2026, 8, 1);

            return RentalContractDetailsPayments(
              contractId: contractId,
              payments: <RentalContractDetailsPaymentRecord>[
                RentalContractDetailsPaymentRecord(
                  paymentId: 'payment-001',
                  paymentNumber: 'RNT-1002-P001',
                  sequence: 1,
                  periodStart: scheduledDate,
                  periodEnd: DateTime(2026, 8, 31),
                  scheduledDate: scheduledDate,
                  amount: 550,
                  status: RentalContractDetailsPaymentStatus.scheduled,
                  transactionId: null,
                  paidAt: DateTime(2026, 8, 1, 10),
                ),
              ],
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(
          rentalContractDetailsPaymentsProvider('rental-contract-002').future,
        ),
        throwsA(
          isA<RentalContractDetailsFailure>().having(
            (RentalContractDetailsFailure failure) => failure.type,
            'type',
            RentalContractDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test(
      'accepts an optional payment timestamp for a PAID payment record',
      () async {
        final DateTime scheduledDate = DateTime(2026, 8, 1);
        final DateTime paidAt = DateTime(2026, 8, 1, 10);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              return RentalContractDetailsPayments(
                contractId: contractId,
                payments: <RentalContractDetailsPaymentRecord>[
                  RentalContractDetailsPaymentRecord(
                    paymentId: 'payment-001',
                    paymentNumber: 'RNT-1002-P001',
                    sequence: 1,
                    periodStart: scheduledDate,
                    periodEnd: DateTime(2026, 8, 31),
                    scheduledDate: scheduledDate,
                    amount: 550,
                    status: RentalContractDetailsPaymentStatus.paid,
                    transactionId: 'transaction-001',
                    paidAt: paidAt,
                  ),
                ],
              );
            }),
          ],
        );

        addTearDown(container.dispose);

        final RentalContractDetailsPayments result = await container.read(
          rentalContractDetailsPaymentsProvider('rental-contract-002').future,
        );

        expect(result.payments, hasLength(1));
        expect(result.payments.single.paymentNumber, 'RNT-1002-P001');
        expect(
          result.payments.single.status,
          RentalContractDetailsPaymentStatus.paid,
        );
        expect(result.payments.single.paidAt, paidAt);
        expect(result.payments.single.hasTransaction, isTrue);
      },
    );

    test(
      'empty contract id is rejected before calling a backend loader',
      () async {
        int loaderCalls = 0;

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              loaderCalls += 1;

              throw RentalContractDetailsFailure.unexpected();
            }),
          ],
        );

        addTearDown(container.dispose);

        await expectLater(
          container.read(rentalContractDetailsProvider('   ').future),
          throwsA(
            isA<RentalContractDetailsFailure>().having(
              (RentalContractDetailsFailure failure) => failure.type,
              'type',
              RentalContractDetailsFailureType.notFound,
            ),
          ),
        );

        expect(loaderCalls, 0);
      },
    );
  });
}

RentalContractDetails _authoritativeContractDetails({required bool approved}) {
  return RentalContractDetails(
    contractId: 'rental-contract-002',
    displayId: 'RNT-1002',
    contractName: 'Dabouq Home Rental',
    role: RentalContractRole.tenant,
    status: approved
        ? RentalContractStatus.approved
        : RentalContractStatus.waitingForTenantReview,
    revisionNumber: 2,
    landlord: const RentalContractDetailsParty(
      userId: 'user-landlord-002',
      fullName: 'Lina Haddad',
    ),
    tenant: const RentalContractDetailsParty(
      userId: 'user-tenant-002',
      fullName: 'Demo Tenant',
    ),
    property: const RentalContractDetailsProperty(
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
    startDate: DateTime.utc(2026, 10, 1),
    endDate: DateTime.utc(2027, 9, 30),
    description:
        'Synthetic rental contract used for the DARRA training project.',
    terms:
        'Simulated rent follows the authoritative payment schedule shown in DARRA.',
    notes:
        'This revision was updated after the tenant feedback on the previous review.',
    payment: approved ? _authoritativePaymentConfiguration() : null,
    termination: null,
    permissions: const RentalContractDetailsPermissions.readOnly(),
  );
}

RentalContractDetailsPaymentConfiguration _authoritativePaymentConfiguration() {
  return RentalContractDetailsPaymentConfiguration(
    monthlyRent: 550,
    paymentFrequency: RentalPaymentFrequency.everyThreeMonths,
    scheduledPaymentAmount: 1650,
    upfront: RentalContractDetailsUpfront(
      received: false,
      amount: 0,
      fullMonthsCovered: 0,
      remainderAmount: 0,
      firstDeductionDate: DateTime.utc(2026, 10, 1),
    ),
    schedule: <RentalContractDetailsScheduleItem>[
      RentalContractDetailsScheduleItem(
        sequence: 1,
        periodStart: DateTime.utc(2026, 10, 1),
        periodEnd: DateTime.utc(2026, 12, 31),
        scheduledDate: DateTime.utc(2026, 10, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalContractDetailsScheduleItem(
        sequence: 2,
        periodStart: DateTime.utc(2027, 1, 1),
        periodEnd: DateTime.utc(2027, 3, 31),
        scheduledDate: DateTime.utc(2027, 1, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalContractDetailsScheduleItem(
        sequence: 3,
        periodStart: DateTime.utc(2027, 4, 1),
        periodEnd: DateTime.utc(2027, 6, 30),
        scheduledDate: DateTime.utc(2027, 4, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
      RentalContractDetailsScheduleItem(
        sequence: 4,
        periodStart: DateTime.utc(2027, 7, 1),
        periodEnd: DateTime.utc(2027, 9, 30),
        scheduledDate: DateTime.utc(2027, 7, 1),
        amount: 1650,
        status: 'SCHEDULED',
      ),
    ],
  );
}

RentalContractDetailsPayments _authoritativePayments() {
  return RentalContractDetailsPayments(
    contractId: 'rental-contract-002',
    payments: <RentalContractDetailsPaymentRecord>[
      RentalContractDetailsPaymentRecord(
        paymentId: 'rental-payment-004',
        paymentNumber: 'RNT-1002-P004',
        sequence: 4,
        periodStart: DateTime.utc(2027, 7, 1),
        periodEnd: DateTime.utc(2027, 9, 30),
        scheduledDate: DateTime.utc(2027, 7, 1),
        amount: 1650,
        status: RentalContractDetailsPaymentStatus.scheduled,
        transactionId: null,
      ),
      RentalContractDetailsPaymentRecord(
        paymentId: 'rental-payment-003',
        paymentNumber: 'RNT-1002-P003',
        sequence: 3,
        periodStart: DateTime.utc(2027, 4, 1),
        periodEnd: DateTime.utc(2027, 6, 30),
        scheduledDate: DateTime.utc(2027, 4, 1),
        amount: 1650,
        status: RentalContractDetailsPaymentStatus.scheduled,
        transactionId: null,
      ),
      RentalContractDetailsPaymentRecord(
        paymentId: 'rental-payment-002',
        paymentNumber: 'RNT-1002-P002',
        sequence: 2,
        periodStart: DateTime.utc(2027, 1, 1),
        periodEnd: DateTime.utc(2027, 3, 31),
        scheduledDate: DateTime.utc(2027, 1, 1),
        amount: 1650,
        status: RentalContractDetailsPaymentStatus.scheduled,
        transactionId: null,
      ),
      RentalContractDetailsPaymentRecord(
        paymentId: 'rental-payment-001',
        paymentNumber: 'RNT-1002-P001',
        sequence: 1,
        periodStart: DateTime.utc(2026, 10, 1),
        periodEnd: DateTime.utc(2026, 12, 31),
        scheduledDate: DateTime.utc(2026, 10, 1),
        amount: 1650,
        status: RentalContractDetailsPaymentStatus.scheduled,
        transactionId: null,
      ),
    ],
  );
}

RentalContractDetailsHistory _authoritativeHistory() {
  return RentalContractDetailsHistory(
    contractId: 'rental-contract-002',
    items: <RentalContractDetailsHistoryItem>[
      RentalContractDetailsHistoryItem(
        kind: RentalContractDetailsHistoryKind.tenantReview,
        title: 'Contract Approved',
        description: 'Tenant approved revision 2.',
        occurredAt: DateTime.utc(2026, 8, 12, 8, 30),
        revisionNumber: 2,
      ),
      RentalContractDetailsHistoryItem(
        kind: RentalContractDetailsHistoryKind.tenantLink,
        title: 'Tenant Linked',
        description: 'The landlord approved the linked tenant account.',
        occurredAt: DateTime.utc(2026, 8, 11, 10),
        revisionNumber: 2,
      ),
      RentalContractDetailsHistoryItem(
        kind: RentalContractDetailsHistoryKind.contractCreated,
        title: 'Contract Created',
        description: 'The rental contract was created in DARRA.',
        occurredAt: DateTime.utc(2026, 8, 10, 8),
        revisionNumber: 1,
      ),
    ],
  );
}
