import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AdminAccessGuard } from './admin-access.guard';
import { AdminTransactionsService } from './admin-transactions.service';
import { AdminTransactionsQueryDto } from './dto/admin-transactions-query.dto';

@ApiTags('Administration')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard, AdminAccessGuard)
@Controller('admin/transactions')
export class AdminTransactionsController {
  constructor(private readonly service: AdminTransactionsService) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'List simulated DARRA wallet transactions for administrator oversight',
  })
  @SuccessResponse(
    'ADMIN_TRANSACTIONS_RETRIEVED',
    'Administration transactions retrieved successfully.',
  )
  listTransactions(@Query() query: AdminTransactionsQueryDto) {
    return this.service.listTransactions(query);
  }
}
