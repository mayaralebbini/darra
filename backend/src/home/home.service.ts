import {
  ForbiddenException,
  Injectable,
  InternalServerErrorException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { HomeRepository } from './home.repository';

@Injectable()
export class HomeService {
  constructor(private readonly repository: HomeRepository) {}

  async getSummary(userId: string) {
    let result: Awaited<ReturnType<HomeRepository['getSummary']>>;

    try {
      result = await this.repository.getSummary(userId);
    } catch {
      throw this.homeSummaryUnavailableException();
    }

    if (result.user === null) {
      throw new NotFoundException({
        code: 'USER_NOT_FOUND',
        message: 'The authenticated user could not be found.',
        errors: [],
      });
    }

    if (result.user.status !== 'ACTIVE') {
      throw new ForbiddenException({
        code: 'HOME_SUMMARY_FORBIDDEN',
        message: 'You are not allowed to access this home summary.',
        errors: [],
      });
    }

    const displayName = result.user.fullName.trim();

    if (
      displayName.length === 0 ||
      !Number.isInteger(result.activeJam3eteCycles) ||
      result.activeJam3eteCycles < 0 ||
      !Number.isInteger(result.rentalPaymentsDue) ||
      result.rentalPaymentsDue < 0 ||
      !Number.isInteger(result.unreadNotifications) ||
      result.unreadNotifications < 0
    ) {
      throw this.homeSummaryServerErrorException();
    }

    return {
      displayName,
      activeJam3eteCycles: result.activeJam3eteCycles,

      // The existing mobile field name is preserved during Phase 10.
      // No arbitrary "soon" time window is introduced.
      // This count is backend-authoritative PaymentStatus.DUE only.
      rentalPaymentsDueSoon: result.rentalPaymentsDue,

      unreadNotifications: result.unreadNotifications,
    };
  }

  private homeSummaryUnavailableException(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'HOME_SUMMARY_UNAVAILABLE',
      message: 'Home summary information is temporarily unavailable.',
      errors: [],
    });
  }

  private homeSummaryServerErrorException(): InternalServerErrorException {
    return new InternalServerErrorException({
      code: 'HOME_SUMMARY_SERVER_ERROR',
      message: 'Home summary information could not be processed.',
      errors: [],
    });
  }
}
