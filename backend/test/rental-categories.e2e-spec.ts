/* eslint-disable @typescript-eslint/no-unsafe-assignment, @typescript-eslint/no-unsafe-member-access, @typescript-eslint/no-unsafe-call, @typescript-eslint/no-unsafe-return -- response bodies are asserted dynamically as loosely typed JSON in this e2e suite. */
import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';

jest.setTimeout(180_000);

interface SuccessEnvelope<T> {
  success: true;
  code: string;
  message: string;
  data: T;
}

interface ErrorEnvelope {
  success: false;
  code: string;
  message: string;
  errors: unknown[];
}

interface TestAccount {
  id: string;
  email: string;
  password: string;
  accessToken: string;
}

type Json = Record<string, any>;

/**
 * Rental categories (DAY / WEEK pricing, category attributes, license
 * confirmation) against a real database, plus backward compatibility of
 * legacy residential payloads and of rows written before categories.
 */
describe('DARRA Rentals categories (e2e)', () => {
  const password = 'RentalCategories123';

  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  let landlord: TestAccount;
  let tenant: TestAccount;
  let admin: TestAccount;
  let termsVersion: string;

  const createdEmails = new Set<string>();
  const createdContractIds = new Set<string>();

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = module.createNestApplication();

    const config = app.get(ConfigService);

    config.set('jwt.accessSecret', randomBytes(32).toString('hex'));
    config.set('jwt.refreshSecret', randomBytes(32).toString('hex'));
    config.set('jwt.accessTtlSeconds', 3600);
    config.set('jwt.refreshTtlSeconds', 3600);
    config.set('jwt.rememberMeRefreshTtlSeconds', 7200);

    termsVersion = `rcat-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);
    config.set(
      'rentals.shareAppLink',
      'https://training.example.test/rentals/join',
    );

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);

    landlord = await createAccount('Categories Landlord');
    tenant = await createAccount('Categories Tenant');
    admin = await createAccount('Categories Admin');

    await prisma.user.update({
      where: { id: admin.id },
      data: { role: 'ADMIN' },
    });

    admin = await login(admin);
  });

  afterAll(async () => {
    try {
      if (!prisma) {
        return;
      }

      const contractIds = Array.from(createdContractIds);

      const users = await prisma.user.findMany({
        where: { email: { in: Array.from(createdEmails) } },
        select: { id: true },
      });

      const userIds = users.map((user) => user.id);

      const revisionIds = (
        await prisma.rentalContractRevision.findMany({
          where: { contractId: { in: contractIds } },
          select: { id: true },
        })
      ).map((revision) => revision.id);

      await prisma.$transaction(async (tx) => {
        await tx.rentalTenantReview.deleteMany({
          where: { revisionId: { in: revisionIds } },
        });
        await tx.rentalScheduleItem.deleteMany({
          where: { revisionId: { in: revisionIds } },
        });
        await tx.rentalPropertySnapshot.deleteMany({
          where: { revisionId: { in: revisionIds } },
        });
        await tx.rentalContractAttachment.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalLinkRequest.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalContractHistoryEvent.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalContractCode.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalContractRevision.deleteMany({
          where: { id: { in: revisionIds } },
        });
        await tx.rentalContract.deleteMany({
          where: { id: { in: contractIds } },
        });
        await tx.notification.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.auditEvent.deleteMany({
          where: { actorUserId: { in: userIds } },
        });
        await tx.idempotencyRecord.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.mockPaymentCard.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.authSession.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.termsAcceptance.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.userSettings.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.user.deleteMany({ where: { id: { in: userIds } } });
      });
    } finally {
      if (app) {
        await app.close();
      }
    }
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const email = `rcat-${suffix}@example.test`;
    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    createdEmails.add(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName,
        username: `rcat_${suffix.slice(0, 18)}`,
        email,
        mobileNumber: `+999${mobileDigits}`,
        password,
        confirmPassword: password,
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<Json>;

    return {
      id: body.data.user.id as string,
      email,
      password,
      accessToken: body.data.tokens.accessToken as string,
    };
  }

  async function login(account: TestAccount): Promise<TestAccount> {
    const response = await request(httpServer)
      .post('/api/auth/login')
      .send({
        identifier: account.email,
        password: account.password,
        rememberMe: false,
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<Json>;

    return { ...account, accessToken: body.data.tokens.accessToken as string };
  }

  function legacyApartmentPayload() {
    return {
      contractName: 'Legacy client apartment',
      startDate: '2027-01-01',
      endDate: '2027-12-31',
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      description: 'Legacy payload without category fields.',
      terms: 'Simulated terms.',
      notes: '',
      upfront: { received: true, amount: 900 },
      property: {
        name: 'Legacy Apartment',
        type: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Synthetic address',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
        description: 'Synthetic property.',
      },
    };
  }

  function carPayload(overrides: Json = {}) {
    return {
      contractName: 'Toyota Corolla 10 days',
      startDate: '2027-02-01',
      endDate: '2027-02-10',
      category: 'VEHICLE',
      pricingUnit: 'DAY',
      unitPrice: 35,
      securityDepositAmount: 150,
      description: 'Car rental.',
      terms: 'Return with the same fuel level.',
      notes: '',
      upfront: { received: false, amount: 0 },
      property: {
        name: 'Toyota Corolla 2022',
        subtype: 'CAR',
        governorate: 'Amman',
        cityArea: 'Sweifieh',
        detailedAddress: 'Owner office pickup point',
        description: 'White sedan.',
        attributes: {
          make: 'Toyota',
          model: 'Corolla',
          year: 2022,
          plateNumber: '12-34567',
          color: 'White',
          transmission: 'AUTOMATIC',
          fuelType: 'PETROL',
          seats: 5,
          odometerKm: 45000,
          includedKmPerDay: 200,
          extraKmFee: 0.15,
          fuelPolicy: 'SAME_LEVEL',
          insuranceType: 'COMPREHENSIVE',
          trafficFinesPaidBy: 'RENTER',
          minimumDriverAge: 21,
          deliveryIncluded: false,
        },
      },
      ...overrides,
    };
  }

  function excavatorPayload() {
    return {
      contractName: 'Hyundai excavator 6 weeks',
      startDate: '2027-03-01',
      endDate: '2027-04-11',
      category: 'MACHINERY',
      pricingUnit: 'WEEK',
      unitPrice: 1200,
      billingEveryUnits: 2,
      description: '',
      terms: '',
      notes: '',
      upfront: { received: false },
      property: {
        name: 'Hyundai R220 excavator',
        subtype: 'EXCAVATOR',
        governorate: 'Zarqa',
        cityArea: 'Russeifa',
        detailedAddress: 'Work site near the industrial zone',
        attributes: {
          make: 'Hyundai',
          model: 'R220',
          year: 2019,
          capacityValue: 22,
          capacityUnit: 'TONS',
          operatorIncluded: true,
          operatorCostIncluded: false,
          operatorDailyCost: 30,
          maxHoursPerDay: 10,
          overtimeRatePerHour: 15,
          fuelPaidBy: 'RENTER',
          transportIncluded: true,
          maintenanceBy: 'OWNER',
          insured: true,
        },
      },
    };
  }

  async function createContract(payload: Json, account = landlord) {
    const response = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .set('Idempotency-Key', `rcat-${randomUUID()}`)
      .send(payload);

    if (response.status === 201) {
      createdContractIds.add(
        (response.body as SuccessEnvelope<Json>).data.contractId as string,
      );
    }

    return response;
  }

  async function linkTenant(created: Json) {
    const linkResponse = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .set('Idempotency-Key', `rcat-link-${randomUUID()}`)
      .send({ code: created.share.contractCode })
      .expect(201);

    const requestId = (linkResponse.body as SuccessEnvelope<Json>).data
      .requestId as string;

    await request(httpServer)
      .patch(`/api/rentals/link-requests/${requestId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);
  }

  function expectError(response: Response, status: number, code: string) {
    expect(response.status).toBe(status);
    expect((response.body as ErrorEnvelope).code).toBe(code);
  }

  function data(response: Response): Json {
    return (response.body as SuccessEnvelope<Json>).data;
  }

  it('serves the category registry to authenticated users only', async () => {
    expectError(
      await request(httpServer).get('/api/rentals/categories'),
      401,
      'AUTHENTICATION_REQUIRED',
    );

    const response = await request(httpServer)
      .get('/api/rentals/categories')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const body = data(response);

    expect(body.categories.map((item: Json) => item.code)).toEqual([
      'RESIDENTIAL',
      'COMMERCIAL',
      'VEHICLE',
      'MACHINERY',
    ]);
    expect(body.pricingRules.DAY.maxDays).toBe(90);
  });

  it('keeps legacy residential payloads and responses unchanged (old app builds)', async () => {
    const createResponse = await createContract(legacyApartmentPayload());

    expect(createResponse.status).toBe(201);

    const created = data(createResponse);

    expect(created).toEqual(
      expect.objectContaining({
        monthlyRent: 450,
        paymentFrequencyMonths: 1,
        scheduledPaymentAmount: 450,
        category: 'RESIDENTIAL',
        subtype: 'APARTMENT',
        pricingUnit: 'MONTH',
        unitPrice: 450,
        billingEveryUnits: 1,
        securityDepositAmount: 0,
        totalAmount: 5400,
      }),
    );
    expect(created.upfront).toEqual({
      received: true,
      amount: 900,
      fullMonthsCovered: 2,
      remainderAmount: 0,
      firstDeductionDate: '2027-03-01',
    });
    expect(created.schedule).toHaveLength(10);

    const details = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${created.contractId}`)
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .expect(200),
    );

    expect(details.property).toEqual(
      expect.objectContaining({
        type: 'APARTMENT',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        category: 'RESIDENTIAL',
        subtype: 'APARTMENT',
        attributes: {},
      }),
    );

    const home = data(
      await request(httpServer)
        .get('/api/rentals/contracts/me')
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .expect(200),
    );

    const summary = home.contracts.find(
      (item: Json) => item.contractId === created.contractId,
    );

    expect(summary).toEqual(
      expect.objectContaining({
        monthlyRent: 450,
        paymentFrequencyMonths: 1,
        category: 'RESIDENTIAL',
        pricingUnit: 'MONTH',
      }),
    );
  });

  it('still reads revisions written by a pre-category backend (NULL generic columns)', async () => {
    const created = data(await createContract(legacyApartmentPayload()));

    // Simulate the row shape an older backend writes after the migration:
    // defaults for category / pricing unit, NULL unit_price / subtype.
    await prisma.$executeRaw`
      UPDATE rental_contract_revisions
      SET unit_price = NULL, billing_every_units = NULL
      WHERE contract_id = ${created.contractId}::uuid
    `;
    await prisma.$executeRaw`
      UPDATE rental_property_snapshots
      SET subtype = NULL
      WHERE revision_id IN (
        SELECT id FROM rental_contract_revisions
        WHERE contract_id = ${created.contractId}::uuid
      )
    `;

    const details = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${created.contractId}`)
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .expect(200),
    );

    expect(details.property.subtype).toBe('APARTMENT');
    expect(details.category).toBe('RESIDENTIAL');

    const home = data(
      await request(httpServer)
        .get('/api/rentals/contracts/me')
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .expect(200),
    );

    expect(
      home.contracts.find(
        (item: Json) => item.contractId === created.contractId,
      ),
    ).toEqual(
      expect.objectContaining({
        monthlyRent: 450,
        unitPrice: 450,
        billingEveryUnits: 1,
        subtype: 'APARTMENT',
      }),
    );
  });

  it('runs the full vehicle flow with a renter-only driving license confirmation', async () => {
    const createResponse = await createContract(carPayload());

    expect(createResponse.status).toBe(201);

    const created = data(createResponse);

    expect(created).toEqual(
      expect.objectContaining({
        monthlyRent: null,
        paymentFrequencyMonths: null,
        category: 'VEHICLE',
        subtype: 'CAR',
        pricingUnit: 'DAY',
        unitPrice: 35,
        billingEveryUnits: null,
        securityDepositAmount: 150,
        totalAmount: 350,
        scheduledPaymentAmount: 350,
      }),
    );
    expect(created.schedule).toEqual([
      expect.objectContaining({
        sequence: 1,
        periodStart: '2027-02-01',
        periodEnd: '2027-02-10',
        scheduledDate: '2027-02-01',
        amount: 350,
      }),
    ]);

    const revision = await prisma.rentalContractRevision.findFirstOrThrow({
      where: { contractId: created.contractId },
      include: { property: true },
    });

    expect(revision.monthlyRent).toBeNull();
    expect(revision.paymentFrequencyMonths).toBeNull();
    expect(revision.pricingUnit).toBe('DAY');
    expect(revision.property?.type).toBeNull();
    expect(revision.property?.rooms).toBeNull();
    expect(revision.property?.approximateAreaSqM).toBeNull();

    await linkTenant(created);

    const review = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${created.contractId}/review`)
        .set('Authorization', `Bearer ${tenant.accessToken}`)
        .expect(200),
    );

    expect(review).toEqual(
      expect.objectContaining({
        monthlyRent: null,
        category: 'VEHICLE',
        pricingUnit: 'DAY',
        requiresDrivingLicenseConfirmation: true,
        securityDepositAmount: 150,
      }),
    );
    expect(review.property.attributes.plateNumber).toBe('12-34567');

    // Approval without the confirmation is rejected.
    expectError(
      await request(httpServer)
        .patch(`/api/rentals/contracts/${created.contractId}/approve`)
        .set('Authorization', `Bearer ${tenant.accessToken}`)
        .send({ revisionNumber: 1 }),
      400,
      'RENTAL_DRIVING_LICENSE_CONFIRMATION_REQUIRED',
    );

    // Returning for changes does not require it.
    await request(httpServer)
      .patch(`/api/rentals/contracts/${created.contractId}/return`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({ revisionNumber: 1, notes: 'Please make it 17 days weekly.' })
      .expect(200);

    const edit = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${created.contractId}/edit`)
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .expect(200),
    );

    expect(edit.contract).toEqual(
      expect.objectContaining({
        monthlyRent: null,
        pricingUnit: 'DAY',
        unitPrice: 35,
        category: 'VEHICLE',
      }),
    );
    expect(edit.calculatedPreview.scheduledPaymentAmount).toBe(350);

    // The category is locked after the first revision.
    expectError(
      await request(httpServer)
        .patch(`/api/rentals/contracts/${created.contractId}/resubmit`)
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .set('Idempotency-Key', `rcat-resubmit-${randomUUID()}`)
        .send({ ...excavatorPayload(), expectedRevisionNumber: 1 }),
      400,
      'INVALID_RENTAL_CONTRACT_REVISION',
    );

    // Revise to a 17-day weekly rental (2 weeks + 3 days at 120 JOD/week).
    await request(httpServer)
      .patch(`/api/rentals/contracts/${created.contractId}/resubmit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', `rcat-resubmit-${randomUUID()}`)
      .send({
        ...carPayload({
          startDate: '2027-02-01',
          endDate: '2027-02-17',
          pricingUnit: 'WEEK',
          unitPrice: 120,
        }),
        expectedRevisionNumber: 1,
      })
      .expect(200);

    const revised = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${created.contractId}/review`)
        .set('Authorization', `Bearer ${tenant.accessToken}`)
        .expect(200),
    );

    expect(revised.revisionNumber).toBe(2);
    expect(revised.pricingUnit).toBe('WEEK');
    expect(revised.schedule).toEqual([
      expect.objectContaining({ amount: 291.43, periodEnd: '2027-02-17' }),
    ]);

    // Revision 1 stays frozen with its original pricing.
    const firstRevision = await prisma.rentalContractRevision.findFirstOrThrow({
      where: { contractId: created.contractId, revisionNumber: 1 },
      include: { schedule: true },
    });

    expect(firstRevision.pricingUnit).toBe('DAY');
    expect(
      firstRevision.schedule.map((item) => item.amount.toNumber()),
    ).toEqual([350]);

    await request(httpServer)
      .patch(`/api/rentals/contracts/${created.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({ revisionNumber: 2, drivingLicenseConfirmed: true })
      .expect(200);

    const tenantReview = await prisma.rentalTenantReview.findFirstOrThrow({
      where: {
        revision: { contractId: created.contractId, revisionNumber: 2 },
      },
    });

    expect(tenantReview.tenantId).toBe(tenant.id);
    expect(tenantReview.status).toBe('APPROVED');
    expect(tenantReview.drivingLicenseConfirmedAt).not.toBeNull();

    const details = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${created.contractId}`)
        .set('Authorization', `Bearer ${tenant.accessToken}`)
        .expect(200),
    );

    expect(details).toEqual(
      expect.objectContaining({
        status: 'APPROVED',
        category: 'VEHICLE',
        pricingUnit: 'WEEK',
        unitPrice: 120,
        monthlyRent: null,
        paymentFrequencyMonths: null,
        securityDepositAmount: 150,
      }),
    );
  });

  it('does not require the license confirmation for non-vehicle approvals', async () => {
    const created = data(await createContract(legacyApartmentPayload()));

    await linkTenant(created);

    await request(httpServer)
      .patch(`/api/rentals/contracts/${created.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({ revisionNumber: 1 })
      .expect(200);

    const review = await prisma.rentalTenantReview.findFirstOrThrow({
      where: { revision: { contractId: created.contractId } },
    });

    expect(review.drivingLicenseConfirmedAt).toBeNull();
  });

  it('persists a multi-payment weekly machinery schedule whose last payment holds the leftover days', async () => {
    const createResponse = await createContract(excavatorPayload());

    expect(createResponse.status).toBe(201);

    const created = data(createResponse);

    // 42 days = 6 weeks exactly, billed every 2 weeks.
    expect(created.totalAmount).toBe(7200);
    expect(created.schedule.map((item: Json) => item.amount)).toEqual([
      2400, 2400, 2400,
    ]);

    const leftover = data(
      await createContract({
        ...excavatorPayload(),
        endDate: '2027-04-15',
      }),
    );

    // 46 days = 6 weeks + 4 days: 7200 + round(1200 x 4 / 7) = 7885.71,
    // billed in 14-day periods: 14 + 14 + 14 + 4 days.
    expect(leftover.totalAmount).toBe(7885.71);
    expect(leftover.schedule.map((item: Json) => item.amount)).toEqual([
      2400, 2400, 2400, 685.71,
    ]);
    expect(leftover.schedule[3]).toEqual(
      expect.objectContaining({
        periodStart: '2027-04-12',
        periodEnd: '2027-04-15',
      }),
    );

    const details = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${leftover.contractId}`)
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .expect(200),
    );

    expect(details.property.attributes.operatorDailyCost).toBe(30);
  });

  it('persists annual commercial billing and one-day DAY contracts (DB constraints)', async () => {
    const shopResponse = await createContract({
      ...legacyApartmentPayload(),
      contractName: 'Downtown shop yearly',
      category: 'COMMERCIAL',
      startDate: '2027-01-01',
      endDate: '2028-12-31',
      monthlyRent: 900,
      paymentFrequencyMonths: 12,
      securityDepositAmount: 1000,
      upfront: { received: false, amount: 0 },
      property: {
        name: 'Downtown shop',
        subtype: 'SHOP',
        governorate: 'Amman',
        cityArea: 'Downtown',
        detailedAddress: 'King Faisal Street',
        approximateAreaSqM: 45,
        attributes: {
          permittedActivity: 'Clothing retail',
          frontageWidthM: 4.5,
          floorLevel: 'GROUND',
        },
      },
    });

    expect(shopResponse.status).toBe(201);
    expect(data(shopResponse)).toEqual(
      expect.objectContaining({
        category: 'COMMERCIAL',
        paymentFrequencyMonths: 12,
        scheduledPaymentAmount: 10800,
        totalAmount: 21600,
      }),
    );

    const oneDay = await createContract(
      carPayload({ startDate: '2027-02-01', endDate: '2027-02-01' }),
    );

    expect(oneDay.status).toBe(201);
    expect(data(oneDay).totalAmount).toBe(35);

    const details = data(
      await request(httpServer)
        .get(`/api/rentals/contracts/${data(oneDay).contractId}`)
        .set('Authorization', `Bearer ${landlord.accessToken}`)
        .expect(200),
    );

    expect(details.startDate).toBe('2027-02-01');
    expect(details.endDate).toBe('2027-02-01');

    // Annual billing stays commercial-only.
    expectError(
      await createContract({
        ...legacyApartmentPayload(),
        paymentFrequencyMonths: 12,
        upfront: { received: false },
      }),
      422,
      'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  });

  it('rejects invalid category payloads with 400 / 422', async () => {
    const unknownAttribute = carPayload();
    (unknownAttribute.property.attributes as Json).licenseNumber = 'X-1';

    expectError(
      await createContract(unknownAttribute),
      400,
      'INVALID_RENTAL_CONTRACT',
    );

    expectError(
      await createContract(carPayload({ monthlyRent: 1000 })),
      400,
      'INVALID_RENTAL_CONTRACT',
    );

    expectError(
      await createContract({
        ...legacyApartmentPayload(),
        monthlyRent: undefined,
        paymentFrequencyMonths: undefined,
        pricingUnit: 'DAY',
        unitPrice: 30,
      }),
      400,
      'INVALID_RENTAL_CONTRACT',
    );

    expectError(
      await createContract(
        carPayload({ upfront: { received: true, amount: 100 } }),
      ),
      422,
      'RENTAL_CONTRACT_VALIDATION_FAILED',
    );

    expectError(
      await createContract(
        carPayload({ endDate: '2027-05-15', billingEveryUnits: 30 }),
      ),
      422,
      'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  });

  it('filters admin rentals by category and exposes category fields', async () => {
    const car = data(await createContract(carPayload()));

    const list = data(
      await request(httpServer)
        .get('/api/admin/rentals')
        .query({ category: 'VEHICLE', search: car.displayId, pageSize: '50' })
        .set('Authorization', `Bearer ${admin.accessToken}`)
        .expect(200),
    );

    expect(list.items).toEqual([
      expect.objectContaining({
        id: car.contractId,
        monthlyRent: null,
        pricingUnit: 'DAY',
        unitPrice: 35,
        property: expect.objectContaining({
          type: null,
          category: 'VEHICLE',
          subtype: 'CAR',
        }),
      }),
    ]);

    const residentialOnly = data(
      await request(httpServer)
        .get('/api/admin/rentals')
        .query({ category: 'RESIDENTIAL', search: car.displayId })
        .set('Authorization', `Bearer ${admin.accessToken}`)
        .expect(200),
    );

    expect(residentialOnly.items).toEqual([]);

    const details = data(
      await request(httpServer)
        .get(`/api/admin/rentals/${car.contractId}`)
        .set('Authorization', `Bearer ${admin.accessToken}`)
        .expect(200),
    );

    expect(details.latestRevision).toEqual(
      expect.objectContaining({
        pricingUnit: 'DAY',
        unitPrice: 35,
        securityDepositAmount: 150,
        monthlyRent: null,
      }),
    );
    expect(details.latestRevision.property.attributes.make).toBe('Toyota');

    expectError(
      await request(httpServer)
        .get('/api/admin/rentals')
        .query({ category: 'BOATS' })
        .set('Authorization', `Bearer ${admin.accessToken}`),
      400,
      'VALIDATION_ERROR',
    );
  });
});
