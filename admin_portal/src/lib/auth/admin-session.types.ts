export const ADMIN_ACCESS_TOKEN_COOKIE = "darra_admin_access";
export const ADMIN_REFRESH_TOKEN_COOKIE = "darra_admin_refresh";

export type AdminRole = "ADMIN";

export type AdminSessionSnapshot = {
  adminUserId: string;
  displayName: string;
  role: AdminRole;
};

export type AdminTokenPair = {
  accessToken: string;
  refreshToken: string;
};

export type AdminSessionState =
  | {
      status: "AUTHENTICATED";
      admin: AdminSessionSnapshot;
    }
  | {
      status: "ANONYMOUS";
    }
  | {
      status: "EXPIRED";
    };
