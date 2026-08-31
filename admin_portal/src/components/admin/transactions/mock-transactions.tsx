"use client";

import Link from "next/link";
import {
  AlertCircle,
  ArrowDownLeft,
  ArrowUpRight,
  ArrowUpRightFromSquare,
  CalendarDays,
  Check,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  LoaderCircle,
  Network,
  ReceiptText,
  RotateCcw,
  Search,
  UserRound,
  UsersRound,
  type LucideIcon,
} from "lucide-react";
import { useRouter } from "next/navigation";
import {
  useMemo,
  useState,
  useTransition,
  type FormEvent,
  type ReactNode,
} from "react";

import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export type TransactionModule = "JAM3ETE" | "RENTALS";
export type TransactionDirection = "CREDIT" | "DEBIT";
export type TransactionStatus = "COMPLETED" | "PENDING" | "FAILED";

export type AdminTransactionListItem = {
  id: string;
  title: string;
  user: {
    id: string;
    fullName: string;
    username: string;
  };
  module: TransactionModule;
  direction: TransactionDirection;
  amount: number;
  currencyCode: "JOD";
  status: TransactionStatus;
  sourceObjectId: string;
  sourceDisplayName: string;
  sourceKind: "ASSOCIATION" | "RENTAL";
  occurredAt: string;
};

export type AdminTransactionsListData = {
  items: AdminTransactionListItem[];
  totalTransactions: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
};

export type TransactionsListFilters = {
  transactionId: string;
  user: string;
  module: "ALL" | TransactionModule;
  direction: "ALL" | TransactionDirection;
  status: "ALL" | TransactionStatus;
  from: string;
  to: string;
  sourceObjectId: string;
  page: number;
};

const dateTimeFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
  hour: "numeric",
  minute: "2-digit",
  timeZone: "UTC",
});

const moneyFormatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

