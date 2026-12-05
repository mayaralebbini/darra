"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import {
  AlertCircle,
  Building2,
  CalendarDays,
  Car,
  Check,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Eye,
  FileText,
  Home,
  LoaderCircle,
  RotateCcw,
  Search,
  ShieldCheck,
  Store,
  Tractor,
  UserRound,
} from "lucide-react";
import { useState, useTransition, type FormEvent, type ReactNode } from "react";

import {
  ADMIN_RENTAL_CATEGORIES,
  RENTAL_CATEGORY_LABELS,
  rentalCategoryLabel,
  rentalPerUnitLabel,
  rentalSubtypeLabel,
  type AdminRentalCategory,
  type AdminRentalPricingUnit,
} from "@/lib/constants/rental-categories";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export type AdminRentalStatus =
  | "DRAFT"
  | "WAITING_FOR_TENANT_VERIFICATION"
  | "TENANT_VERIFICATION_REJECTED"
  | "WAITING_FOR_TENANT_REVIEW"
  | "RETURNED_WITH_NOTES"
  | "APPROVED"
  | "READY_TO_START"
  | "ACTIVE"
  | "EXPIRED"
  | "TERMINATION_REQUESTED"
  | "TERMINATION_REJECTED"
  | "TERMINATED"
  | "CANCELLED";

export type AdminRentalPropertyType =
  "APARTMENT" | "STUDIO" | "HOUSE" | "VILLA" | "OTHER";

export type RentalStatusFilter = "ALL" | AdminRentalStatus;

export type RentalPropertyTypeFilter = "ALL" | AdminRentalPropertyType;

export type RentalCategoryFilter = "ALL" | AdminRentalCategory;

export type AdminRentalParty = {
  id: string;
  fullName: string;
  username: string;
};

export type AdminRentalPropertySummary = {
  name: string;
  /** Legacy residential type; null for non-residential categories. */
  type: AdminRentalPropertyType | null;
  category: AdminRentalCategory;
  subtype: string | null;
  governorate: string;
  cityArea: string;
};

export type AdminManagedRental = {
  id: string;
  displayId: string;
  revisionNumber: number;
  contractName: string;

  landlord: AdminRentalParty;
  tenant: AdminRentalParty | null;

  status: AdminRentalStatus;

  property: AdminRentalPropertySummary | null;

  /** Legacy monthly fields: null for DAY / WEEK contracts. */
  monthlyRent: number | null;
  paymentFrequencyMonths: number | null;

  pricingUnit: AdminRentalPricingUnit;
  unitPrice: number;
  billingEveryUnits: number | null;

  startDate: string;
  endDate: string;
};

export type AdminRentalsListData = {
  items: AdminManagedRental[];

  totalContracts: number;

  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
};

export type RentalsListFilters = {
  search: string;
  status: RentalStatusFilter;
  category: RentalCategoryFilter;
  propertyType: RentalPropertyTypeFilter;
  startFrom: string;
  startTo: string;
  page: number;
};

