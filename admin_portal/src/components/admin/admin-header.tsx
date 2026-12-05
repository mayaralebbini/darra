"use client";

import { useState } from "react";
import { usePathname, useRouter } from "next/navigation";
import { LoaderCircle, LogOut, Menu } from "lucide-react";

import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type AdminHeaderProps = {
  displayName: string;
  onOpenNavigation: () => void;
};

function getSectionLabel(pathname: string): string {
  if (pathname === ADMIN_ROUTES.dashboard) {
    return "Dashboard";
  }

  if (pathname.startsWith(ADMIN_ROUTES.users)) {
    return "Users";
  }

  if (pathname.startsWith(ADMIN_ROUTES.associations)) {
    return "Associations";
  }

  if (pathname.startsWith(ADMIN_ROUTES.rentals)) {
    return "Rentals";
  }

  if (pathname.startsWith(ADMIN_ROUTES.transactions)) {
    return "Mock Transactions";
  }

  return "Administration";
}

function getInitials(displayName: string): string {
  const initials = displayName
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((part) => part.charAt(0))
    .join("")
    .toUpperCase();

  return initials || "AD";
}

export function AdminHeader({
  displayName,
  onOpenNavigation,
}: AdminHeaderProps) {
  const pathname = usePathname();
  const router = useRouter();
  const [isSigningOut, setIsSigningOut] = useState(false);
  const sectionLabel = getSectionLabel(pathname);

  async function handleLogout() {
    if (isSigningOut) {
      return;
    }

    setIsSigningOut(true);

    try {
      await fetch("/api/admin/session/logout", {
        method: "POST",
        headers: {
          Accept: "application/json",
        },
      });
    } finally {
      router.replace(`${ADMIN_ROUTES.login}?signedOut=1`);
      router.refresh();
    }
  }

  return (
    <header className="sticky top-0 z-30 flex min-h-[84px] items-center justify-between gap-4 border-b border-[#dde2e0] bg-white/95 px-4 backdrop-blur-sm sm:px-6 lg:px-10">
      <div className="flex min-w-0 items-center gap-3">
        <button
          type="button"
          onClick={onOpenNavigation}
          className="flex size-10 shrink-0 items-center justify-center rounded-[9px] border border-[#dde2e0] bg-white text-[#44535a] transition hover:bg-[#f2f4f3] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] lg:hidden"
          aria-label="Open navigation"
        >
          <Menu aria-hidden="true" className="size-[18px] stroke-[1.7]" />
        </button>

        <div className="min-w-0">
          <div className="flex items-center gap-2 text-[11px] text-[#6e7b80]">
            <span className="hidden sm:inline">Administration</span>
            <span
              className="hidden text-[#b0b8bb] sm:inline"
              aria-hidden="true"
            >
              /
            </span>
            <strong className="truncate font-medium text-[#101820]">
              {sectionLabel}
            </strong>
          </div>
          <p className="mt-1 hidden text-[10px] text-[#8a9498] sm:block">
            Operational workspace
          </p>
        </div>
      </div>

      <div className="flex shrink-0 items-center gap-2.5">
        <div className="flex size-9 items-center justify-center rounded-[10px] bg-[#101820] text-[10px] font-medium tracking-wide text-white">
          {getInitials(displayName)}
        </div>

        <div className="hidden min-w-0 sm:grid sm:gap-0.5">
          <strong className="max-w-44 truncate text-xs font-medium text-[#101820]">
            {displayName}
          </strong>
          <small className="text-[9px] text-[#6e7b80]">
            System Administrator
          </small>
        </div>

        <span
          className="mx-0.5 hidden h-7 w-px bg-[#dde2e0] sm:block"
          aria-hidden="true"
        />

        <button
          type="button"
          onClick={handleLogout}
          disabled={isSigningOut}
          className="flex min-h-9 items-center gap-2 rounded-lg px-2.5 text-[11px] font-medium text-[#59676d] transition hover:bg-[#f0f2f1] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:cursor-not-allowed disabled:opacity-50"
          aria-label={isSigningOut ? "Signing out" : "Logout"}
        >
          {isSigningOut ? (
            <LoaderCircle
              aria-hidden="true"
              className="size-4 animate-spin stroke-[1.7]"
            />
          ) : (
            <LogOut aria-hidden="true" className="size-4 stroke-[1.7]" />
          )}
          <span className="hidden sm:inline">
            {isSigningOut ? "Signing out..." : "Logout"}
          </span>
        </button>
      </div>
    </header>
  );
}
