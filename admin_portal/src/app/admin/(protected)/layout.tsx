import type { ReactNode } from "react";
import { cookies } from "next/headers";

import { AdminShell } from "@/components/admin/admin-shell";
import { requireAdminSession } from "@/lib/auth/admin-session.server";
import { ADMIN_SIDEBAR_COOKIE } from "@/lib/navigation/admin-sidebar";

type ProtectedAdminLayoutProps = {
  children: ReactNode;
};

export default async function ProtectedAdminLayout({
  children,
}: ProtectedAdminLayoutProps) {
  const session = await requireAdminSession();
  const cookieStore = await cookies();
  const sidebarCollapsed =
    cookieStore.get(ADMIN_SIDEBAR_COOKIE)?.value === "collapsed";

  return (
    <AdminShell
      displayName={session.displayName}
      initialSidebarCollapsed={sidebarCollapsed}
    >
      {children}
    </AdminShell>
  );
}
