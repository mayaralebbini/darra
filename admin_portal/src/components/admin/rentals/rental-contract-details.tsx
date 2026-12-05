"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, type ReactNode } from "react";
import {
  AlertCircle,
  ArrowLeft,
  Building2,
  CalendarDays,
  Car,
  ChevronDown,
  ChevronUp,
  CheckCircle2,
  CircleDollarSign,
  FileClock,
  FileText,
  History,
  ReceiptText,
  RotateCcw,
  ShieldCheck,
  Store,
  Tractor,
  UserRound,
  type LucideIcon,
} from "lucide-react";

import {
  rentalAttributeRows,
  rentalBillingLabel,
  rentalCategoryLabel,
  rentalPerUnitLabel,
  rentalPriceLabel,
  rentalPricingUnitLabel,
  rentalSubtypeLabel,
  type AdminRentalAttributes,
  type AdminRentalCategory,
  type AdminRentalPricingUnit,
} from "@/lib/constants/rental-categories";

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

export type AdminRentalPaymentStatus =
  | "SCHEDULED"
  | "DUE"
  | "PROCESSING"
  | "PAID"
  | "FAILED"
  | "RETRYING"
  | "OVERDUE";

export type AdminRentalTransactionType = "RENTAL_PAID" | "RENTAL_RECEIVED";

export type AdminRentalTransactionStatus = "COMPLETED" | "PENDING" | "FAILED";

export type AdminRentalTerminationStatus = "PENDING" | "APPROVED" | "REJECTED";

export type AdminRentalPartyRole = "LANDLORD" | "TENANT";

export type AdminRentalHistoryKind =
  | "CONTRACT_CREATED"
  | "TENANT_LINK"
  | "TENANT_REVIEW"
  | "REVISION"
  | "STATUS_CHANGE"
  | "TERMINATION"
  | "PAYMENT_STATUS"
  | "OTHER";

export type AdminRentalAuditActorType = "USER" | "ADMIN" | "SYSTEM";

export type AdminRentalParty = {
  id: string;
  fullName: string;
  username: string;
};

export type AdminRentalPropertyDetails = {
  name: string;
  /** Legacy residential type; null for non-residential categories. */
  type: AdminRentalPropertyType | null;
  category: AdminRentalCategory;
  subtype: string | null;
  governorate: string;
  cityArea: string;
  detailedAddress: string;
  buildingNumber: string | null;
  floorNumber: string | null;
  unitNumber: string | null;
  rooms: number | null;
  bathrooms: number | null;
  approximateAreaSqM: number | null;
  furnished: boolean;
  description: string | null;
  attributes: AdminRentalAttributes;
};

export type AdminRentalSchedulePayment = {
  id: string;
  paymentNumber: string;
  status: AdminRentalPaymentStatus;
  paidAt: string | null;
};

export type AdminRentalScheduleItem = {
  id: string;
  sequence: number;
  periodStart: string;
  periodEnd: string;
  scheduledDate: string;
  amount: number;
  status: AdminRentalPaymentStatus;
  payment: AdminRentalSchedulePayment | null;
};

export type AdminRentalRevisionDetails = {
  id: string;
  revisionNumber: number;
  contractName: string;
  startDate: string;
  endDate: string;
  /** Legacy monthly fields: null for DAY / WEEK contracts. */
  monthlyRent: number | null;
  paymentFrequencyMonths: number | null;
  scheduledPaymentAmount: number;
  pricingUnit: AdminRentalPricingUnit;
  unitPrice: number;
  billingEveryUnits: number | null;
  securityDepositAmount: number;
  description: string;
  terms: string;
  notes: string;
  upfrontReceived: boolean;
  upfrontAmount: number;
  upfrontFullMonthsCovered: number;
  upfrontRemainderAmount: number;
  firstDeductionDate: string | null;
  createdAt: string;
  property: AdminRentalPropertyDetails | null;
  schedule: AdminRentalScheduleItem[];
};

export type AdminRentalTransactionItem = {
  id: string;
  user: AdminRentalParty;
  type: AdminRentalTransactionType;
  status: AdminRentalTransactionStatus;
  title: string;
  amount: number;
  currencyCode: "JOD";
  occurredAt: string;
};

export type AdminRentalTerminationItem = {
  id: string;
  requester: AdminRentalParty;
  requesterRole: AdminRentalPartyRole;
  reason: string;
  status: AdminRentalTerminationStatus;
  decisionBy: AdminRentalParty | null;
  decisionNote: string | null;
  requestedAt: string;
  decidedAt: string | null;
  effectiveAt: string | null;
};

export type AdminRentalHistoryItem = {
  id: string;
  kind: AdminRentalHistoryKind;
  title: string;
  description: string;
  revisionNumber: number | null;
  occurredAt: string;
};

export type AdminRentalAuditItem = {
  id: string;
  actorType: AdminRentalAuditActorType;
  actor: AdminRentalParty | null;
  action: string;
  entityType: string;
  entityId: string | null;
  createdAt: string;
};

