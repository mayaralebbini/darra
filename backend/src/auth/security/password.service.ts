import { BadRequestException, Injectable } from '@nestjs/common';
import { compare, hash } from 'bcryptjs';

const BCRYPT_COST = 12;
const MAX_BCRYPT_PASSWORD_BYTES = 72;

@Injectable()
export class PasswordService {
  async hashPassword(password: string): Promise<string> {
    this.assertPasswordSupported(password);

    return hash(password, BCRYPT_COST);
  }

  async verifyPassword(
    password: string,
    passwordHash: string,
  ): Promise<boolean> {
    if (Buffer.byteLength(password, 'utf8') > MAX_BCRYPT_PASSWORD_BYTES) {
      return false;
    }

    return compare(password, passwordHash);
  }

  private assertPasswordSupported(password: string): void {
    if (Buffer.byteLength(password, 'utf8') > MAX_BCRYPT_PASSWORD_BYTES) {
      throw new BadRequestException({
        code: 'PASSWORD_TOO_LONG',
        message: 'The password is too long.',
        errors: [],
      });
    }
  }
}
