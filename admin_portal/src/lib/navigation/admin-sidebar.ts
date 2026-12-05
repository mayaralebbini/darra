// The desktop sidebar's open/closed choice is kept in a cookie so the
// server renders the same width the admin left it at (no layout flash).
export const ADMIN_SIDEBAR_COOKIE = "darra_admin_sidebar";

export function persistAdminSidebarCollapsed(collapsed: boolean): void {
  const oneYear = 60 * 60 * 24 * 365;

  document.cookie = `${ADMIN_SIDEBAR_COOKIE}=${
    collapsed ? "collapsed" : "expanded"
  }; path=/admin; max-age=${oneYear}; samesite=lax`;
}
