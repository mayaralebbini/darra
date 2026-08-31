"use client";

import Link from "next/link";
import {
  AlertCircle,
  AlertTriangle,
  ArrowLeft,
  ArrowUpRight,
  CalendarDays,
  Check,
  CheckCircle2,
  CircleDollarSign,
  Clock3,
  Globe2,
  LoaderCircle,
  LockKeyhole,
  ReceiptText,
  RotateCcw,
  ShieldAlert,
  ShieldCheck,
  UserRound,
  UsersRound,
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

export type AdminAssociationStatus =
  | "OPEN_FOR_JOINING"
  | "FULL"
  | "READY_TO_START"
  | "ACTIVE"
  | "COMPLETED"
  | "SUSPENDED"
  | "CANCELLED";

export type AdminAssociationDetailsData = {
  id: string;
  displayId: string;
  name: string;
  visibility: "PUBLIC" | "PRIVATE";
  status: AdminAssociationStatus;
  owner: {
    id: string;
    fullName: string;
    username: string;
  };
  monthlyReceivingAmount: number;
  monthlyContributionPerShare: number;
  totalShares: number;
  startDate: string;
  ownerReceivingTurn: number;
  description: string;
  conditions: string;
  suspendedAt: string | null;
  cancelledAt: string | null;
  completedAt: string | null;
  createdAt: string;
  members: Array<{
    id: string;
    userId: string;
    fullName: string;
    username: string;
    role: "OWNER" | "MEMBER";
    status: "ACTIVE" | "WITHDRAWN" | "REMOVED";
    shares: Array<{
      shareNumber: number;
      status:
        | "AVAILABLE"
        | "RESERVED"
        | "APPROVED"
        | "ACTIVE"
        | "WITHDRAWN"
        | "COMPLETED";
    }>;
  }>;
  schedule: Array<{
    id: string;
    turnNumber: number;
    scheduledDate: string;
    receiver: {
      userId: string;
      fullName: string;
      username: string;
    } | null;
    shareNumber: number | null;
    status: "UNASSIGNED" | "READY" | "COMPLETED";
  }>;
  readiness: {
    shareCapacity: {
      complete: boolean;
      assignedShares: number;
      totalShares: number;
    };
    receivingSchedule: {
      complete: boolean;
      preparedTurns: number;
      totalTurns: number;
    };
    startDate: {
      configured: boolean;
      date: string;
    };
    readyToStart: boolean;
  };
  transactions: {
    total: number;
    completed: number;
    failed: number;
  };
  actions: {
    canSuspend: boolean;
    canCancel: boolean;
  };
};

type StatusMutationData = {
  id: string;
  status: AdminAssociationStatus;
  suspendedAt: string | null;
  cancelledAt: string | null;
  actions: {
    canSuspend: boolean;
    canCancel: boolean;
  };
};

type Feedback =
  | { tone: "success"; message: string }
  | { tone: "error"; message: string };

type PendingAction = "SUSPEND" | "CANCEL";

const dateFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  year: "numeric",
  timeZone: "UTC",
});

const moneyFormatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

