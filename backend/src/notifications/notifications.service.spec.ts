import { randomUUID } from 'node:crypto';

import { NotificationsRepository } from './notifications.repository';
import { NotificationsService } from './notifications.service';

describe('NotificationsService', () => {
  let repository: jest.Mocked<
    Pick<
      NotificationsRepository,
      'listNotifications' | 'markNotificationRead' | 'markAllRead'
    >
  >;

  let service: NotificationsService;

  const userId = randomUUID();
  const notificationId = randomUUID();
  const createdAt = new Date('2026-09-02T09:00:00.000Z');

  beforeEach(() => {
    repository = {
      listNotifications: jest.fn(),
      markNotificationRead: jest.fn(),
      markAllRead: jest.fn(),
    };

    service = new NotificationsService(
      repository as unknown as NotificationsRepository,
    );
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it('returns an authoritative notification page and opaque next cursor', async () => {
    repository.listNotifications.mockResolvedValue({
      items: [
        {
          id: notificationId,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_INVITATION',
          title: 'New Jam3ete Invitation',
          message: 'A synthetic invitation is available.',
          createdAt,
          readAt: null,
          target: {
            type: 'ASSOCIATION_INVITATIONS',
            associationId: null,
            associationJoinRequestId: null,
            rentalContractId: null,
            rentalVerificationRequestId: null,
            rentalTerminationRequestId: null,
            paymentId: null,
            transactionId: null,
            available: true,
          },
        },
      ],
      unreadCount: 4,
      hasMore: true,
    });

    const result = await service.listNotifications(userId, {
      limit: '20',
    });

    expect(result).toMatchObject({
      unreadCount: 4,
      hasMore: true,
      notifications: [
        {
          notificationId,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_INVITATION',
          title: 'New Jam3ete Invitation',
          message: 'A synthetic invitation is available.',
          createdAt: '2026-09-02T09:00:00.000Z',
          readAt: null,
          target: {
            type: 'ASSOCIATION_INVITATIONS',
            available: true,
          },
        },
      ],
    });

    expect(result.nextCursor).toEqual(expect.any(String));

    repository.listNotifications.mockResolvedValue({
      items: [],
      unreadCount: 4,
      hasMore: false,
    });

    await service.listNotifications(userId, {
      limit: '20',
      cursor: result.nextCursor!,
    });

    expect(repository.listNotifications).toHaveBeenLastCalledWith({
      userId,
      module: undefined,
      limit: 20,
      cursor: {
        createdAt,
        id: notificationId,
      },
    });
  });

  it('clamps a stored readAt earlier than createdAt instead of failing the page', async () => {
    const skewedId = randomUUID();
    const healthyId = randomUUID();
    const skewedCreatedAt = new Date('2026-12-05T16:04:32.959Z');

    repository.listNotifications.mockResolvedValue({
      items: [
        {
          id: skewedId,
          module: 'WALLET',
          type: 'PAYMENT_DUE',
          title: 'Upcoming rental payment',
          message: 'Your next simulated rental payment is scheduled.',
          createdAt: skewedCreatedAt,
          // Written 3h "early" by a non-UTC database session.
          readAt: new Date('2026-12-05T14:58:19.100Z'),
          target: null,
        },
        {
          id: healthyId,
          module: 'RENTALS',
          type: 'RENTAL_CONTRACT_REVIEW',
          title: 'Rental contract review',
          message: 'A contract is waiting for your review.',
          createdAt,
          readAt: null,
          target: null,
        },
      ],
      unreadCount: 1,
      hasMore: false,
    });

    const result = await service.listNotifications(userId, { limit: '20' });

    expect(result.notifications).toHaveLength(2);
    expect(result.notifications[0]).toMatchObject({
      notificationId: skewedId,
      createdAt: '2026-12-05T16:04:32.959Z',
      readAt: '2026-12-05T16:04:32.959Z',
    });
    expect(result.notifications[1]).toMatchObject({
      notificationId: healthyId,
      readAt: null,
    });
  });

  it('maps association join-request target identities', async () => {
    const associationId = randomUUID();
    const requestId = randomUUID();

    repository.listNotifications.mockResolvedValue({
      items: [
        {
          id: notificationId,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_JOIN_REQUEST',
          title: 'New Jam3ete join request',
          message: 'A synthetic join request is available.',
          createdAt,
          readAt: null,
          target: {
            type: 'ASSOCIATION_JOIN_REQUEST',
            associationId,
            associationJoinRequestId: requestId,
            rentalContractId: null,
            rentalVerificationRequestId: null,
            rentalTerminationRequestId: null,
            paymentId: null,
            transactionId: null,
            available: true,
          },
        },
      ],
      unreadCount: 1,
      hasMore: false,
    });

    await expect(
      service.listNotifications(userId, {
        limit: '20',
      }),
    ).resolves.toMatchObject({
      notifications: [
        {
          type: 'ASSOCIATION_JOIN_REQUEST',
          target: {
            type: 'ASSOCIATION_JOIN_REQUEST',
            available: true,
            associationId,
            requestId,
          },
        },
      ],
    });
  });

  it.each([
    {
      module: 'SYSTEM',
      limit: '20',
    },
    {
      module: 'RENTALS',
      limit: '19',
    },
    {
      limit: '20',
      cursor: 'not-a-cursor',
    },
    {
      limit: '20',
      unexpected: 'value',
    },
  ])('rejects invalid notification queries', async (query) => {
    await expect(
      service.listNotifications(userId, query),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'INVALID_NOTIFICATION_QUERY',
      },
    });

    expect(repository.listNotifications).not.toHaveBeenCalled();
  });

  it('maps inbox infrastructure failure to NOTIFICATIONS_UNAVAILABLE', async () => {
    repository.listNotifications.mockRejectedValue(
      new Error('synthetic failure'),
    );

    await expect(
      service.listNotifications(userId, {
        limit: '20',
      }),
    ).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'NOTIFICATIONS_UNAVAILABLE',
      },
    });
  });

  it('returns backend-authoritative mark-read data', async () => {
    const readAt = new Date('2026-09-02T10:00:00.000Z');

    repository.markNotificationRead.mockResolvedValue({
      kind: 'UPDATED',
      notificationId,
      readAt,
      unreadCount: 2,
    });

    await expect(
      service.markNotificationRead(userId, notificationId),
    ).resolves.toEqual({
      notificationId,
      readAt: readAt.toISOString(),
      unreadCount: 2,
    });
  });

  it('keeps repeated mark-read idempotent', async () => {
    const readAt = new Date('2026-09-02T10:00:00.000Z');

    repository.markNotificationRead.mockResolvedValue({
      kind: 'UNCHANGED',
      notificationId,
      readAt,
      unreadCount: 2,
    });

    await expect(
      service.markNotificationRead(userId, notificationId),
    ).resolves.toEqual({
      notificationId,
      readAt: readAt.toISOString(),
      unreadCount: 2,
    });
  });

  it('rejects structurally invalid notification IDs', async () => {
    await expect(
      service.markNotificationRead(userId, 'invalid-id'),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'INVALID_NOTIFICATION_ID',
      },
    });

    expect(repository.markNotificationRead).not.toHaveBeenCalled();
  });

  it('maps forbidden and missing notification ownership results', async () => {
    repository.markNotificationRead.mockResolvedValueOnce({
      kind: 'FORBIDDEN',
    });

    await expect(
      service.markNotificationRead(userId, notificationId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'NOTIFICATION_READ_FORBIDDEN',
      },
    });

    repository.markNotificationRead.mockResolvedValueOnce({
      kind: 'NOT_FOUND',
    });

    await expect(
      service.markNotificationRead(userId, notificationId),
    ).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'NOTIFICATION_NOT_FOUND',
      },
    });
  });

  it('maps mark-read infrastructure failure to NOTIFICATION_READ_UNAVAILABLE', async () => {
    repository.markNotificationRead.mockRejectedValue(
      new Error('synthetic failure'),
    );

    await expect(
      service.markNotificationRead(userId, notificationId),
    ).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'NOTIFICATION_READ_UNAVAILABLE',
      },
    });
  });

  it('returns authoritative mark-all data', async () => {
    const readAt = new Date('2026-09-02T10:30:00.000Z');

    repository.markAllRead.mockResolvedValue({
      readAt,
      unreadCount: 0,
    });

    await expect(service.markAllRead(userId)).resolves.toEqual({
      readAt: readAt.toISOString(),
      unreadCount: 0,
    });
  });

  it('maps mark-all infrastructure failure to NOTIFICATIONS_READ_ALL_UNAVAILABLE', async () => {
    repository.markAllRead.mockRejectedValue(new Error('synthetic failure'));

    await expect(service.markAllRead(userId)).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'NOTIFICATIONS_READ_ALL_UNAVAILABLE',
      },
    });
  });
});
