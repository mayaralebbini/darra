import { createHash } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  CreateRentalTerminationRequestDto,
  RejectRentalTerminationRequestDto,
} from './dto/rental-termination.dto';
import {
  CreateRentalTerminationRequestResult,
  RentalTerminationDecisionResult,
  RentalTerminationRepository,
} from './rental-termination.repository';

const RENTAL_TERMINATION_IDEMPOTENCY_SCOPE =
  'rentals.contract-termination-request.create';

/*
 * Infrastructure retention only.
 *
 * This is not a termination-request expiry rule and must never be
 * interpreted as an automatic termination timeout.
 */
const IDEMPOTENCY_RECORD_TTL_MS = 24 * 60 * 60 * 1000;

type RentalTerminationReadRecord = NonNullable<
  Awaited<
    ReturnType<RentalTerminationRepository['findTerminationRequestForContract']>
  >
>;

type RentalTerminationReadRequest =
  RentalTerminationReadRecord['terminationRequests'][number];

type RentalPartyRoleValue = 'LANDLORD' | 'TENANT';

@Injectable()
export class RentalTerminationService {
  constructor(private readonly repository: RentalTerminationRepository) {}

  async createTerminationRequest(
    contractId: string,
    actorUserId: string,
    dto: CreateRentalTerminationRequestDto,
    idempotencyKey: string | undefined,
  ) {
    const reason = this.requireReason(dto.reason);

    const normalizedIdempotencyKey = this.requireIdempotencyKey(idempotencyKey);

    const requestHash = this.hash(
      JSON.stringify({
        contractId,
        reason,
      }),
    );

    const idempotencyKeyHash = this.hash(normalizedIdempotencyKey);

    const result = await this.repository.createIdempotently({
      contractId,
      actorUserId,
      reason,

      idempotencyScope: RENTAL_TERMINATION_IDEMPOTENCY_SCOPE,

      idempotencyKeyHash,
      requestHash,

      idempotencyExpiresAt: new Date(Date.now() + IDEMPOTENCY_RECORD_TTL_MS),
    });

    return this.resolveCreateResult(result);
  }

  async getTerminationRequest(contractId: string, actorUserId: string) {
    const record =
      await this.repository.findTerminationRequestForContract(contractId);

    if (record === null) {
      throw this.terminationRequestNotFound();
    }

    this.validateContractRelationship(record);

    this.resolveRole(record, actorUserId);

    const request = record.terminationRequests[0];

    if (request === undefined) {
      throw this.terminationRequestNotFound();
    }

    this.validateTerminationRequestIntegrity(record, request);

    const currentUserIsRequester = request.requesterUserId === actorUserId;

    const canDecide =
      request.status === 'PENDING' &&
      record.status === 'TERMINATION_REQUESTED' &&
      !currentUserIsRequester;

    const decision =
      request.status === 'PENDING'
        ? null
        : {
            status: request.status,
            decidedAt: request.decidedAt!.toISOString(),
            effectiveAt:
              request.effectiveAt === null
                ? null
                : request.effectiveAt.toISOString(),
            note:
              request.decisionNote === null
                ? null
                : request.decisionNote.trim(),
          };

    return {
      requestId: request.id,
      contractId: record.id,
      status: request.status,

      requester: {
        userId: request.requester.id,
        role: request.requesterRole,
        fullName: request.requester.fullName.trim(),
      },

      reason: request.reason.trim(),
      requestedAt: request.requestedAt.toISOString(),

      permissions: {
        canApprove: canDecide,
        canReject: canDecide,
      },

      decision,
    };
  }

  async approveTermination(requestId: string, actorUserId: string) {
    const result = await this.repository.decide({
      requestId,
      actorUserId,
      decision: 'APPROVE',
      decisionNote: null,
    });

    return this.resolveDecisionResult(result);
  }

  async rejectTermination(
    requestId: string,
    actorUserId: string,
    dto: RejectRentalTerminationRequestDto,
  ) {
    const decisionNote = this.normalizeOptionalNote(dto.note);

    const result = await this.repository.decide({
      requestId,
      actorUserId,
      decision: 'REJECT',
      decisionNote,
    });

    return this.resolveDecisionResult(result);
  }