export function RentalContractsManagement({
  data,
  filters,
}: {
  data: AdminRentalsListData | null;
  filters: RentalsListFilters;
}) {
  const router = useRouter();

  const [isNavigating, startNavigation] = useTransition();

  const [draftFilters, setDraftFilters] = useState(() => ({
    search: filters.search,
    status: filters.status,
    category: filters.category,
    propertyType: filters.propertyType,
    startFrom: filters.startFrom,
    startTo: filters.startTo,
  }));

  const [filterError, setFilterError] = useState<string | null>(null);

  const returnTo = buildRentalsHref(filters);

  function handleApplyFilters(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    if (
      draftFilters.startFrom &&
      draftFilters.startTo &&
      draftFilters.startFrom > draftFilters.startTo
    ) {
      setFilterError("The Start From date cannot be after the Start To date.");

      return;
    }

    setFilterError(null);

    startNavigation(() => {
      router.push(
        buildRentalsHref({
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
      category: "ALL",
      propertyType: "ALL",
      startFrom: "",
      startTo: "",
    });

    setFilterError(null);

    startNavigation(() => {
      router.push(ADMIN_ROUTES.rentals);
    });
  }

  function handlePageChange(page: number) {
    if (page < 1 || page === filters.page) {
      return;
    }

    startNavigation(() => {
      router.push(
        buildRentalsHref({
          ...filters,
          page,
        }),
      );
    });
  }

  return (
    <div className="space-y-4">
      <RentalContractsHeader totalContracts={data?.totalContracts ?? null} />

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
        <form
          onSubmit={handleApplyFilters}
          className="border-b border-[#e1e6e3] bg-[#fbfcfa] px-5 py-4"
        >
          <div className="grid gap-3 xl:grid-cols-[1.6fr_200px_170px_170px_160px_160px]">
            <TextFilter
              label="Contract / Party"
              value={draftFilters.search}
              placeholder="Display ID, contract, landlord, or tenant"
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  search: value,
                }))
              }
            />

            <FilterSelect
              label="Status"
              value={draftFilters.status}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  status: value as RentalStatusFilter,
                }))
              }
              options={[
                ["ALL", "All statuses"],
                ["DRAFT", "Draft"],
                [
                  "WAITING_FOR_TENANT_VERIFICATION",
                  "Awaiting tenant verification",
                ],
                ["TENANT_VERIFICATION_REJECTED", "Verification rejected"],
                ["WAITING_FOR_TENANT_REVIEW", "Awaiting tenant review"],
                ["RETURNED_WITH_NOTES", "Returned with notes"],
                ["APPROVED", "Approved"],
                ["READY_TO_START", "Ready to start"],
                ["ACTIVE", "Active"],
                ["EXPIRED", "Expired"],
                ["TERMINATION_REQUESTED", "Termination requested"],
                ["TERMINATION_REJECTED", "Termination rejected"],
                ["TERMINATED", "Terminated"],
                ["CANCELLED", "Cancelled"],
              ]}
            />

            <FilterSelect
              label="Category"
              value={draftFilters.category}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  category: value as RentalCategoryFilter,
                }))
              }
              options={[
                ["ALL", "All categories"],
                ...ADMIN_RENTAL_CATEGORIES.map(
                  (category) =>
                    [category, RENTAL_CATEGORY_LABELS[category]] as const,
                ),
              ]}
            />

            <FilterSelect
              label="Property Type"
              value={draftFilters.propertyType}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  propertyType: value as RentalPropertyTypeFilter,
                }))
              }
              options={[
                ["ALL", "All types"],
                ["APARTMENT", "Apartment"],
                ["STUDIO", "Studio"],
                ["HOUSE", "House"],
                ["VILLA", "Villa"],
                ["OTHER", "Other"],
              ]}
            />

            <DateFilter
              label="Start From"
              value={draftFilters.startFrom}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  startFrom: value,
                }))
              }
            />

            <DateFilter
              label="Start To"
              value={draftFilters.startTo}
              onChange={(value) =>
                setDraftFilters((current) => ({
                  ...current,
                  startTo: value,
                }))
              }
            />
          </div>

          <div className="mt-3 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div>
              {filterError ? (
                <p
                  role="alert"
                  className="text-[9px] font-medium text-[#8a6258]"
                >
                  {filterError}
                </p>
              ) : (
                <p className="text-[8px] text-[#899599]">
                  Oversight only. Contract lifecycle actions remain with the
                  landlord and tenant.
                </p>
              )}
            </div>

            <div className="flex items-center gap-2">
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
                className="inline-flex h-10 items-center justify-center rounded-[9px] px-3 text-[10px] font-medium text-[#657278] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:opacity-50"
              >
                Clear
              </button>
            </div>
          </div>
        </form>

        {data === null ? (
          <RentalContractsErrorState onRetry={() => router.refresh()} />
        ) : data.totalContracts === 0 ? (
          <RentalContractsEmptyState />
        ) : data.pagination.total === 0 ? (
          <RentalContractsFilteredEmptyState onClear={handleClearFilters} />
        ) : (
          <>
            <RentalContractsTable rentals={data.items} returnTo={returnTo} />

            <RentalContractsPagination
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

function RentalContractsHeader({
  totalContracts,
}: {
  totalContracts: number | null;
}) {
  return (
    <header className="flex flex-col justify-between gap-4 pb-2 sm:flex-row sm:items-end">
      <div>
        <h1 className="text-[34px] font-semibold leading-none tracking-[-0.04em] text-[#101820] sm:text-[40px]">
          Rental Contracts
        </h1>

        <p className="mt-3 max-w-3xl text-[12px] leading-5 text-[#657278]">
          Monitor rental contracts, parties, property details, and lifecycle
          status across DARRA.
        </p>
      </div>

      <div className="flex flex-wrap items-center gap-2">
        <span className="inline-flex items-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-3.5 py-2.5 text-[11px] text-[#657278] shadow-[0_4px_12px_rgba(16,24,32,0.035)]">
          <FileText aria-hidden="true" className="size-4 stroke-[1.7]" />
          <strong className="font-semibold text-[#26343d]">
            {totalContracts === null
              ? "-"
              : new Intl.NumberFormat("en-US").format(totalContracts)}
          </strong>
          contracts
        </span>

        <span className="inline-flex items-center gap-1.5 rounded-full border border-[#d3dfdc] bg-[#edf3f1] px-3.5 py-2.5 text-[9px] font-semibold uppercase tracking-[0.08em] text-[#50665f]">
          <ShieldCheck aria-hidden="true" className="size-3.5" />
          Read-only
        </span>
      </div>
    </header>
  );
}

function RentalContractsTable({
  rentals,
  returnTo,
}: {
  rentals: AdminManagedRental[];
  returnTo: string;
}) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full min-w-[1300px] border-collapse text-left">
        <thead>
          <tr className="border-b border-[#e1e6e3] text-[9px] font-medium uppercase tracking-[0.1em] text-[#849095]">
            <th className="px-5 py-3.5 font-medium">Contract</th>

            <th className="px-4 py-3.5 font-medium">Category</th>

            <th className="px-4 py-3.5 font-medium">Property</th>

            <th className="px-4 py-3.5 font-medium">Landlord</th>

            <th className="px-4 py-3.5 font-medium">Tenant</th>

            <th className="min-w-[175px] px-4 py-3.5 font-medium">Status</th>

            <th className="px-4 py-3.5 font-medium">Price</th>

            <th className="px-4 py-3.5 font-medium">Contract Period</th>

            <th className="px-5 py-3.5 text-right font-medium">Details</th>
          </tr>
        </thead>

        <tbody>
          {rentals.map((rental) => (
            <RentalRow key={rental.id} rental={rental} returnTo={returnTo} />
          ))}
        </tbody>
      </table>
    </div>
  );
}

