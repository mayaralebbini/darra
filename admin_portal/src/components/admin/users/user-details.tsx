"use client";

import Link from "next/link";
import {
  AlertCircle,
  ArrowLeft,
  ArrowUpRight,
  CalendarDays,
  Check,
  CheckCircle2,
  CreditCard,
  LoaderCircle,
  Mail,
  Phone,
  ReceiptText,
  RotateCcw,
  ShieldCheck,
  UserRound,
  UserRoundX,
  UsersRound,
  WalletCards,
  X,
  type LucideIcon,
} from "lucide-react";
import { useRouter } from "next/navigation";
import {
  useMemo,
  useState,
  useTransition,
  type ReactNode,
} from "react";

import type { ApiSuccessEnvelope } from "@/lib/api/api-types";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export type AdminUserStatus = "ACTIVE" | "INACTIVE";

export type AdminManagedUser = {
  id: string;
  fullName: string;
  username: string;
  email: string;
  mobileNumber: string;
  status: AdminUserStatus;
  createdAt: string;
};

export type AdminUserAssociationStatus =
  | "DRAFT"
  | "OPEN_FOR_JOINING"
  | "FULL"
  | "READY_TO_START"
  | "ACTIVE"
  | "COMPLETED"
  | "SUSPENDED"
  | "CANCELLED";

export type AdminUserAssociationItem = {
  id: string;
  displayId: string;
  name: string;
  role: "OWNER" | "MEMBER";
  shares: number;
  status: AdminUserAssociationStatus;
};

