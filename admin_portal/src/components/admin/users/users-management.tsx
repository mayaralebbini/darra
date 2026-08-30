"use client";

import { useMemo, useState, useTransition, type FormEvent } from "react";
import Link from "next/link";
import {
  AlertCircle,
  ArrowUpRight,
  CalendarDays,
  Check,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  LoaderCircle,
  RotateCcw,
  Search,
  UserRoundCheck,
  UserRoundX,
  Users,
  X,
} from "lucide-react";
import { useRouter } from "next/navigation";

import type { ApiSuccessEnvelope } from "@/lib/api/api-types";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export type AdminUserStatus = "ACTIVE" | "INACTIVE";
export type StatusFilter = "ALL" | AdminUserStatus;

export type AdminManagedUser = {
  id: string;
  fullName: string;
  username: string;
  email: string;
  mobileNumber: string;
  status: AdminUserStatus;
  createdAt: string;
};

export type AdminUsersListData = {
  items: AdminManagedUser[];
  totalRegisteredUsers: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
};

export type UsersListFilters = {
  search: string;
  status: StatusFilter;
  createdFrom: string;
  createdTo: string;
  page: number;
};

type PendingStatusAction = {
  userId: string;
  fullName: string;
  nextStatus: AdminUserStatus;
};

type Feedback =
  | {
      tone: "success";
      message: string;
    }
  | {
      tone: "error";
      message: string;
    };

const dateFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
  timeZone: "UTC",
});

