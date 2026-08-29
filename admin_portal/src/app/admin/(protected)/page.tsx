import Link from "next/link";

import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

const sections = [
  {
    title: "Users",
    description:
      "Registered-user oversight and account-status management will appear here.",
    href: ADMIN_ROUTES.users,
  },
  {
    title: "Associations",
    description:
      "Jam3ete oversight, lifecycle status, members, and shares will appear here.",
    href: ADMIN_ROUTES.associations,
  },
  {
    title: "Mock Transactions",
    description:
      "Simulated deductions, credits, failures, retries, and source tracing will appear here.",
    href: ADMIN_ROUTES.transactions,
  },
] as const;

export default function AdminDashboardShellPage() {
  return (
    <div className="space-y-8">
      <div>
        <p className="text-sm font-medium text-muted-foreground">ADM-02</p>
        <h2 className="mt-1 text-3xl font-bold tracking-tight">Dashboard</h2>
        <p className="mt-2 max-w-2xl text-sm leading-6 text-muted-foreground">
          The protected Administration shell is ready. Dashboard metrics will be
          connected to the authorized NestJS admin API in the next phase.
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-3">
        {sections.map((section) => (
          <Link key={section.href} href={section.href} className="group">
            <Card className="h-full transition group-hover:-translate-y-0.5 group-hover:shadow-md">
              <CardHeader>
                <CardTitle className="text-lg">{section.title}</CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-sm leading-6 text-muted-foreground">
                  {section.description}
                </p>
              </CardContent>
            </Card>
          </Link>
        ))}
      </div>

      <div className="rounded-xl border bg-card p-5">
        <p className="font-semibold">Administration scope</p>
        <p className="mt-2 text-sm leading-6 text-muted-foreground">
          This training portal provides administrator oversight only. It does
          not expose real payment processing, settlement, banking controls, or
          unapproved Rental administration screens.
        </p>
      </div>
    </div>
  );
}
