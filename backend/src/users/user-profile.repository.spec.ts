import { PrismaService } from '../database/prisma.service';
import { UserProfileRepository } from './user-profile.repository';

describe('UserProfileRepository', () => {
  let associationMemberCount: jest.Mock;
  let rentalContractCount: jest.Mock;
  let repository: UserProfileRepository;

  beforeEach(() => {
    associationMemberCount = jest.fn();
    rentalContractCount = jest.fn();

    const prisma = {
      associationMember: {
        count: associationMemberCount,
      },
      rentalContract: {
        count: rentalContractCount,
      },
    };

    repository = new UserProfileRepository(prisma as unknown as PrismaService);
  });

  it('counts active Jam3ete memberships and all user rental contracts', async () => {
    associationMemberCount.mockResolvedValue(3);
    rentalContractCount.mockResolvedValue(2);

    await expect(
      repository.getParticipationCounts('11111111-1111-4111-8111-111111111111'),
    ).resolves.toEqual({
      jam3eteCount: 3,
      rentalContractsCount: 2,
    });

    expect(associationMemberCount).toHaveBeenCalledWith({
      where: {
        userId: '11111111-1111-4111-8111-111111111111',
        status: 'ACTIVE',
      },
    });

    expect(rentalContractCount).toHaveBeenCalledWith({
      where: {
        OR: [
          {
            landlordId: '11111111-1111-4111-8111-111111111111',
          },
          {
            tenantId: '11111111-1111-4111-8111-111111111111',
          },
        ],
      },
    });
  });
});
