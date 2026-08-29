import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";

export default function UsersManagementPlaceholderPage() {
  return (
    <div className="space-y-6">
      <div>
        <p className="text-sm font-medium text-muted-foreground">ADM-03</p>
        <h2 className="mt-1 text-3xl font-bold tracking-tight">
          Users Management
        </h2>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Protected route ready</CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-sm leading-6 text-muted-foreground">
            The protected Users route is connected to the shared Administration
            shell. The real table, filters, pagination, and account-status
            actions are implemented in Phase 9.4.
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
