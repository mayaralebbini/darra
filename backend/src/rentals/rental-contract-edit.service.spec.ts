import {
  ConflictException,
  ForbiddenException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { RentalContractCalculatorService } from './rental-contract-calculator.service';
import { RentalContractEditRepository } from './rental-contract-edit.repository';
import { RentalContractEditService } from './rental-contract-edit.service';

describe('RentalContractEditService', () => {
  let service: RentalContractEditService;

  let repository: {
    findContractForEdit: jest.Mock;
  };

  beforeEach(() => {
    repository = {
      findContractForEdit: jest.fn(),
    };

    service = new RentalContractEditService(
      repository as unknown as RentalContractEditRepository,
      new RentalContractCalculatorService(),
    );
  });

  function decimal(value: string) {
    return {
      toString: () => value,
    };
  }

  function date(value: string) {
    return new Date(`${value}T00:00:00.000Z`);
  }

  function record(overrides: Record<string, unknown> = {}) {
    return {
      id: '123e4567-e89b-42d3-a456-426614174000',
      displayId: 'RNT-1001',
      landlordId: 'landlord-1',
      status: 'RETURNED_WITH_NOTES',

      revisions: [
        {
          revisionNumber: 2,
          contractName: 'Apartment 12 Rental',
          startDate: date('2026-09-01'),
          endDate: date('2027-08-31'),

          monthlyRent: decimal('450.00'),
          paymentFrequencyMonths: 1,
          scheduledPaymentAmount: decimal('450.00'),

          pricingUnit: 'MONTH',

          unitPrice: decimal('450.00'),

          billingEveryUnits: 1,

          securityDepositAmount: decimal('0.00'),

          description: 'Training rental contract.',
          terms: 'Simulated rental terms.',
          notes: 'Landlord contract notes.',

          upfrontReceived: true,
          upfrontAmount: decimal('900.00'),
          upfrontFullMonthsCovered: 2,
          upfrontRemainderAmount: decimal('0.00'),
          firstDeductionDate: date('2026-11-01'),

          property: {
            name: 'Al Yasmeen Apartment',
            type: 'APARTMENT',
            category: 'RESIDENTIAL',
            subtype: 'APARTMENT',
            attributes: {},
            governorate: 'Amman',
            cityArea: 'Khalda',
            detailedAddress: 'Training address only',
            buildingNumber: '12',
            floorNumber: '3',
            unitNumber: '12',
            rooms: 3,
            bathrooms: 2,
            approximateAreaSqM: decimal('130.00'),
            furnished: false,
            description: 'Synthetic property used for the training project.',
          },

          tenantReview: {
            tenantId: 'tenant-1',
            status: 'RETURNED_WITH_NOTES',
            notes: 'Please correct the property floor information.',
            decidedAt: new Date('2026-08-10T12:10:00.000Z'),
          },
        },
      ],

      ...overrides,
    };
  }

  it('returns the latest authoritative editable revision', async () => {
    repository.findContractForEdit.mockResolvedValue(record());

    await expect(
      service.getEditData('123e4567-e89b-42d3-a456-426614174000', 'landlord-1'),
    ).resolves.toEqual({
      contractId: '123e4567-e89b-42d3-a456-426614174000',
      displayId: 'RNT-1001',
      status: 'RETURNED_WITH_NOTES',
      revisionNumber: 2,

      contract: {
        contractName: 'Apartment 12 Rental',
        startDate: '2026-09-01',
        endDate: '2027-08-31',
        monthlyRent: 450,
        paymentFrequencyMonths: 1,
        category: 'RESIDENTIAL',
        subtype: 'APARTMENT',
        pricingUnit: 'MONTH',
        unitPrice: 450,
        billingEveryUnits: 1,
        securityDepositAmount: 0,
        description: 'Training rental contract.',
        terms: 'Simulated rental terms.',
        notes: 'Landlord contract notes.',
        upfront: {
          received: true,
          amount: 900,
        },
      },

      property: {
        name: 'Al Yasmeen Apartment',
        type: 'APARTMENT',
        category: 'RESIDENTIAL',
        subtype: 'APARTMENT',
        attributes: {},
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Training address only',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
        description: 'Synthetic property used for the training project.',
      },

      calculatedPreview: {
        scheduledPaymentAmount: 450,
        fullMonthsCovered: 2,
        remainderAmount: 0,
      },

      attachments: [],
      stagedAttachments: [],

      latestTenantReturn: {
        revisionNumber: 2,
        notes: 'Please correct the property floor information.',
        returnedAt: '2026-08-10T12:10:00.000Z',
      },

      permissions: {
        canEdit: true,
      },
    });
  });

  it('does not copy tenant return notes into landlord notes', async () => {
    repository.findContractForEdit.mockResolvedValue(record());

    const result = await service.getEditData(
      '123e4567-e89b-42d3-a456-426614174000',
      'landlord-1',
    );

    expect(result.contract.notes).toBe('Landlord contract notes.');

    expect(result.latestTenantReturn.notes).toBe(
      'Please correct the property floor information.',
    );

    expect(result.contract.notes).not.toBe(result.latestTenantReturn.notes);
  });

  it('returns 404 for an unknown contract', async () => {
    repository.findContractForEdit.mockResolvedValue(null);

    await expect(
      service.getEditData('123e4567-e89b-42d3-a456-426614174000', 'landlord-1'),
    ).rejects.toBeInstanceOf(NotFoundException);
  });

  it('blocks edit loading for a non-landlord', async () => {
    repository.findContractForEdit.mockResolvedValue(record());

    await expect(
      service.getEditData('123e4567-e89b-42d3-a456-426614174000', 'tenant-1'),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('blocks edit loading outside RETURNED_WITH_NOTES', async () => {
    repository.findContractForEdit.mockResolvedValue(
      record({
        status: 'WAITING_FOR_TENANT_REVIEW',
      }),
    );

    await expect(
      service.getEditData('123e4567-e89b-42d3-a456-426614174000', 'landlord-1'),
    ).rejects.toBeInstanceOf(ConflictException);
  });

  it('rejects inconsistent persisted calculated values', async () => {
    const inconsistent = record();

    inconsistent.revisions[0].scheduledPaymentAmount = decimal('999.00');

    repository.findContractForEdit.mockResolvedValue(inconsistent);

    await expect(
      service.getEditData('123e4567-e89b-42d3-a456-426614174000', 'landlord-1'),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('rejects a returned contract without tenant return context', async () => {
    const inconsistent = record();

    inconsistent.revisions[0].tenantReview = null as never;

    repository.findContractForEdit.mockResolvedValue(inconsistent);

    await expect(
      service.getEditData('123e4567-e89b-42d3-a456-426614174000', 'landlord-1'),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('maps repository failures to edit unavailable', async () => {
    repository.findContractForEdit.mockRejectedValue(
      new Error('Synthetic database failure'),
    );

    await expect(
      service.getEditData('123e4567-e89b-42d3-a456-426614174000', 'landlord-1'),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });
});
