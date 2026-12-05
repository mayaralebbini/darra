// Shared chart constants. Kept out of the "use client" chart module so
// Server Components (admin-dashboard.tsx) can read them as plain values:
// a Server Component only sees client references for a client module's
// exports, never the actual arrays and objects.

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

export const RENTAL_STAGE_SERIES = [
  { key: "active", label: "Active", color: DASHBOARD_CHART_COLORS.green },
  { key: "inSetup", label: "In setup", color: DASHBOARD_CHART_COLORS.sand },
  { key: "ended", label: "Ended", color: DASHBOARD_CHART_COLORS.gray },
] as const;
