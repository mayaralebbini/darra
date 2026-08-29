import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";

export default function MockTransactionsPlaceholderPage() {
  return (
    <div className="space-y-6">
      <div>
        <p className="text-sm font-medium text-muted-foreground">ADM-07</p>
        <h2 className="mt-1 text-3xl font-bold tracking-tight">
          Mock Transactions
        </h2>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Protected route ready</CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-sm leading-6 text-muted-foreground">
            The protected Mock Transactions route is connected to the shared
            Administration shell. The real simulated-ledger table and filters
            are implemented in Phase 9.8.
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