export type AdminUserSummaryData = {
  partial: boolean;
  unavailableSections: Array<
    "ASSOCIATIONS" | "MOCK_CARD" | "TRANSACTIONS"
  >;
  associations: {
    totalAssociations: number;
    totalShares: number;
    items: AdminUserAssociationItem[];
  } | null;
  mockCard: {
    last4: string;
    expiryMonth: number;
    expiryYear: number;
    status: "ACTIVE";
  } | null;
  transactions: {
    total: number;
    completed: number;
    failed: number;
  } | null;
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

export function UserDetails({
  user,
  summary,
  summaryRequestFailed,
  returnTo,
}: {
  user: AdminManagedUser;
  summary: AdminUserSummaryData | null;
  summaryRequestFailed: boolean;
  returnTo: string;
}) {
  const router = useRouter();
  const [isRefreshing, startRefresh] = useTransition();
  const [statusOverride, setStatusOverride] =
    useState<AdminUserStatus | null>(null);
  const [confirmationOpen, setConfirmationOpen] = useState(false);
  const [updatingStatus, setUpdatingStatus] = useState(false);
  const [feedback, setFeedback] = useState<Feedback | null>(null);

  const status = statusOverride ?? user.status;
  const nextStatus: AdminUserStatus =
    status === "ACTIVE" ? "INACTIVE" : "ACTIVE";

  const summaryPartial =
    summaryRequestFailed || summary?.partial === true;

  const associationsUnavailable =
    summaryRequestFailed ||
    summary?.unavailableSections.includes("ASSOCIATIONS") === true;

  const mockCardUnavailable =
    summaryRequestFailed ||
    summary?.unavailableSections.includes("MOCK_CARD") === true;

  const transactionsUnavailable =
    summaryRequestFailed ||
    summary?.unavailableSections.includes("TRANSACTIONS") === true;

  const createdAt = formatDate(user.createdAt);
  const initials = getInitials(user.fullName);

  const transactionHref = useMemo(() => {
    const params = new URLSearchParams();
    params.set("userId", user.id);

    return `${ADMIN_ROUTES.transactions}?${params.toString()}`;
  }, [user.id]);

  async function handleStatusChange() {
    if (updatingStatus) {
      return;
    }

    setConfirmationOpen(false);
    setUpdatingStatus(true);
    setFeedback(null);

    try {
      const response = await fetch(
        `/api/admin/users/${encodeURIComponent(user.id)}/status`,
        {
          method: "PATCH",
          headers: {
            Accept: "application/json",
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            status: nextStatus,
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
          payload &&
          "message" in payload &&
          typeof payload.message === "string"
            ? payload.message
            : "We could not update this user account. Try again.";

        throw new Error(message);
      }

      setStatusOverride(payload.data.status);
      setFeedback({
        tone: "success",
        message: "User account status updated.",
      });

      startRefresh(() => {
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
      setUpdatingStatus(false);
    }
  }

  return (
    <div className="space-y-5">
      <Link
        href={returnTo}
        className="inline-flex items-center gap-2 rounded-md text-[10px] font-medium text-[#657278] transition hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-[#6f8987]"
      >
        <ArrowLeft
          aria-hidden="true"
          className="size-3.5 stroke-[1.8]"
        />
        Back to users
      </Link>

      {feedback ? (
        <FeedbackBanner
          feedback={feedback}
          onDismiss={() => setFeedback(null)}
        />
      ) : null}

      {summaryPartial ? (
        <div
          className="flex items-center gap-2 rounded-[10px] border border-[#e4ddd6] bg-[#faf7f3] px-4 py-3 text-[#745f55]"
          role="status"
        >
          <AlertCircle
            aria-hidden="true"
            className="size-4 shrink-0 stroke-[1.7]"
          />
          <p className="text-[10px] font-medium">
            Some user activity could not be loaded.
          </p>
        </div>
      ) : null}

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white px-5 py-5 shadow-[0_8px_24px_rgba(16,24,32,0.04)] sm:px-6">
        <div className="flex flex-col justify-between gap-5 lg:flex-row lg:items-start">
          <div className="flex min-w-0 items-start gap-4">
            <div className="flex size-14 shrink-0 items-center justify-center rounded-[14px] bg-[#edf2f0] text-[15px] font-semibold tracking-[0.04em] text-[#405650]">
              {initials}
            </div>

            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2.5">
                <h1 className="truncate text-[28px] font-semibold leading-none tracking-[-0.035em] text-[#101820] sm:text-[34px]">
                  {user.fullName}
                </h1>

                <StatusBadge status={status} />
              </div>

              <p className="mt-2 text-[11px] text-[#718087]">
                @{user.username}
              </p>

              <div className="mt-4 flex flex-wrap items-center gap-x-5 gap-y-2 text-[9px] text-[#77858a]">
                <span className="inline-flex items-center gap-1.5">
                  <CalendarDays
                    aria-hidden="true"
                    className="size-3.5 stroke-[1.7]"
                  />
                  Registered {createdAt}
                </span>

                <span className="inline-flex items-center gap-1.5">
                  <ShieldCheck
                    aria-hidden="true"
                    className="size-3.5 stroke-[1.7]"
                  />
                  Registered user account
                </span>

                <span className="font-mono text-[8px] text-[#94a0a4]">
                  {user.id}
                </span>
              </div>
            </div>
          </div>

          <button
            type="button"
            disabled={updatingStatus || isRefreshing}
            onClick={() => setConfirmationOpen(true)}
            className={`inline-flex h-9 shrink-0 items-center justify-center gap-2 rounded-[9px] border px-4 text-[10px] font-medium transition focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987] disabled:cursor-wait disabled:opacity-60 ${
              status === "ACTIVE"
                ? "border-[#e0d5cf] bg-white text-[#735f56] hover:bg-[#f8f3f0]"
                : "border-[#d1dfdb] bg-white text-[#45615b] hover:bg-[#eef5f2]"
            }`}
          >
            {updatingStatus || isRefreshing ? (
              <LoaderCircle
                aria-hidden="true"
                className="size-4 animate-spin stroke-[1.7]"
              />
            ) : status === "ACTIVE" ? (
              <UserRoundX
                aria-hidden="true"
                className="size-4 stroke-[1.7]"
              />
            ) : (
              <CheckCircle2
                aria-hidden="true"
                className="size-4 stroke-[1.7]"
              />
            )}

            {updatingStatus || isRefreshing
              ? "Updating"
              : status === "ACTIVE"
                ? "Deactivate user"
                : "Activate user"}
          </button>
        </div>
      </section>

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
        <SectionHeader
          title="Account information"
          description="Registered profile and contact information."
          icon={UserRound}
        />

        <div className="grid border-t border-[#e6eae8] sm:grid-cols-2 xl:grid-cols-4">
          <DetailField
            icon={Mail}
            label="Email"
            value={user.email}
          />

          <DetailField
            icon={Phone}
            label="Mobile"
            value={user.mobileNumber}
          />

          <DetailField
            icon={UserRound}
            label="Username"
            value={`@${user.username}`}
          />

          <DetailField
            icon={CalendarDays}
            label="Account created"
            value={createdAt}
          />
        </div>
      </section>

      <section className="overflow-hidden rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
        <SectionHeader
          title="Association participation"
          description="Associations created or joined by this user, including historical participation."
          icon={UsersRound}
          trailing={
            associationsUnavailable || !summary?.associations ? null : (
              <div className="flex items-center gap-2">
                <span className="rounded-full bg-[#eef2f0] px-2.5 py-1 text-[9px] font-semibold text-[#50645f]">
                  {summary.associations.totalAssociations} associations
                </span>

                <span className="rounded-full bg-[#f3f5f4] px-2.5 py-1 text-[9px] font-semibold text-[#64736f]">
                  {summary.associations.totalShares} shares
                </span>
              </div>
            )
          }
        />

        <div className="border-t border-[#e6eae8]">
          {associationsUnavailable ? (
            <SectionUnavailable message="Association participation is temporarily unavailable." />
          ) : summary?.associations &&
            summary.associations.items.length > 0 ? (
            <AssociationsTable
              associations={summary.associations.items}
            />
          ) : (
            <InlineEmptyState
              icon={UsersRound}
              title="No association participation"
              description="This user has not created or joined an association."
            />
          )}
        </div>
      </section>

      <div className="grid gap-5 xl:grid-cols-2">
        <section className="rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
          <SectionHeader
            title="Mock payment card"
            description="Masked training-card information only."
            icon={CreditCard}
          />

          <div className="border-t border-[#e6eae8] p-5">
            {mockCardUnavailable ? (
              <SectionUnavailable message="Mock card summary is temporarily unavailable." />
            ) : summary?.mockCard ? (
              <>
                <div className="flex items-center justify-between gap-4 rounded-[12px] border border-[#dde3e0] bg-[#f8faf8] p-4">
                  <div>
                    <p className="text-[8px] font-medium uppercase tracking-[0.1em] text-[#849095]">
                      Mock card
                    </p>

                    <p className="mt-2 font-mono text-[16px] font-semibold tracking-[0.1em] text-[#25353c]">
                      •••• •••• •••• {summary.mockCard.last4}
                    </p>

                    <p className="mt-2 text-[9px] text-[#748187]">
                      Expires{" "}
                      {formatExpiry(
                        summary.mockCard.expiryMonth,
                        summary.mockCard.expiryYear,
                      )}
                    </p>
                  </div>

                  <span className="flex size-10 items-center justify-center rounded-[10px] bg-[#edf2f0] text-[#50645f]">
                    <CreditCard
                      aria-hidden="true"
                      className="size-[18px] stroke-[1.6]"
                    />
                  </span>
                </div>

                <p className="mt-3 text-[9px] leading-4 text-[#879398]">
                  Training card only. No real card number or security data is
                  displayed.
                </p>
              </>
            ) : (
              <InlineEmptyState
                icon={CreditCard}
                title="No mock card on file"
                description="No masked training-card summary is available for this user."
                compact
              />
            )}
          </div>
        </section>

        <section className="rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
          <SectionHeader
            title="Simulated activity"
            description="High-level wallet and transaction activity."
            icon={WalletCards}
          />

          <div className="border-t border-[#e6eae8] p-5">
            {transactionsUnavailable ? (
              <SectionUnavailable message="Simulated activity summary is temporarily unavailable." />
            ) : (
              <div className="grid grid-cols-3 divide-x divide-[#e2e7e4] rounded-[11px] border border-[#dde3e0] bg-[#fbfcfa]">
                <ActivityMetric
                  label="Transactions"
                  value={summary?.transactions?.total ?? 0}
                />

                <ActivityMetric
                  label="Completed"
                  value={summary?.transactions?.completed ?? 0}
                />

                <ActivityMetric
                  label="Failed"
                  value={summary?.transactions?.failed ?? 0}
                />
              </div>
            )}

            <div className="mt-4 flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
              <div className="flex items-center gap-2 text-[9px] text-[#7c898e]">
                <ReceiptText
                  aria-hidden="true"
                  className="size-3.5 stroke-[1.7]"
                />
                This is simulated activity. No real money was processed.
              </div>

              <Link
                href={transactionHref}
                className="inline-flex h-9 items-center justify-center gap-2 rounded-[8px] bg-[#101820] px-4 text-[9px] font-medium text-white transition hover:bg-[#26343d] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987]"
              >
                View transactions
                <ArrowUpRight
                  aria-hidden="true"
                  className="size-3.5 stroke-[1.7]"
                />
              </Link>
            </div>
          </div>
        </section>
      </div>

      {confirmationOpen ? (
        <StatusConfirmationDialog
          nextStatus={nextStatus}
          onCancel={() => setConfirmationOpen(false)}
          onConfirm={handleStatusChange}
        />
      ) : null}
    </div>
  );
}

function AssociationsTable({
  associations,
}: {
  associations: AdminUserAssociationItem[];
}) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full min-w-[760px] border-collapse text-left">
        <thead>
          <tr className="border-b border-[#e6eae8] bg-[#fbfcfa] text-[8px] font-medium uppercase tracking-[0.1em] text-[#879398]">
            <th className="px-5 py-3 font-medium">
              Association
            </th>
            <th className="px-4 py-3 font-medium">
              Role
            </th>
            <th className="px-4 py-3 font-medium">
              Shares
            </th>
            <th className="px-4 py-3 font-medium">
              Status
            </th>
            <th className="px-5 py-3 text-right font-medium">
              Details
            </th>
          </tr>
        </thead>

        <tbody>
          {associations.map((association) => (
            <tr
              key={association.id}
              className="border-b border-[#e8ebe9] last:border-b-0 hover:bg-[#f8faf8]"
            >
              <td className="px-5 py-3.5">
                <strong className="block text-[10px] font-semibold text-[#26343d]">
                  {association.name}
                </strong>
                <span className="mt-1 block text-[8px] text-[#839095]">
                  {association.displayId}
                </span>
              </td>

              <td className="px-4 py-3.5">
                <span className="text-[9px] font-medium text-[#536167]">
                  {association.role === "OWNER" ? "Owner" : "Member"}
                </span>
              </td>

              <td className="px-4 py-3.5">
                <span className="text-[10px] font-semibold text-[#35454b]">
                  {association.shares}
                </span>
              </td>

              <td className="px-4 py-3.5">
                <AssociationStatusBadge
                  status={association.status}
                />
              </td>

              <td className="px-5 py-3.5 text-right">
                <Link
                  href={ADMIN_ROUTES.associationDetails(
                    association.id,
                  )}
                  className="inline-flex size-8 items-center justify-center rounded-[8px] text-[#6e7b80] transition hover:bg-[#edf0ef] hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-[#6f8987]"
                  aria-label={`Open ${association.name}`}
                >
                  <ArrowUpRight
                    aria-hidden="true"
                    className="size-4 stroke-[1.7]"
                  />
                </Link>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

function SectionHeader({
  title,
  description,
  icon: Icon,
  trailing,
}: {
  title: string;
  description: string;
  icon: LucideIcon;
  trailing?: ReactNode;
}) {
  return (
    <header className="flex items-start justify-between gap-4 px-5 py-4">
      <div className="flex items-start gap-3">
        <span className="flex size-8 shrink-0 items-center justify-center rounded-[8px] bg-[#eef2f0] text-[#536a66]">
          <Icon
            aria-hidden="true"
            className="size-4 stroke-[1.7]"
          />
        </span>

        <div>
          <h2 className="text-[12px] font-semibold text-[#182229]">
            {title}
          </h2>

          <p className="mt-1 text-[9px] leading-4 text-[#7a878c]">
            {description}
          </p>
        </div>
      </div>

      {trailing}
    </header>
  );
}

function DetailField({
  icon: Icon,
  label,
  value,
}: {
  icon: LucideIcon;
  label: string;
  value: string;
}) {
  return (
    <div className="border-b border-[#e6eae8] px-5 py-4 last:border-b-0 sm:border-b-0 sm:border-r sm:last:border-r-0">
      <div className="flex items-center gap-2 text-[8px] font-medium uppercase tracking-[0.09em] text-[#899599]">
        <Icon
          aria-hidden="true"
          className="size-3.5 stroke-[1.6]"
        />
        {label}
      </div>

      <p className="mt-2 break-all text-[10px] font-medium text-[#35454b]">
        {value}
      </p>
    </div>
  );
}

function ActivityMetric({
  label,
  value,
}: {
  label: string;
  value: number;
}) {
  return (
    <div className="px-3 py-4 text-center">
      <strong className="block text-[18px] font-semibold tracking-[-0.02em] text-[#25353c]">
        {value}
      </strong>

      <span className="mt-1 block text-[8px] text-[#819095]">
        {label}
      </span>
    </div>
  );
}

function StatusBadge({
  status,
}: {
  status: AdminUserStatus;
}) {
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

function AssociationStatusBadge({
  status,
}: {
  status: AdminUserAssociationStatus;
}) {
  const labels: Record<AdminUserAssociationStatus, string> = {
    DRAFT: "Draft",
    OPEN_FOR_JOINING: "Open for joining",
    FULL: "Full",
    READY_TO_START: "Ready to start",
    ACTIVE: "Active",
    COMPLETED: "Completed",
    SUSPENDED: "Suspended",
    CANCELLED: "Cancelled",
  };

  return (
    <span className="inline-flex min-h-6 items-center rounded-full border border-[#d8e0dd] bg-[#f2f6f4] px-2.5 text-[8px] font-semibold text-[#536964]">
      {labels[status]}
    </span>
  );
}

function StatusConfirmationDialog({
  nextStatus,
  onCancel,
  onConfirm,
}: {
  nextStatus: AdminUserStatus;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-[#101820]/35 p-4 backdrop-blur-[1px]">
      <section
        role="dialog"
        aria-modal="true"
        aria-labelledby="user-status-dialog-title"
        className="w-full max-w-[430px] rounded-[14px] border border-[#d9dfdc] bg-white p-6 shadow-[0_24px_70px_rgba(16,24,32,0.22)]"
      >
        <div
          className={`flex size-10 items-center justify-center rounded-[10px] ${
            nextStatus === "ACTIVE"
              ? "bg-[#edf3f1] text-[#49635f]"
              : "bg-[#f3efec] text-[#79665d]"
          }`}
        >
          {nextStatus === "ACTIVE" ? (
            <CheckCircle2
              aria-hidden="true"
              className="size-[19px] stroke-[1.7]"
            />
          ) : (
            <UserRoundX
              aria-hidden="true"
              className="size-[19px] stroke-[1.7]"
            />
          )}
        </div>

        <h2
          id="user-status-dialog-title"
          className="mt-4 text-[17px] font-semibold tracking-[-0.02em] text-[#101820]"
        >
          {nextStatus === "ACTIVE"
            ? "Activate this user account?"
            : "Deactivate this user account?"}
        </h2>

        <p className="mt-2 text-[11px] leading-5 text-[#657278]">
          {nextStatus === "ACTIVE"
            ? "The user will regain access to the DARRA platform."
            : "Historical records will be preserved. The user will not be able to access the platform until reactivated."}
        </p>

        <div className="mt-6 flex justify-end gap-2">
          <button
            type="button"
            onClick={onCancel}
            className="inline-flex h-9 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white px-4 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7]"
          >
            Cancel
          </button>

          <button
            type="button"
            onClick={onConfirm}
            className={`inline-flex h-9 items-center justify-center rounded-[8px] px-4 text-[10px] font-medium text-white ${
              nextStatus === "ACTIVE"
                ? "bg-[#405c58] hover:bg-[#354d4a]"
                : "bg-[#6f5b53] hover:bg-[#5e4c45]"
            }`}
          >
            {nextStatus === "ACTIVE"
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
          <Check
            aria-hidden="true"
            className="size-4 stroke-[1.8]"
          />
        ) : (
          <AlertCircle
            aria-hidden="true"
            className="size-4 stroke-[1.7]"
          />
        )}
        <p className="text-[10px] font-medium">
          {feedback.message}
        </p>
      </div>

      <button
        type="button"
        onClick={onDismiss}
        className="inline-flex size-7 items-center justify-center rounded-md hover:bg-black/5 focus-visible:outline-2 focus-visible:outline-[#6f8987]"
        aria-label="Dismiss message"
      >
        <X
          aria-hidden="true"
          className="size-3.5 stroke-[1.7]"
        />
      </button>
    </div>
  );
}

function SectionUnavailable({
  message,
}: {
  message: string;
}) {
  return (
    <div className="flex items-center gap-2 rounded-[10px] border border-[#e4ddd6] bg-[#faf7f3] px-4 py-4 text-[#745f55]">
      <AlertCircle
        aria-hidden="true"
        className="size-4 shrink-0 stroke-[1.7]"
      />
      <p className="text-[9px] font-medium">
        {message}
      </p>
    </div>
  );
}

function InlineEmptyState({
  icon: Icon,
  title,
  description,
  compact = false,
}: {
  icon: LucideIcon;
  title: string;
  description: string;
  compact?: boolean;
}) {
  return (
    <div
      className={`text-center ${
        compact ? "py-5" : "px-5 py-10"
      }`}
    >
      <span className="mx-auto flex size-9 items-center justify-center rounded-[9px] bg-[#eef2f0] text-[#536a66]">
        <Icon
          aria-hidden="true"
          className="size-4 stroke-[1.7]"
        />
      </span>

      <h3 className="mt-3 text-[11px] font-semibold text-[#182229]">
        {title}
      </h3>

      <p className="mx-auto mt-1.5 max-w-sm text-[9px] leading-4 text-[#7a878c]">
        {description}
      </p>
    </div>
  );
}

export function UserDetailsNotFoundState({
  returnTo,
}: {
  returnTo: string;
}) {
  return (
    <div className="space-y-4">
      <Link
        href={returnTo}
        className="inline-flex items-center gap-2 text-[10px] font-medium text-[#657278] hover:text-[#101820]"
      >
        <ArrowLeft
          aria-hidden="true"
          className="size-3.5 stroke-[1.8]"
        />
        Back to users
      </Link>

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white px-5 py-16 text-center shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
        <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#f2ece9] text-[#8a6d61]">
          <UserRoundX
            aria-hidden="true"
            className="size-5 stroke-[1.7]"
          />
        </span>

        <h1 className="mt-4 text-[14px] font-semibold text-[#101820]">
          User not found.
        </h1>

        <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
          The requested registered user is not available.
        </p>
      </section>
    </div>
  );
}

export function UserDetailsErrorState({
  returnTo,
}: {
  returnTo: string;
}) {
  const router = useRouter();

  return (
    <div className="space-y-4">
      <Link
        href={returnTo}
        className="inline-flex items-center gap-2 text-[10px] font-medium text-[#657278] hover:text-[#101820]"
      >
        <ArrowLeft
          aria-hidden="true"
          className="size-3.5 stroke-[1.8]"
        />
        Back to users
      </Link>

      <section
        className="rounded-[14px] border border-[#d9dfdc] bg-white px-5 py-16 text-center shadow-[0_8px_24px_rgba(16,24,32,0.04)]"
        role="alert"
      >
        <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#f2ece9] text-[#8a6d61]">
          <AlertCircle
            aria-hidden="true"
            className="size-5 stroke-[1.7]"
          />
        </span>

        <h1 className="mt-4 text-[14px] font-semibold text-[#101820]">
          We could not load this information.
        </h1>

        <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
          Check your connection and try again.
        </p>

        <button
          type="button"
          onClick={() => router.refresh()}
          className="mt-4 inline-flex h-9 items-center justify-center gap-2 rounded-[8px] bg-[#101820] px-4 text-[10px] font-medium text-white transition hover:bg-[#26343d]"
        >
          <RotateCcw
            aria-hidden="true"
            className="size-3.5 stroke-[1.7]"
          />
          Retry
        </button>
      </section>
    </div>
  );
}

export function UserDetailsSkeleton() {
  return (
    <div
      className="animate-pulse space-y-5"
      aria-label="Loading user details"
    >
      <div className="h-4 w-24 rounded bg-[#e7ebe9]" />

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white p-6">
        <div className="flex items-start gap-4">
          <div className="size-14 rounded-[14px] bg-[#e7ebe9]" />
          <div className="flex-1">
            <div className="h-8 w-56 rounded bg-[#e3e8e6]" />
            <div className="mt-3 h-3 w-28 rounded bg-[#edf0ef]" />
            <div className="mt-4 h-3 w-80 max-w-full rounded bg-[#edf0ef]" />
          </div>
          <div className="h-9 w-28 rounded-[9px] bg-[#e7ebe9]" />
        </div>
      </section>

      {Array.from({ length: 3 }).map((_, index) => (
        <section
          key={index}
          className="rounded-[14px] border border-[#d9dfdc] bg-white p-5"
        >
          <div className="h-5 w-48 rounded bg-[#e7ebe9]" />
          <div className="mt-5 h-24 rounded-[10px] bg-[#f0f2f1]" />
        </section>
      ))}

      <div className="grid gap-5 xl:grid-cols-2">
        {Array.from({ length: 2 }).map((_, index) => (
          <section
            key={index}
            className="rounded-[14px] border border-[#d9dfdc] bg-white p-5"
          >
            <div className="h-5 w-40 rounded bg-[#e7ebe9]" />
            <div className="mt-5 h-32 rounded-[10px] bg-[#f0f2f1]" />
          </section>
        ))}
      </div>
    </div>
  );
}

function formatDate(value: string): string {
  const date = new Date(value);

  return Number.isNaN(date.getTime())
    ? "—"
    : dateFormatter.format(date);
}

function formatExpiry(
  month: number,
  year: number,
): string {
  return `${String(month).padStart(2, "0")}/${String(year).slice(-2)}`;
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

