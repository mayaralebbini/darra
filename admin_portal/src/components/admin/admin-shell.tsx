"use client";

import type { ReactNode } from "react";
import { useState } from "react";

import { AdminHeader } from "@/components/admin/admin-header";
import { AdminSidebar } from "@/components/admin/admin-sidebar";

type AdminShellProps = {
  displayName: string;
  children: ReactNode;
};

export function AdminShell({ displayName, children }: AdminShellProps) {
  const [mobileNavigationOpen, setMobileNavigationOpen] = useState(false);

  return (
    <div
      className="min-h-dvh bg-[#edf0ef] text-[#34434a]"
      style={{ fontFamily: "var(--font-geist-sans), Arial, sans-serif" }}
    >
      <div className="flex min-h-dvh">
        <AdminSidebar
          mobileOpen={mobileNavigationOpen}
          onMobileOpenChange={setMobileNavigationOpen}
        />

        <div className="flex min-w-0 flex-1 flex-col">
          <AdminHeader
            displayName={displayName}
            onOpenNavigation={() => setMobileNavigationOpen(true)}
          />

          <main className="min-w-0 flex-1 bg-[#edf0ef] px-5 py-7 sm:px-7 lg:px-10 lg:py-10">
            <div className="mx-auto w-full max-w-[1180px]">{children}</div>
          </main>
        </div>
      </div>
    </div>
  );
}