export function UsersManagement({
  data,
  filters,
}: {
  data: AdminUsersListData | null;
  filters: UsersListFilters;
}) {
  const router = useRouter();
  const [isNavigating, startNavigation] = useTransition();

  const [userOverrides, setUserOverrides] = useState<
    Record<string, AdminManagedUser>
  >({});

  const users = useMemo(
    () => (data?.items ?? []).map((user) => userOverrides[user.id] ?? user),
    [data?.items, userOverrides],
  );

  const [draftFilters, setDraftFilters] = useState(() => ({
    search: filters.search,
    status: filters.status,
    createdFrom: filters.createdFrom,
    createdTo: filters.createdTo,
  }));

  const [filterError, setFilterError] = useState<string | null>(null);

  const [pendingAction, setPendingAction] =
    useState<PendingStatusAction | null>(null);

  const [updatingUserId, setUpdatingUserId] = useState<string | null>(null);

  const [feedback, setFeedback] = useState<Feedback | null>(null);

  const currentListHref = useMemo(() => buildUsersHref(filters), [filters]);

  function handleApplyFilters(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setFeedback(null);

    if (
      draftFilters.createdFrom &&
      draftFilters.createdTo &&
      draftFilters.createdFrom > draftFilters.createdTo
    ) {
      setFilterError("Created from date cannot be after created to date.");
      return;
    }

    setFilterError(null);

    startNavigation(() => {
      router.push(
        buildUsersHref({
          ...draftFilters,
          page: 1,
        }),
      );
    });
  }

  function handleClearFilters() {
    setDraftFilters({
      search: "",
      status: "ALL",
      createdFrom: "",
      createdTo: "",
    });

    setFilterError(null);
    setFeedback(null);

    startNavigation(() => {
      router.push(ADMIN_ROUTES.users);
    });
  }

  function handlePageChange(page: number) {
    if (page < 1 || page === filters.page) {
      return;
    }

    startNavigation(() => {
      router.push(
        buildUsersHref({
          ...filters,
          page,
        }),
      );
    });
  }

  async function handleConfirmStatusChange() {
    if (!pendingAction || updatingUserId) {
      return;
    }

    const action = pendingAction;

    setPendingAction(null);
    setUpdatingUserId(action.userId);
    setFeedback(null);

    try {
      const response = await fetch(
        `/api/admin/users/${encodeURIComponent(action.userId)}/status`,
        {
          method: "PATCH",
          headers: {
            Accept: "application/json",
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            status: action.nextStatus,
          }),
        },
      );

      const payload = (await response.json().catch(() => null)) as
        | ApiSuccessEnvelope<AdminManagedUser>
        | {
            success?: false;
            message?: string;
          }
        | null;

      if (!response.ok || !payload || payload.success !== true) {
        const message =
          payload && "message" in payload && typeof payload.message === "string"
            ? payload.message
            : "We could not update this user account. Try again.";

        throw new Error(message);
      }

      setUserOverrides((current) => ({
        ...current,
        [action.userId]: payload.data,
      }));

      setFeedback({
        tone: "success",
        message:
          payload.data.status === "ACTIVE"
            ? "User account activated."
            : "User account deactivated.",
      });

      startNavigation(() => {
        router.refresh();
      });
    } catch (error) {
      setFeedback({
        tone: "error",
        message:
          error instanceof Error && error.message.trim()
            ? error.message
            : "We could not update this user account. Try again.",
      });
    } finally {
      setUpdatingUserId(null);
    }
  }

  return (
    <div className="space-y-4">
      <UsersHeader totalRegisteredUsers={data?.totalRegisteredUsers ?? null} />

      {feedback ? (
        <FeedbackBanner
          feedback={feedback}
          onDismiss={() => setFeedback(null)}
        />
      ) : null}

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
        <form
          onSubmit={handleApplyFilters}
          className="border-b border-[#e1e6e3] bg-[#fbfcfa] px-4 py-4 lg:px-5"
        >
          <div className="grid gap-3 lg:grid-cols-[minmax(260px,1.6fr)_150px_minmax(170px,0.8fr)_minmax(170px,0.8fr)_auto] lg:items-end">
            <label className="grid min-w-0 gap-1.5">
              <span className="text-[9px] font-medium text-[#536167]">
                Search users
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
                  placeholder="Search name, username, email, or mobile"
                  className="h-10 w-full rounded-[9px] border border-[#d9dfdc] bg-white pl-9 pr-3 text-[11px] text-[#26343d] outline-none transition placeholder:text-[#9aa4a7] focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
                />
              </span>
            </label>

            <label className="grid gap-1.5">
              <span className="text-[9px] font-medium text-[#536167]">
                Status
              </span>

              <span className="relative block">
                <select
                  value={draftFilters.status}
                  onChange={(event) =>
                    setDraftFilters((current) => ({
                      ...current,
                      status: event.target.value as StatusFilter,
                    }))
                  }
                  className="h-10 w-full appearance-none rounded-[9px] border border-[#d9dfdc] bg-white px-3 pr-9 text-[11px] text-[#26343d] outline-none transition focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
                >
                  <option value="ALL">All</option>
                  <option value="ACTIVE">Active</option>
                  <option value="INACTIVE">Inactive</option>
                </select>

                <ChevronDown
                  aria-hidden="true"
                  className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 stroke-[1.7] text-[#7c898e]"
                />
              </span>
            </label>

            <DateFilter
              label="Created from"
              value={draftFilters.createdFrom}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  createdFrom: value,
                }))
              }
            />

            <DateFilter
              label="Created to"
              value={draftFilters.createdTo}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  createdTo: value,
                }))
              }
            />

            <div className="flex items-center gap-2 lg:justify-end">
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
                  <Check aria-hidden="true" className="size-3.5 stroke-[1.8]" />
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
          <UsersErrorState onRetry={() => router.refresh()} />
        ) : data.totalRegisteredUsers === 0 ? (
          <UsersEmptyState />
        ) : data.pagination.total === 0 ? (
          <UsersFilteredEmptyState onClear={handleClearFilters} />
        ) : (
          <>
            <UsersTable
              users={users}
              currentListHref={currentListHref}
              updatingUserId={updatingUserId}
              onRequestStatusChange={setPendingAction}
            />

            <UsersPagination
              pagination={data.pagination}
              isNavigating={isNavigating}
              onPageChange={handlePageChange}
            />
          </>
        )}
      </section>

      {pendingAction ? (
        <StatusConfirmationDialog
          action={pendingAction}
          onCancel={() => setPendingAction(null)}
          onConfirm={handleConfirmStatusChange}
        />
      ) : null}
    </div>
  );
}

