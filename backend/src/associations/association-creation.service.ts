import { createHash, randomInt, randomUUID } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  UnprocessableEntityException,
} from '@nestjs/common';

import {
  AssociationCreationRepository,
  InitialReceivingTurnInput,
} from './association-creation.repository';
import { CreateAssociationDto } from './dto/create-association.dto';

const ASSOCIATION_CREATE_SCOPE = 'ASSOCIATIONS_CREATE';

const IDEMPOTENCY_FAR_FUTURE_EXPIRY = new Date('9999-12-31T23:59:59.999Z');

const JOIN_CODE_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

@Injectable()
export class AssociationCreationService {
  constructor(private readonly repository: AssociationCreationRepository) {}

  async createAssociation(
    userId: string,
    idempotencyKey: string | undefined,
    dto: CreateAssociationDto,
  ) {
    const normalizedIdempotencyKey =
      this.validateIdempotencyKey(idempotencyKey);

    const startDate = this.parseAndValidateStartDate(dto.startDate);

    if (dto.ownerReceivingTurn > dto.totalShares) {
      throw new BadRequestException({
        code: 'OWNER_RECEIVING_TURN_OUT_OF_RANGE',
        message: 'Owner receiving turn must be within the Jam3ete share range.',
        errors: [],
      });
    }

    const monetaryValues = this.calculateMonetaryValues(
      dto.monthlyReceivingAmount,
      dto.totalShares,
    );

    const requestHash = this.hash(
      JSON.stringify({
        name: dto.name,
        visibility: dto.visibility,
        monthlyReceivingAmountCents: monetaryValues.monthlyReceivingAmountCents,
        totalShares: dto.totalShares,
        startDate: dto.startDate,
        ownerReceivingTurn: dto.ownerReceivingTurn,
        description: dto.description,
        conditions: dto.conditions,
      }),
    );

    const idempotencyKeyHash = this.hash(normalizedIdempotencyKey);

    const schedule = this.buildInitialSchedule(startDate, dto.totalShares);

    for (let attempt = 0; attempt < 5; attempt += 1) {
      const associationId = randomUUID();

      try {
        const result = await this.repository.createIdempotently({
          userId,

          idempotencyScope: ASSOCIATION_CREATE_SCOPE,

          idempotencyKeyHash,
          requestHash,

          idempotencyExpiresAt: IDEMPOTENCY_FAR_FUTURE_EXPIRY,

          associationId,

          displayId: this.generateDisplayId(),

          ownerMemberId: randomUUID(),
          ownerShareId: randomUUID(),

          name: dto.name,
          visibility: dto.visibility,

          monthlyReceivingAmountDb: monetaryValues.monthlyReceivingAmountDb,

          monthlyReceivingAmountResponse:
            monetaryValues.monthlyReceivingAmountResponse,

          monthlyContributionDb: monetaryValues.monthlyContributionDb,

          monthlyContributionResponse:
            monetaryValues.monthlyContributionResponse,

          totalShares: dto.totalShares,

          startDate,
          startDateResponse: dto.startDate,

          ownerReceivingTurn: dto.ownerReceivingTurn,

          description: dto.description,
          conditions: dto.conditions,

          privateJoinCode:
            dto.visibility === 'PRIVATE' ? this.generateJoinCode() : null,

          schedule,
        });

        switch (result.kind) {
          case 'CREATED':
          case 'REPLAY':
            return result.data;

          case 'IDEMPOTENCY_CONFLICT':
            throw new ConflictException({
              code: 'IDEMPOTENCY_KEY_CONFLICT',
              message:
                'The idempotency key was already used for a different request.',
              errors: [],
            });

          case 'IDEMPOTENCY_IN_PROGRESS':
            throw new ConflictException({
              code: 'IDEMPOTENCY_REQUEST_IN_PROGRESS',
              message:
                'A request with this idempotency key is already being processed.',
              errors: [],
            });

          case 'FORBIDDEN':
            throw new ForbiddenException({
              code: 'ASSOCIATION_CREATION_FORBIDDEN',
              message: 'You are not permitted to create a Jam3ete.',
              errors: [],
            });
        }
      } catch (error: unknown) {
        if (this.isPrismaUniqueConstraintError(error) && attempt < 4) {
          continue;
        }

        throw error;
      }
    }

    throw new ConflictException({
      code: 'ASSOCIATION_CREATION_CONFLICT',
      message:
        'The Jam3ete could not be created because a generated identifier conflicted.',
      errors: [],
    });
  }

