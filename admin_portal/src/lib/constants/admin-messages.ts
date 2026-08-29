export const ADMIN_MESSAGES = {
  invalidCredentials: "Invalid administrator credentials.",
  unauthorizedRole:
    "This account is not authorized for the Administration Portal.",
  inactiveAdmin: "This administrator account is inactive.",

  generalLoadError:
    "We could not load this information. Check your connection and try again.",
  dashboardLoadError: "We could not load the administration dashboard.",
  dashboardPartial: "Some dashboard totals are unavailable.",

  offline: "You appear to be offline.",
  sessionExpired: "Your session has expired. Please sign in again.",
  unauthorizedObject: "You do not have access to this item.",
  notFound: "This item could not be found.",

  signedOut: "You have been signed out of the Administration Portal.",
  discardChanges: "Discard unsaved changes?",
  mockFinancialDisclaimer:
    "This is simulated activity. No real money was processed.",
} as const;
