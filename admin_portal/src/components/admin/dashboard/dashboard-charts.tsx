"use client";

import { useRouter } from "next/navigation";
import type { ReactNode } from "react";
import {
  Area,
  AreaChart,
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";

/**
 * DARRA chart palette. Brand-adjacent hues (navy blue, sage green, clay,
 * sand) stepped to stay distinguishable for colour-blind readers. Each
 * entity keeps the same colour on every chart.
 */
export const DASHBOARD_CHART_COLORS = {
  blue: "#3b6fa8",
  green: "#2f9a7c",
  clay: "#c96a3f",
  sand: "#d3a12c",
  violet: "#8a6bb0",
  red: "#c0503a",
  gray: "#8c979b",
  slate: "#5f6b70",
  mist: "#c3ccce",
} as const;

const AXIS_INK = "#758287";
const GRID_INK = "#edf0ef";
const SURFACE = "#ffffff";

const numberFormatter = new Intl.NumberFormat("en-US");

function formatNumber(value: number): string {
  return numberFormatter.format(value);
}

function formatPercent(part: number, total: number): string {
  if (total <= 0) {
    return "0%";
  }

  const percent = (part / total) * 100;

  return `${percent < 10 && percent > 0 ? percent.toFixed(1) : Math.round(percent)}%`;
}

/* ------------------------------------------------------------------ */
/* Shared pieces                                                       */
/* ------------------------------------------------------------------ */

type TooltipRow = {
  label: string;
  value: string;
  color?: string;
};

function TooltipCard({
  title,
  rows,
  footer,
}: {
  title: string;
  rows: ReadonlyArray<TooltipRow>;
  footer?: string;
}) {
  return (
    <div className="min-w-[150px] rounded-[9px] border border-[#d9dfdc] bg-white px-3 py-2.5 shadow-[0_10px_28px_rgba(16,24,32,0.12)]">
      <p className="text-[10px] font-semibold text-[#101820]">{title}</p>

      <ul className="mt-1.5 space-y-1">
        {rows.map((row) => (
          <li
            key={row.label}
            className="flex items-center justify-between gap-4 text-[9px] text-[#536167]"
          >
            <span className="flex items-center gap-1.5">
              {row.color ? (
                <span
                  className="size-2 shrink-0 rounded-[2px]"
                  style={{ backgroundColor: row.color }}
                  aria-hidden="true"
                />
              ) : null}
              {row.label}
            </span>
            <strong className="font-semibold text-[#26343d]">
              {row.value}
            </strong>
          </li>
        ))}
      </ul>

      {footer ? (
        <p className="mt-2 border-t border-[#e5e9e7] pt-1.5 text-[8px] text-[#849095]">
          {footer}
        </p>
      ) : null}
    </div>
  );
}

export type ChartLegendItem = {
  key: string;
  label: string;
  color: string;
  value?: number;
};

export function ChartLegend({
  items,
  className = "",
}: {
  items: ReadonlyArray<ChartLegendItem>;
  className?: string;
}) {
  return (
    <ul
      className={`flex flex-wrap items-center gap-x-4 gap-y-1.5 ${className}`}
    >
      {items.map((item) => (
        <li
          key={item.key}
          className="inline-flex items-center gap-1.5 text-[9px] text-[#657278]"
        >
          <span
            className="size-2 shrink-0 rounded-[2px]"
            style={{ backgroundColor: item.color }}
            aria-hidden="true"
          />
          {item.label}
          {item.value === undefined ? null : (
            <strong className="font-semibold text-[#26343d]">
              {formatNumber(item.value)}
            </strong>
          )}
        </li>
      ))}
    </ul>
  );
}

export function ChartEmptyState({ message }: { message: string }) {
  return (
    <div className="flex h-full min-h-[180px] items-center justify-center rounded-[9px] border border-dashed border-[#d9dfdc] bg-[#fafbf9] px-4 text-center">
      <p className="text-[10px] font-medium text-[#536167]">{message}</p>
    </div>
  );
}

function ChartFrame({
  height,
  label,
  children,
}: {
  height: number;
  label: string;
  children: ReactNode;
}) {
  return (
    <div role="img" aria-label={label} style={{ height }} className="w-full">
      {children}
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Donut                                                               */
/* ------------------------------------------------------------------ */

export type DonutSlice = {
  key: string;
  label: string;
  value: number;
  color: string;
  href?: string;
};

export function DonutChart({
  slices,
  centerLabel,
  ariaLabel,
  size = 184,
}: {
  slices: ReadonlyArray<DonutSlice>;
  centerLabel: string;
  ariaLabel: string;
  size?: number;
}) {
  const router = useRouter();
  const total = slices.reduce((sum, slice) => sum + slice.value, 0);
  const visibleSlices = slices.filter((slice) => slice.value > 0);
  const data =
    visibleSlices.length > 0
      ? visibleSlices.map((slice) => ({ ...slice }))
      : [
          {
            key: "empty",
            label: "No data",
            value: 1,
            color: GRID_INK,
            href: undefined,
          },
        ];

  return (
    <div className="relative mx-auto" style={{ width: size, height: size }}>
      <ChartFrame height={size} label={ariaLabel}>
        <ResponsiveContainer width="100%" height="100%">
          <PieChart>
            <Pie
              data={data}
              dataKey="value"
              nameKey="label"
              innerRadius="70%"
              outerRadius="100%"
              startAngle={90}
              endAngle={-270}
              cornerRadius={4}
              paddingAngle={visibleSlices.length > 1 ? 1.5 : 0}
              stroke={SURFACE}
              strokeWidth={2}
              isAnimationActive
              animationDuration={700}
              onClick={(entry) => {
                const href = (entry as { payload?: DonutSlice }).payload?.href;

                if (href) {
                  router.push(href);
                }
              }}
            >
              {data.map((slice) => (
                <Cell
                  key={slice.key}
                  fill={slice.color}
                  cursor={slice.href ? "pointer" : "default"}
                />
              ))}
            </Pie>

            {visibleSlices.length > 0 ? (
              <Tooltip
                cursor={false}
                wrapperStyle={{ zIndex: 20 }}
                content={({ active, payload }) => {
                  const slice = payload?.[0]?.payload as DonutSlice | undefined;

                  if (!active || slice === undefined) {
                    return null;
                  }

                  return (
                    <TooltipCard
                      title={slice.label}
                      rows={[
                        {
                          label: "Count",
                          value: formatNumber(slice.value),
                          color: slice.color,
                        },
                        {
                          label: "Share",
                          value: formatPercent(slice.value, total),
                        },
                      ]}
                      footer={slice.href ? "Click to open the list" : undefined}
                    />
                  );
                }}
              />
            ) : null}
          </PieChart>
        </ResponsiveContainer>
      </ChartFrame>

      <div className="pointer-events-none absolute inset-0 flex flex-col items-center justify-center">
        <strong className="text-[26px] font-semibold leading-none tracking-[-0.035em] text-[#101820]">
          {formatNumber(total)}
        </strong>
        <span className="mt-1 text-[9px] text-[#758287]">{centerLabel}</span>
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Transactions over time (stacked area)                               */
/* ------------------------------------------------------------------ */

export type TransactionTrendDay = {
  date: string;
  completed: number;
  pending: number;
  failed: number;
};

const TREND_SERIES = [
  { key: "completed", label: "Completed", color: DASHBOARD_CHART_COLORS.green },
  { key: "pending", label: "Pending", color: DASHBOARD_CHART_COLORS.sand },
  { key: "failed", label: "Failed", color: DASHBOARD_CHART_COLORS.red },
] as const;

const shortDateFormatter = new Intl.DateTimeFormat("en-US", {
  month: "short",
  day: "numeric",
  timeZone: "UTC",
});

const longDateFormatter = new Intl.DateTimeFormat("en-US", {
  weekday: "short",
  month: "short",
  day: "numeric",
  year: "numeric",
  timeZone: "UTC",
});

function formatDay(value: string, formatter: Intl.DateTimeFormat): string {
  const date = new Date(`${value}T00:00:00Z`);

  return Number.isNaN(date.getTime()) ? value : formatter.format(date);
}

export function TransactionsTrendChart({
  days,
  transactionsHref,
}: {
  days: ReadonlyArray<TransactionTrendDay>;
  transactionsHref: string;
}) {
  const router = useRouter();
  const totals = TREND_SERIES.map((series) => ({
    ...series,
    value: days.reduce((sum, day) => sum + day[series.key], 0),
  }));
  const grandTotal = totals.reduce((sum, series) => sum + series.value, 0);

  return (
    <div>
      <ChartLegend
        className="mb-3"
        items={totals.map((series) => ({
          key: series.key,
          label: series.label,
          color: series.color,
          value: series.value,
        }))}
      />

      {grandTotal === 0 ? (
        <ChartEmptyState message="No simulated transactions in the last 30 days." />
      ) : (
        <ChartFrame
          height={220}
          label={`Simulated transactions per day over the last ${days.length} days: ${totals
            .map((series) => `${series.value} ${series.label.toLowerCase()}`)
            .join(", ")}.`}
        >
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart
              data={[...days]}
              margin={{ top: 6, right: 6, bottom: 0, left: -18 }}
              style={{ cursor: "pointer" }}
              onClick={(state) => {
                const date = state?.activeLabel;

                if (typeof date === "string" && date.length > 0) {
                  router.push(
                    `${transactionsHref}?from=${encodeURIComponent(date)}&to=${encodeURIComponent(date)}`,
                  );
                }
              }}
            >
              <defs>
                {TREND_SERIES.map((series) => (
                  <linearGradient
                    key={series.key}
                    id={`trend-fill-${series.key}`}
                    x1="0"
                    y1="0"
                    x2="0"
                    y2="1"
                  >
                    <stop
                      offset="0%"
                      stopColor={series.color}
                      stopOpacity={0.4}
                    />
                    <stop
                      offset="100%"
                      stopColor={series.color}
                      stopOpacity={0.06}
                    />
                  </linearGradient>
                ))}
              </defs>

              <CartesianGrid stroke={GRID_INK} vertical={false} />

              <XAxis
                dataKey="date"
                tickFormatter={(value: string) =>
                  formatDay(value, shortDateFormatter)
                }
                tick={{ fontSize: 9, fill: AXIS_INK }}
                tickLine={false}
                axisLine={{ stroke: "#d9dfdc" }}
                minTickGap={28}
                interval="preserveStartEnd"
              />

              <YAxis
                allowDecimals={false}
                tick={{ fontSize: 9, fill: AXIS_INK }}
                tickLine={false}
                axisLine={false}
                width={42}
              />

              <Tooltip
                cursor={{
                  stroke: "#9aa7ab",
                  strokeWidth: 1,
                  strokeDasharray: "3 3",
                }}
                wrapperStyle={{ zIndex: 20 }}
                content={({ active, payload, label }) => {
                  const day = payload?.[0]?.payload as
                    TransactionTrendDay | undefined;

                  if (!active || day === undefined) {
                    return null;
                  }

                  const dayTotal = day.completed + day.pending + day.failed;

                  return (
                    <TooltipCard
                      title={formatDay(
                        String(label ?? day.date),
                        longDateFormatter,
                      )}
                      rows={[
                        ...TREND_SERIES.map((series) => ({
                          label: series.label,
                          value: formatNumber(day[series.key]),
                          color: series.color,
                        })),
                        { label: "Total", value: formatNumber(dayTotal) },
                      ]}
                      footer="Click to see this day's transactions"
                    />
                  );
                }}
              />

              {TREND_SERIES.map((series) => (
                <Area
                  key={series.key}
                  type="monotone"
                  dataKey={series.key}
                  name={series.label}
                  stackId="transactions"
                  stroke={series.color}
                  strokeWidth={2}
                  fill={`url(#trend-fill-${series.key})`}
                  activeDot={{ r: 4, stroke: SURFACE, strokeWidth: 2 }}
                  animationDuration={700}
                />
              ))}
            </AreaChart>
          </ResponsiveContainer>
        </ChartFrame>
      )}
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Horizontal bars (transactions by type)                              */
/* ------------------------------------------------------------------ */

export type HorizontalBarItem = {
  key: string;
  label: string;
  value: number;
  color: string;
  detail?: string;
  href?: string;
};

export function HorizontalBarChart({
  items,
  ariaLabel,
  valueLabel,
  emptyMessage,
}: {
  items: ReadonlyArray<HorizontalBarItem>;
  ariaLabel: string;
  valueLabel: string;
  emptyMessage: string;
}) {
  const router = useRouter();
  const total = items.reduce((sum, item) => sum + item.value, 0);

  if (total === 0) {
    return <ChartEmptyState message={emptyMessage} />;
  }

  return (
    <ChartFrame height={Math.max(150, items.length * 44)} label={ariaLabel}>
      <ResponsiveContainer width="100%" height="100%">
        <BarChart
          data={items.map((item) => ({ ...item }))}
          layout="vertical"
          margin={{ top: 0, right: 30, bottom: 0, left: 0 }}
          barCategoryGap={10}
        >
          <XAxis type="number" hide allowDecimals={false} />
          <YAxis
            type="category"
            dataKey="label"
            width={118}
            tick={{ fontSize: 9, fill: "#536167" }}
            tickLine={false}
            axisLine={false}
          />

          <Tooltip
            cursor={{ fill: "#f3f5f4" }}
            wrapperStyle={{ zIndex: 20 }}
            content={({ active, payload }) => {
              const item = payload?.[0]?.payload as
                HorizontalBarItem | undefined;

              if (!active || item === undefined) {
                return null;
              }

              return (
                <TooltipCard
                  title={item.label}
                  rows={[
                    {
                      label: valueLabel,
                      value: formatNumber(item.value),
                      color: item.color,
                    },
                    ...(item.detail
                      ? [{ label: "Amount", value: item.detail }]
                      : []),
                    { label: "Share", value: formatPercent(item.value, total) },
                  ]}
                  footer={item.href ? "Click to open the list" : undefined}
                />
              );
            }}
          />

          <Bar
            dataKey="value"
            radius={[0, 4, 4, 0]}
            maxBarSize={18}
            animationDuration={700}
            label={{
              position: "right",
              fontSize: 9,
              fill: "#26343d",
              formatter: (value: unknown) =>
                typeof value === "number" ? formatNumber(value) : "",
            }}
            onClick={(entry) => {
              const href = (entry as { payload?: HorizontalBarItem }).payload
                ?.href;

              if (href) {
                router.push(href);
              }
            }}
          >
            {items.map((item) => (
              <Cell
                key={item.key}
                fill={item.color}
                cursor={item.href ? "pointer" : "default"}
              />
            ))}
          </Bar>
        </BarChart>
      </ResponsiveContainer>
    </ChartFrame>
  );
}

/* ------------------------------------------------------------------ */
/* Column bars (payment statuses)                                      */
/* ------------------------------------------------------------------ */

export function ColumnBarChart({
  items,
  ariaLabel,
  valueLabel,
  emptyMessage,
}: {
  items: ReadonlyArray<HorizontalBarItem>;
  ariaLabel: string;
  valueLabel: string;
  emptyMessage: string;
}) {
  const router = useRouter();
  const total = items.reduce((sum, item) => sum + item.value, 0);

  if (total === 0) {
    return <ChartEmptyState message={emptyMessage} />;
  }

  return (
    <ChartFrame height={220} label={ariaLabel}>
      <ResponsiveContainer width="100%" height="100%">
        <BarChart
          data={items.map((item) => ({ ...item }))}
          margin={{ top: 16, right: 4, bottom: 0, left: -18 }}
          barCategoryGap="22%"
        >
          <CartesianGrid stroke={GRID_INK} vertical={false} />
          <XAxis
            dataKey="label"
            tick={{ fontSize: 8.5, fill: AXIS_INK }}
            tickLine={false}
            axisLine={{ stroke: "#d9dfdc" }}
            interval={0}
          />
          <YAxis
            allowDecimals={false}
            tick={{ fontSize: 9, fill: AXIS_INK }}
            tickLine={false}
            axisLine={false}
            width={42}
          />

          <Tooltip
            cursor={{ fill: "#f3f5f4" }}
            wrapperStyle={{ zIndex: 20 }}
            content={({ active, payload }) => {
              const item = payload?.[0]?.payload as
                HorizontalBarItem | undefined;

              if (!active || item === undefined) {
                return null;
              }

              return (
                <TooltipCard
                  title={item.label}
                  rows={[
                    {
                      label: valueLabel,
                      value: formatNumber(item.value),
                      color: item.color,
                    },
                    { label: "Share", value: formatPercent(item.value, total) },
                  ]}
                  footer={item.href ? "Click to open the list" : undefined}
                />
              );
            }}
          />

          <Bar
            dataKey="value"
            radius={[4, 4, 0, 0]}
            maxBarSize={30}
            animationDuration={700}
            label={{
              position: "top",
              fontSize: 9,
              fill: "#26343d",
              formatter: (value: unknown) =>
                typeof value === "number" && value > 0
                  ? formatNumber(value)
                  : "",
            }}
            onClick={(entry) => {
              const href = (entry as { payload?: HorizontalBarItem }).payload
                ?.href;

              if (href) {
                router.push(href);
              }
            }}
          >
            {items.map((item) => (
              <Cell
                key={item.key}
                fill={item.color}
                cursor={item.href ? "pointer" : "default"}
              />
            ))}
          </Bar>
        </BarChart>
      </ResponsiveContainer>
    </ChartFrame>
  );
}

/* ------------------------------------------------------------------ */
/* Stacked columns (rentals by category and lifecycle stage)           */
/* ------------------------------------------------------------------ */

export type RentalCategoryBar = {
  key: string;
  label: string;
  inSetup: number;
  active: number;
  ended: number;
  href: string;
};

export const RENTAL_STAGE_SERIES = [
  { key: "active", label: "Active", color: DASHBOARD_CHART_COLORS.green },
  { key: "inSetup", label: "In setup", color: DASHBOARD_CHART_COLORS.sand },
  { key: "ended", label: "Ended", color: DASHBOARD_CHART_COLORS.gray },
] as const;

export function RentalsByCategoryChart({
  categories,
}: {
  categories: ReadonlyArray<RentalCategoryBar>;
}) {
  const router = useRouter();
  const total = categories.reduce(
    (sum, item) => sum + item.inSetup + item.active + item.ended,
    0,
  );

  if (total === 0) {
    return <ChartEmptyState message="No rental contracts yet." />;
  }

  return (
    <ChartFrame
      height={220}
      label={`Rental contracts by category: ${categories
        .map(
          (item) => `${item.label} ${item.inSetup + item.active + item.ended}`,
        )
        .join(", ")}.`}
    >
      <ResponsiveContainer width="100%" height="100%">
        <BarChart
          data={categories.map((item) => ({ ...item }))}
          margin={{ top: 6, right: 4, bottom: 0, left: -18 }}
          barCategoryGap="26%"
        >
          <CartesianGrid stroke={GRID_INK} vertical={false} />
          <XAxis
            dataKey="label"
            tick={{ fontSize: 9, fill: AXIS_INK }}
            tickLine={false}
            axisLine={{ stroke: "#d9dfdc" }}
            interval={0}
          />
          <YAxis
            allowDecimals={false}
            tick={{ fontSize: 9, fill: AXIS_INK }}
            tickLine={false}
            axisLine={false}
            width={42}
          />

          <Tooltip
            cursor={{ fill: "#f3f5f4" }}
            wrapperStyle={{ zIndex: 20 }}
            content={({ active, payload }) => {
              const item = payload?.[0]?.payload as
                RentalCategoryBar | undefined;

              if (!active || item === undefined) {
                return null;
              }

              const categoryTotal = item.inSetup + item.active + item.ended;

              return (
                <TooltipCard
                  title={item.label}
                  rows={[
                    ...RENTAL_STAGE_SERIES.map((series) => ({
                      label: series.label,
                      value: formatNumber(item[series.key]),
                      color: series.color,
                    })),
                    { label: "Total", value: formatNumber(categoryTotal) },
                  ]}
                  footer="Click to open this category"
                />
              );
            }}
          />

          {RENTAL_STAGE_SERIES.map((series, index) => (
            <Bar
              key={series.key}
              dataKey={series.key}
              name={series.label}
              stackId="rentals"
              fill={series.color}
              stroke={SURFACE}
              strokeWidth={1}
              maxBarSize={38}
              radius={
                index === RENTAL_STAGE_SERIES.length - 1 ? [4, 4, 0, 0] : 0
              }
              cursor="pointer"
              animationDuration={700}
              onClick={(entry) => {
                const href = (entry as { payload?: RentalCategoryBar }).payload
                  ?.href;

                if (href) {
                  router.push(href);
                }
              }}
            />
          ))}
        </BarChart>
      </ResponsiveContainer>
    </ChartFrame>
  );
}
