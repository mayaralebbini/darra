export const ADMIN_ROUTES = {
  login: "/admin/login",
  dashboard: "/admin",
  users: "/admin/users",
  associations: "/admin/associations",
  rentals: "/admin/rentals",
  transactions: "/admin/transactions",

  userDetails(userId: string): string {
    return `/admin/users/${encodeURIComponent(userId)}`;
  },

  associationDetails(associationId: string): string {
    return `/admin/associations/${encodeURIComponent(associationId)}`;
  },

  rentalDetails(contractId: string): string {
    return `/admin/rentals/${encodeURIComponent(contractId)}`;
  },
} as const;

export type AdminTopLevelRoute =
  | typeof ADMIN_ROUTES.dashboard
  | typeof ADMIN_ROUTES.users
  | typeof ADMIN_ROUTES.associations
  | typeof ADMIN_ROUTES.rentals
  | typeof ADMIN_ROUTES.transactions;
