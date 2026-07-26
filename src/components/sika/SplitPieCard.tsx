import { Pie, PieChart, ResponsiveContainer, Tooltip } from "recharts";
import { Card } from "@/components/ui/card";
import { useTransactions } from "@/sika/useTransactions";

export function SplitPieCard() {
  const { totals } = useTransactions();
  const data = [
    { name: "Sales", value: Math.max(0, totals.sales) },
    { name: "Costs", value: Math.max(0, totals.costs) },
  ].filter((d) => d.value > 0);

  return (
    <Card className="rounded-3xl border-border bg-card p-4 shadow-soft">
      <h2 className="text-sm font-semibold tracking-tight">Income vs Cost</h2>
      <div className="mt-3 h-48">
        {data.length ? (
          <ResponsiveContainer width="100%" height="100%">
            <PieChart>
              <Tooltip contentStyle={{ borderRadius: 16, border: "1px solid hsl(var(--border))", background: "hsl(var(--card) / 0.95)" }} />
              <Pie data={data} dataKey="value" nameKey="name" innerRadius={50} outerRadius={86} stroke="hsl(var(--border))" fill="hsl(var(--primary))" />
            </PieChart>
          </ResponsiveContainer>
        ) : (
          <div className="flex h-full items-center justify-center rounded-2xl border border-border bg-background/60">
            <p className="text-sm text-muted-foreground">Add your first transaction to see analytics.</p>
          </div>
        )}
      </div>
    </Card>
  );
}
