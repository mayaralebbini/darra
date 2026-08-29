export const ADMIN_ROUTES = {
  login: "/admin/login",
  dashboard: "/admin",
  users: "/admin/users",
  associations: "/admin/associations",
  transactions: "/admin/transactions",

  userDetails(userId: string): string {
    return `/admin/users/${encodeURIComponent(userId)}`;
  },

  associationDetails(associationId: string): string {
    return `/admin/associations/${encodeURIComponent(associationId)}`;
  },
} as const;

export type AdminTopLevelRoute =
  | typeof ADMIN_ROUTES.dashboard
  | typeof ADMIN_ROUTES.users
  | typeof ADMIN_ROUTES.associations
  | typeof ADMIN_ROUTES.transactions;