  private validateIdempotencyKey(value: string | undefined): string {
    if (typeof value !== 'string' || value.trim().length === 0) {
      throw new BadRequestException({
        code: 'IDEMPOTENCY_KEY_REQUIRED',
        message: 'A valid Idempotency-Key header is required.',
        errors: [],
      });
    }

    return value.trim();
  }

  private parseAndValidateStartDate(value: string): Date {
    const startDate = new Date(`${value}T00:00:00.000Z`);

    if (
      Number.isNaN(startDate.getTime()) ||
      startDate.toISOString().slice(0, 10) !== value
    ) {
      throw new BadRequestException({
        code: 'INVALID_START_DATE',
        message: 'The Jam3ete start date is invalid.',
        errors: [],
      });
    }

    const now = new Date();

    const today = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()),
    );

    if (startDate <= today) {
      throw new BadRequestException({
        code: 'START_DATE_MUST_BE_FUTURE',
        message: 'The Jam3ete start date must be in the future.',
        errors: [],
      });
    }

    return startDate;
  }

  private calculateMonetaryValues(
    monthlyReceivingAmount: number,
    totalShares: number,
  ) {
    const monthlyReceivingAmountCents = Math.round(
      monthlyReceivingAmount * 100,
    );

    const monthlyContributionCents = Math.round(
      monthlyReceivingAmountCents / totalShares,
    );

    if (monthlyContributionCents < 1) {
      throw new UnprocessableEntityException({
        code: 'MONTHLY_CONTRIBUTION_TOO_SMALL',
        message: 'The calculated monthly contribution must be at least 0.01.',
        errors: [],
      });
    }

    const monthlyReceivingAmountResponse = monthlyReceivingAmountCents / 100;

    const monthlyContributionResponse = monthlyContributionCents / 100;

    return {
      monthlyReceivingAmountCents,

      monthlyReceivingAmountDb: monthlyReceivingAmountResponse.toFixed(2),

      monthlyReceivingAmountResponse,

      monthlyContributionDb: monthlyContributionResponse.toFixed(2),

      monthlyContributionResponse,
    };
  }

  private buildInitialSchedule(
    startDate: Date,
    totalShares: number,
  ): InitialReceivingTurnInput[] {
    return Array.from(
      {
        length: totalShares,
      },
      (_, index) => ({
        turnNumber: index + 1,
        scheduledDate: this.addCalendarMonths(startDate, index),
      }),
    );
  }

  private addCalendarMonths(startDate: Date, monthsToAdd: number): Date {
    const targetMonthStart = new Date(
      Date.UTC(
        startDate.getUTCFullYear(),
        startDate.getUTCMonth() + monthsToAdd,
        1,
      ),
    );

    const lastDayOfTargetMonth = new Date(
      Date.UTC(
        targetMonthStart.getUTCFullYear(),
        targetMonthStart.getUTCMonth() + 1,
        0,
      ),
    ).getUTCDate();

    const day = Math.min(startDate.getUTCDate(), lastDayOfTargetMonth);

    return new Date(
      Date.UTC(
        targetMonthStart.getUTCFullYear(),
        targetMonthStart.getUTCMonth(),
        day,
      ),
    );
  }

  private generateDisplayId(): string {
    return `DR-${randomInt(1000, 10_000)}`;
  }

  private generateJoinCode(): string {
    let code = '';

    for (let index = 0; index < 6; index += 1) {
      code += JOIN_CODE_ALPHABET[randomInt(0, JOIN_CODE_ALPHABET.length)];
    }

    return code;
  }

  private hash(value: string): string {
    return createHash('sha256').update(value).digest('hex');
  }

  private isPrismaUniqueConstraintError(error: unknown): boolean {
    if (typeof error !== 'object' || error === null || !('code' in error)) {
      return false;
    }

    return error.code === 'P2002';
  }
}
