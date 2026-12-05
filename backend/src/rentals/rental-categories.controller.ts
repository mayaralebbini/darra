import { Controller, Get, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { rentalCategoriesView } from './rental-category.registry';

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals')
export class RentalCategoriesController {
  @Get('categories')
  @ApiOperation({
    summary:
      'Load the backend-authoritative rental categories, subtypes, pricing units and attribute rules',
  })
  @SuccessResponse(
    'RENTAL_CATEGORIES_LOADED',
    'Rental categories loaded successfully.',
  )
  getCategories() {
    return rentalCategoriesView();
  }
}
