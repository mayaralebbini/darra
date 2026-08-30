"use client";

import Link from "next/link";
import {
  AlertCircle,
  ArrowUpRight,
  CalendarDays,
  Check,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Globe2,
  LoaderCircle,
  LockKeyhole,
  RotateCcw,
  Search,
  UsersRound,
} from "lucide-react";
import { useRouter } from "next/navigation";
import {
  useMemo,
  useState,
  useTransition,
  type FormEvent,
} from "react";

import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export type AdminAssociationVisibility =
  | "PUBLIC"
  | "PRIVATE";

export type AdminAssociationStatus =
  | "OPEN_FOR_JOINING"
  | "FULL"
  | "READY_TO_START"
  | "ACTIVE"
  | "COMPLETED"
  | "SUSPENDED"
  | "CANCELLED";

export type AdminAssociationListItem = {
  id: string;
  displayId: string;
  name: string;
  owner: {
    id: string;
    fullName: string;
    username: string;
  };
  visibility: AdminAssociationVisibility;
  status: AdminAssociationStatus;
  startDate: string;
};

export type AdminAssociationsListData = {
  items: AdminAssociationListItem[];
  totalAssociations: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
};

export type AssociationsListFilters = {
  search: string;
  visibility: "ALL" | AdminAssociationVisibility;
  status: "ALL" | AdminAssociationStatus;
  startFrom: string;
  startTo: string;
  page: number;
};

const dateFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
  timeZone: "UTC",
});

