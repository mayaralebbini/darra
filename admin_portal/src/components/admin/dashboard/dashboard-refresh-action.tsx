"use client";

import { useTransition } from "react";
import { RefreshCw } from "lucide-react";
import { useRouter } from "next/navigation";

export function DashboardRefreshAction() {
  const router = useRouter();
  const [isPending, startTransition] = useTransition();

  function handleRefresh() {
    if (isPending) {
      return;
    }

    startTransition(() => {
      router.refresh();
    });
  }

  return (
    <div className="flex items-center gap-3 sm:flex-col sm:items-end sm:gap-1.5">
      <button
        type="button"
        onClick={handleRefresh}
        disabled={isPending}
        className="inline-flex min-h-10 items-center justify-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-4 text-[11px] font-medium text-[#26343d] shadow-[0_4px_12px_rgba(16,24,32,0.05)] transition hover:border-[#cbd3d0] hover:bg-[#f8f9f7] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987] disabled:cursor-wait disabled:opacity-65"
        aria-label={isPending ? "Refreshing dashboard" : "Refresh dashboard"}
      >
        <RefreshCw
          aria-hidden="true"
          className={`size-4 stroke-[1.7] ${isPending ? "animate-spin" : ""}`}
        />
        {isPending ? "Refreshing..." : "Refresh"}
      </button>
    </div>
  );
}