function RentalRow({
  rental,
  returnTo,
}: {
  rental: AdminManagedRental;
  returnTo: string;
}) {
  return (
    <tr className="border-b border-[#e8ebe9] transition last:border-b-0 hover:bg-[#f8faf8]">
      <td className="px-5 py-3.5">
        <strong className="block max-w-[190px] truncate text-[11px] font-semibold text-[#26343d]">
          {rental.contractName}
        </strong>

        <span className="mt-1 block font-mono text-[9px] text-[#849095]">
          {rental.displayId}
        </span>
      </td>

      <td className="px-4 py-3.5">
        <CategoryBadge category={rental.property?.category ?? "RESIDENTIAL"} />
      </td>

      <td className="px-4 py-3.5">
        {rental.property ? (
          <div className="flex items-center gap-2">
            <span className="flex size-7 shrink-0 items-center justify-center rounded-[7px] bg-[#eef2f0] text-[#536a66]">
              <PropertyIcon property={rental.property} />
            </span>

            <span className="min-w-0">
              <strong className="block max-w-[150px] truncate text-[10px] font-medium text-[#35454b]">
                {rental.property.name}
              </strong>

              <small className="mt-1 block max-w-[170px] truncate text-[9px] text-[#839095]">
                {formatPropertySubtype(rental.property)}
                {" \u00B7 "}
                {rental.property.cityArea}, {rental.property.governorate}
              </small>
            </span>
          </div>
        ) : (
          <div className="flex items-center gap-2">
            <span className="flex size-7 shrink-0 items-center justify-center rounded-[7px] bg-[#eef2f0] text-[#7c898e]">
              <Building2 className="size-3.5 stroke-[1.7]" />
            </span>

            <span>
              <strong className="block text-[10px] font-medium text-[#758287]">
                Property unavailable
              </strong>

              <small className="mt-1 block text-[9px] text-[#9aa4a7]">
                No snapshot
              </small>
            </span>
          </div>
        )}
      </td>

      <td className="px-4 py-3.5">
        <Party party={rental.landlord} />
      </td>

      <td className="px-4 py-3.5">
        {rental.tenant ? (
          <Party party={rental.tenant} />
        ) : (
          <div>
            <strong className="block text-[10px] font-medium text-[#758287]">
              Not linked
            </strong>

            <small className="mt-1 block text-[9px] text-[#9aa4a7]">
              Awaiting tenant
            </small>
          </div>
        )}
      </td>

      <td className="px-4 py-3.5">
        <StatusBadge status={rental.status} />
      </td>

      <td className="px-4 py-3.5">
        <strong className="whitespace-nowrap text-[11px] font-semibold text-[#35454b]">
          JOD {moneyFormatter.format(rental.unitPrice)}
        </strong>

        <small className="mt-1 block whitespace-nowrap text-[9px] text-[#899599]">
          {rentalPerUnitLabel(rental.pricingUnit)}
        </small>
      </td>

      <td className="px-4 py-3.5">
        <span className="block whitespace-nowrap text-[10px] text-[#536167]">
          {formatDate(rental.startDate)}
        </span>

        <small className="mt-1 block whitespace-nowrap text-[9px] text-[#899599]">
          to {formatDate(rental.endDate)}
        </small>
      </td>

      <td className="px-5 py-3.5 text-right">
        <Link
          href={buildRentalDetailsHref(rental.id, returnTo)}
          aria-label={`View ${rental.displayId} details`}
          className="inline-flex h-8 items-center gap-1.5 rounded-[8px] border border-[#d9dfdc] bg-white px-3 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
        >
          <Eye aria-hidden="true" className="size-3.5 stroke-[1.7]" />
          View
        </Link>
      </td>
    </tr>
  );
}

