export type AuthenticatedUserRole = 'USER' | 'ADMIN';

export interface AuthenticatedUser {
  id: string;
  role: AuthenticatedUserRole;
  sessionId: string;
}