  private resolveCreateResult(result: CreateRentalTerminationRequestResult) {
    switch (result.kind) {
      case 'CREATED':
      case 'REPLAY':
        return result.data;

      case 'IDEMPOTENCY_CONFLICT':
        throw new ConflictException({
          code: 'IDEMPOTENCY_CONFLICT',
          message:
            'This Idempotency-Key was already used for a different request.',
          errors: [],
        });

      case 'IDEMPOTENCY_IN_PROGRESS':
        throw new ConflictException({
          code: 'IDEMPOTENCY_IN_PROGRESS',
          message:
            'A request with this Idempotency-Key is already being processed.',
          errors: [],
        });

      case 'CONTRACT_NOT_FOUND':
        throw this.contractNotFound();

      case 'FORBIDDEN':
        throw this.terminationRequestForbidden();

      case 'ALREADY_PENDING':
        throw new ConflictException({
          code: 'RENTAL_TERMINATION_ALREADY_PENDING',
          message: 'A termination request is already pending.',
          errors: [],
        });

      case 'STATE_CONFLICT':
        throw this.stateConflict();

      case 'UNAVAILABLE':
        throw this.terminationRequestUnavailable();
    }
  }

  private resolveDecisionResult(result: RentalTerminationDecisionResult) {
    switch (result.kind) {
      case 'APPROVED':
      case 'REJECTED':
        return result.data;

      case 'REQUEST_NOT_FOUND':
        throw this.terminationRequestNotFound();

      case 'FORBIDDEN':
        throw this.terminationDecisionForbidden();

      case 'ALREADY_DECIDED':
        throw new ConflictException({
          code: 'RENTAL_TERMINATION_ALREADY_DECIDED',
          message: 'This termination request has already been decided.',
          errors: [],
        });

      case 'STATE_CONFLICT':
        throw this.stateConflict();

      case 'UNAVAILABLE':
        throw this.terminationDecisionUnavailable();
    }
  }

  private validateContractRelationship(
    record: RentalTerminationReadRecord,
  ): void {
    if (
      record.landlord.id !== record.landlordId ||
      record.landlord.fullName.trim().length === 0
    ) {
      throw this.terminationRequestUnavailable();
    }

    if (record.tenantId === null) {
      if (record.tenant !== null) {
        throw this.terminationRequestUnavailable();
      }

      return;
    }

    if (
      record.tenant === null ||
      record.tenant.id !== record.tenantId ||
      record.tenant.fullName.trim().length === 0
    ) {
      throw this.terminationRequestUnavailable();
    }
  }

  private validateTerminationRequestIntegrity(
    record: RentalTerminationReadRecord,
    request: RentalTerminationReadRequest,
  ): void {
    if (
      request.contractId !== record.id ||
      request.requester.id !== request.requesterUserId ||
      request.requester.fullName.trim().length === 0 ||
      request.reason.trim().length === 0 ||
      !Number.isFinite(request.requestedAt.getTime())
    ) {
      throw this.terminationRequestUnavailable();
    }

    const expectedRequesterRole =
      request.requesterUserId === record.landlordId
        ? 'LANDLORD'
        : request.requesterUserId === record.tenantId
          ? 'TENANT'
          : null;

    if (
      expectedRequesterRole === null ||
      request.requesterRole !== expectedRequesterRole
    ) {
      throw this.terminationRequestUnavailable();
    }

    if (request.status === 'PENDING') {
      if (
        record.status !== 'TERMINATION_REQUESTED' ||
        record.tenantId === null ||
        request.decisionByUserId !== null ||
        request.decisionNote !== null ||
        request.decidedAt !== null ||
        request.effectiveAt !== null
      ) {
        throw this.terminationRequestUnavailable();
      }

      return;
    }

    if (
      request.decisionByUserId === null ||
      request.decisionByUserId === request.requesterUserId ||
      request.decidedAt === null ||
      !Number.isFinite(request.decidedAt.getTime()) ||
      request.decidedAt.getTime() < request.requestedAt.getTime()
    ) {
      throw this.terminationRequestUnavailable();
    }

    const expectedDecisionUserId =
      request.requesterRole === 'LANDLORD'
        ? record.tenantId
        : record.landlordId;

    if (
      expectedDecisionUserId === null ||
      request.decisionByUserId !== expectedDecisionUserId
    ) {
      throw this.terminationRequestUnavailable();
    }

    if (request.status === 'APPROVED') {
      if (
        record.status !== 'TERMINATED' ||
        request.decisionNote !== null ||
        request.effectiveAt === null ||
        !Number.isFinite(request.effectiveAt.getTime()) ||
        request.effectiveAt.getTime() < request.requestedAt.getTime() ||
        request.effectiveAt.getTime() !== request.decidedAt.getTime()
      ) {
        throw this.terminationRequestUnavailable();
      }

      return;
    }

    if (request.status === 'REJECTED') {
      if (
        record.status !== 'TERMINATION_REJECTED' ||
        request.effectiveAt !== null ||
        (request.decisionNote !== null &&
          request.decisionNote.trim().length === 0)
      ) {
        throw this.terminationRequestUnavailable();
      }

      return;
    }

    throw this.terminationRequestUnavailable();
  }