export function AssociationsManagement({
  data,
  filters,
}: {
  data: AdminAssociationsListData | null;
  filters: AssociationsListFilters;
}) {
  const router = useRouter();
  const [isNavigating, startNavigation] = useTransition();

  const [draftFilters, setDraftFilters] = useState(() => ({
    search: filters.search,
    visibility: filters.visibility,
    status: filters.status,
    startFrom: filters.startFrom,
    startTo: filters.startTo,
  }));

  const [filterError, setFilterError] =
    useState<string | null>(null);

  const currentListHref = useMemo(
    () => buildAssociationsHref(filters),
    [filters],
  );

  function handleApplyFilters(
    event: FormEvent<HTMLFormElement>,
  ) {
    event.preventDefault();

    if (
      draftFilters.startFrom &&
      draftFilters.startTo &&
      draftFilters.startFrom > draftFilters.startTo
    ) {
      setFilterError(
        "Start from date cannot be after start to date.",
      );
      return;
    }

    setFilterError(null);

    startNavigation(() => {
      router.push(
        buildAssociationsHref({
          ...draftFilters,
          page: 1,
        }),
      );
    });
  }

  function handleClearFilters() {
    setDraftFilters({
      search: "",
      visibility: "ALL",
      status: "ALL",
      startFrom: "",
      startTo: "",
    });

    setFilterError(null);

    startNavigation(() => {
      router.push(ADMIN_ROUTES.associations);
    });
  }

  function handlePageChange(page: number) {
    if (page < 1 || page === filters.page) {
      return;
    }

    startNavigation(() => {
      router.push(
        buildAssociationsHref({
          ...filters,
          page,
        }),
      );
    });
  }

  return (
    <div className="space-y-4">
      <header className="flex flex-col justify-between gap-4 pb-2 sm:flex-row sm:items-end">
        <div>
          <h1 className="text-[34px] font-semibold leading-none tracking-[-0.04em] text-[#101820] sm:text-[40px]">
            Associations
          </h1>

          <p className="mt-3 max-w-2xl text-[12px] leading-5 text-[#657278]">
            Review public and private associations and open
            oversight details without changing ordinary member
            operations.
          </p>
        </div>

        <div className="inline-flex w-fit items-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-3 py-2 text-[10px] text-[#657278] shadow-[0_4px_12px_rgba(16,24,32,0.035)]">
          <UsersRound
            aria-hidden="true"
            className="size-4 stroke-[1.7]"
          />

          <strong className="font-semibold text-[#26343d]">
            {data?.totalAssociations ?? "—"}
          </strong>

          associations
        </div>
      </header>

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
        <form
          onSubmit={handleApplyFilters}
          className="border-b border-[#e1e6e3] bg-[#fbfcfa] px-4 py-4 lg:px-5"
        >
          <div className="grid gap-3 xl:grid-cols-[minmax(250px,1.5fr)_140px_180px_minmax(155px,0.8fr)_minmax(155px,0.8fr)_auto] xl:items-end">
            <label className="grid min-w-0 gap-1.5">
              <span className="text-[9px] font-medium text-[#536167]">
                Search associations
              </span>

              <span className="relative block">
                <Search
                  aria-hidden="true"
                  className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 stroke-[1.7] text-[#7c898e]"
                />

                <input
                  type="search"
                  value={draftFilters.search}
                  onChange={(event) =>
                    setDraftFilters((current) => ({
                      ...current,
                      search: event.target.value,
                    }))
                  }
                  placeholder="Search association or owner"
                  className="h-10 w-full rounded-[9px] border border-[#d9dfdc] bg-white pl-9 pr-3 text-[11px] text-[#26343d] outline-none transition placeholder:text-[#9aa4a7] focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
                />
              </span>
            </label>

            <FilterSelect
              label="Type"
              value={draftFilters.visibility}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  visibility:
                    value as AssociationsListFilters["visibility"],
                }))
              }
              options={[
                ["ALL", "All"],
                ["PUBLIC", "Public"],
                ["PRIVATE", "Private"],
              ]}
            />

            <FilterSelect
              label="Status"
              value={draftFilters.status}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  status:
                    value as AssociationsListFilters["status"],
                }))
              }
              options={[
                ["ALL", "All"],
                ["OPEN_FOR_JOINING", "Open for joining"],
                ["FULL", "Full"],
                ["READY_TO_START", "Ready to start"],
                ["ACTIVE", "Active"],
                ["COMPLETED", "Completed"],
                ["SUSPENDED", "Suspended"],
                ["CANCELLED", "Cancelled"],
              ]}
            />

            <DateFilter
              label="Start from"
              value={draftFilters.startFrom}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  startFrom: value,
                }))
              }
            />

            <DateFilter
              label="Start to"
              value={draftFilters.startTo}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  startTo: value,
                }))
              }
            />

            <div className="flex items-center gap-2 xl:justify-end">
              <button
                type="submit"
                disabled={isNavigating}
                className="inline-flex h-10 items-center justify-center gap-2 rounded-[9px] bg-[#101820] px-4 text-[10px] font-medium text-white transition hover:bg-[#26343d] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987] disabled:cursor-wait disabled:opacity-65"
              >
                {isNavigating ? (
                  <LoaderCircle
                    aria-hidden="true"
                    className="size-3.5 animate-spin stroke-[1.8]"
                  />
                ) : (
                  <Check
                    aria-hidden="true"
                    className="size-3.5 stroke-[1.8]"
                  />
                )}

                Apply Filters
              </button>

              <button
                type="button"
                onClick={handleClearFilters}
                disabled={isNavigating}
                className="inline-flex h-10 items-center justify-center rounded-[9px] px-2.5 text-[10px] font-medium text-[#657278] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:opacity-50"
              >
                Clear
              </button>
            </div>
          </div>

          {filterError ? (
            <p
              className="mt-2 text-[9px] font-medium text-[#8a6258]"
              role="alert"
            >
              {filterError}
            </p>
          ) : null}
        </form>

        {data === null ? (
          <AssociationsErrorState
            onRetry={() => router.refresh()}
          />
        ) : data.totalAssociations === 0 ? (
          <AssociationsEmptyState />
        ) : data.pagination.total === 0 ? (
          <AssociationsFilteredEmptyState
            onClear={handleClearFilters}
          />
        ) : (
          <>
            <AssociationsTable
              associations={data.items}
              currentListHref={currentListHref}
            />

            <AssociationsPagination
              pagination={data.pagination}
              isNavigating={isNavigating}
              onPageChange={handlePageChange}
            />
          </>
        )}
      </section>
    </div>
  );
}

