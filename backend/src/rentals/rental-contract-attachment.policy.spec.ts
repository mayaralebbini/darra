import {
  resolveAttachmentEditMode,
  toRentalAttachmentViews,
} from './rental-contract-attachment.policy';

describe('resolveAttachmentEditMode', () => {
  it.each([
    ['DRAFT', false, 'DRAFT_REVISION'],
    ['WAITING_FOR_TENANT_VERIFICATION', false, 'DRAFT_REVISION'],
    ['TENANT_VERIFICATION_REJECTED', false, 'DRAFT_REVISION'],
    ['DRAFT', true, 'READ_ONLY'],
    ['WAITING_FOR_TENANT_REVIEW', true, 'LOCKED_FOR_REVIEW'],
    ['RETURNED_WITH_NOTES', true, 'NEXT_REVISION_STAGING'],
    ['APPROVED', true, 'READ_ONLY'],
    ['READY_TO_START', true, 'READ_ONLY'],
    ['ACTIVE', true, 'READ_ONLY'],
    ['EXPIRED', true, 'READ_ONLY'],
    ['TERMINATION_REQUESTED', true, 'READ_ONLY'],
    ['TERMINATED', true, 'READ_ONLY'],
    ['CANCELLED', false, 'READ_ONLY'],
  ])('%s (review=%s) -> %s', (status, hasReview, expected) => {
    expect(resolveAttachmentEditMode(status, hasReview)).toBe(expected);
  });
});

describe('toRentalAttachmentViews', () => {
  it('orders pages and never exposes storage internals', () => {
    const uploadedAt = new Date('2026-11-01T10:00:00.000Z');

    const views = toRentalAttachmentViews(
      [
        {
          id: 'b',
          displayOrder: 2,
          originalFilename: 'p2.jpg',
          mimeType: 'image/jpeg',
          sizeBytes: 10,
          width: 1,
          height: 1,
          uploadedAt,
          storageKey: 'secret/key.jpg',
        } as never,
        {
          id: 'a',
          displayOrder: 1,
          originalFilename: 'p1.jpg',
          mimeType: 'image/jpeg',
          sizeBytes: 10,
          width: 1,
          height: 1,
          uploadedAt,
        },
      ],
      3,
    );

    expect(views.map((view) => [view.attachmentId, view.pageNumber])).toEqual([
      ['a', 1],
      ['b', 2],
    ]);
    expect(JSON.stringify(views)).not.toContain('secret');
    expect(views[0].revisionNumber).toBe(3);
  });

  it('tolerates missing relations', () => {
    expect(toRentalAttachmentViews(undefined, 1)).toEqual([]);
  });
});
