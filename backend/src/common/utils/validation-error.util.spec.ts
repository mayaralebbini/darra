import { ValidationError } from 'class-validator';

import { flattenValidationErrors } from './validation-error.util';

describe('flattenValidationErrors', () => {
  it('should convert validation constraints into API error details', () => {
    const validationError = new ValidationError();

    validationError.property = 'email';
    validationError.constraints = {
      isEmail: 'email must be an email',
    };
    validationError.children = [];

    expect(flattenValidationErrors([validationError])).toEqual([
      {
        field: 'email',
        message: 'email must be an email',
      },
    ]);
  });

  it('should preserve nested field paths', () => {
    const parent = new ValidationError();
    parent.property = 'profile';
    parent.constraints = undefined;

    const child = new ValidationError();
    child.property = 'username';
    child.constraints = {
      isNotEmpty: 'username should not be empty',
    };
    child.children = [];

    parent.children = [child];

    expect(flattenValidationErrors([parent])).toEqual([
      {
        field: 'profile.username',
        message: 'username should not be empty',
      },
    ]);
  });
});