export function MockTransactions({
  data,
  filters,
}: {
  data: AdminTransactionsListData | null;
  filters: TransactionsListFilters;
}) {
  const router = useRouter();
  const [isNavigating, startNavigation] = useTransition();

  const [draftFilters, setDraftFilters] = useState(() => ({
    transactionId: filters.transactionId,
    user: filters.user,
    module: filters.module,
    direction: filters.direction,
    status: filters.status,
    from: filters.from,
    to: filters.to,
  }));

  const [filterError, setFilterError] = useState<string | null>(null);

  const currentListHref = useMemo(
    () => buildTransactionsHref(filters),
    [filters],
  );

  function handleApply(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    if (
      draftFilters.from &&
      draftFilters.to &&
      draftFilters.from > draftFilters.to
    ) {
      setFilterError(
        "The From date cannot be after the To date.",
      );
      return;
    }

    setFilterError(null);

    startNavigation(() => {
      router.push(
        buildTransactionsHref({
          ...draftFilters,
          sourceObjectId: filters.sourceObjectId,
          page: 1,
        }),
      );
    });
  }

  function handleClear() {
    setDraftFilters({
      transactionId: "",
      user: "",
      module: "ALL",
      direction: "ALL",
      status: "ALL",
      from: "",
      to: "",
    });

    setFilterError(null);

    startNavigation(() => {
      router.push(ADMIN_ROUTES.transactions);
    });
  }

  function handlePageChange(page: number) {
    if (page < 1 || page === filters.page) {
      return;
    }

    startNavigation(() => {
      router.push(
        buildTransactionsHref({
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
            Mock Transactions
          </h1>

          <p className="mt-3 max-w-3xl text-[12px] leading-5 text-[#657278]">
            Review simulated deductions, credits, failures, and source
            activity across DARRA.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <span className="inline-flex items-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-3 py-2 text-[10px] text-[#657278] shadow-[0_4px_12px_rgba(16,24,32,0.035)]">
            <ReceiptText
              aria-hidden="true"
              className="size-4 stroke-[1.7]"
            />

            <strong className="font-semibold text-[#26343d]">
              {data?.totalTransactions ?? "—"}
            </strong>

            simulated transactions
          </span>

          <span className="rounded-full border border-[#d3dfdc] bg-[#edf3f1] px-3 py-2 text-[8px] font-semibold uppercase tracking-[0.08em] text-[#50665f]">
            Simulated only
          </span>
        </div>
      </header>

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
        <form
          onSubmit={handleApply}
          className="border-b border-[#e1e6e3] bg-[#fbfcfa] px-5 py-4"
        >
          <div className="grid gap-3 xl:grid-cols-[1.25fr_1.15fr_150px_150px_150px]">
            <TextFilter
              label="Transaction ID"
              value={draftFilters.transactionId}
              placeholder="Exact or partial ID"
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  transactionId: value,
                }))
              }
            />

            <TextFilter
              label="User"
              value={draftFilters.user}
              placeholder="User ID or username"
              icon="user"
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  user: value,
                }))
              }
            />

            <FilterSelect
              label="Module"
              value={draftFilters.module}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  module: value as TransactionsListFilters["module"],
                }))
              }
              options={[
                ["ALL", "All"],
                ["JAM3ETE", "Jam3ete"],
                ["RENTALS", "Rentals"],
              ]}
            />

            <FilterSelect
              label="Direction"
              value={draftFilters.direction}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  direction:
                    value as TransactionsListFilters["direction"],
                }))
              }
              options={[
                ["ALL", "All"],
                ["CREDIT", "Credit"],
                ["DEBIT", "Deduction"],
              ]}
            />

            <FilterSelect
              label="Status"
              value={draftFilters.status}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  status: value as TransactionsListFilters["status"],
                }))
              }
              options={[
                ["ALL", "All"],
                ["COMPLETED", "Completed"],
                ["PENDING", "Pending"],
                ["FAILED", "Failed"],
              ]}
            />
          </div>

          <div className="mt-3 flex flex-col gap-3 lg:flex-row lg:items-end lg:justify-between">
            <div className="grid gap-3 sm:grid-cols-2 lg:w-[390px]">
              <DateFilter
                label="From"
                value={draftFilters.from}
                onChange={(value) =>
                  setDraftFilters((current) => ({
                    ...current,
                    from: value,
                  }))
                }
              />

              <DateFilter
                label="To"
                value={draftFilters.to}
                onChange={(value) =>
                  setDraftFilters((current) => ({
                    ...current,
                    to: value,
                  }))
                }
              />
            </div>

            <div className="flex items-center gap-2">
              <button
                type="submit"
                disabled={isNavigating}
                className="inline-flex h-10 items-center justify-center gap-2 rounded-[9px] bg-[#101820] px-4 text-[10px] font-medium text-white transition hover:bg-[#26343d] disabled:cursor-wait disabled:opacity-60"
              >
                {isNavigating ? (
                  <LoaderCircle
                    aria-hidden="true"
                    className="size-3.5 animate-spin"
                  />
                ) : (
                  <Check
                    aria-hidden="true"
                    className="size-3.5"
                  />
                )}
                Apply Filters
              </button>

              <button
                type="button"
                onClick={handleClear}
                disabled={isNavigating}
                className="inline-flex h-10 items-center justify-center rounded-[9px] px-3 text-[10px] font-medium text-[#657278] transition hover:bg-[#edf0ef] hover:text-[#101820] disabled:opacity-50"
              >
                Clear
              </button>
            </div>
          </div>

          {filterError ? (
            <p
              role="alert"
              className="mt-2 text-[9px] font-medium text-[#8a6258]"
            >
              {filterError}
            </p>
          ) : null}

          {filters.sourceObjectId ? (
            <div className="mt-3 flex items-center gap-2 text-[8px] text-[#7b878b]">
              <span className="rounded-full border border-[#d9dfdc] bg-white px-2.5 py-1 font-medium text-[#5f6f73]">
                Source scope applied
              </span>
              <span className="font-mono">
                {filters.sourceObjectId}
              </span>
            </div>
          ) : null}
        </form>

        {data === null ? (
          <TransactionsErrorState
            onRetry={() => router.refresh()}
          />
        ) : data.totalTransactions === 0 ? (
          <EmptyState />
        ) : data.pagination.total === 0 ? (
          <FilteredEmptyState onClear={handleClear} />
        ) : (
          <>
            <TransactionsTable
              transactions={data.items}
              currentListHref={currentListHref}
            />

            <TransactionsPagination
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

function TransactionsTable({
  transactions,
  currentListHref,
}: {
  transactions: AdminTransactionListItem[];
  currentListHref: string;
}) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full min-w-[1060px] border-collapse text-left">
        <thead>
          <tr className="border-b border-[#e1e6e3] text-[8px] font-medium uppercase tracking-[0.1em] text-[#849095]">
            <th className="px-5 py-3.5 font-medium">
              Transaction
            </th>
            <th className="px-4 py-3.5 font-medium">
              User
            </th>
            <th className="px-4 py-3.5 font-medium">
              Module
            </th>
            <th className="px-4 py-3.5 font-medium">
              Direction
            </th>
            <th className="px-4 py-3.5 font-medium">
              Amount
            </th>
            <th className="px-4 py-3.5 font-medium">
              Status
            </th>
            <th className="px-4 py-3.5 font-medium">
              Source
            </th>
            <th className="px-5 py-3.5 font-medium">
              Occurred
            </th>
          </tr>
        </thead>

        <tbody>
          {transactions.map((transaction) => (
            <TransactionRow
              key={transaction.id}
              transaction={transaction}
              currentListHref={currentListHref}
            />
          ))}
        </tbody>
      </table>
    </div>
  );
}

