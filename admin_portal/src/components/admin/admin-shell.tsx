"use client";

import type { ReactNode } from "react";
import { useState } from "react";

import { AdminHeader } from "@/components/admin/admin-header";
import { AdminSidebar } from "@/components/admin/admin-sidebar";
import { persistAdminSidebarCollapsed } from "@/lib/navigation/admin-sidebar";

type AdminShellProps = {
  displayName: string;
  initialSidebarCollapsed?: boolean;
  children: ReactNode;
};

export function AdminShell({
  displayName,
  initialSidebarCollapsed = false,
  children,
}: AdminShellProps) {
  const [mobileNavigationOpen, setMobileNavigationOpen] = useState(false);
  const [sidebarCollapsed, setSidebarCollapsed] = useState(
    initialSidebarCollapsed,
  );

  function toggleSidebar() {
    setSidebarCollapsed((current) => {
      const next = !current;
      persistAdminSidebarCollapsed(next);
      return next;
    });
  }

  return (
    <div
      className="min-h-dvh bg-[#edf0ef] text-[#34434a]"
      style={{ fontFamily: "var(--font-geist-sans), Arial, sans-serif" }}
    >
      <div className="flex min-h-dvh">
        <AdminSidebar
          mobileOpen={mobileNavigationOpen}
          onMobileOpenChange={setMobileNavigationOpen}
          collapsed={sidebarCollapsed}
          onToggleCollapsed={toggleSidebar}
        />

        <div className="flex min-w-0 flex-1 flex-col">
          <AdminHeader
            displayName={displayName}
            onOpenNavigation={() => setMobileNavigationOpen(true)}
          />

          <main className="min-w-0 flex-1 bg-[#edf0ef] px-5 py-6 sm:px-7 lg:px-8 lg:py-7">
            <div className="mx-auto w-full max-w-[1480px]">{children}</div>
          </main>
        </div>
      </div>
    </div>
  );
}