export type AdminRentalDetailsData = {
  id: string;
  displayId: string;
  status: AdminRentalStatus;

  landlord: AdminRentalParty;
  tenant: AdminRentalParty | null;

  tenantLinkedAt: string | null;
  approvedAt: string | null;
  readyToStartAt: string | null;
  activatedAt: string | null;
  expiredAt: string | null;
  terminatedAt: string | null;
  cancelledAt: string | null;

  createdAt: string;
  updatedAt: string;

  latestRevision: AdminRentalRevisionDetails;

  transactions: {
    total: number;
    items: AdminRentalTransactionItem[];
  };

  terminationRequests: AdminRentalTerminationItem[];
  historyEvents: AdminRentalHistoryItem[];
  auditEvents: AdminRentalAuditItem[];
};

export function RentalContractDetails({
  rental,
  returnTo,
}: {
  rental: AdminRentalDetailsData;
  returnTo: string;
}) {
  const [showAllSchedule, setShowAllSchedule] = useState(false);

  const revision = rental.latestRevision;
  const property = revision.property;

  const scheduleItems = showAllSchedule
    ? revision.schedule
    : revision.schedule.slice(0, 4);

  const paidScheduleItems = revision.schedule.filter(
    (item) => item.status === "PAID",
  ).length;

  const dueScheduleItems = revision.schedule.filter(
    (item) => item.status === "DUE" || item.status === "OVERDUE",
  ).length;

  const contractMonths = calculateContractMonths(
    revision.startDate,
    revision.endDate,
  );

  const timelineEvents = [
    ...rental.historyEvents.map((event) => ({
      id: `history:${event.id}`,
      title: event.title || humanizeEnum(event.kind),
      detail:
        event.revisionNumber === null
          ? event.description
          : `${event.description} | Revision ${event.revisionNumber}`,
      occurredAt: event.occurredAt,
    })),

    ...rental.auditEvents.map((event) => ({
      id: `audit:${event.id}`,
      title: humanizeEnum(event.action),
      detail: `${auditActorLabel(event)} | ${event.entityType}`,
      occurredAt: event.createdAt,
    })),
  ].sort(
    (left, right) =>
      new Date(right.occurredAt).getTime() -
      new Date(left.occurredAt).getTime(),
  );

  return (
    <div className="space-y-5">
      <header>
        <Link
          href={returnTo}
          className="inline-flex items-center gap-1.5 rounded-md text-[10px] font-medium text-[#657278] transition hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
        >
          <ArrowLeft className="size-3.5 stroke-[1.8]" />
          Rental Contracts
        </Link>

        <div className="mt-4 flex flex-col justify-between gap-4 xl:flex-row xl:items-end">
          <div>
            <div className="flex flex-wrap items-center gap-2">
              <h1 className="text-[34px] font-semibold leading-none tracking-[-0.04em] text-[#101820] sm:text-[40px]">
                {revision.contractName}
              </h1>

              <RentalStatusBadge status={rental.status} />
            </div>

            <div className="mt-3 flex flex-wrap items-center gap-x-4 gap-y-2 text-[10px] text-[#718086]">
              <span className="font-mono">{rental.displayId}</span>
              <span>Revision {revision.revisionNumber}</span>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <span className="inline-flex items-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-3.5 py-2.5 text-[10px] text-[#657278] shadow-[0_4px_12px_rgba(16,24,32,0.035)]">
              <FileText className="size-4 stroke-[1.7]" />
              Contract Details
            </span>

            <span className="inline-flex items-center gap-1.5 rounded-full border border-[#d3dfdc] bg-[#edf3f1] px-3.5 py-2.5 text-[9px] font-semibold uppercase tracking-[0.08em] text-[#50665f]">
              <ShieldCheck className="size-3.5" />
              Read-only
            </span>
          </div>
        </div>
      </header>

      <section className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <SummaryCard
          icon={CircleDollarSign}
          label={rentalPriceLabel(revision.pricingUnit)}
          value={`JOD ${moneyFormatter.format(revision.unitPrice)}`}
          detail={rentalBillingLabel(
            revision.pricingUnit,
            revision.billingEveryUnits,
          )}
        />

        <SummaryCard
          icon={CalendarDays}
          label="Contract Period"
          value={formatContractLength(
            revision.pricingUnit,
            revision.startDate,
            revision.endDate,
            contractMonths,
          )}
          detail={`${formatDateOnly(revision.startDate)} - ${formatDateOnly(
            revision.endDate,
          )}`}
        />

        <SummaryCard
          icon={ReceiptText}
          label="Schedule"
          value={`${revision.schedule.length} payments`}
          detail={`${paidScheduleItems} paid | ${dueScheduleItems} due`}
        />

        <SummaryCard
          icon={FileClock}
          label="Latest Revision"
          value={`Revision ${revision.revisionNumber}`}
          detail={
            rental.approvedAt
              ? `Approved ${formatDateTime(rental.approvedAt)}`
              : `Created ${formatDateTime(revision.createdAt)}`
          }
        />
      </section>

      <div className="grid gap-5 xl:grid-cols-[minmax(0,1.65fr)_minmax(310px,0.75fr)]">
        <div className="space-y-5">
          <SectionCard
            title="Contract Parties"
            subtitle="Linked landlord and tenant accounts."
          >
            <div className="grid gap-3 md:grid-cols-2">
              <PartyCard
                role="Landlord"
                party={rental.landlord}
                detail="Contract owner"
              />

              {rental.tenant ? (
                <PartyCard
                  role="Tenant"
                  party={rental.tenant}
                  detail={
                    rental.tenantLinkedAt
                      ? `Linked ${formatDateTime(rental.tenantLinkedAt)}`
                      : "Linked tenant"
                  }
                />
              ) : (
                <MissingPartyCard />
              )}
            </div>
          </SectionCard>

          <SectionCard
            title="Payment Schedule"
            subtitle="Persisted simulated rental obligations for this contract."
          >
            {revision.schedule.length === 0 ? (
              <InlineEmptyState
                title="No payment schedule is available."
                description="No persisted schedule items were returned for this contract revision."
              />
            ) : (
              <>
                <div className="overflow-x-auto">
                  <table className="w-full min-w-[650px] border-collapse text-left">
                    <thead>
                      <tr className="border-b border-[#e1e6e3] text-[8px] font-medium uppercase tracking-[0.1em] text-[#849095]">
                        <th className="py-3 pr-4 font-medium">
                          Covered Period
                        </th>

                        <th className="px-4 py-3 font-medium">Due Date</th>

                        <th className="px-4 py-3 font-medium">Amount</th>

                        <th className="py-3 pl-4 text-right font-medium">
                          Status
                        </th>
                      </tr>
                    </thead>

                    <tbody>
                      {scheduleItems.map((item) => (
                        <tr
                          key={item.id}
                          className="border-b border-[#edf0ee] last:border-0"
                        >
                          <td className="py-3.5 pr-4 text-[10px] font-medium text-[#35454b]">
                            {formatDateOnly(item.periodStart)} -{" "}
                            {formatDateOnly(item.periodEnd)}
                          </td>

                          <td className="px-4 py-3.5 text-[10px] text-[#657278]">
                            {formatDateOnly(item.scheduledDate)}
                          </td>

                          <td className="px-4 py-3.5 text-[10px] font-semibold text-[#35454b]">
                            JOD {moneyFormatter.format(item.amount)}
                          </td>

                          <td className="py-3.5 pl-4 text-right">
                            <PaymentStatusBadge status={item.status} />
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>

                {revision.schedule.length > 4 ? (
                  <div className="mt-4 flex items-center justify-between gap-3 border-t border-[#edf0ee] pt-3">
                    <span className="text-[8px] text-[#899599]">
                      {showAllSchedule
                        ? `Showing all ${revision.schedule.length} schedule items`
                        : `Showing first 4 of ${revision.schedule.length} schedule items`}
                    </span>
                    <button
                      type="button"
                      onClick={() => setShowAllSchedule((current) => !current)}
                      className="inline-flex h-8 items-center justify-center gap-1.5 rounded-[8px] border border-[#d9dfdc] bg-white px-3 text-[9px] font-medium text-[#536167] shadow-[0_2px_6px_rgba(16,24,32,0.025)] transition hover:border-[#c8d1cd] hover:bg-[#f7f9f7] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987]"
                    >
                      {showAllSchedule ? (
                        <ChevronUp
                          aria-hidden="true"
                          className="size-3.5 stroke-[1.8]"
                        />
                      ) : (
                        <ChevronDown
                          aria-hidden="true"
                          className="size-3.5 stroke-[1.8]"
                        />
                      )}

                      {showAllSchedule
                        ? "Show fewer"
                        : `Show all ${revision.schedule.length} payments`}
                    </button>
                  </div>
                ) : null}
              </>
            )}
          </SectionCard>

          <SectionCard
            title="Mock Transactions"
            subtitle="Simulated financial activity linked to this rental contract."
            action={
              <span className="rounded-full border border-[#d9dfdc] bg-[#f7f9f7] px-2.5 py-1 text-[8px] font-semibold uppercase tracking-[0.08em] text-[#6c7a7f]">
                Simulated
              </span>
            }
          >
            {rental.transactions.items.length === 0 ? (
              <InlineEmptyState
                title="No mock transactions recorded."
                description="Simulated rental transactions will appear here when payment activity exists."
              />
            ) : (
              <>
                <div className="space-y-1">
                  {rental.transactions.items.map((transaction) => (
                    <div
                      key={transaction.id}
                      className="grid gap-3 rounded-[9px] px-2 py-3 transition hover:bg-[#f8faf8] sm:grid-cols-[1.1fr_1fr_auto]"
                    >
                      <div>
                        <strong className="block text-[10px] font-medium text-[#35454b]">
                          {transaction.title || humanizeEnum(transaction.type)}
                        </strong>

                        <span className="mt-1 block font-mono text-[8px] text-[#849095]">
                          {transaction.id}
                        </span>
                      </div>

                      <div>
                        <span className="block text-[9px] text-[#536167]">
                          {transaction.user.fullName}
                        </span>

                        <small className="mt-1 block text-[8px] text-[#899599]">
                          {formatDateTime(transaction.occurredAt)}
                        </small>
                      </div>

                      <div className="text-left sm:text-right">
                        <strong className="block whitespace-nowrap text-[10px] font-semibold text-[#35454b]">
                          JOD {moneyFormatter.format(transaction.amount)}
                        </strong>

                        <TransactionStatusBadge status={transaction.status} />
                      </div>
                    </div>
                  ))}
                </div>

                {rental.transactions.total >
                rental.transactions.items.length ? (
                  <p className="mt-3 border-t border-[#edf0ee] pt-3 text-[8px] text-[#899599]">
                    Showing latest {rental.transactions.items.length} of{" "}
                    {rental.transactions.total} linked mock transactions.
                  </p>
                ) : null}
              </>
            )}
          </SectionCard>

          <SectionCard
            title="Termination History"
            subtitle="Mutual termination requests and decisions."
          >
            {rental.terminationRequests.length === 0 ? (
              <div className="flex items-start gap-3 rounded-[9px] border border-[#e8ebe9] bg-[#fbfcfa] p-4">
                <span className="flex size-9 shrink-0 items-center justify-center rounded-[9px] bg-[#eef2f0] text-[#536a66]">
                  <History className="size-4 stroke-[1.7]" />
                </span>

                <div className="min-w-0 flex-1">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <strong className="text-[10px] font-semibold text-[#35454b]">
                      No termination request has been recorded
                    </strong>

                    <NeutralBadge label="None" />
                  </div>

                  <p className="mt-2 text-[9px] leading-5 text-[#758287]">
                    No mutual termination activity is currently stored for this
                    rental contract.
                  </p>
                </div>
              </div>
            ) : (
              <div className="space-y-3">
                {rental.terminationRequests.map((request) => (
                  <div
                    key={request.id}
                    className="rounded-[9px] border border-[#e8ebe9] bg-[#fbfcfa] p-4"
                  >
                    <div className="flex flex-wrap items-start justify-between gap-3">
                      <div>
                        <strong className="text-[10px] font-semibold text-[#35454b]">
                          {request.requester.fullName} requested termination
                        </strong>

                        <p className="mt-1 text-[8px] text-[#899599]">
                          {humanizeEnum(request.requesterRole)} |{" "}
                          {formatDateTime(request.requestedAt)}
                        </p>
                      </div>

                      <TerminationStatusBadge status={request.status} />
                    </div>

                    <p className="mt-3 text-[9px] leading-5 text-[#657278]">
                      {request.reason}
                    </p>

                    {request.decisionBy ||
                    request.decisionNote ||
                    request.decidedAt ? (
                      <div className="mt-3 border-t border-[#e8ebe9] pt-3 text-[8px] leading-5 text-[#758287]">
                        {request.decisionBy ? (
                          <div>
                            Decision by{" "}
                            <strong className="font-medium text-[#536167]">
                              {request.decisionBy.fullName}
                            </strong>
                          </div>
                        ) : null}

                        {request.decisionNote ? (
                          <div>{request.decisionNote}</div>
                        ) : null}

                        {request.decidedAt ? (
                          <div>Decided {formatDateTime(request.decidedAt)}</div>
                        ) : null}

                        {request.effectiveAt ? (
                          <div>
                            Effective {formatDateTime(request.effectiveAt)}
                          </div>
                        ) : null}
                      </div>
                    ) : null}
                  </div>
                ))}
              </div>
            )}
          </SectionCard>

          <SectionCard
            title="Audit & Contract History"
            subtitle="Read-only lifecycle and audit events in newest-first order."
          >
            {timelineEvents.length === 0 ? (
              <InlineEmptyState
                title="No history events are available."
                description="Contract and audit history will appear here when lifecycle activity exists."
              />
            ) : (
              <div className="space-y-0">
                {timelineEvents.map((event, index) => (
                  <div
                    key={event.id}
                    className="relative flex gap-3 pb-5 last:pb-0"
                  >
                    {index < timelineEvents.length - 1 ? (
                      <span className="absolute left-[15px] top-7 h-[calc(100%-16px)] w-px bg-[#dde3e0]" />
                    ) : null}

                    <span className="relative z-10 mt-0.5 flex size-8 shrink-0 items-center justify-center rounded-full border border-[#d9dfdc] bg-white text-[#60726d]">
                      <CheckCircle2 className="size-3.5 stroke-[1.7]" />
                    </span>

                    <div className="min-w-0">
                      <strong className="block text-[10px] font-medium text-[#35454b]">
                        {event.title}
                      </strong>

                      <span className="mt-1 block text-[9px] text-[#657278]">
                        {event.detail || "Recorded contract event"}
                      </span>

                      <small className="mt-1 block text-[8px] text-[#929ca0]">
                        {formatDateTime(event.occurredAt)}
                      </small>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </SectionCard>
        </div>

        <aside className="space-y-5">
          <SectionCard
            title="Contract Information"
            subtitle="Current authoritative revision."
          >
            <DetailsList
              items={[
                ["Contract ID", rental.displayId],
                ["Status", rentalStatusLabel(rental.status)],
                ["Revision", String(revision.revisionNumber)],
                ["Start Date", formatDateOnly(revision.startDate)],
                ["End Date", formatDateOnly(revision.endDate)],
                ["Category", rentalCategoryLabel(property?.category)],
                ["Pricing Unit", rentalPricingUnitLabel(revision.pricingUnit)],
                [
                  rentalPriceLabel(revision.pricingUnit),
                  `JOD ${moneyFormatter.format(revision.unitPrice)} ${rentalPerUnitLabel(
                    revision.pricingUnit,
                  )}`,
                ],
                [
                  "Frequency",
                  rentalBillingLabel(
                    revision.pricingUnit,
                    revision.billingEveryUnits,
                  ),
                ],
                [
                  "Scheduled Amount",
                  `JOD ${moneyFormatter.format(
                    revision.scheduledPaymentAmount,
                  )}`,
                ],
                [
                  "Upfront Amount",
                  revision.upfrontReceived
                    ? `JOD ${moneyFormatter.format(revision.upfrontAmount)}`
                    : "None",
                ],
                [
                  "Security Deposit",
                  revision.securityDepositAmount > 0
                    ? `JOD ${moneyFormatter.format(
                        revision.securityDepositAmount,
                      )}`
                    : "None",
                ],
              ]}
            />
          </SectionCard>

          <SectionCard
            title="Property Snapshot"
            subtitle="Property data captured with the current revision."
          >
            {property ? (
              <>
                <div className="mb-4 flex items-center gap-3 rounded-[9px] bg-[#f5f8f6] p-3">
                  <span className="flex size-9 items-center justify-center rounded-[8px] bg-[#e7eeeb] text-[#536a66]">
                    <CategoryIcon category={property.category} />
                  </span>

                  <div>
                    <strong className="block text-[10px] font-semibold text-[#35454b]">
                      {property.name}
                    </strong>

                    <small className="mt-1 block text-[8px] text-[#839095]">
                      {rentalCategoryLabel(property.category)} |{" "}
                      {rentalSubtypeLabel(property.subtype ?? property.type)} |{" "}
                      {property.cityArea},{" "}
                      {property.governorate}
                    </small>
                  </div>
                </div>

                <DetailsList items={propertyDetailItems(property)} />

                {rentalAttributeRows(property.attributes).length > 0 ? (
                  <div className="mt-4 border-t border-[#edf0ee] pt-4">
                    <DetailsList
                      items={rentalAttributeRows(property.attributes).map(
                        (row) => [row.label, row.value] as [string, string],
                      )}
                    />
                  </div>
                ) : null}
              </>
            ) : (
              <InlineEmptyState
                title="Property snapshot unavailable."
                description="No property snapshot was returned for the current revision."
              />
            )}
          </SectionCard>

          <SectionCard
            title="Terms & Notes"
            subtitle="Contract text from the latest revision."
          >
            <div className="space-y-4">
              <ContractTextBlock
                label="Description"
                value={revision.description}
                emptyText="No description recorded."
              />

              <div className="border-t border-[#edf0ee] pt-4">
                <ContractTextBlock
                  label="Terms"
                  value={revision.terms}
                  emptyText="No additional terms recorded."
                />
              </div>

              <div className="border-t border-[#edf0ee] pt-4">
                <ContractTextBlock
                  label="Notes"
                  value={revision.notes}
                  emptyText="No additional notes recorded."
                />
              </div>
            </div>
          </SectionCard>

          <div className="rounded-[12px] border border-[#d3dfdc] bg-[#f4f8f6] p-4">
            <div className="flex items-start gap-3">
              <span className="flex size-9 shrink-0 items-center justify-center rounded-[9px] bg-white text-[#536a66]">
                <ShieldCheck className="size-4 stroke-[1.7]" />
              </span>

              <div>
                <strong className="text-[10px] font-semibold text-[#405c58]">
                  Administrator oversight only
                </strong>

                <p className="mt-2 text-[9px] leading-5 text-[#657278]">
                  Contract editing, tenant decisions, termination decisions,
                  payment execution, settlement, and lifecycle changes are not
                  available from the Administration Portal.
                </p>
              </div>
            </div>
          </div>

          <Link
            href={returnTo}
            className="inline-flex h-10 w-full items-center justify-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
          >
            <ArrowLeft className="size-3.5 stroke-[1.7]" />
            Back to Rental Contracts
          </Link>
        </aside>
      </div>
    </div>
  );
}

export function RentalContractDetailsNotFoundState({
  returnTo,
}: {
  returnTo: string;
}) {
  return (
    <section className="rounded-[12px] border border-[#d9dfdc] bg-white px-6 py-20 text-center shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
      <span className="mx-auto flex size-12 items-center justify-center rounded-[12px] bg-[#eef2f0] text-[#536a66]">
        <FileText className="size-5 stroke-[1.7]" />
      </span>

      <h1 className="mt-4 text-[18px] font-semibold text-[#101820]">
        Rental contract not found.
      </h1>

      <p className="mx-auto mt-2 max-w-md text-[10px] leading-5 text-[#758287]">
        This rental contract does not exist or is no longer available for
        administrator oversight.
      </p>

      <Link
        href={returnTo}
        className="mt-5 inline-flex h-10 items-center justify-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-4 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7] hover:text-[#101820]"
      >
        <ArrowLeft className="size-3.5 stroke-[1.7]" />
        Back to Rental Contracts
      </Link>
    </section>
  );
}

export function RentalContractDetailsErrorState({
  returnTo,
}: {
  returnTo: string;
}) {
  const router = useRouter();

  return (
    <section
      role="alert"
      className="rounded-[12px] border border-[#d9dfdc] bg-white px-6 py-20 text-center shadow-[0_8px_24px_rgba(16,24,32,0.035)]"
    >
      <span className="mx-auto flex size-12 items-center justify-center rounded-[12px] bg-[#f2ece9] text-[#8a6d61]">
        <AlertCircle className="size-5 stroke-[1.7]" />
      </span>

      <h1 className="mt-4 text-[18px] font-semibold text-[#101820]">
        We could not load this rental contract.
      </h1>

      <p className="mx-auto mt-2 max-w-md text-[10px] leading-5 text-[#758287]">
        Rental contract details are temporarily unavailable. You can retry the
        request or return to the contracts list.
      </p>

      <div className="mt-5 flex flex-wrap items-center justify-center gap-2">
        <button
          type="button"
          onClick={() => router.refresh()}
          className="inline-flex h-10 items-center justify-center gap-2 rounded-[9px] bg-[#101820] px-4 text-[10px] font-medium text-white transition hover:bg-[#26343d]"
        >
          <RotateCcw className="size-3.5 stroke-[1.7]" />
          Retry
        </button>

        <Link
          href={returnTo}
          className="inline-flex h-10 items-center justify-center gap-2 rounded-[9px] border border-[#d9dfdc] bg-white px-4 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7] hover:text-[#101820]"
        >
          <ArrowLeft className="size-3.5 stroke-[1.7]" />
          Back
        </Link>
      </div>
    </section>
  );
}

function SectionCard({
  title,
  subtitle,
  action,
  children,
}: {
  title: string;
  subtitle: string;
  action?: ReactNode;
  children: ReactNode;
}) {
  return (
    <section className="rounded-[12px] border border-[#d9dfdc] bg-white p-5 shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
      <div className="flex items-start justify-between gap-4">
        <div>
          <h2 className="text-[12px] font-semibold text-[#26343d]">{title}</h2>

          <p className="mt-1 text-[9px] leading-4 text-[#839095]">{subtitle}</p>
        </div>

        {action}
      </div>

      <div className="mt-4">{children}</div>
    </section>
  );
}

function SummaryCard({
  icon: Icon,
  label,
  value,
  detail,
}: {
  icon: LucideIcon;
  label: string;
  value: string;
  detail: string;
}) {
  return (
    <div className="rounded-[11px] border border-[#d9dfdc] bg-white p-4 shadow-[0_5px_16px_rgba(16,24,32,0.025)]">
      <div className="flex items-center gap-2 text-[#718086]">
        <Icon className="size-4 stroke-[1.7]" />

        <span className="text-[8px] font-medium uppercase tracking-[0.08em]">
          {label}
        </span>
      </div>

      <strong className="mt-3 block text-[15px] font-semibold tracking-[-0.02em] text-[#26343d]">
        {value}
      </strong>

      <small className="mt-1 block text-[8px] text-[#899599]">{detail}</small>
    </div>
  );
}

function PartyCard({
  role,
  party,
  detail,
}: {
  role: string;
  party: AdminRentalParty;
  detail: string;
}) {
  return (
    <div className="flex items-center gap-3 rounded-[10px] border border-[#e4e8e6] bg-[#fbfcfa] p-4">
      <span className="flex size-10 shrink-0 items-center justify-center rounded-[9px] bg-[#eaf0ed] text-[#536a66]">
        <UserRound className="size-[18px] stroke-[1.7]" />
      </span>

      <div className="min-w-0">
        <span className="text-[8px] font-semibold uppercase tracking-[0.09em] text-[#899599]">
          {role}
        </span>

        <strong className="mt-1 block truncate text-[11px] font-semibold text-[#35454b]">
          {party.fullName}
        </strong>

        <small className="mt-1 block truncate text-[8px] text-[#839095]">
          @{party.username} | {detail}
        </small>
      </div>
    </div>
  );
}

function MissingPartyCard() {
  return (
    <div className="flex items-center gap-3 rounded-[10px] border border-[#e4e8e6] bg-[#fbfcfa] p-4">
      <span className="flex size-10 shrink-0 items-center justify-center rounded-[9px] bg-[#eef2f0] text-[#7a888c]">
        <UserRound className="size-[18px] stroke-[1.7]" />
      </span>

      <div>
        <span className="text-[8px] font-semibold uppercase tracking-[0.09em] text-[#899599]">
          Tenant
        </span>

        <strong className="mt-1 block text-[11px] font-semibold text-[#657278]">
          Not linked
        </strong>

        <small className="mt-1 block text-[8px] text-[#9aa4a7]">
          No tenant account is currently linked
        </small>
      </div>
    </div>
  );
}

function DetailsList({ items }: { items: Array<[string, string]> }) {
  return (
    <dl className="divide-y divide-[#edf0ee]">
      {items.map(([label, value]) => (
        <div
          key={label}
          className="flex items-start justify-between gap-4 py-2.5 first:pt-0 last:pb-0"
        >
          <dt className="text-[9px] text-[#839095]">{label}</dt>

          <dd className="max-w-[58%] break-words text-right text-[9px] font-medium text-[#35454b]">
            {value}
          </dd>
        </div>
      ))}
    </dl>
  );
}

function InlineEmptyState({
  title,
  description,
}: {
  title: string;
  description: string;
}) {
  return (
    <div className="rounded-[9px] border border-[#e8ebe9] bg-[#fbfcfa] px-4 py-5 text-center">
      <strong className="text-[10px] font-semibold text-[#536167]">
        {title}
      </strong>

      <p className="mx-auto mt-1 max-w-md text-[8px] leading-4 text-[#899599]">
        {description}
      </p>
    </div>
  );
}

function ContractTextBlock({
  label,
  value,
  emptyText,
}: {
  label: string;
  value: string;
  emptyText: string;
}) {
  return (
    <div>
      <span className="text-[8px] font-semibold uppercase tracking-[0.08em] text-[#8a9599]">
        {label}
      </span>

      <p className="mt-2 whitespace-pre-wrap text-[9px] leading-5 text-[#657278]">
        {value.trim() || emptyText}
      </p>
    </div>
  );
}

function RentalStatusBadge({ status }: { status: AdminRentalStatus }) {
  return (
    <span
      className={`inline-flex min-h-7 items-center rounded-full border px-3 text-[9px] font-semibold ${rentalStatusTone(
        status,
      )}`}
    >
      {rentalStatusLabel(status)}
    </span>
  );
}

function NeutralBadge({ label }: { label: string }) {
  return (
    <span className="inline-flex min-h-6 items-center rounded-full border border-[#d9dfdc] bg-[#f2f4f3] px-2.5 text-[8px] font-semibold text-[#657278]">
      {label}
    </span>
  );
}

function PaymentStatusBadge({ status }: { status: AdminRentalPaymentStatus }) {
  return (
    <span
      className={`inline-flex min-h-6 items-center rounded-full border px-2.5 text-[8px] font-semibold ${paymentStatusTone(
        status,
      )}`}
    >
      {humanizeEnum(status)}
    </span>
  );
}

function TransactionStatusBadge({
  status,
}: {
  status: AdminRentalTransactionStatus;
}) {
  return (
    <small
      className={`mt-1 inline-block text-[8px] font-medium ${transactionStatusTone(
        status,
      )}`}
    >
      {humanizeEnum(status)}
    </small>
  );
}

function TerminationStatusBadge({
  status,
}: {
  status: AdminRentalTerminationStatus;
}) {
  const tone =
    status === "APPROVED"
      ? "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]"
      : status === "PENDING"
        ? "border-[#dddccf] bg-[#f5f4ec] text-[#706d52]"
        : "border-[#e2d7d1] bg-[#f5efec] text-[#80665d]";

  return (
    <span
      className={`inline-flex min-h-6 items-center rounded-full border px-2.5 text-[8px] font-semibold ${tone}`}
    >
      {humanizeEnum(status)}
    </span>
  );
}

const moneyFormatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

const numberFormatter = new Intl.NumberFormat("en-US", {
  maximumFractionDigits: 2,
});

const dateOnlyFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
  timeZone: "UTC",
});

const dateTimeFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
  hour: "numeric",
  minute: "2-digit",
  timeZone: "UTC",
});

function formatDateOnly(value: string): string {
  const date = new Date(`${value}T00:00:00.000Z`);

  return Number.isNaN(date.getTime()) ? "-" : dateOnlyFormatter.format(date);
}

function formatDateTime(value: string): string {
  const date = new Date(value);

  return Number.isNaN(date.getTime()) ? "-" : dateTimeFormatter.format(date);
}

function calculateContractMonths(startDate: string, endDate: string): number {
  const start = new Date(`${startDate}T00:00:00.000Z`);
  const end = new Date(`${endDate}T00:00:00.000Z`);

  if (
    Number.isNaN(start.getTime()) ||
    Number.isNaN(end.getTime()) ||
    end.getTime() < start.getTime()
  ) {
    return 0;
  }

  return (
    (end.getUTCFullYear() - start.getUTCFullYear()) * 12 +
    (end.getUTCMonth() - start.getUTCMonth()) +
    1
  );
}

function addressLabel(category: AdminRentalCategory): string {
  if (category === "VEHICLE") {
    return "Pickup Location";
  }

  if (category === "MACHINERY") {
    return "Work Site";
  }

  return "Address";
}

function propertyDetailItems(
  property: AdminRentalPropertyDetails,
): Array<[string, string]> {
  const items: Array<[string, string]> = [
    [addressLabel(property.category), property.detailedAddress],
  ];

  if (property.category === "RESIDENTIAL") {
    items.push(
      ["Building", property.buildingNumber ?? "-"],
      ["Floor", property.floorNumber ?? "-"],
      ["Unit", property.unitNumber ?? "-"],
      ["Rooms", property.rooms === null ? "-" : String(property.rooms)],
      [
        "Bathrooms",
        property.bathrooms === null ? "-" : String(property.bathrooms),
      ],
    );
  }

  if (property.category === "RESIDENTIAL" || property.category === "COMMERCIAL") {
    items.push(
      [
        "Area",
        property.approximateAreaSqM === null
          ? "-"
          : `${numberFormatter.format(property.approximateAreaSqM)} m2`,
      ],
      ["Furnished", property.furnished ? "Yes" : "No"],
    );
  }

  return items;
}

function CategoryIcon({ category }: { category: AdminRentalCategory }) {
  if (category === "VEHICLE") {
    return <Car className="size-4 stroke-[1.7]" />;
  }

  if (category === "MACHINERY") {
    return <Tractor className="size-4 stroke-[1.7]" />;
  }

  if (category === "COMMERCIAL") {
    return <Store className="size-4 stroke-[1.7]" />;
  }

  return <Building2 className="size-4 stroke-[1.7]" />;
}

function formatContractLength(
  unit: AdminRentalPricingUnit,
  startDate: string,
  endDate: string,
  contractMonths: number,
): string {
  if (unit === "MONTH") {
    return contractMonths > 0
      ? `${contractMonths} ${contractMonths === 1 ? "month" : "months"}`
      : "-";
  }

  const start = new Date(`${startDate}T00:00:00.000Z`);
  const end = new Date(`${endDate}T00:00:00.000Z`);

  if (
    Number.isNaN(start.getTime()) ||
    Number.isNaN(end.getTime()) ||
    end.getTime() < start.getTime()
  ) {
    return "-";
  }

  // Inclusive on both ends, like the backend calculator.
  const days = Math.round((end.getTime() - start.getTime()) / 86_400_000) + 1;

  return `${days} ${days === 1 ? "day" : "days"}`;
}

function humanizeEnum(value: string): string {
  const normalized = value.toLowerCase().replaceAll("_", " ").trim();

  if (!normalized) {
    return "-";
  }

  return normalized.charAt(0).toUpperCase() + normalized.slice(1);
}

function rentalStatusLabel(status: AdminRentalStatus): string {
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

function rentalStatusTone(status: AdminRentalStatus): string {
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

function paymentStatusTone(status: AdminRentalPaymentStatus): string {
  if (status === "PAID") {
    return "border-[#d3dfdc] bg-[#edf3f1] text-[#46635f]";
  }

  if (status === "DUE" || status === "PROCESSING" || status === "RETRYING") {
    return "border-[#dddccf] bg-[#f5f4ec] text-[#706d52]";
  }

  if (status === "FAILED" || status === "OVERDUE") {
    return "border-[#e2d7d1] bg-[#f5efec] text-[#80665d]";
  }

  return "border-[#d9dfdc] bg-[#f2f4f3] text-[#657278]";
}

function transactionStatusTone(status: AdminRentalTransactionStatus): string {
  if (status === "COMPLETED") {
    return "text-[#557068]";
  }

  if (status === "FAILED") {
    return "text-[#80665d]";
  }

  return "text-[#706d52]";
}

function auditActorLabel(event: AdminRentalAuditItem): string {
  if (event.actor) {
    return event.actor.fullName;
  }

  return humanizeEnum(event.actorType);
}