function TransactionRow({
  transaction,
  currentListHref,
}: {
  transaction: AdminTransactionListItem;
  currentListHref: string;
}) {
  const userHref = `${ADMIN_ROUTES.userDetails(
    transaction.user.id,
  )}?returnTo=${encodeURIComponent(currentListHref)}`;

  const associationHref =
    transaction.sourceKind === "ASSOCIATION"
      ? `${ADMIN_ROUTES.associationDetails(
          transaction.sourceObjectId,
        )}?returnTo=${encodeURIComponent(currentListHref)}`
      : null;

  return (
    <tr className="border-b border-[#e8ebe9] last:border-b-0 hover:bg-[#f8faf8]">
      <td className="px-5 py-3.5">
        <strong className="block text-[10px] font-semibold text-[#26343d]">
          {transaction.title}
        </strong>

        <span className="mt-1 block max-w-[190px] truncate font-mono text-[8px] text-[#849095]">
          {transaction.id}
        </span>
      </td>

      <td className="px-4 py-3.5">
        <Link
          href={userHref}
          className="group inline-flex items-center gap-2"
        >
          <span className="flex size-7 items-center justify-center rounded-[7px] bg-[#eef2f0] text-[#536a66]">
            <UserRound
              aria-hidden="true"
              className="size-3.5 stroke-[1.7]"
            />
          </span>

          <span>
            <strong className="block text-[9px] font-medium text-[#35454b] group-hover:text-[#101820]">
              {transaction.user.fullName}
            </strong>

            <small className="mt-1 block text-[8px] text-[#839095]">
              @{transaction.user.username}
            </small>
          </span>
        </Link>
      </td>

      <td className="px-4 py-3.5">
        <ModuleBadge module={transaction.module} />
      </td>

      <td className="px-4 py-3.5">
        <DirectionBadge direction={transaction.direction} />
      </td>

      <td className="px-4 py-3.5">
        <strong className="text-[10px] font-semibold text-[#35454b]">
          {transaction.currencyCode}{" "}
          {moneyFormatter.format(transaction.amount)}
        </strong>
      </td>

      <td className="px-4 py-3.5">
        <StatusBadge status={transaction.status} />
      </td>

      <td className="px-4 py-3.5">
        {associationHref ? (
          <Link
            href={associationHref}
            className="group inline-flex items-center gap-2 text-[9px] font-medium text-[#536167] hover:text-[#101820]"
          >
            <span className="max-w-[150px] truncate">
              {transaction.sourceDisplayName}
            </span>

            <ArrowUpRightFromSquare
              aria-hidden="true"
              className="size-3 stroke-[1.7] opacity-60"
            />
          </Link>
        ) : (
          <div>
            <span className="block max-w-[150px] truncate text-[9px] font-medium text-[#536167]">
              {transaction.sourceDisplayName}
            </span>

            <small className="mt-1 block text-[8px] text-[#899599]">
              Rental contract
            </small>
          </div>
        )}
      </td>

      <td className="px-5 py-3.5">
        <time className="text-[9px] text-[#657278]">
          {formatDateTime(transaction.occurredAt)}
        </time>
      </td>
    </tr>
  );
}

