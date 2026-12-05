"use client";

import type { CSSProperties } from "react";
import { useEffect } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  ArrowLeftRight,
  Building2,
  LayoutDashboard,
  Network,
  PanelLeftClose,
  PanelLeftOpen,
  Users,
  X,
  type LucideIcon,
} from "lucide-react";

import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type AdminSidebarProps = {
  mobileOpen: boolean;
  onMobileOpenChange: (open: boolean) => void;
  collapsed: boolean;
  onToggleCollapsed: () => void;
};

type NavigationItem = {
  label: string;
  href: string;
  icon: LucideIcon;
};

const navigation: readonly NavigationItem[] = [
  {
    label: "Dashboard",
    href: ADMIN_ROUTES.dashboard,
    icon: LayoutDashboard,
  },
  {
    label: "Users",
    href: ADMIN_ROUTES.users,
    icon: Users,
  },
  {
    label: "Associations",
    href: ADMIN_ROUTES.associations,
    icon: Network,
  },
  {
    label: "Rentals",
    href: ADMIN_ROUTES.rentals,
    icon: Building2,
  },
  {
    label: "Mock Transactions",
    href: ADMIN_ROUTES.transactions,
    icon: ArrowLeftRight,
  },
];

const darraMarkStyle: CSSProperties = {
  WebkitMaskImage: "url('/brand/darra-icon.png')",
  maskImage: "url('/brand/darra-icon.png')",
  WebkitMaskPosition: "center",
  maskPosition: "center",
  WebkitMaskRepeat: "no-repeat",
  maskRepeat: "no-repeat",
  WebkitMaskSize: "contain",
  maskSize: "contain",
};

function isNavigationItemActive(pathname: string, href: string): boolean {
  if (href === ADMIN_ROUTES.dashboard) {
    return pathname === href;
  }

  return pathname === href || pathname.startsWith(`${href}/`);
}

type SidebarContentProps = {
  pathname: string;
  showCloseButton?: boolean;
  collapsed?: boolean;
  onToggleCollapsed?: () => void;
  onNavigate?: () => void;
  onClose?: () => void;
};

