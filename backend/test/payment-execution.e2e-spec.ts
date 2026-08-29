import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';
import { PaymentExecutionService } from '../src/wallet/payment-execution.service';

jest.setTimeout(60_000);

type SeedUser = {
  id: string;
  email: string;
};

type SeedRental = {
  contractId: string;
  revisionId: string;
  scheduleItemId: string;
};

type SeedJam3ete = {
  associationId: string;
  firstUser: SeedUser;
  secondUser: SeedUser;
  firstShareNumber: number;
  secondShareNumber: number;
  firstTurnId: string;
};

describe('DARRA Wallet phase 8.2 payment execution engine (e2e)', () => {
  let app: INestApplication;
  let prisma: PrismaService;
  let engine: PaymentExecutionService;

  const createdUserIds = new Set<string>();
  const createdContractIds = new Set<string>();
  const createdAssociationIds = new Set<string>();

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
    config.set(
      'terms.currentVersion',
      `wallet-8-2-${randomUUID().slice(0, 8)}`,
    );

    configureApplication(app, config);
    await app.init();

    prisma = app.get(PrismaService);
    engine = app.get(PaymentExecutionService);
  }, 30_000);

  afterAll(async () => {
    try {
      if (!prisma) {
        return;
      }

      const userIds = Array.from(createdUserIds);
      const contractIds = Array.from(createdContractIds);
      const associationIds = Array.from(createdAssociationIds);

      const revisions = await prisma.rentalContractRevision.findMany({
        where: {
          contractId: {
            in: contractIds,
          },
        },
        select: {
          id: true,
        },
      });

      const revisionIds = revisions.map((revision) => revision.id);

      await prisma.$transaction(async (transaction) => {
        await transaction.notification.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.auditEvent.deleteMany({
          where: {
            OR: [
              {
                actorUserId: {
                  in: userIds,
                },
              },
              {
                entityId: {
                  in: [...contractIds, ...associationIds],
                },
              },
              {
                action: {
                  in: [
                    'RENTAL_PAYMENT_COMPLETED',
                    'RENTAL_PAYMENT_FAILED',
                    'JAM3ETE_CONTRIBUTION_COMPLETED',
                    'JAM3ETE_CONTRIBUTION_FAILED',
                    'JAM3ETE_PAYOUT_COMPLETED',
                    'PAYMENT_MARKED_OVERDUE',
                    'RENTAL_SCHEDULE_PAYMENT_MARKED_OVERDUE',
                    'ASSOCIATION_COMPLETED',
                  ],
                },
              },
            ],
          },
        });

        await transaction.idempotencyRecord.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.walletTransaction.deleteMany({
          where: {
            OR: [
              {
                userId: {
                  in: userIds,
                },
              },
              {
                sourceObjectId: {
                  in: [...contractIds, ...associationIds],
                },
              },
            ],
          },
        });

        const payments = await transaction.payment.findMany({
          where: {
            OR: [
              {
                userId: {
                  in: userIds,
                },
              },
              {
                sourceObjectId: {
                  in: [...contractIds, ...associationIds],
                },
              },
            ],
          },
          select: {
            id: true,
          },
        });

        const paymentIds = payments.map((payment) => payment.id);

        await transaction.paymentTimelineEvent.deleteMany({
          where: {
            paymentId: {
              in: paymentIds,
            },
          },
        });

        await transaction.payment.deleteMany({
          where: {
            id: {
              in: paymentIds,
            },
          },
        });

        await transaction.rentalContractHistoryEvent.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalScheduleItem.deleteMany({
          where: {
            revisionId: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalPropertySnapshot.deleteMany({
          where: {
            revisionId: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalTenantReview.deleteMany({
          where: {
            revisionId: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalContractRevision.deleteMany({
          where: {
            id: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalTerminationRequest.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalLinkRequest.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalContractCode.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalContract.deleteMany({
          where: {
            id: {
              in: contractIds,
            },
          },
        });

        await transaction.associationInvitation.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationJoinRequest.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationJoinCode.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationReceivingTurn.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationShare.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationMember.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.association.deleteMany({
          where: {
            id: {
              in: associationIds,
            },
          },
        });

        await transaction.mockPaymentCard.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.authSession.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.passwordRecoveryContext.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.termsAcceptance.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.userSettings.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.user.deleteMany({
          where: {
            id: {
              in: userIds,
            },
          },
        });
      });
    } finally {
      if (app) {
        await app.close();
      }
    }
  }, 30_000);

  it('executes one Rental payment atomically and creates debit, credit, timeline, audit, and notifications', async () => {
    const landlord = await seedUser('Rental Success Landlord');
    const tenant = await seedUser('Rental Success Tenant');

    await seedMockCard(tenant.id);

    const rental = await seedRental(landlord.id, tenant.id, 'Rental Success');

    const result = await engine.executeRentalScheduledPayment(
      rental.scheduleItemId,
      `rental-success-${randomUUID()}`,
      'SUCCESS',
    );

    expect(result).toMatchObject({
      sourceModule: 'RENTALS',
      sourceObjectId: rental.contractId,
      amount: 450,
      currencyCode: 'JOD',
      status: 'PAID',
      failureReason: null,
    });
    expect(result.transactionId).toBeTruthy();
    expect(result.counterpartyTransactionId).toBeTruthy();
    expect(result.payoutTransactionId).toBeNull();
    expect(result.paidAt).not.toBeNull();

    const payment = await prisma.payment.findUniqueOrThrow({
      where: {
        id: result.paymentId,
      },
      include: {
        timelineEvents: {
          orderBy: {
            occurredAt: 'asc',
          },
        },
        transaction: true,
      },
    });

    expect(payment.status).toBe('PAID');
    expect(payment.rentalScheduleItemId).toBe(rental.scheduleItemId);
    expect(payment.amount.toString()).toBe('450');
    expect(payment.transaction?.type).toBe('RENTAL_PAID');
    expect(payment.transaction?.status).toBe('COMPLETED');
    expect(payment.timelineEvents.map((event) => event.status)).toEqual([
      'OVERDUE',
      'PROCESSING',
      'PAID',
    ]);

    const landlordCredit = await prisma.walletTransaction.findUniqueOrThrow({
      where: {
        id: result.counterpartyTransactionId!,
      },
    });

    expect(landlordCredit.userId).toBe(landlord.id);
    expect(landlordCredit.paymentId).toBeNull();
    expect(landlordCredit.type).toBe('RENTAL_RECEIVED');
    expect(landlordCredit.status).toBe('COMPLETED');
    expect(landlordCredit.amount.toString()).toBe('450');

    const schedule = await prisma.rentalScheduleItem.findUniqueOrThrow({
      where: {
        id: rental.scheduleItemId,
      },
    });

    expect(schedule.status).toBe('PAID');

    expect(
      await prisma.auditEvent.count({
        where: {
          action: 'RENTAL_PAYMENT_COMPLETED',
          entityId: result.paymentId,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.notification.count({
        where: {
          userId: {
            in: [landlord.id, tenant.id],
          },
        },
      }),
    ).toBe(2);
  });

  it('replays the same Rental execution key without creating duplicate financial records', async () => {
    const landlord = await seedUser('Rental Replay Landlord');
    const tenant = await seedUser('Rental Replay Tenant');

    await seedMockCard(tenant.id);

    const rental = await seedRental(landlord.id, tenant.id, 'Rental Replay');
    const executionKey = `rental-replay-${randomUUID()}`;

    const first = await engine.executeRentalScheduledPayment(
      rental.scheduleItemId,
      executionKey,
      'SUCCESS',
    );

    const second = await engine.executeRentalScheduledPayment(
      rental.scheduleItemId,
      executionKey,
      'SUCCESS',
    );

    expect(second).toEqual(first);

    expect(
      await prisma.payment.count({
        where: {
          rentalScheduleItemId: rental.scheduleItemId,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.walletTransaction.count({
        where: {
          sourceObjectId: rental.contractId,
        },
      }),
    ).toBe(2);
  });

  it('records a failed Rental attempt and retries the same Payment and payer transaction successfully', async () => {
    const landlord = await seedUser('Rental Retry Landlord');
    const tenant = await seedUser('Rental Retry Tenant');

    await seedMockCard(tenant.id);

    const rental = await seedRental(landlord.id, tenant.id, 'Rental Retry');

    const failed = await engine.executeRentalScheduledPayment(
      rental.scheduleItemId,
      `rental-failed-${randomUUID()}`,
      'FAILURE',
    );

    expect(failed.status).toBe('FAILED');
    expect(failed.failureReason).toBe('SIMULATED_FAILURE');
    expect(failed.counterpartyTransactionId).toBeNull();

    const retried = await engine.retryPayment(
      failed.paymentId,
      `rental-retry-${randomUUID()}`,
      'SUCCESS',
    );

    expect(retried.paymentId).toBe(failed.paymentId);
    expect(retried.transactionId).toBe(failed.transactionId);
    expect(retried.status).toBe('PAID');
    expect(retried.failureReason).toBeNull();
    expect(retried.counterpartyTransactionId).not.toBeNull();

    const payment = await prisma.payment.findUniqueOrThrow({
      where: {
        id: failed.paymentId,
      },
      include: {
        timelineEvents: {
          orderBy: [
            {
              occurredAt: 'asc',
            },
            {
              id: 'asc',
            },
          ],
        },
        transaction: true,
      },
    });

    expect(payment.status).toBe('PAID');
    expect(payment.transaction?.status).toBe('COMPLETED');
    expect(payment.timelineEvents.map((event) => event.status)).toEqual([
      'OVERDUE',
      'PROCESSING',
      'FAILED',
      'RETRYING',
      'PAID',
    ]);

    expect(
      await prisma.walletTransaction.count({
        where: {
          paymentId: failed.paymentId,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.walletTransaction.count({
        where: {
          sourceObjectId: rental.contractId,
          type: 'RENTAL_RECEIVED',
        },
      }),
    ).toBe(1);
  });

  it('fails safely when the synthetic payer has no usable mock card', async () => {
    const landlord = await seedUser('No Card Landlord');
    const tenant = await seedUser('No Card Tenant');

    const rental = await seedRental(landlord.id, tenant.id, 'Rental No Card');

    const result = await engine.executeRentalScheduledPayment(
      rental.scheduleItemId,
      `rental-no-card-${randomUUID()}`,
      'SUCCESS',
    );

    expect(result.status).toBe('FAILED');
    expect(result.failureReason).toBe('MOCK_PAYMENT_CARD_UNAVAILABLE');
    expect(result.counterpartyTransactionId).toBeNull();

    const payment = await prisma.payment.findUniqueOrThrow({
      where: {
        id: result.paymentId,
      },
      include: {
        transaction: true,
      },
    });

    expect(payment.status).toBe('FAILED');
    expect(payment.transaction?.status).toBe('FAILED');
  });

  it('collects one Jam3ete contribution per share and creates exactly one payout after the cycle is fully collected', async () => {
    const jam3ete = await seedJam3ete('Jam3ete Payout');

    await seedMockCard(jam3ete.firstUser.id);
    await seedMockCard(jam3ete.secondUser.id);

    const first = await engine.executeJam3eteContribution(
      jam3ete.firstUser.id,
      jam3ete.associationId,
      1,
      jam3ete.firstShareNumber,
      `jam-first-${randomUUID()}`,
      'SUCCESS',
    );

    expect(first.status).toBe('PAID');
    expect(first.payoutTransactionId).toBeNull();

    const second = await engine.executeJam3eteContribution(
      jam3ete.secondUser.id,
      jam3ete.associationId,
      1,
      jam3ete.secondShareNumber,
      `jam-second-${randomUUID()}`,
      'SUCCESS',
    );

    expect(second.status).toBe('PAID');
    expect(second.payoutTransactionId).not.toBeNull();

    expect(
      await prisma.payment.count({
        where: {
          sourceModule: 'JAM3ETE',
          sourceObjectId: jam3ete.associationId,
          jam3eteCycleNumber: 1,
          status: 'PAID',
        },
      }),
    ).toBe(2);

    expect(
      await prisma.walletTransaction.count({
        where: {
          sourceObjectId: jam3ete.associationId,
          type: 'JAM3ETE_CONTRIBUTION',
          status: 'COMPLETED',
        },
      }),
    ).toBe(2);

    const payouts = await prisma.walletTransaction.findMany({
      where: {
        sourceObjectId: jam3ete.associationId,
        type: 'JAM3ETE_PAYOUT',
      },
    });

    expect(payouts).toHaveLength(1);
    expect(payouts[0].userId).toBe(jam3ete.firstUser.id);
    expect(payouts[0].paymentId).toBeNull();
    expect(payouts[0].status).toBe('COMPLETED');
    expect(payouts[0].amount.toString()).toBe('200');

    const turn = await prisma.associationReceivingTurn.findUniqueOrThrow({
      where: {
        id: jam3ete.firstTurnId,
      },
    });

    expect(turn.completedAt).not.toBeNull();
  });

  it('serializes concurrent Jam3ete execution for the same obligation and never double-charges it', async () => {
    const jam3ete = await seedJam3ete('Jam3ete Concurrent');

    await seedMockCard(jam3ete.firstUser.id);

    const [first, second] = await Promise.all([
      engine.executeJam3eteContribution(
        jam3ete.firstUser.id,
        jam3ete.associationId,
        1,
        jam3ete.firstShareNumber,
        `jam-concurrent-a-${randomUUID()}`,
        'SUCCESS',
      ),
      engine.executeJam3eteContribution(
        jam3ete.firstUser.id,
        jam3ete.associationId,
        1,
        jam3ete.firstShareNumber,
        `jam-concurrent-b-${randomUUID()}`,
        'SUCCESS',
      ),
    ]);

    expect(first.paymentId).toBe(second.paymentId);
    expect(first.transactionId).toBe(second.transactionId);
    expect(first.status).toBe('PAID');
    expect(second.status).toBe('PAID');

    expect(
      await prisma.payment.count({
        where: {
          userId: jam3ete.firstUser.id,
          sourceModule: 'JAM3ETE',
          sourceObjectId: jam3ete.associationId,
          jam3eteCycleNumber: 1,
          jam3eteShareNumber: jam3ete.firstShareNumber,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.walletTransaction.count({
        where: {
          userId: jam3ete.firstUser.id,
          sourceObjectId: jam3ete.associationId,
          type: 'JAM3ETE_CONTRIBUTION',
        },
      }),
    ).toBe(1);
  });

  it('marks past-due records Overdue without changing the authoritative amount or adding fees', async () => {
    const landlord = await seedUser('Overdue Landlord');
    const tenant = await seedUser('Overdue Tenant');

    const rental = await seedRental(landlord.id, tenant.id, 'Rental Overdue');

    const before = await prisma.rentalScheduleItem.findUniqueOrThrow({
      where: {
        id: rental.scheduleItemId,
      },
    });

    expect(before.status).toBe('SCHEDULED');
    expect(before.amount.toString()).toBe('450');

    const result = await engine.reconcileOverdue(new Date());

    expect(result.rentalScheduleItemsMarkedOverdue).toBeGreaterThanOrEqual(1);

    const after = await prisma.rentalScheduleItem.findUniqueOrThrow({
      where: {
        id: rental.scheduleItemId,
      },
    });

    expect(after.status).toBe('OVERDUE');
    expect(after.amount.toString()).toBe('450');

    expect(
      await prisma.payment.count({
        where: {
          rentalScheduleItemId: rental.scheduleItemId,
        },
      }),
    ).toBe(0);
  });

  async function seedUser(label: string): Promise<SeedUser> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 12).toLowerCase();
    const username = `p${suffix}`.slice(0, 30);
    const email = `${suffix}@phase82.test`;
    const mobileDigits = parseInt(suffix.slice(0, 8), 16)
      .toString()
      .padStart(10, '0')
      .slice(0, 7);
    const mobileNumber = `079${mobileDigits}`;

    const user = await prisma.user.create({
      data: {
        fullName: label,
        username,
        mobileNumber,
        email,
        passwordHash: 'phase-8-2-not-used',
        role: 'USER',
        status: 'ACTIVE',
      },
      select: {
        id: true,
        email: true,
      },
    });

    createdUserIds.add(user.id);

    return user;
  }

  async function seedMockCard(userId: string): Promise<void> {
    const now = new Date();

    await prisma.mockPaymentCard.create({
      data: {
        userId,
        status: 'ACTIVE',
        last4: '4242',
        expiryMonth: 12,
        expiryYear: now.getUTCFullYear() + 3,
      },
    });
  }

  async function seedRental(
    landlordId: string,
    tenantId: string,
    label: string,
  ): Promise<SeedRental> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId: `RNT-P82-${suffix}`,
        landlordId,
        tenantId,
        status: 'ACTIVE',
        tenantLinkedAt: new Date(),
        approvedAt: new Date(),
        activatedAt: new Date(),
      },
      select: {
        id: true,
      },
    });

    createdContractIds.add(contract.id);

    const revision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,
        revisionNumber: 1,
        createdByUserId: landlordId,
        contractName: label,
        startDate: daysFromNow(-60),
        endDate: daysFromNow(305),
        monthlyRent: '450.00',
        paymentFrequencyMonths: 1,
        scheduledPaymentAmount: '450.00',
        description: 'Phase 8.2 synthetic rental contract.',
        terms: 'Training-only payment terms.',
        notes: '',
        upfrontReceived: false,
        upfrontAmount: '0.00',
        upfrontFullMonthsCovered: 0,
        upfrontRemainderAmount: '0.00',
        firstDeductionDate: daysFromNow(-5),
      },
      select: {
        id: true,
      },
    });

    const schedule = await prisma.rentalScheduleItem.create({
      data: {
        revisionId: revision.id,
        sequence: 1,
        periodStart: daysFromNow(-35),
        periodEnd: daysFromNow(-6),
        scheduledDate: daysFromNow(-5),
        amount: '450.00',
        status: 'SCHEDULED',
      },
      select: {
        id: true,
      },
    });

    return {
      contractId: contract.id,
      revisionId: revision.id,
      scheduleItemId: schedule.id,
    };
  }

  async function seedJam3ete(label: string): Promise<SeedJam3ete> {
    const firstUser = await seedUser(`${label} First`);
    const secondUser = await seedUser(`${label} Second`);

    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const association = await prisma.association.create({
      data: {
        displayId: `JAM-P82-${suffix}`,
        ownerId: firstUser.id,
        name: label,
        visibility: 'PRIVATE',
        status: 'ACTIVE',
        monthlyReceivingAmount: '200.00',
        monthlyContributionPerShare: '100.00',
        totalShares: 2,
        startDate: daysFromNow(-30),
        ownerReceivingTurn: 1,
        description: 'Phase 8.2 synthetic Jam3ete.',
        conditions: 'Training-only conditions.',
      },
      select: {
        id: true,
      },
    });

    createdAssociationIds.add(association.id);

    const firstMember = await prisma.associationMember.create({
      data: {
        associationId: association.id,
        userId: firstUser.id,
        role: 'OWNER',
        status: 'ACTIVE',
      },
      select: {
        id: true,
      },
    });

    const secondMember = await prisma.associationMember.create({
      data: {
        associationId: association.id,
        userId: secondUser.id,
        role: 'MEMBER',
        status: 'ACTIVE',
      },
      select: {
        id: true,
      },
    });

    const firstShare = await prisma.associationShare.create({
      data: {
        associationId: association.id,
        memberId: firstMember.id,
        shareNumber: 1,
        status: 'ACTIVE',
        assignedAt: new Date(),
      },
      select: {
        id: true,
      },
    });

    const secondShare = await prisma.associationShare.create({
      data: {
        associationId: association.id,
        memberId: secondMember.id,
        shareNumber: 2,
        status: 'ACTIVE',
        assignedAt: new Date(),
      },
      select: {
        id: true,
      },
    });

    const firstTurn = await prisma.associationReceivingTurn.create({
      data: {
        associationId: association.id,
        shareId: firstShare.id,
        turnNumber: 1,
        scheduledDate: daysFromNow(-2),
        ownerReserved: true,
      },
      select: {
        id: true,
      },
    });

    await prisma.associationReceivingTurn.create({
      data: {
        associationId: association.id,
        shareId: secondShare.id,
        turnNumber: 2,
        scheduledDate: daysFromNow(28),
        ownerReserved: false,
      },
    });

    return {
      associationId: association.id,
      firstUser,
      secondUser,
      firstShareNumber: 1,
      secondShareNumber: 2,
      firstTurnId: firstTurn.id,
    };
  }

  function daysFromNow(offset: number): Date {
    const now = new Date();

    return new Date(
      Date.UTC(
        now.getUTCFullYear(),
        now.getUTCMonth(),
        now.getUTCDate() + offset,
      ),
    );
  }
});