function TransactionsPagination({
  pagination,
  isNavigating,
  onPageChange,
}: {
  pagination: AdminTransactionsListData["pagination"];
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
        <strong className="text-[#35454b]">
          {rangeStart}
        </strong>
        {"–"}
        <strong className="text-[#35454b]">
          {rangeEnd}
        </strong>{" "}
        of{" "}
        <strong className="text-[#35454b]">
          {pagination.total}
        </strong>{" "}
        transactions
      </p>

      <nav
        className="flex items-center gap-1"
        aria-label="Transactions pagination"
      >
        <PageButton
          disabled={pagination.page <= 1 || isNavigating}
          label="Previous page"
          onClick={() => onPageChange(pagination.page - 1)}
        >
          <ChevronLeft className="size-4" />
        </PageButton>

        {pages.map((pageNumber) => {
          const active = pageNumber === pagination.page;

          return (
            <button
              key={pageNumber}
              type="button"
              disabled={isNavigating}
              onClick={() => onPageChange(pageNumber)}
              aria-current={active ? "page" : undefined}
              className={`inline-flex size-8 items-center justify-center rounded-[8px] text-[9px] font-semibold disabled:cursor-wait disabled:opacity-60 ${
                active
                  ? "bg-[#101820] text-white"
                  : "border border-[#d9dfdc] bg-white text-[#657278] hover:bg-[#edf0ef]"
              }`}
            >
              {pageNumber}
            </button>
          );
        })}

        <PageButton
          disabled={
            pagination.totalPages === 0 ||
            pagination.page >= pagination.totalPages ||
            isNavigating
          }
          label="Next page"
          onClick={() => onPageChange(pagination.page + 1)}
        >
          <ChevronRight className="size-4" />
        </PageButton>
      </nav>
    </footer>
  );
}