function SidebarContent({
  pathname,
  showCloseButton = false,
  collapsed = false,
  onToggleCollapsed,
  onNavigate,
  onClose,
}: SidebarContentProps) {
  const ToggleIcon = collapsed ? PanelLeftOpen : PanelLeftClose;

  return (
    <>
      <div
        className={`flex min-h-[84px] items-center border-b border-[#e8ebe9] ${
          collapsed ? "flex-col justify-center gap-2 px-2 py-3" : "px-[22px]"
        }`}
      >
        <Link
          href={ADMIN_ROUTES.dashboard}
          className={`flex min-w-0 items-center gap-3 ${
            collapsed ? "justify-center" : "flex-1"
          }`}
          onClick={onNavigate}
          title={collapsed ? "DARRA Administration Portal" : undefined}
        >
          <span
            className="block size-[38px] shrink-0 bg-[#101820]"
            style={darraMarkStyle}
            aria-hidden="true"
          />

          <span className={`min-w-0 gap-0.5 ${collapsed ? "hidden" : "grid"}`}>
            <strong className="text-sm font-medium tracking-[0.24em] text-[#101820]">
              DARRA
            </strong>

            <small className="truncate text-[10px] text-[#6e7b80]">
              Administration Portal
            </small>
          </span>
        </Link>

        {onToggleCollapsed ? (
          <button
            type="button"
            onClick={onToggleCollapsed}
            className={`flex size-8 shrink-0 items-center justify-center rounded-lg text-[#66747a] transition hover:bg-[#e6edeb] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] ${
              collapsed ? "" : "ml-2"
            }`}
            aria-label={collapsed ? "Open sidebar" : "Close sidebar"}
            aria-expanded={!collapsed}
            title={collapsed ? "Open sidebar" : "Close sidebar"}
          >
            <ToggleIcon
              aria-hidden="true"
              className="size-[17px] stroke-[1.7]"
            />
          </button>
        ) : null}

        {showCloseButton ? (
          <button
            type="button"
            onClick={onClose}
            className="ml-3 flex size-10 shrink-0 items-center justify-center rounded-lg text-[#66747a] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
            aria-label="Close navigation"
          >
            <X aria-hidden="true" className="size-[18px]" />
          </button>
        ) : null}
      </div>

      <div
        className={`px-6 pb-3 pt-7 text-[10px] font-medium uppercase tracking-[0.15em] text-[#8a9498] ${
          collapsed ? "invisible h-0 overflow-hidden p-0 pt-5" : ""
        }`}
      >
        Workspace
      </div>

      <nav
        className={`grid gap-1.5 ${collapsed ? "px-2.5" : "px-[13px]"}`}
        aria-label="Administration"
      >
        {navigation.map((item) => {
          const active = isNavigationItemActive(pathname, item.href);
          const Icon = item.icon;

          return (
            <Link
              key={item.href}
              href={item.href}
              onClick={onNavigate}
              aria-current={active ? "page" : undefined}
              title={collapsed ? item.label : undefined}
              className={`relative flex min-h-11 items-center gap-3 rounded-[9px] text-[13px] transition ${
                collapsed ? "justify-center px-0" : "px-[13px]"
              } before:absolute before:bottom-3 before:left-0 before:top-3 before:w-0.5 before:rounded-full ${
                active
                  ? "bg-[#e6edeb] font-medium text-[#101820] before:bg-[#6f8987]"
                  : "text-[#5d6a70] before:bg-transparent hover:bg-[#eef1ef] hover:text-[#101820]"
              }`}
            >
              <Icon
                aria-hidden="true"
                className="size-[18px] shrink-0 stroke-[1.7]"
              />

              <span className={collapsed ? "sr-only" : undefined}>
                {item.label}
              </span>
            </Link>
          );
        })}
      </nav>

      <footer
        className={`mt-auto flex items-start gap-2.5 border-t border-[#e8ebe9] pb-5 pt-[18px] text-[#6e7b80] ${
          collapsed ? "justify-center px-2" : "px-[22px]"
        }`}
        title={
          collapsed
            ? "Simulated environment: no real financial activity"
            : undefined
        }
      >
        <span
          className="mt-1 size-[7px] shrink-0 rounded-full bg-[#6f8987] shadow-[0_0_0_4px_rgba(111,137,135,0.10)]"
          aria-hidden="true"
        />

        <span className={collapsed ? "sr-only" : "grid gap-0.5"}>
          <strong className="text-[10px] font-medium text-[#536167]">
            Simulated environment
          </strong>

          <small className="text-[9px] text-[#8a9498]">
            No real financial activity
          </small>
        </span>
      </footer>
    </>
  );
}

export function AdminSidebar({
  mobileOpen,
  onMobileOpenChange,
  collapsed,
  onToggleCollapsed,
}: AdminSidebarProps) {
  const pathname = usePathname();

  useEffect(() => {
    if (!mobileOpen) {
      return;
    }

    function handleKeyDown(event: KeyboardEvent) {
      if (event.key === "Escape") {
        onMobileOpenChange(false);
      }
    }

    document.addEventListener("keydown", handleKeyDown);

    return () => document.removeEventListener("keydown", handleKeyDown);
  }, [mobileOpen, onMobileOpenChange]);

  return (
    <>
      <aside
        className={`hidden h-dvh shrink-0 flex-col overflow-hidden border-r border-[#dde2e0] bg-[#f8f9f7] transition-[width] duration-200 ease-out lg:sticky lg:top-0 lg:flex ${
          collapsed ? "w-[72px]" : "w-[244px]"
        }`}
      >
        <SidebarContent
          pathname={pathname}
          collapsed={collapsed}
          onToggleCollapsed={onToggleCollapsed}
        />
      </aside>

      {mobileOpen ? (
        <div className="fixed inset-0 z-50 lg:hidden">
          <button
            type="button"
            className="absolute inset-0 bg-[#101820]/30"
            onClick={() => onMobileOpenChange(false)}
            aria-label="Close navigation"
          />

          <aside
            className="relative flex h-full w-[min(280px,calc(100%-52px))] flex-col border-r border-[#dde2e0] bg-[#f8f9f7] shadow-[18px_0_40px_rgba(16,24,32,0.14)]"
            role="dialog"
            aria-modal="true"
            aria-label="Administration navigation"
          >
            <SidebarContent
              pathname={pathname}
              showCloseButton
              onNavigate={() => onMobileOpenChange(false)}
              onClose={() => onMobileOpenChange(false)}
            />
          </aside>
        </div>
      ) : null}
    </>
  );
}