export function AssociationDetails({
  association,
  returnTo,
}: {
  association: AdminAssociationDetailsData;
  returnTo: string;
}) {
  const router = useRouter();
  const [isRefreshing, startRefresh] = useTransition();
  const [statusOverride, setStatusOverride] =
    useState<AdminAssociationStatus | null>(null);
  const [actionsOverride, setActionsOverride] = useState<{
    canSuspend: boolean;
    canCancel: boolean;
  } | null>(null);
  const [pendingAction, setPendingAction] =
    useState<PendingAction | null>(null);
  const [updatingStatus, setUpdatingStatus] = useState(false);
  const [feedback, setFeedback] = useState<Feedback | null>(null);

  const status = statusOverride ?? association.status;
  const actions = actionsOverride ?? association.actions;

  const activeMemberCount = association.members.filter(
    (member) => member.status === "ACTIVE",
  ).length;

  const assignedShareCount =
    association.readiness.shareCapacity.assignedShares;

  const transactionsHref = useMemo(() => {
    const params = new URLSearchParams();
    params.set("associationId", association.id);
    return `${ADMIN_ROUTES.transactions}?${params.toString()}`;
  }, [association.id]);

  async function handleConfirmAction() {
    if (!pendingAction || updatingStatus) {
      return;
    }

    const action = pendingAction;
    const nextStatus =
      action === "SUSPEND" ? "SUSPENDED" : "CANCELLED";

    setPendingAction(null);
    setUpdatingStatus(true);
    setFeedback(null);

    try {
      const response = await fetch(
        `/api/admin/associations/${encodeURIComponent(
          association.id,
        )}/status`,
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
        | ApiSuccessEnvelope<StatusMutationData>
        | {
            success?: false;
            code?: string;
            message?: string;
          }
        | null;

      if (!response.ok || !payload || payload.success !== true) {
        const message =
          payload &&
          "message" in payload &&
          typeof payload.message === "string"
            ? payload.message
            : "We could not update this association.";

        if (
          payload &&
          "code" in payload &&
          payload.code === "ADMIN_ASSOCIATION_STATUS_CONFLICT"
        ) {
          startRefresh(() => {
            router.refresh();
          });
        }

        throw new Error(message);
      }

      setStatusOverride(payload.data.status);
      setActionsOverride(payload.data.actions);

      setFeedback({
        tone: "success",
        message:
          payload.data.status === "SUSPENDED"
            ? "Association suspended."
            : "Association cancelled.",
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
            : "We could not update this association.",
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
        <ArrowLeft aria-hidden="true" className="size-3.5 stroke-[1.8]" />
        Back to associations
      </Link>

      {feedback ? (
        <FeedbackBanner
          feedback={feedback}
          onDismiss={() => setFeedback(null)}
        />
      ) : null}

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white px-5 py-5 shadow-[0_8px_24px_rgba(16,24,32,0.04)] sm:px-6">
        <div className="flex flex-col justify-between gap-5 xl:flex-row xl:items-start">
          <div className="flex min-w-0 items-start gap-4">
            <span className="flex size-14 shrink-0 items-center justify-center rounded-[14px] bg-[#edf2f0] text-[#49615b]">
              <UsersRound aria-hidden="true" className="size-6 stroke-[1.6]" />
            </span>

            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2.5">
                <h1 className="text-[28px] font-semibold leading-none tracking-[-0.035em] text-[#101820] sm:text-[34px]">
                  {association.name}
                </h1>

                <StatusBadge status={status} />
                <VisibilityBadge visibility={association.visibility} />
              </div>

              <p className="mt-2 text-[10px] font-medium text-[#718087]">
                {association.displayId}
              </p>

              <div className="mt-4 flex flex-wrap items-center gap-x-5 gap-y-2 text-[9px] text-[#77858a]">
                <span className="inline-flex items-center gap-1.5">
                  <CalendarDays
                    aria-hidden="true"
                    className="size-3.5 stroke-[1.7]"
                  />
                  Starts {formatDate(association.startDate)}
                </span>

                <span className="inline-flex items-center gap-1.5">
                  <UsersRound
                    aria-hidden="true"
                    className="size-3.5 stroke-[1.7]"
                  />
                  {activeMemberCount} members · {assignedShareCount} shares
                </span>

                <span className="font-mono text-[8px] text-[#94a0a4]">
                  {association.id}
                </span>
              </div>
            </div>
          </div>

          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              disabled={
                !actions.canSuspend || updatingStatus || isRefreshing
              }
              onClick={() => setPendingAction("SUSPEND")}
              className="inline-flex h-9 items-center justify-center gap-2 rounded-[9px] border border-[#ded8d2] bg-white px-4 text-[10px] font-medium text-[#715f57] transition hover:bg-[#f7f3f0] disabled:cursor-not-allowed disabled:opacity-40"
            >
              {updatingStatus || isRefreshing ? (
                <LoaderCircle
                  aria-hidden="true"
                  className="size-4 animate-spin stroke-[1.7]"
                />
              ) : (
                <ShieldAlert
                  aria-hidden="true"
                  className="size-4 stroke-[1.7]"
                />
              )}
              Suspend
            </button>

            <button
              type="button"
              disabled={!actions.canCancel || updatingStatus || isRefreshing}
              onClick={() => setPendingAction("CANCEL")}
              className="inline-flex h-9 items-center justify-center gap-2 rounded-[9px] bg-[#6b554d] px-4 text-[10px] font-medium text-white transition hover:bg-[#59463f] disabled:cursor-not-allowed disabled:opacity-40"
            >
              <X aria-hidden="true" className="size-4 stroke-[1.7]" />
              Cancel before start
            </button>
          </div>
        </div>
      </section>

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
        <SectionHeader
          icon={UserRound}
          title="Owner and configuration"
          description="Read-only association setup and ownership information."
        />

        <div className="grid border-t border-[#e6eae8] sm:grid-cols-2 xl:grid-cols-4">
          <DetailField
            label="Owner"
            value={association.owner.fullName}
            secondary={`@${association.owner.username}`}
          />
          <DetailField
            label="Monthly receiving"
            value={`JOD ${moneyFormatter.format(
              association.monthlyReceivingAmount,
            )}`}
            secondary="Simulated amount"
          />
          <DetailField
            label="Contribution / share"
            value={`JOD ${moneyFormatter.format(
              association.monthlyContributionPerShare,
            )}`}
            secondary="Per monthly cycle"
          />
          <DetailField
            label="Total shares"
            value={String(association.totalShares)}
            secondary={`${association.totalShares} monthly cycles`}
          />
          <DetailField
            label="Start date"
            value={formatDate(association.startDate)}
          />
          <DetailField
            label="Owner receiving turn"
            value={`Turn ${association.ownerReceivingTurn}`}
          />
          <DetailField
            label="Description"
            value={association.description || "—"}
          />
          <DetailField
            label="Conditions"
            value={association.conditions || "—"}
          />
        </div>
      </section>

      <section className="overflow-hidden rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
        <SectionHeader
          icon={UsersRound}
          title="Members and shares"
          description="Approved and historical participants with their assigned shares. Administrator access is read-only."
          trailing={
            <div className="flex items-center gap-2">
              <Pill text={`${association.members.length} member records`} />
              <Pill text={`${assignedShareCount} assigned shares`} />
            </div>
          }
        />

        <div className="overflow-x-auto border-t border-[#e6eae8]">
          {association.members.length === 0 ? (
            <InlineEmptyState
              icon={UsersRound}
              title="No member records"
              description="No association member records are available."
            />
          ) : (
            <table className="w-full min-w-[760px] border-collapse text-left">
              <thead>
                <tr className="border-b border-[#e6eae8] bg-[#fbfcfa] text-[8px] font-medium uppercase tracking-[0.1em] text-[#879398]">
                  <th className="px-5 py-3 font-medium">Member</th>
                  <th className="px-4 py-3 font-medium">Role</th>
                  <th className="px-4 py-3 font-medium">Shares</th>
                  <th className="px-4 py-3 font-medium">Share numbers</th>
                </tr>
              </thead>

              <tbody>
                {association.members.map((member) => (
                  <tr
                    key={member.id}
                    className="border-b border-[#e8ebe9] last:border-b-0"
                  >
                    <td className="px-5 py-3.5">
                      <strong className="block text-[10px] font-semibold text-[#26343d]">
                        {member.fullName}
                      </strong>
                      <span className="mt-1 block text-[8px] text-[#839095]">
                        @{member.username}
                        {member.status !== "ACTIVE"
                          ? ` · ${formatMemberStatus(member.status)}`
                          : ""}
                      </span>
                    </td>

                    <td className="px-4 py-3.5">
                      <span className="text-[9px] font-medium text-[#536167]">
                        {member.role === "OWNER" ? "Owner" : "Member"}
                      </span>
                    </td>

                    <td className="px-4 py-3.5 text-[10px] font-semibold text-[#35454b]">
                      {member.shares.length}
                    </td>

                    <td className="px-4 py-3.5">
                      {member.shares.length > 0 ? (
                        <div className="flex flex-wrap gap-1.5">
                          {member.shares.map((share) => (
                            <span
                              key={`${member.id}:${share.shareNumber}`}
                              className="inline-flex size-6 items-center justify-center rounded-[7px] bg-[#eef2f0] text-[8px] font-semibold text-[#526761]"
                              title={formatShareStatus(share.status)}
                            >
                              {share.shareNumber}
                            </span>
                          ))}
                        </div>
                      ) : (
                        <span className="text-[8px] text-[#899599]">
                          None
                        </span>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </section>

      <div className="grid gap-5 xl:grid-cols-[1.35fr_0.65fr]">
        <section className="overflow-hidden rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
          <SectionHeader
            icon={CalendarDays}
            title="Receiving schedule"
            description="Authoritative receiving turns and scheduled dates. No administrator editing is available."
            trailing={<Pill text={`${association.schedule.length} turns`} />}
          />

          <div className="overflow-x-auto border-t border-[#e6eae8]">
            {association.schedule.length === 0 ? (
              <InlineEmptyState
                icon={CalendarDays}
                title="No receiving schedule"
                description="No receiving turns are available for this association."
              />
            ) : (
              <table className="w-full min-w-[680px] border-collapse text-left">
                <thead>
                  <tr className="border-b border-[#e6eae8] bg-[#fbfcfa] text-[8px] font-medium uppercase tracking-[0.1em] text-[#879398]">
                    <th className="px-5 py-3 font-medium">Turn</th>
                    <th className="px-4 py-3 font-medium">Date</th>
                    <th className="px-4 py-3 font-medium">Receiver</th>
                    <th className="px-4 py-3 font-medium">Share</th>
                    <th className="px-5 py-3 font-medium">Status</th>
                  </tr>
                </thead>

                <tbody>
                  {association.schedule.map((item) => (
                    <tr
                      key={item.id}
                      className="border-b border-[#e8ebe9] last:border-b-0"
                    >
                      <td className="px-5 py-3.5 text-[10px] font-semibold text-[#35454b]">
                        {item.turnNumber}
                      </td>

                      <td className="px-4 py-3.5 text-[9px] text-[#536167]">
                        {formatDate(item.scheduledDate)}
                      </td>

                      <td className="px-4 py-3.5">
                        <span className="block text-[9px] font-medium text-[#35454b]">
                          {item.receiver?.fullName ?? "Unassigned"}
                        </span>
                        {item.receiver ? (
                          <span className="mt-1 block text-[8px] text-[#839095]">
                            @{item.receiver.username}
                          </span>
                        ) : null}
                      </td>

                      <td className="px-4 py-3.5">
                        {item.shareNumber === null ? (
                          <span className="text-[8px] text-[#899599]">—</span>
                        ) : (
                          <span className="inline-flex size-6 items-center justify-center rounded-[7px] bg-[#eef2f0] text-[8px] font-semibold text-[#526761]">
                            {item.shareNumber}
                          </span>
                        )}
                      </td>

                      <td className="px-5 py-3.5">
                        <ScheduleStatusBadge status={item.status} />
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </section>

        <section className="rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
          <SectionHeader
            icon={ShieldCheck}
            title="Readiness"
            description="Pre-start operational readiness summary."
          />

          <div className="space-y-3 border-t border-[#e6eae8] p-5">
            <ReadinessItem
              title="Share capacity"
              description={`${association.readiness.shareCapacity.assignedShares} of ${association.readiness.shareCapacity.totalShares} shares are assigned.`}
              complete={association.readiness.shareCapacity.complete}
            />
            <ReadinessItem
              title="Receiving schedule"
              description={`${association.readiness.receivingSchedule.preparedTurns} of ${association.readiness.receivingSchedule.totalTurns} turns are prepared.`}
              complete={association.readiness.receivingSchedule.complete}
            />
            <ReadinessItem
              title="Start date"
              description={`Scheduled for ${formatDate(
                association.readiness.startDate.date,
              )}.`}
              complete={association.readiness.startDate.configured}
            />

            <div
              className={`rounded-[10px] border px-4 py-3 ${
                association.readiness.readyToStart
                  ? "border-[#d7e2de] bg-[#f4f8f6] text-[#49635d]"
                  : "border-[#e4ddd6] bg-[#faf7f3] text-[#745f55]"
              }`}
            >
              <p className="text-[9px] font-semibold">
                {association.readiness.readyToStart
                  ? "Association readiness requirements are complete."
                  : "Association readiness requirements are incomplete."}
              </p>
            </div>
          </div>
        </section>
      </div>

      <div className="grid gap-5 xl:grid-cols-2">
        <section className="rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
          <SectionHeader
            icon={CircleDollarSign}
            title="Simulated transaction activity"
            description="High-level association transaction traceability."
          />

          <div className="border-t border-[#e6eae8] p-5">
            <div className="grid grid-cols-3 divide-x divide-[#e2e7e4] rounded-[11px] border border-[#dde3e0] bg-[#fbfcfa]">
              <Metric value={association.transactions.total} label="Transactions" />
              <Metric
                value={association.transactions.completed}
                label="Completed"
              />
              <Metric value={association.transactions.failed} label="Failed" />
            </div>

            <div className="mt-4 flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
              <p className="flex items-center gap-2 text-[9px] text-[#7c898e]">
                <ReceiptText
                  aria-hidden="true"
                  className="size-3.5 stroke-[1.7]"
                />
                This is simulated activity. No real money was processed.
              </p>

              <Link
                href={transactionsHref}
                className="inline-flex h-9 items-center justify-center gap-2 rounded-[8px] bg-[#101820] px-4 text-[9px] font-medium text-white transition hover:bg-[#26343d]"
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

        <section className="rounded-[14px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.035)]">
          <SectionHeader
            icon={ShieldAlert}
            title="Oversight actions"
            description="Administrative lifecycle controls only. Ordinary member operations remain unavailable."
          />

          <div className="space-y-3 border-t border-[#e6eae8] p-5">
            <ActionRow
              icon={ShieldAlert}
              title="Suspend association"
              description="Restrict normal activity while preserving historical records."
              enabled={actions.canSuspend}
              buttonLabel="Suspend"
              onClick={() => setPendingAction("SUSPEND")}
            />

            <ActionRow
              icon={X}
              title="Cancel before start"
              description="Cancel an eligible pre-start association while preserving its history."
              enabled={actions.canCancel}
              destructive
              buttonLabel="Cancel"
              onClick={() => setPendingAction("CANCEL")}
            />

            {!actions.canSuspend && !actions.canCancel ? (
              <div className="rounded-[10px] border border-[#e4ddd6] bg-[#faf7f3] px-4 py-3">
                <p className="text-[9px] font-medium text-[#745f55]">
                  This association is historical and read-only.
                </p>
              </div>
            ) : null}
          </div>
        </section>
      </div>

      {pendingAction ? (
        <ConfirmationDialog
          type={pendingAction}
          onCancel={() => setPendingAction(null)}
          onConfirm={handleConfirmAction}
        />
      ) : null}
    </div>
  );
}

function SectionHeader({
  icon: Icon,
  title,
  description,
  trailing,
}: {
  icon: LucideIcon;
  title: string;
  description: string;
  trailing?: ReactNode;
}) {
  return (
    <header className="flex items-start justify-between gap-4 px-5 py-4">
      <div className="flex items-start gap-3">
        <span className="flex size-8 shrink-0 items-center justify-center rounded-[8px] bg-[#eef2f0] text-[#536a66]">
          <Icon aria-hidden="true" className="size-4 stroke-[1.7]" />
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
  label,
  value,
  secondary,
}: {
  label: string;
  value: string;
  secondary?: string;
}) {
  return (
    <div className="border-b border-[#e6eae8] px-5 py-4 last:border-b-0 sm:border-r sm:nth-[2n]:border-r-0 xl:nth-[2n]:border-r xl:nth-[4n]:border-r-0">
      <p className="text-[8px] font-medium uppercase tracking-[0.09em] text-[#899599]">
        {label}
      </p>
      <p className="mt-2 break-words text-[10px] font-medium text-[#35454b]">
        {value}
      </p>
      {secondary ? (
        <p className="mt-1 text-[8px] text-[#899599]">{secondary}</p>
      ) : null}
    </div>
  );
}

function ReadinessItem({
  title,
  description,
  complete,
}: {
  title: string;
  description: string;
  complete: boolean;
}) {
  return (
    <div className="flex items-start gap-3">
      <span
        className={`mt-0.5 flex size-7 shrink-0 items-center justify-center rounded-[8px] ${
          complete
            ? "bg-[#edf4f1] text-[#506a63]"
            : "bg-[#f3efec] text-[#806c62]"
        }`}
      >
        {complete ? (
          <CheckCircle2
            aria-hidden="true"
            className="size-4 stroke-[1.7]"
          />
        ) : (
          <Clock3 aria-hidden="true" className="size-4 stroke-[1.7]" />
        )}
      </span>

      <div>
        <p className="text-[9px] font-semibold text-[#35454b]">{title}</p>
        <p className="mt-1 text-[8px] leading-4 text-[#819095]">
          {description}
        </p>
      </div>
    </div>
  );
}

function ActionRow({
  icon: Icon,
  title,
  description,
  enabled,
  buttonLabel,
  destructive = false,
  onClick,
}: {
  icon: LucideIcon;
  title: string;
  description: string;
  enabled: boolean;
  buttonLabel: string;
  destructive?: boolean;
  onClick: () => void;
}) {
  return (
    <div className="flex flex-col justify-between gap-3 rounded-[11px] border border-[#e0e5e2] bg-[#fbfcfa] p-4 sm:flex-row sm:items-center">
      <div className="flex items-start gap-3">
        <span className="flex size-8 shrink-0 items-center justify-center rounded-[8px] bg-[#eef2f0] text-[#5f716d]">
          <Icon aria-hidden="true" className="size-4 stroke-[1.7]" />
        </span>
        <div>
          <p className="text-[10px] font-semibold text-[#35454b]">{title}</p>
          <p className="mt-1 max-w-sm text-[8px] leading-4 text-[#819095]">
            {description}
          </p>
        </div>
      </div>

      <button
        type="button"
        disabled={!enabled}
        onClick={onClick}
        className={`inline-flex h-8 shrink-0 items-center justify-center rounded-[8px] px-3 text-[9px] font-medium transition disabled:cursor-not-allowed disabled:opacity-40 ${
          destructive
            ? "bg-[#6b554d] text-white hover:bg-[#59463f]"
            : "border border-[#ded8d2] bg-white text-[#715f57] hover:bg-[#f7f3f0]"
        }`}
      >
        {buttonLabel}
      </button>
    </div>
  );
}

function Metric({
  value,
  label,
}: {
  value: number;
  label: string;
}) {
  return (
    <div className="px-3 py-4 text-center">
      <strong className="block text-[18px] font-semibold tracking-[-0.02em] text-[#25353c]">
        {value}
      </strong>
      <span className="mt-1 block text-[8px] text-[#819095]">{label}</span>
    </div>
  );
}

function Pill({ text }: { text: string }) {
  return (
    <span className="rounded-full bg-[#eef2f0] px-2.5 py-1 text-[8px] font-semibold text-[#50645f]">
      {text}
    </span>
  );
}

function VisibilityBadge({
  visibility,
}: {
  visibility: "PUBLIC" | "PRIVATE";
}) {
  const isPublic = visibility === "PUBLIC";

  return (
    <span className="inline-flex min-h-6 items-center gap-1.5 rounded-full border border-[#d6dfdc] bg-[#f0f4f2] px-2.5 text-[8px] font-semibold text-[#536964]">
      {isPublic ? (
        <Globe2 aria-hidden="true" className="size-3 stroke-[1.7]" />
      ) : (
        <LockKeyhole aria-hidden="true" className="size-3 stroke-[1.7]" />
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
    status === "ACTIVE" ||
    status === "OPEN_FOR_JOINING" ||
    status === "READY_TO_START"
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

function ScheduleStatusBadge({
  status,
}: {
  status: "UNASSIGNED" | "READY" | "COMPLETED";
}) {
  if (status === "COMPLETED") {
    return (
      <span className="inline-flex min-h-6 items-center rounded-full border border-[#d4e0dc] bg-[#edf4f1] px-2.5 text-[8px] font-semibold text-[#4e665f]">
        Completed
      </span>
    );
  }

  if (status === "READY") {
    return (
      <span className="inline-flex min-h-6 items-center rounded-full border border-[#d4e0dc] bg-[#f0f5f3] px-2.5 text-[8px] font-semibold text-[#50665f]">
        Ready
      </span>
    );
  }

  return (
    <span className="inline-flex min-h-6 items-center rounded-full border border-[#e2ddd8] bg-[#f3f0ed] px-2.5 text-[8px] font-semibold text-[#746862]">
      Unassigned
    </span>
  );
}

function ConfirmationDialog({
  type,
  onCancel,
  onConfirm,
}: {
  type: PendingAction;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  const suspend = type === "SUSPEND";

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-[#101820]/35 p-4 backdrop-blur-[1px]">
      <section
        role="dialog"
        aria-modal="true"
        aria-labelledby="association-action-title"
        className="w-full max-w-[440px] rounded-[14px] border border-[#d9dfdc] bg-white p-6 shadow-[0_24px_70px_rgba(16,24,32,0.22)]"
      >
        <span className="flex size-10 items-center justify-center rounded-[10px] bg-[#f3efec] text-[#79665d]">
          {suspend ? (
            <ShieldAlert
              aria-hidden="true"
              className="size-[19px] stroke-[1.7]"
            />
          ) : (
            <AlertTriangle
              aria-hidden="true"
              className="size-[19px] stroke-[1.7]"
            />
          )}
        </span>

        <h2
          id="association-action-title"
          className="mt-4 text-[17px] font-semibold tracking-[-0.02em] text-[#101820]"
        >
          {suspend
            ? "Suspend this association?"
            : "Cancel this association before its start date?"}
        </h2>

        <p className="mt-2 text-[11px] leading-5 text-[#657278]">
          {suspend
            ? "Normal activity may be restricted."
            : "Historical data will be preserved."}
        </p>

        <div className="mt-6 flex justify-end gap-2">
          <button
            type="button"
            onClick={onCancel}
            className="inline-flex h-9 items-center justify-center rounded-[8px] border border-[#d9dfdc] bg-white px-4 text-[10px] font-medium text-[#536167] transition hover:bg-[#f7f9f7]"
          >
            Keep current status
          </button>

          <button
            type="button"
            onClick={onConfirm}
            className="inline-flex h-9 items-center justify-center rounded-[8px] bg-[#6b554d] px-4 text-[10px] font-medium text-white transition hover:bg-[#59463f]"
          >
            {suspend ? "Suspend association" : "Cancel association"}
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
          <AlertCircle
            aria-hidden="true"
            className="size-4 stroke-[1.7]"
          />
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

function InlineEmptyState({
  icon: Icon,
  title,
  description,
}: {
  icon: LucideIcon;
  title: string;
  description: string;
}) {
  return (
    <div className="px-5 py-10 text-center">
      <span className="mx-auto flex size-9 items-center justify-center rounded-[9px] bg-[#eef2f0] text-[#536a66]">
        <Icon aria-hidden="true" className="size-4 stroke-[1.7]" />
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

export function AssociationDetailsNotFoundState({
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
        <ArrowLeft aria-hidden="true" className="size-3.5 stroke-[1.8]" />
        Back to associations
      </Link>

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white px-5 py-16 text-center shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
        <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#f2ece9] text-[#8a6d61]">
          <UsersRound aria-hidden="true" className="size-5 stroke-[1.7]" />
        </span>
        <h1 className="mt-4 text-[14px] font-semibold text-[#101820]">
          Association not found.
        </h1>
        <p className="mx-auto mt-2 max-w-sm text-[10px] leading-5 text-[#758287]">
          The requested association is not available.
        </p>
      </section>
    </div>
  );
}

export function AssociationDetailsErrorState({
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
        <ArrowLeft aria-hidden="true" className="size-3.5 stroke-[1.8]" />
        Back to associations
      </Link>

      <section
        className="rounded-[14px] border border-[#d9dfdc] bg-white px-5 py-16 text-center shadow-[0_8px_24px_rgba(16,24,32,0.04)]"
        role="alert"
      >
        <span className="mx-auto flex size-11 items-center justify-center rounded-[11px] bg-[#f2ece9] text-[#8a6d61]">
          <AlertCircle aria-hidden="true" className="size-5 stroke-[1.7]" />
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

export function AssociationDetailsSkeleton() {
  return (
    <div
      className="animate-pulse space-y-5"
      aria-label="Loading association details"
    >
      <div className="h-4 w-32 rounded bg-[#e7ebe9]" />

      <section className="rounded-[14px] border border-[#d9dfdc] bg-white p-6">
        <div className="flex items-start gap-4">
          <div className="size-14 rounded-[14px] bg-[#e7ebe9]" />
          <div className="flex-1">
            <div className="h-8 w-64 rounded bg-[#e3e8e6]" />
            <div className="mt-3 h-3 w-28 rounded bg-[#edf0ef]" />
            <div className="mt-4 h-3 w-80 max-w-full rounded bg-[#edf0ef]" />
          </div>
          <div className="h-9 w-48 rounded-[9px] bg-[#e7ebe9]" />
        </div>
      </section>

      {Array.from({ length: 3 }).map((_, index) => (
        <section
          key={index}
          className="rounded-[14px] border border-[#d9dfdc] bg-white p-5"
        >
          <div className="h-5 w-52 rounded bg-[#e7ebe9]" />
          <div className="mt-5 h-32 rounded-[10px] bg-[#f0f2f1]" />
        </section>
      ))}

      <div className="grid gap-5 xl:grid-cols-2">
        {Array.from({ length: 2 }).map((_, index) => (
          <section
            key={index}
            className="rounded-[14px] border border-[#d9dfdc] bg-white p-5"
          >
            <div className="h-5 w-44 rounded bg-[#e7ebe9]" />
            <div className="mt-5 h-36 rounded-[10px] bg-[#f0f2f1]" />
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

function formatMemberStatus(
  status: "WITHDRAWN" | "REMOVED",
): string {
  return status === "WITHDRAWN" ? "Withdrawn" : "Removed";
}

function formatShareStatus(
  status:
    | "AVAILABLE"
    | "RESERVED"
    | "APPROVED"
    | "ACTIVE"
    | "WITHDRAWN"
    | "COMPLETED",
): string {
  return status
    .toLowerCase()
    .replaceAll("_", " ")
    .replace(/\b\w/g, (letter) => letter.toUpperCase());
}