function TextFilter({
  label,
  value,
  placeholder,
  onChange,
  icon = "search",
}: {
  label: string;
  value: string;
  placeholder: string;
  onChange: (value: string) => void;
  icon?: "search" | "user";
}) {
  const Icon = icon === "user" ? UserRound : Search;

  return (
    <label className="grid gap-1.5">
      <span className="text-[9px] font-medium text-[#536167]">
        {label}
      </span>

      <span className="relative">
        <Icon className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 stroke-[1.7] text-[#7c898e]" />

        <input
          value={value}
          onChange={(event) => onChange(event.target.value)}
          placeholder={placeholder}
          className="h-10 w-full rounded-[9px] border border-[#d9dfdc] bg-white pl-9 pr-3 text-[10px] text-[#26343d] outline-none placeholder:text-[#9aa4a7] focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
        />
      </span>
    </label>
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

      <span className="relative">
        <select
          value={value}
          onChange={(event) => onChange(event.target.value)}
          className="h-10 w-full appearance-none rounded-[9px] border border-[#d9dfdc] bg-white px-3 pr-8 text-[10px] text-[#26343d] outline-none"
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

        <ChevronDown className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 text-[#7c898e]" />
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

      <span className="relative">
        <CalendarDays className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-[#7c898e]" />

        <input
          type="date"
          value={value}
          onChange={(event) => onChange(event.target.value)}
          className="h-10 w-full rounded-[9px] border border-[#d9dfdc] bg-white pl-9 pr-2 text-[10px] text-[#536167]"
        />
      </span>
    </label>
  );
}

function ModuleBadge({
  module,
}: {
  module: TransactionModule;
}) {
  return (
    <span className="inline-flex min-h-6 items-center gap-1.5 rounded-full border border-[#d8e0dd] bg-[#f2f6f4] px-2.5 text-[8px] font-semibold text-[#536964]">
      {module === "JAM3ETE" ? (
        <UsersRound className="size-3" />
      ) : (
        <Network className="size-3" />
      )}

      {module === "JAM3ETE" ? "Jam3ete" : "Rentals"}
    </span>
  );
}

function DirectionBadge({
  direction,
}: {
  direction: TransactionDirection;
}) {
  const credit = direction === "CREDIT";

  return (
    <span
      className={`inline-flex min-h-6 items-center gap-1.5 rounded-full border px-2.5 text-[8px] font-semibold ${
        credit
          ? "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]"
          : "border-[#e1ddd8] bg-[#f4f1ef] text-[#74645d]"
      }`}
    >
      {credit ? (
        <ArrowDownLeft className="size-3" />
      ) : (
        <ArrowUpRight className="size-3" />
      )}

      {credit ? "Credit" : "Deduction"}
    </span>
  );
}

function StatusBadge({
  status,
}: {
  status: TransactionStatus;
}) {
  const styles: Record<TransactionStatus, string> = {
    COMPLETED:
      "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]",
    PENDING:
      "border-[#dddccf] bg-[#f5f4ec] text-[#706d52]",
    FAILED:
      "border-[#e2d7d1] bg-[#f5efec] text-[#80665d]",
  };

  return (
    <span
      className={`inline-flex min-h-6 items-center rounded-full border px-2.5 text-[8px] font-semibold ${styles[status]}`}
    >
      {status.charAt(0) + status.slice(1).toLowerCase()}
    </span>
  );
}

function PageButton({
  disabled,
  label,
  onClick,
  children,
}: {
  disabled: boolean;
  label: string;
  onClick: () => void;
  children: ReactNode;
}) {
  return (
    <button
      type="button"
      disabled={disabled}
      aria-label={label}
      onClick={onClick}
      className="inline-flex size-8 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white text-[#657278] hover:bg-[#edf0ef] disabled:cursor-not-allowed disabled:opacity-40"
    >
      {children}
    </button>
  );
}

function EmptyState() {
  return (
    <StatePanel
      icon={ReceiptText}
      title="No mock transactions found."
      description="Simulated transaction activity will appear here when available."
    />
  );
}

function FilteredEmptyState({
  onClear,
}: {
  onClear: () => void;
}) {
  return (
    <StatePanel
      icon={Search}
      title="No mock transactions match these filters."
      description="Adjust the criteria or clear the filters."
      action={onClear}
    />
  );
}

function TransactionsErrorState({
  onRetry,
}: {
  onRetry: () => void;
}) {
  return (
    <StatePanel
      icon={AlertCircle}
      title="We could not load mock transactions."
      description="Check your connection and try again."
      action={onRetry}
      actionLabel="Retry"
    />
  );
}

function StatePanel({
  icon: Icon,
  title,
  description,
  action,
  actionLabel = "Clear filters",
}: {
  icon: LucideIcon;
  title: string;
  description: string;
  action?: () => void;
  actionLabel?: string;
}) {
  return (
    <div className="px-5 py-16 text-center">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#eef2f0] text-[#536a66]">
        <Icon className="size-5 stroke-[1.7]" />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        {title}
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        {description}
      </p>

      {action ? (
        <button
          type="button"
          onClick={action}
          className="mt-4 inline-flex h-9 items-center gap-2 rounded-[8px] border border-[#d9dfdc] px-4 text-[10px] font-medium text-[#536167]"
        >
          <RotateCcw className="size-3.5" />
          {actionLabel}
        </button>
      ) : null}
    </div>
  );
}

export function MockTransactionsSkeleton() {
  return (
    <div
      className="animate-pulse space-y-4"
      aria-label="Loading mock transactions"
    >
      <header className="flex flex-col justify-between gap-4 pb-2 sm:flex-row sm:items-end">
        <div>
          <div className="h-10 w-72 rounded bg-[#e6eae8]" />
          <div className="mt-3 h-4 w-[min(620px,70vw)] rounded bg-[#edf0ef]" />
        </div>
        <div className="h-9 w-52 rounded-[9px] bg-[#e6eae8]" />
      </header>

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white">
        <div className="grid gap-3 border-b border-[#e1e6e3] bg-[#fbfcfa] px-5 py-4 xl:grid-cols-5">
          {Array.from({ length: 5 }).map((_, index) => (
            <div
              key={index}
              className="h-10 rounded-[9px] bg-[#e8ecea]"
            />
          ))}
        </div>

        {Array.from({ length: 6 }).map((_, index) => (
          <div
            key={index}
            className="grid min-h-[68px] grid-cols-8 items-center gap-5 border-b border-[#e8ebe9] px-5"
          >
            {Array.from({ length: 8 }).map((_, cellIndex) => (
              <div
                key={cellIndex}
                className="h-3 rounded bg-[#e8ecea]"
              />
            ))}
          </div>
        ))}
      </section>
    </div>
  );
}

function buildTransactionsHref(
  filters: TransactionsListFilters,
): string {
  const params = new URLSearchParams();

  if (filters.transactionId.trim()) {
    params.set(
      "transactionId",
      filters.transactionId.trim(),
    );
  }

  if (filters.user.trim()) {
    params.set("user", filters.user.trim());
  }

  if (filters.module !== "ALL") {
    params.set("module", filters.module);
  }

  if (filters.direction !== "ALL") {
    params.set("direction", filters.direction);
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.from) {
    params.set("from", filters.from);
  }

  if (filters.to) {
    params.set("to", filters.to);
  }

  if (filters.sourceObjectId) {
    params.set("sourceObjectId", filters.sourceObjectId);
  }

  if (filters.page > 1) {
    params.set("page", String(filters.page));
  }

  const query = params.toString();

  return query
    ? `${ADMIN_ROUTES.transactions}?${query}`
    : ADMIN_ROUTES.transactions;
}

function formatDateTime(value: string): string {
  const date = new Date(value);

  return Number.isNaN(date.getTime())
    ? "—"
    : dateTimeFormatter.format(date);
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