function AssociationsTable({
  associations,
  currentListHref,
}: {
  associations: AdminAssociationListItem[];
  currentListHref: string;
}) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full min-w-[980px] border-collapse text-left">
        <thead>
          <tr className="border-b border-[#e1e6e3] bg-white text-[9px] font-medium uppercase tracking-[0.1em] text-[#849095]">
            <th className="px-5 py-3.5 font-medium">
              Association
            </th>
            <th className="px-4 py-3.5 font-medium">
              Owner
            </th>
            <th className="px-4 py-3.5 font-medium">
              Type
            </th>
            <th className="px-4 py-3.5 font-medium">
              Status
            </th>
            <th className="px-4 py-3.5 font-medium">
              Start date
            </th>
            <th className="px-5 py-3.5 text-right font-medium">
              Details
            </th>
          </tr>
        </thead>

        <tbody>
          {associations.map((association) => {
            const detailsHref = buildAssociationDetailsHref(
              association.id,
              currentListHref,
            );

            return (
              <tr
                key={association.id}
                className="group/row border-b border-[#e8ebe9] transition last:border-b-0 hover:bg-[#f8faf8]"
              >
                <td className="px-5 py-3.5">
                  <Link
                    href={detailsHref}
                    className="group/association flex min-w-0 items-center gap-3 rounded-md focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-[#6f8987]"
                  >
                    <span className="flex size-9 shrink-0 items-center justify-center rounded-[9px] bg-[#eef2f0] text-[#50645f]">
                      <UsersRound
                        aria-hidden="true"
                        className="size-4 stroke-[1.7]"
                      />
                    </span>

                    <span className="min-w-0">
                      <span className="flex items-center gap-1.5">
                        <strong className="truncate text-[11px] font-semibold text-[#26343d] group-hover/association:text-[#101820]">
                          {association.name}
                        </strong>

                        <ArrowUpRight
                          aria-hidden="true"
                          className="size-3 shrink-0 stroke-[1.7] text-[#8a979b] opacity-0 transition group-hover/row:opacity-100"
                        />
                      </span>

                      <small className="mt-1 block truncate text-[9px] text-[#7b878b]">
                        {association.displayId}
                      </small>
                    </span>
                  </Link>
                </td>

                <td className="px-4 py-3.5">
                  <div>
                    <strong className="block text-[10px] font-medium text-[#35454b]">
                      {association.owner.fullName}
                    </strong>

                    <small className="mt-1 block text-[9px] text-[#7b878b]">
                      @{association.owner.username}
                    </small>
                  </div>
                </td>

                <td className="px-4 py-3.5">
                  <VisibilityBadge
                    visibility={association.visibility}
                  />
                </td>

                <td className="px-4 py-3.5">
                  <StatusBadge status={association.status} />
                </td>

                <td className="px-4 py-3.5">
                  <time className="text-[10px] text-[#536167]">
                    {formatDate(association.startDate)}
                  </time>
                </td>

                <td className="px-5 py-3.5">
                  <div className="flex justify-end">
                    <Link
                      href={detailsHref}
                      aria-label={`Open ${association.name} details`}
                      title="Open association details"
                      className="inline-flex size-8 items-center justify-center rounded-[8px] text-[#6e7b80] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
                    >
                      <ArrowUpRight
                        aria-hidden="true"
                        className="size-4 stroke-[1.7]"
                      />
                    </Link>
                  </div>
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}

function AssociationsPagination({
  pagination,
  isNavigating,
  onPageChange,
}: {
  pagination: AdminAssociationsListData["pagination"];
  isNavigating: boolean;
  onPageChange: (page: number) => void;
}) {
  const rangeStart =
    pagination.total === 0
      ? 0
      : (pagination.page - 1) * pagination.pageSize + 1;

  const rangeEnd = Math.min(
    pagination.page * pagination.pageSize,
    pagination.total,
  );

  const pages = getVisiblePages(
    pagination.page,
    pagination.totalPages,
  );

  return (
    <footer className="flex flex-col gap-3 border-t border-[#e1e6e3] bg-[#fbfcfa] px-5 py-3.5 sm:flex-row sm:items-center sm:justify-between">
      <p className="text-[9px] text-[#758287]">
        Showing{" "}
        <strong className="font-semibold text-[#35454b]">
          {rangeStart}
        </strong>
        {"–"}
        <strong className="font-semibold text-[#35454b]">
          {rangeEnd}
        </strong>{" "}
        of{" "}
        <strong className="font-semibold text-[#35454b]">
          {pagination.total}
        </strong>{" "}
        associations
      </p>

      <nav
        className="flex items-center gap-1"
        aria-label="Associations pagination"
      >
        <button
          type="button"
          disabled={pagination.page <= 1 || isNavigating}
          onClick={() => onPageChange(pagination.page - 1)}
          className="inline-flex size-8 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white text-[#657278] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:cursor-not-allowed disabled:opacity-40"
          aria-label="Previous page"
        >
          <ChevronLeft
            aria-hidden="true"
            className="size-4 stroke-[1.7]"
          />
        </button>

        {pages.map((pageNumber) => {
          const active = pageNumber === pagination.page;

          return (
            <button
              key={pageNumber}
              type="button"
              disabled={isNavigating}
              onClick={() => onPageChange(pageNumber)}
              aria-current={active ? "page" : undefined}
              className={`inline-flex size-8 items-center justify-center rounded-[8px] text-[9px] font-semibold transition focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:cursor-wait disabled:opacity-60 ${
                active
                  ? "bg-[#101820] text-white"
                  : "border border-[#d9dfdc] bg-white text-[#657278] hover:bg-[#edf0ef] hover:text-[#101820]"
              }`}
            >
              {pageNumber}
            </button>
          );
        })}

        <button
          type="button"
          disabled={
            pagination.totalPages === 0 ||
            pagination.page >= pagination.totalPages ||
            isNavigating
          }
          onClick={() => onPageChange(pagination.page + 1)}
          className="inline-flex size-8 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white text-[#657278] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:cursor-not-allowed disabled:opacity-40"
          aria-label="Next page"
        >
          <ChevronRight
            aria-hidden="true"
            className="size-4 stroke-[1.7]"
          />
        </button>
      </nav>
    </footer>
  );
}

function FilterSelect({
  label,
  value,
  onChange,
  options,
}: {
  label: string;
  value: string;
  onChange: (value: string) => void;
  options: Array<readonly [string, string]>;
}) {
  return (
    <label className="grid gap-1.5">
      <span className="text-[9px] font-medium text-[#536167]">
        {label}
      </span>

      <span className="relative block">
        <select
          value={value}
          onChange={(event) => onChange(event.target.value)}
          className="h-10 w-full appearance-none rounded-[9px] border border-[#d9dfdc] bg-white px-3 pr-9 text-[11px] text-[#26343d] outline-none transition focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
        >
          {options.map(([optionValue, text]) => (
            <option
              key={optionValue}
              value={optionValue}
            >
              {text}
            </option>
          ))}
        </select>

        <ChevronDown
          aria-hidden="true"
          className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 stroke-[1.7] text-[#7c898e]"
        />
      </span>
    </label>
  );
}

function DateFilter({
  label,
  value,
  onChange,
}: {
  label: string;
  value: string;
  onChange: (value: string) => void;
}) {
  return (
    <label className="grid gap-1.5">
      <span className="text-[9px] font-medium text-[#536167]">
        {label}
      </span>

      <span className="relative block">
        <CalendarDays
          aria-hidden="true"
          className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 stroke-[1.7] text-[#7c898e]"
        />

        <input
          type="date"
          aria-label={label}
          value={value}
          onChange={(event) => onChange(event.target.value)}
          className="h-10 w-full rounded-[9px] border border-[#d9dfdc] bg-white pl-9 pr-2 text-[10px] text-[#536167] outline-none transition focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
        />
      </span>
    </label>
  );
}

function VisibilityBadge({
  visibility,
}: {
  visibility: AdminAssociationVisibility;
}) {
  const isPublic = visibility === "PUBLIC";

  return (
    <span
      className={`inline-flex min-h-6 items-center gap-1.5 rounded-full border px-2.5 text-[9px] font-semibold ${
        isPublic
          ? "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]"
          : "border-[#dde0e3] bg-[#f1f3f4] text-[#59656b]"
      }`}
    >
      {isPublic ? (
        <Globe2
          aria-hidden="true"
          className="size-3 stroke-[1.7]"
        />
      ) : (
        <LockKeyhole
          aria-hidden="true"
          className="size-3 stroke-[1.7]"
        />
      )}

      {isPublic ? "Public" : "Private"}
    </span>
  );
}

function StatusBadge({
  status,
}: {
  status: AdminAssociationStatus;
}) {
  const labels: Record<AdminAssociationStatus, string> = {
    OPEN_FOR_JOINING: "Open for joining",
    FULL: "Full",
    READY_TO_START: "Ready to start",
    ACTIVE: "Active",
    COMPLETED: "Completed",
    SUSPENDED: "Suspended",
    CANCELLED: "Cancelled",
  };

  const tone =
    status === "ACTIVE" || status === "OPEN_FOR_JOINING"
      ? "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]"
      : status === "SUSPENDED" || status === "CANCELLED"
        ? "border-[#e2ddd8] bg-[#f3f0ed] text-[#746862]"
        : "border-[#dbe1df] bg-[#f4f6f5] text-[#5e6d69]";

  return (
    <span
      className={`inline-flex min-h-6 items-center rounded-full border px-2.5 text-[8px] font-semibold ${tone}`}
    >
      {labels[status]}
    </span>
  );
}

function AssociationsEmptyState() {
  return (
    <div className="px-5 py-16 text-center">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#eef2f0] text-[#536a66]">
        <UsersRound
          aria-hidden="true"
          className="size-5 stroke-[1.7]"
        />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        No associations found.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        Associations will appear here when they become available.
      </p>
    </div>
  );
}

function AssociationsFilteredEmptyState({
  onClear,
}: {
  onClear: () => void;
}) {
  return (
    <div className="px-5 py-16 text-center">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#eef2f0] text-[#536a66]">
        <Search
          aria-hidden="true"
          className="size-5 stroke-[1.7]"
        />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        No associations match these filters.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        Adjust the criteria or clear the filters to review all
        associations.
      </p>

      <button
        type="button"
        onClick={onClear}
        className="mt-4 inline-flex h-9 items-center justify-center gap-2 rounded-[8px] border border-[#d9dfdc] bg-white px-4 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
      >
        <RotateCcw
          aria-hidden="true"
          className="size-3.5 stroke-[1.7]"
        />

        Clear filters
      </button>
    </div>
  );
}

function AssociationsErrorState({
  onRetry,
}: {
  onRetry: () => void;
}) {
  return (
    <div
      className="px-5 py-16 text-center"
      role="alert"
    >
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#f2ece9] text-[#8a6d61]">
        <AlertCircle
          aria-hidden="true"
          className="size-5 stroke-[1.7]"
        />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        We could not load associations.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        Check your connection and try again.
      </p>

      <button
        type="button"
        onClick={onRetry}
        className="mt-4 inline-flex h-9 items-center justify-center gap-2 rounded-[8px] bg-[#101820] px-4 text-[10px] font-medium text-white transition hover:bg-[#26343d] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987]"
      >
        <RotateCcw
          aria-hidden="true"
          className="size-3.5 stroke-[1.7]"
        />

        Retry
      </button>
    </div>
  );
}

export function AssociationsManagementSkeleton() {
  return (
    <div
      className="animate-pulse space-y-4"
      aria-label="Loading associations"
    >
      <header className="flex flex-col justify-between gap-4 pb-2 sm:flex-row sm:items-end">
        <div>
          <div className="h-10 w-52 rounded bg-[#e6eae8]" />
          <div className="mt-3 h-4 w-[min(620px,70vw)] rounded bg-[#edf0ef]" />
        </div>
        <div className="h-9 w-36 rounded-[9px] bg-[#e6eae8]" />
      </header>

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white">
        <div className="grid gap-3 border-b border-[#e1e6e3] bg-[#fbfcfa] px-5 py-4 xl:grid-cols-[minmax(250px,1.5fr)_140px_180px_minmax(155px,0.8fr)_minmax(155px,0.8fr)_auto]">
          {Array.from({ length: 6 }).map((_, index) => (
            <div
              key={index}
              className="h-10 rounded-[9px] bg-[#e8ecea]"
            />
          ))}
        </div>

        {Array.from({ length: 6 }).map((_, index) => (
          <div
            key={index}
            className="grid min-h-[66px] grid-cols-[1.5fr_1.1fr_0.6fr_0.8fr_0.7fr_0.4fr] items-center gap-5 border-b border-[#e8ebe9] px-5 last:border-b-0"
          >
            <div className="flex items-center gap-3">
              <span className="size-9 rounded-[9px] bg-[#e8ecea]" />
              <span className="grid gap-2">
                <span className="h-2.5 w-32 rounded bg-[#e4e9e7]" />
                <span className="h-2 w-20 rounded bg-[#eef1ef]" />
              </span>
            </div>

            <span className="h-2.5 w-28 rounded bg-[#e8ecea]" />
            <span className="h-6 w-16 rounded-full bg-[#e8ecea]" />
            <span className="h-6 w-24 rounded-full bg-[#e8ecea]" />
            <span className="h-2.5 w-20 rounded bg-[#e8ecea]" />
            <span className="ml-auto size-8 rounded-[8px] bg-[#e8ecea]" />
          </div>
        ))}
      </section>
    </div>
  );
}

function buildAssociationsHref(
  filters: AssociationsListFilters,
): string {
  const params = new URLSearchParams();

  if (filters.search.trim()) {
    params.set("search", filters.search.trim());
  }

  if (filters.visibility !== "ALL") {
    params.set("visibility", filters.visibility);
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.startFrom) {
    params.set("startFrom", filters.startFrom);
  }

  if (filters.startTo) {
    params.set("startTo", filters.startTo);
  }

  if (filters.page > 1) {
    params.set("page", String(filters.page));
  }

  const query = params.toString();

  return query
    ? `${ADMIN_ROUTES.associations}?${query}`
    : ADMIN_ROUTES.associations;
}

function buildAssociationDetailsHref(
  associationId: string,
  returnTo: string,
): string {
  return `${ADMIN_ROUTES.associationDetails(
    associationId,
  )}?returnTo=${encodeURIComponent(returnTo)}`;
}

function formatDate(value: string): string {
  const date = new Date(value);

  return Number.isNaN(date.getTime())
    ? "—"
    : dateFormatter.format(date);
}

function getVisiblePages(
  currentPage: number,
  totalPages: number,
): number[] {
  if (totalPages <= 5) {
    return Array.from({
      length: totalPages,
    }).map((_, index) => index + 1);
  }

  const start = Math.max(
    1,
    Math.min(currentPage - 2, totalPages - 4),
  );

  return Array.from({
    length: 5,
  }).map((_, index) => start + index);
}
