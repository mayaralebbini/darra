export type BackendUserRole = "USER" | "ADMIN";
export type BackendUserStatus = "ACTIVE" | "INACTIVE";

export type BackendAuthTokens = {
  accessToken: string;
  refreshToken: string;
};

export type BackendLoginData = {
  user: {
    id: string;
    fullName: string;
    username: string;
    mobileNumber: string;
    email: string;
    role: BackendUserRole;
    status: BackendUserStatus;
  };
  requiresTermsAcceptance: boolean;
  termsVersion: string;
  tokens: BackendAuthTokens;
};

export type BackendProfileData = {
  userId: string;
  fullName: string;
  username: string;
  summary: {
    jam3eteCount: number;
    rentalContractsCount: number;
    walletBalance: number;
    currencyCode: string;
  };
  permissions: {
    canEditProfile: boolean;
    canManageMockCard: boolean;
    canOpenSettings: boolean;
  };
};

export type BackendRefreshData = {
  tokens: BackendAuthTokens;
};

export type AdminLoginRequest = {
  identifier: string;
  password: string;
};

export type AdminLoginResult =
  | {
      success: true;
      redirectTo: "/admin";
    }
  | {
      success: false;
      code:
        | "INVALID_ADMIN_CREDENTIALS"
        | "ADMIN_ROLE_REQUIRED"
        | "ADMIN_ACCOUNT_INACTIVE"
        | "ADMIN_LOGIN_UNAVAILABLE"
        | "INVALID_ADMIN_LOGIN";
      message: string;
    };