  private resolveRole(
    record: {
      landlordId: string;
      tenantId: string | null;
    },
    actorUserId: string,
  ): RentalPartyRoleValue {
    if (record.landlordId === actorUserId) {
      return 'LANDLORD';
    }

    if (record.tenantId === actorUserId) {
      return 'TENANT';
    }

    throw this.terminationRequestForbidden();
  }

  private requireReason(value: unknown): string {
    if (typeof value !== 'string') {
      throw this.invalidReason();
    }

    const normalized = value.trim();

    if (normalized.length === 0) {
      throw this.invalidReason();
    }

    return normalized;
  }

  private normalizeOptionalNote(value: unknown): string | null {
    if (value === undefined || value === null) {
      return null;
    }

    if (typeof value !== 'string') {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_TERMINATION_DECISION',
        message: 'Review the information and try again.',
        errors: [],
      });
    }

    const normalized = value.trim();

    return normalized.length === 0 ? null : normalized;
  }

  private requireIdempotencyKey(value: string | undefined): string {
    if (typeof value !== 'string') {
      throw this.idempotencyKeyRequired();
    }

    const normalized = value.trim();

    if (normalized.length === 0) {
      throw this.idempotencyKeyRequired();
    }

    return normalized;
  }

  private hash(value: string): string {
    return createHash('sha256').update(value, 'utf8').digest('hex');
  }

  private invalidReason(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_TERMINATION_REQUEST',
      message: 'Enter a reason for the termination request.',
      errors: [],
    });
  }

  private idempotencyKeyRequired(): BadRequestException {
    return new BadRequestException({
      code: 'IDEMPOTENCY_KEY_REQUIRED',
      message: 'A valid Idempotency-Key header is required.',
      errors: [],
    });
  }

  private contractNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'RENTAL_CONTRACT_NOT_FOUND',
      message: 'Rental contract not found.',
      errors: [],
    });
  }

  private terminationRequestNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'RENTAL_TERMINATION_REQUEST_NOT_FOUND',
      message: 'Rental termination request not found.',
      errors: [],
    });
  }

  private terminationRequestForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'RENTAL_TERMINATION_REQUEST_FORBIDDEN',
      message: 'You do not have permission to access this termination request.',
      errors: [],
    });
  }

  private terminationRequestUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_TERMINATION_REQUEST_UNAVAILABLE',
      message: 'The rental termination request is temporarily unavailable.',
      errors: [],
    });
  }

  private terminationDecisionForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'RENTAL_TERMINATION_DECISION_FORBIDDEN',
      message: 'You do not have permission to decide this termination request.',
      errors: [],
    });
  }

  private terminationDecisionUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_TERMINATION_DECISION_UNAVAILABLE',
      message:
        'The rental termination decision service is temporarily unavailable.',
      errors: [],
    });
  }

  private stateConflict(): ConflictException {
    return new ConflictException({
      code: 'RENTAL_TERMINATION_STATE_CONFLICT',
      message:
        'The rental contract or termination request state has changed. Refresh and try again.',
      errors: [],
    });
  }
}
