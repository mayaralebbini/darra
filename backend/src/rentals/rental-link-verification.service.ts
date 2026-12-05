import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  RentalLinkVerificationRecord,
  RentalLinkVerificationRepository,
  RentalTenantVerificationRejectedData,
  RentalTenantVerifiedData,
} from './rental-link-verification.repository';

export interface RentalLinkVerificationView {
  requestId: string;
  contractId: string;
  contractDisplayId: string;
  contractName: string;
  propertyName: string;
  /** Rental category code (RESIDENTIAL for pre-category contracts). */
  category: string;
  /** Canonical asset subtype code, when known. */
  subtype: string | null;

  requester: {
    userId: string;
    username: string;
    fullName: string;
    initials: string;
  };

  status: 'PENDING' | 'APPROVED' | 'REJECTED';
  requestedAt: string;

  permissions: {
    canApprove: boolean;
    canReject: boolean;
  };
}

@Injectable()
export class RentalLinkVerificationService {
  constructor(private readonly repository: RentalLinkVerificationRepository) {}

  async getRequest(
    actorUserId: string,
    requestId: string,
  ): Promise<RentalLinkVerificationView> {
    let record: RentalLinkVerificationRecord | null;

    try {
      record = await this.repository.findVerificationRequest(requestId);
    } catch {
      throw this.readUnavailableException();
    }

    if (!record) {
      throw this.notFoundException();
    }

    /*
     * Do not expose even privacy-safe requester/contract context until
     * object-level authorization has been established.
     */
    if (record.contract.landlordId !== actorUserId) {
      throw new ForbiddenException({
        code: 'RENTAL_LINK_REQUEST_FORBIDDEN',
        message: 'You do not have access to this tenant verification request.',
        errors: [],
      });
    }

    this.validateReadRecord(record, requestId);

    const revision = record.contract.latestRevision;

    if (!revision || revision.propertyName === null) {
      throw this.readUnavailableException();
    }

    const canDecide =
      record.status === 'PENDING' &&
      record.contract.status === 'WAITING_FOR_TENANT_VERIFICATION' &&
      record.contract.tenantId === null &&
      record.contractCode.available &&
      record.contractCode.contractId === record.contract.id &&
      record.requester.userId !== record.contract.landlordId;

    return {
      requestId: record.requestId,
      contractId: record.contract.id,
      contractDisplayId: record.contract.displayId,
      contractName: revision.contractName,
      propertyName: revision.propertyName,
      category: revision.propertyCategory ?? 'RESIDENTIAL',
      subtype: revision.propertySubtype,

      requester: {
        userId: record.requester.userId,
        username: record.requester.username,
        fullName: record.requester.fullName,
        initials: this.initialsFromName(record.requester.fullName),
      },

      status: record.status,
      requestedAt: record.requestedAt.toISOString(),

      permissions: {
        canApprove: canDecide,
        canReject: canDecide,
      },
    };
  }

  async approveRequest(
    actorUserId: string,
    requestId: string,
  ): Promise<RentalTenantVerifiedData> {
    let result;

    try {
      result = await this.repository.approve({
        requestId,
        actorUserId,
      });
    } catch {
      throw this.decisionUnavailableException();
    }

    switch (result.kind) {
      case 'APPROVED':
        return result.data;

      case 'NOT_FOUND':
        throw this.notFoundException();

      case 'FORBIDDEN':
        throw this.decisionForbiddenException();

      case 'ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'RENTAL_LINK_REQUEST_ALREADY_PROCESSED',
          message:
            'This tenant verification request has already been processed.',
          errors: [],
        });