function Party({ party }: { party: AdminRentalParty }) {
  return (
    <div className="flex items-center gap-2">
      <span className="flex size-7 shrink-0 items-center justify-center rounded-[7px] bg-[#eef2f0] text-[#536a66]">
        <UserRound aria-hidden="true" className="size-3.5 stroke-[1.7]" />
      </span>

      <span className="min-w-0">
        <strong className="block max-w-[120px] truncate text-[10px] font-medium text-[#35454b]">
          {party.fullName}
        </strong>

        <small className="mt-1 block max-w-[120px] truncate text-[9px] text-[#839095]">
          @{party.username}
        </small>
      </span>
    </div>
  );
}

function TextFilter({
  label,
  value,
  placeholder,
  onChange,
}: {
  label: string;
  value: string;
  placeholder: string;
  onChange: (value: string) => void;
}) {
  return (
    <label className="grid gap-1.5">
      <span className="text-[9px] font-medium text-[#536167]">{label}</span>

      <span className="relative">
        <Search className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 stroke-[1.7] text-[#7c898e]" />

        <input
          type="search"
          value={value}
          onChange={(event) => onChange(event.target.value)}
          placeholder={placeholder}
          className="h-10 w-full rounded-[9px] border border-[#d9dfdc] bg-white pl-9 pr-3 text-[10px] text-[#26343d] outline-none transition placeholder:text-[#9aa4a7] focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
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
      <span className="text-[9px] font-medium text-[#536167]">{label}</span>

      <span className="relative">
        <select
          value={value}
          onChange={(event) => onChange(event.target.value)}
          className="h-10 w-full appearance-none rounded-[9px] border border-[#d9dfdc] bg-white px-3 pr-8 text-[10px] text-[#26343d] outline-none transition focus:border-[#91a6a2] focus:ring-2 focus:ring-[#6f8987]/15"
        >
          {options.map(([optionValue, text]) => (
            <option key={optionValue} value={optionValue}>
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
      <span className="text-[9px] font-medium text-[#536167]">{label}</span>

      <span className="relative">
        <CalendarDays className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-[#7c898e]" />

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

function StatusBadge({ status }: { status: AdminRentalStatus }) {
  return (
    <span
      className={`inline-flex min-h-7 max-w-[185px] items-center whitespace-nowrap rounded-full border px-3 py-1.5 text-[9px] font-semibold leading-4 ${statusTone(
        status,
      )}`}
    >
      {statusLabel(status)}
    </span>
  );
}

function RentalContractsPagination({
  pagination,
  isNavigating,
  onPageChange,
}: {
  pagination: AdminRentalsListData["pagination"];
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
        {"\u2013"}
        <strong className="font-semibold text-[#35454b]">
          {rangeEnd}
        </strong> of{" "}
        <strong className="font-semibold text-[#35454b]">
          {pagination.total}
        </strong>{" "}
        contracts
      </p>

      <nav
        className="flex items-center gap-1"
        aria-label="Rental contracts pagination"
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
      className="inline-flex size-8 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white text-[#657278] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:cursor-not-allowed disabled:opacity-40"
    >
      {children}
    </button>
  );
}

function RentalContractsEmptyState() {
  return (
    <div className="px-5 py-16 text-center">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#eef2f0] text-[#536a66]">
        <Building2 className="size-5 stroke-[1.7]" />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        No rental contracts found.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        Rental contracts will appear here when they become available.
      </p>
    </div>
  );
}

function RentalContractsFilteredEmptyState({
  onClear,
}: {
  onClear: () => void;
}) {
  return (
    <div className="px-5 py-16 text-center">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#eef2f0] text-[#536a66]">
        <Search className="size-5 stroke-[1.7]" />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        No rental contracts match these filters.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        Adjust the criteria or clear the filters.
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

function RentalContractsErrorState({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="px-5 py-16 text-center" role="alert">
      <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#f2ece9] text-[#8a6d61]">
        <AlertCircle className="size-5 stroke-[1.7]" />
      </span>

      <h2 className="mt-4 text-[13px] font-semibold text-[#101820]">
        We could not load rental contracts.
      </h2>

      <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
        The rental contracts list is temporarily unavailable. Try loading it
        again.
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

export function RentalContractsManagementSkeleton() {
  return (
    <div
      className="animate-pulse space-y-4"
      aria-label="Loading rental contracts"
    >
      <header className="flex flex-col justify-between gap-4 pb-2 sm:flex-row sm:items-end">
        <div>
          <div className="h-10 w-64 rounded bg-[#e6eae8]" />

          <div className="mt-3 h-4 w-[min(520px,70vw)] rounded bg-[#edf0ef]" />
        </div>

        <div className="flex gap-2">
          <div className="h-10 w-32 rounded-[9px] bg-[#e6eae8]" />
          <div className="h-10 w-24 rounded-full bg-[#e6eae8]" />
        </div>
      </header>

      <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white">
        <div className="grid gap-3 border-b border-[#e1e6e3] bg-[#fbfcfa] px-5 py-4 xl:grid-cols-[1.6fr_200px_170px_170px_160px_160px]">
          {Array.from({
            length: 6,
          }).map((_, index) => (
            <div key={index} className="h-10 rounded-[9px] bg-[#e8ecea]" />
          ))}
        </div>

        {Array.from({
          length: 6,
        }).map((_, index) => (
          <div
            key={index}
            className="grid min-h-[64px] grid-cols-[1.3fr_0.8fr_1.3fr_0.9fr_0.9fr_1fr_0.8fr_1fr_0.5fr] items-center gap-5 border-b border-[#e8ebe9] px-5 last:border-b-0"
          >
            {Array.from({
              length: 9,
            }).map((__, cell) => (
              <span key={cell} className="h-3 rounded bg-[#e8ecea]" />
            ))}
          </div>
        ))}
      </section>
    </div>
  );
}

function PropertyIcon({
  property,
}: {
  property: AdminRentalPropertySummary;
}) {
  if (property.category === "VEHICLE") {
    return <Car className="size-3.5 stroke-[1.7]" />;
  }

  if (property.category === "MACHINERY") {
    return <Tractor className="size-3.5 stroke-[1.7]" />;
  }

  if (property.category === "COMMERCIAL") {
    return <Store className="size-3.5 stroke-[1.7]" />;
  }

  if (property.type === "APARTMENT" || property.type === "STUDIO") {
    return <Building2 className="size-3.5 stroke-[1.7]" />;
  }

  return <Home className="size-3.5 stroke-[1.7]" />;
}

function CategoryBadge({ category }: { category: AdminRentalCategory }) {
  return (
    <span className="inline-flex min-h-7 items-center whitespace-nowrap rounded-full border border-[#d9dfdc] bg-[#f1f3f2] px-3 py-1.5 text-[9px] font-semibold leading-4 text-[#536167]">
      {rentalCategoryLabel(category)}
    </span>
  );
}

const moneyFormatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

const dateFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
  timeZone: "UTC",
});

function formatDate(value: string): string {
  const date = new Date(`${value}T00:00:00.000Z`);

  return Number.isNaN(date.getTime()) ? "-" : dateFormatter.format(date);
}

function formatPropertySubtype(property: AdminRentalPropertySummary): string {
  return rentalSubtypeLabel(property.subtype ?? property.type);
}

function statusLabel(status: AdminRentalStatus): string {
  const labels: Record<AdminRentalStatus, string> = {
    DRAFT: "Draft",
    WAITING_FOR_TENANT_VERIFICATION: "Awaiting verification",
    TENANT_VERIFICATION_REJECTED: "Verification rejected",
    WAITING_FOR_TENANT_REVIEW: "Awaiting tenant review",
    RETURNED_WITH_NOTES: "Returned with notes",
    APPROVED: "Approved",
    READY_TO_START: "Ready to start",
    ACTIVE: "Active",
    EXPIRED: "Expired",
    TERMINATION_REQUESTED: "Termination requested",
    TERMINATION_REJECTED: "Termination rejected",
    TERMINATED: "Terminated",
    CANCELLED: "Cancelled",
  };

  return labels[status];
}

function statusTone(status: AdminRentalStatus): string {
  if (
    status === "ACTIVE" ||
    status === "APPROVED" ||
    status === "READY_TO_START"
  ) {
    return "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]";
  }

  if (
    status === "WAITING_FOR_TENANT_VERIFICATION" ||
    status === "WAITING_FOR_TENANT_REVIEW" ||
    status === "TERMINATION_REQUESTED"
  ) {
    return "border-[#dddccf] bg-[#f5f4ec] text-[#706d52]";
  }

  if (
    status === "TENANT_VERIFICATION_REJECTED" ||
    status === "RETURNED_WITH_NOTES" ||
    status === "TERMINATION_REJECTED"
  ) {
    return "border-[#e2d7d1] bg-[#f5efec] text-[#80665d]";
  }

  return "border-[#d9dfdc] bg-[#f1f3f2] text-[#657278]";
}

function buildRentalsHref(filters: RentalsListFilters): string {
  const params = new URLSearchParams();

  if (filters.search.trim()) {
    params.set("search", filters.search.trim());
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.category !== "ALL") {
    params.set("category", filters.category);
  }

  if (filters.propertyType !== "ALL") {
    params.set("propertyType", filters.propertyType);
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

  return query ? `${ADMIN_ROUTES.rentals}?${query}` : ADMIN_ROUTES.rentals;
}

function buildRentalDetailsHref(rentalId: string, returnTo: string): string {
  const params = new URLSearchParams({
    returnTo,
  });

  return `${ADMIN_ROUTES.rentalDetails(rentalId)}?${params.toString()}`;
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
