import { plainToInstance } from 'class-transformer';
import { validateSync } from 'class-validator';

import { AcceptTermsDto } from './accept-terms.dto';
import { ForgotPasswordDto } from './forgot-password.dto';
import { ResetPasswordDto } from './reset-password.dto';

describe('Batch 4 request validation', () => {
  it('trims identifiers and terms versions without coercing non-strings', () => {
    const terms = plainToInstance(AcceptTermsDto, { termsVersion: ' 1.0 ' });
    const forgot = plainToInstance(ForgotPasswordDto, {
      identifier: ' user@example.test ',
    });

    expect(terms.termsVersion).toBe('1.0');
    expect(forgot.identifier).toBe('user@example.test');
    expect(validateSync(terms)).toEqual([]);
    expect(validateSync(forgot)).toEqual([]);

    expect(
      validateSync(plainToInstance(AcceptTermsDto, { termsVersion: 1 })),
    ).not.toEqual([]);
    expect(
      validateSync(
        plainToInstance(ForgotPasswordDto, { identifier: 12345678 }),
      ),
    ).not.toEqual([]);
  });

  it.each(['', '   ', 'x'.repeat(255)])(
    'rejects an invalid identifier %p',
    (identifier) => {
      expect(
        validateSync(plainToInstance(ForgotPasswordDto, { identifier })),
      ).not.toEqual([]);
    },
  );

  it.each<unknown>([
    undefined,
    null,
    12345678,
    'Short1',
    'LettersOnly',
    '12345678',
    'a'.repeat(72) + '1',
  ])('rejects an invalid new password %p', (newPassword) => {
    const dto = plainToInstance(ResetPasswordDto, {
      recoveryContext: 'synthetic-context',
      newPassword,
      confirmPassword: 'ValidPassword123',
    });

    expect(validateSync(dto).map((error) => error.property)).toContain(
      'newPassword',
    );
  });

  it.each(['Abcdefg1', 'a'.repeat(71) + '1', ' SpacedPassword123 '])(
    'accepts a supported password without trimming it',
    (newPassword) => {
      const dto = plainToInstance(ResetPasswordDto, {
        recoveryContext: 'synthetic-context',
        newPassword,
        confirmPassword: newPassword,
      });

      expect(validateSync(dto)).toEqual([]);
      expect(dto.newPassword).toBe(newPassword);
    },
  );

  it.each<unknown>([undefined, null, 123, ''])(
    'requires a non-empty string recovery context',
    (recoveryContext) => {
      const dto = plainToInstance(ResetPasswordDto, {
        recoveryContext,
        newPassword: 'ValidPassword123',
        confirmPassword: 'ValidPassword123',
      });

      expect(validateSync(dto).map((error) => error.property)).toContain(
        'recoveryContext',
      );
    },
  );
});