      case 'STATE_CONFLICT':
        throw new ConflictException({
          code: 'RENTAL_LINK_REQUEST_STATE_CONFLICT',
          message:
            'The rental contract state has changed. Reload the verification request.',
          errors: [],
        });
    }
  }

  async rejectRequest(
    actorUserId: string,
    requestId: string,
    rawReason: unknown,
  ): Promise<RentalTenantVerificationRejectedData> {
    const reason = this.normalizeOptionalReason(rawReason);

    let result;

    try {
      result = await this.repository.reject({
        requestId,
        actorUserId,
        reason,
      });
    } catch {
      throw this.decisionUnavailableException();
    }

    switch (result.kind) {
      case 'REJECTED':
        return result.data;

      case 'NOT_FOUND':
        throw this.notFoundException();

      case 'FORBIDDEN':
        throw this.decisionForbiddenException();

      case 'ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'RENTAL_LINK_REQUEST_ALREADY_PROCESSED',
          message:
            'This tenant verification request has already been processed.',
          errors: [],
        });

      case 'STATE_CONFLICT':
        throw new ConflictException({
          code: 'RENTAL_LINK_REQUEST_STATE_CONFLICT',
          message:
            'The rental contract state has changed. Reload the verification request.',
          errors: [],
        });
    }
  }

  private validateReadRecord(
    record: RentalLinkVerificationRecord,
    requestedRequestId: string,
  ): void {
    if (
      record.requestId !== requestedRequestId ||
      !this.isNonEmpty(record.contract.id) ||
      !this.isNonEmpty(record.contract.displayId) ||
      !this.isNonEmpty(record.contract.landlordId) ||
      !this.isNonEmpty(record.requester.userId) ||
      !this.isNonEmpty(record.requester.username) ||
      !this.isNonEmpty(record.requester.fullName) ||
      !this.isNonEmpty(record.contractCode.id) ||
      record.contractCode.contractId !== record.contract.id ||
      !this.isValidRequestStatus(record.status) ||
      Number.isNaN(record.requestedAt.getTime())
    ) {
      throw this.readUnavailableException();
    }

    const revision = record.contract.latestRevision;

    if (
      !revision ||
      revision.revisionNumber < 1 ||
      !Number.isInteger(revision.revisionNumber) ||
      !this.isNonEmpty(revision.id) ||
      !this.isNonEmpty(revision.contractName) ||
      revision.propertyName === null ||
      !this.isNonEmpty(revision.propertyName)
    ) {
      throw this.readUnavailableException();
    }
  }

  private normalizeOptionalReason(reason: unknown): string | null {
    if (reason === undefined || reason === null) {
      return null;
    }

    if (typeof reason !== 'string') {
      throw new BadRequestException({
        code: 'VALIDATION_FAILED',
        message: 'One or more fields are invalid.',
        errors: [
          {
            field: 'reason',
            message: 'Reason must be text when provided.',
          },
        ],
      });
    }

    const normalized = reason.trim();

    return normalized.length === 0 ? null : normalized;
  }

  private initialsFromName(fullName: string): string {
    const parts = fullName
      .trim()
      .split(/\s+/)
      .filter((part) => part.length > 0);

    if (parts.length === 0) {
      throw this.readUnavailableException();
    }

    if (parts.length === 1) {
      return parts[0].slice(0, 2).toUpperCase();
    }

    return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
  }

  private isNonEmpty(value: string): boolean {
    return value.trim().length > 0;
  }

  private isValidRequestStatus(
    status: string,
  ): status is 'PENDING' | 'APPROVED' | 'REJECTED' {
    return (
      status === 'PENDING' || status === 'APPROVED' || status === 'REJECTED'
    );
  }

  private notFoundException(): NotFoundException {
    return new NotFoundException({
      code: 'RENTAL_LINK_REQUEST_NOT_FOUND',
      message: 'Tenant verification request not found.',
      errors: [],
    });
  }

  private decisionForbiddenException(): ForbiddenException {
    return new ForbiddenException({
      code: 'RENTAL_LINK_REQUEST_DECISION_FORBIDDEN',
      message: 'You cannot decide this tenant verification request.',
      errors: [],
    });
  }

  private readUnavailableException(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_LINK_REQUEST_UNAVAILABLE',
      message:
        'We could not load this tenant verification request. Please try again.',
      errors: [],
    });
  }

  private decisionUnavailableException(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_LINK_REQUEST_DECISION_UNAVAILABLE',
      message:
        'We could not update this tenant verification request. Please try again.',
      errors: [],
    });
  }
}