function UsersHeader({
  totalRegisteredUsers,
}: {
  totalRegisteredUsers: number | null;
}) {
  return (
    <header className="flex flex-col justify-between gap-4 pb-2 sm:flex-row sm:items-end">
      <div>
        <h1 className="text-[34px] font-semibold leading-none tracking-[-0.04em] text-[#101820] sm:text-[40px]">
          Users
        </h1>

        <p className="mt-3 max-w-2xl text-[12px] leading-5 text-[#657278]">
          Review registered accounts and manage user access while preserving
          historical records.
        </p>
      </div>

      <div className="inline-flex w-fit items-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-3 py-2 text-[10px] text-[#657278] shadow-[0_4px_12px_rgba(16,24,32,0.035)]">
        <Users aria-hidden="true" className="size-4 stroke-[1.7]" />
        <strong className="font-semibold text-[#26343d]">
          {totalRegisteredUsers === null
            ? "—"
            : new Intl.NumberFormat("en-US").format(totalRegisteredUsers)}
        </strong>
        registered users
      </div>
    </header>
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
      <span className="text-[9px] font-medium text-[#536167]">{label}</span>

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

function UsersTable({
  users,
  currentListHref,
  updatingUserId,
  onRequestStatusChange,
}: {
  users: AdminManagedUser[];
  currentListHref: string;
  updatingUserId: string | null;
  onRequestStatusChange: (action: PendingStatusAction) => void;
}) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full min-w-[940px] border-collapse text-left">
        <thead>
          <tr className="border-b border-[#e1e6e3] bg-white text-[9px] font-medium uppercase tracking-[0.1em] text-[#849095]">
            <th className="px-5 py-3.5 font-medium">User</th>

            <th className="px-4 py-3.5 font-medium">Contact</th>

            <th className="px-4 py-3.5 font-medium">Status</th>

            <th className="px-4 py-3.5 font-medium">Created</th>

            <th className="px-5 py-3.5 text-right font-medium">Actions</th>
          </tr>
        </thead>

        <tbody>
          {users.map((user) => {
            const updating = updatingUserId === user.id;

            const nextStatus = user.status === "ACTIVE" ? "INACTIVE" : "ACTIVE";

            const detailsHref = buildUserDetailsHref(user.id, currentListHref);

            return (
              <tr
                key={user.id}
                className="group/row border-b border-[#e8ebe9] transition last:border-b-0 hover:bg-[#f8faf8]"
              >
                <td className="px-5 py-3.5">
                  <Link
                    href={detailsHref}
                    className="group/user flex min-w-0 items-center gap-3 rounded-md focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-[#6f8987]"
                  >
                    <span className="flex size-9 shrink-0 items-center justify-center rounded-[9px] bg-[#eef2f0] text-[10px] font-semibold tracking-wide text-[#41534f]">
                      {getInitials(user.fullName)}
                    </span>

                    <span className="min-w-0">
                      <span className="flex items-center gap-1.5">
                        <strong className="truncate text-[11px] font-semibold text-[#26343d] group-hover/user:text-[#101820]">
                          {user.fullName}
                        </strong>

                        <ArrowUpRight
                          aria-hidden="true"
                          className="size-3 shrink-0 stroke-[1.7] text-[#8a979b] opacity-0 transition group-hover/row:opacity-100"
                        />
                      </span>

                      <small className="mt-1 block truncate text-[9px] text-[#7b878b]">
                        @{user.username}
                      </small>
                    </span>
                  </Link>
                </td>

                <td className="px-4 py-3.5">
                  <Link
                    href={detailsHref}
                    className="block rounded-md focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-[#6f8987]"
                  >
                    <span className="block text-[10px] text-[#35454b]">
                      {user.email}
                    </span>

                    <small className="mt-1 block text-[9px] text-[#7b878b]">
                      {user.mobileNumber}
                    </small>
                  </Link>
                </td>

                <td className="px-4 py-3.5">
                  <StatusBadge status={user.status} />
                </td>

                <td className="px-4 py-3.5">
                  <time className="text-[10px] text-[#536167]">
                    {formatCreatedAt(user.createdAt)}
                  </time>
                </td>

                <td className="px-5 py-3.5">
                  <div className="flex items-center justify-end gap-2">
                    <Link
                      href={detailsHref}
                      className="inline-flex size-8 items-center justify-center rounded-[8px] text-[#6e7b80] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
                      aria-label={`Open ${user.fullName} details`}
                      title="Open user details"
                    >
                      <ArrowUpRight
                        aria-hidden="true"
                        className="size-4 stroke-[1.7]"
                      />
                    </Link>

                    <button
                      type="button"
                      disabled={updating}
                      onClick={() =>
                        onRequestStatusChange({
                          userId: user.id,
                          fullName: user.fullName,
                          nextStatus,
                        })
                      }
                      className={`inline-flex min-h-8 min-w-[88px] items-center justify-center gap-1.5 rounded-[8px] border px-2.5 text-[9px] font-medium transition focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987] disabled:cursor-wait disabled:opacity-65 ${
                        user.status === "ACTIVE"
                          ? "border-[#e1d8d3] bg-white text-[#74635b] hover:bg-[#f5f1ee]"
                          : "border-[#d3dfdc] bg-white text-[#49635f] hover:bg-[#edf3f1]"
                      }`}
                    >
                      {updating ? (
                        <LoaderCircle
                          aria-hidden="true"
                          className="size-3.5 animate-spin stroke-[1.8]"
                        />
                      ) : user.status === "ACTIVE" ? (
                        <UserRoundX
                          aria-hidden="true"
                          className="size-3.5 stroke-[1.7]"
                        />
                      ) : (
                        <UserRoundCheck
                          aria-hidden="true"
                          className="size-3.5 stroke-[1.7]"
                        />
                      )}

                      {updating
                        ? "Updating"
                        : user.status === "ACTIVE"
                          ? "Deactivate"
                          : "Activate"}
                    </button>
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

function UsersPagination({
  pagination,
  isNavigating,
  onPageChange,
}: {
  pagination: AdminUsersListData["pagination"];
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

  const pages = getVisiblePages(pagination.page, pagination.totalPages);

  return (
    <footer className="flex flex-col gap-3 border-t border-[#e1e6e3] bg-[#fbfcfa] px-5 py-3.5 sm:flex-row sm:items-center sm:justify-between">
      <p className="text-[9px] text-[#758287]">
        Showing{" "}
        <strong className="font-semibold text-[#35454b]">{rangeStart}</strong>
        {"–"}
        <strong className="font-semibold text-[#35454b]">
          {rangeEnd}
        </strong> of{" "}
        <strong className="font-semibold text-[#35454b]">
          {pagination.total}
        </strong>{" "}
        users
      </p>

      <nav className="flex items-center gap-1" aria-label="Users pagination">
        <button
          type="button"
          disabled={pagination.page <= 1 || isNavigating}
          onClick={() => onPageChange(pagination.page - 1)}
          className="inline-flex size-8 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white text-[#657278] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:cursor-not-allowed disabled:opacity-40"
          aria-label="Previous page"
        >
          <ChevronLeft aria-hidden="true" className="size-4 stroke-[1.7]" />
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
          <ChevronRight aria-hidden="true" className="size-4 stroke-[1.7]" />
        </button>
      </nav>
    </footer>
  );
}

function StatusBadge({ status }: { status: AdminUserStatus }) {
  const active = status === "ACTIVE";

  return (
    <span
      className={`inline-flex min-h-6 items-center gap-1.5 rounded-full border px-2.5 text-[9px] font-semibold tracking-[0.08em] ${
        active
          ? "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]"
          : "border-[#e2ddd8] bg-[#f3f0ed] text-[#746862]"
      }`}
    >
      <span
        className={`size-1.5 rounded-full ${
          active ? "bg-[#6f8987]" : "bg-[#9a8b83]"
        }`}
        aria-hidden="true"
      />

      {status}
    </span>
  );
}

function StatusConfirmationDialog({
  action,
  onCancel,
  onConfirm,
}: {
  action: PendingStatusAction;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-[#101820]/35 p-4 backdrop-blur-[1px]">
      <section
        role="dialog"
        aria-modal="true"
        aria-labelledby="status-dialog-title"
        className="w-full max-w-[430px] rounded-[14px] border border-[#d9dfdc] bg-white p-5 shadow-[0_24px_70px_rgba(16,24,32,0.22)] sm:p-6"
      >
        <div className="flex items-start justify-between gap-4">
          <span
            className={`flex size-10 shrink-0 items-center justify-center rounded-[10px] ${
              action.nextStatus === "ACTIVE"
                ? "bg-[#edf3f1] text-[#49635f]"
                : "bg-[#f3efec] text-[#79665d]"
            }`}
          >
            {action.nextStatus === "ACTIVE" ? (
              <UserRoundCheck
                aria-hidden="true"
                className="size-[19px] stroke-[1.7]"
              />
            ) : (
              <UserRoundX
                aria-hidden="true"
                className="size-[19px] stroke-[1.7]"
              />
            )}
          </span>

          <button
            type="button"
            onClick={onCancel}
            className="inline-flex size-8 items-center justify-center rounded-[8px] text-[#7b878b] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
            aria-label="Close confirmation"
          >
            <X aria-hidden="true" className="size-4 stroke-[1.7]" />
          </button>
        </div>

        <h2
          id="status-dialog-title"
          className="mt-4 text-[17px] font-semibold tracking-[-0.02em] text-[#101820]"
        >
          {action.nextStatus === "ACTIVE"
            ? "Activate this user account?"
            : "Deactivate this user account?"}
        </h2>

        <p className="mt-2 text-[11px] leading-5 text-[#657278]">
          {action.nextStatus === "ACTIVE"
            ? `${action.fullName} will regain access to the DARRA platform.`
            : "Historical records will be preserved. The user will not be able to access the platform until reactivated."}
        </p>

        <div className="mt-6 flex items-center justify-end gap-2">
          <button
            type="button"
            onClick={onCancel}
            className="inline-flex h-9 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white px-4 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
          >
            Cancel
          </button>

          <button
            type="button"
            onClick={onConfirm}
            className={`inline-flex h-9 items-center justify-center rounded-[8px] px-4 text-[10px] font-medium text-white transition focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987] ${
              action.nextStatus === "ACTIVE"
                ? "bg-[#405c58] hover:bg-[#354d4a]"
                : "bg-[#6f5b53] hover:bg-[#5e4c45]"
            }`}
          >
            {action.nextStatus === "ACTIVE"
              ? "Activate user"
              : "Deactivate user"}
          </button>
        </div>
      </section>
    </div>
  );
}

function FeedbackBanner({
  feedback,
  onDismiss,
}: {
  feedback: Feedback;
  onDismiss: () => void;
}) {
  const success = feedback.tone === "success";

  return (
    <div
      className={`flex items-center justify-between gap-3 rounded-[10px] border px-4 py-3 ${
        success
          ? "border-[#d3dfdc] bg-[#f4f8f6] text-[#405c58]"
          : "border-[#e2d7cf] bg-[#faf7f4] text-[#735f56]"
      }`}
      role={success ? "status" : "alert"}
    >
      <div className="flex items-center gap-2">
        {success ? (
          <Check aria-hidden="true" className="size-4 stroke-[1.8]" />
        ) : (
          <AlertCircle aria-hidden="true" className="size-4 stroke-[1.7]" />
        )}

        <p className="text-[10px] font-medium">{feedback.message}</p>
      </div>

      <button
        type="button"
        onClick={onDismiss}
        className="inline-flex size-7 items-center justify-center rounded-md hover:bg-black/5 focus-visible:outline-2 focus-visible:outline-[#6f8987]"
        aria-label="Dismiss message"
      >
        <X aria-hidden="true" className="size-3.5 stroke-[1.7]" />
      </button>
    </div>
  );
}

function UsersEmptyState() {
  return (
    <div className="px-5 py-16 text-center">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#eef2f0] text-[#536a66]">
        <Users aria-hidden="true" className="size-5 stroke-[1.7]" />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        No users found.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        Registered user accounts will appear here when they become available.
      </p>
    </div>
  );
}

function UsersFilteredEmptyState({ onClear }: { onClear: () => void }) {
  return (
    <div className="px-5 py-16 text-center">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#eef2f0] text-[#536a66]">
        <Search aria-hidden="true" className="size-5 stroke-[1.7]" />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        No users match these filters.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        Adjust the search criteria or clear the filters to review all users.
      </p>

      <button
        type="button"
        onClick={onClear}
        className="mt-4 inline-flex h-9 items-center justify-center gap-2 rounded-[8px] border border-[#d9dfdc] bg-white px-4 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
      >
        <RotateCcw aria-hidden="true" className="size-3.5 stroke-[1.7]" />
        Clear filters
      </button>
    </div>
  );
}

function UsersErrorState({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="px-5 py-16 text-center" role="alert">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#f2ece9] text-[#8a6d61]">
        <AlertCircle aria-hidden="true" className="size-5 stroke-[1.7]" />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        We could not load users.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        The users list is temporarily unavailable. Try loading it again.
      </p>

      <button
        type="button"
        onClick={onRetry}
        className="mt-4 inline-flex h-9 items-center justify-center gap-2 rounded-[8px] bg-[#101820] px-4 text-[10px] font-medium text-white transition hover:bg-[#26343d] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987]"
      >
        <RotateCcw aria-hidden="true" className="size-3.5 stroke-[1.7]" />
        Retry
      </button>
    </div>
  );
}

export function UsersManagementSkeleton() {
  return (
    <div className="animate-pulse space-y-4" aria-label="Loading users">
      <header className="flex flex-col justify-between gap-4 pb-2 sm:flex-row sm:items-end">
        <div>
          <div className="h-10 w-32 rounded bg-[#e6eae8]" />

          <div className="mt-3 h-4 w-[min(560px,70vw)] rounded bg-[#edf0ef]" />
        </div>

        <div className="h-9 w-36 rounded-[9px] bg-[#e6eae8]" />
      </header>

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white">
        <div className="grid gap-3 border-b border-[#e1e6e3] bg-[#fbfcfa] px-5 py-4 lg:grid-cols-[minmax(260px,1.6fr)_150px_minmax(170px,0.8fr)_minmax(170px,0.8fr)_auto]">
          {Array.from({ length: 5 }).map((_, index) => (
            <div key={index} className="h-10 rounded-[9px] bg-[#e8ecea]" />
          ))}
        </div>

        {Array.from({ length: 6 }).map((_, index) => (
          <div
            key={index}
            className="grid min-h-[66px] grid-cols-[1.4fr_1.3fr_0.7fr_0.7fr_0.8fr] items-center gap-5 border-b border-[#e8ebe9] px-5 last:border-b-0"
          >
            <div className="flex items-center gap-3">
              <span className="size-9 rounded-[9px] bg-[#e8ecea]" />

              <span className="grid flex-1 gap-2">
                <span className="h-2.5 w-28 rounded bg-[#e4e9e7]" />
                <span className="h-2 w-20 rounded bg-[#eef1ef]" />
              </span>
            </div>

            <span className="h-2.5 w-40 rounded bg-[#e8ecea]" />
            <span className="h-6 w-16 rounded-full bg-[#e8ecea]" />
            <span className="h-2.5 w-20 rounded bg-[#e8ecea]" />
            <span className="ml-auto h-8 w-24 rounded-[8px] bg-[#e8ecea]" />
          </div>
        ))}
      </section>
    </div>
  );
}

function buildUsersHref(filters: UsersListFilters): string {
  const params = new URLSearchParams();

  if (filters.search.trim()) {
    params.set("search", filters.search.trim());
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.createdFrom) {
    params.set("createdFrom", filters.createdFrom);
  }

  if (filters.createdTo) {
    params.set("createdTo", filters.createdTo);
  }

  if (filters.page > 1) {
    params.set("page", String(filters.page));
  }

  const query = params.toString();

  return query ? `${ADMIN_ROUTES.users}?${query}` : ADMIN_ROUTES.users;
}

function buildUserDetailsHref(userId: string, returnTo: string): string {
  return `${ADMIN_ROUTES.userDetails(
    userId,
  )}?returnTo=${encodeURIComponent(returnTo)}`;
}

function formatCreatedAt(value: string): string {
  const date = new Date(value);

  return Number.isNaN(date.getTime()) ? "—" : dateFormatter.format(date);
}

function getInitials(fullName: string): string {
  return fullName
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((part) => part.charAt(0))
    .join("")
    .toUpperCase();
}

function getVisiblePages(currentPage: number, totalPages: number): number[] {
  if (totalPages <= 5) {
    return Array.from({
      length: totalPages,
    }).map((_, index) => index + 1);
  }

  const start = Math.max(1, Math.min(currentPage - 2, totalPages - 4));

  return Array.from({
    length: 5,
  }).map((_, index) => start + index);
}
