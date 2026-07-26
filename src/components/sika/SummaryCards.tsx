import { useMemo } from "react";
import { Card } from "@/components/ui/card";
import { TrendingDown, TrendingUp, Wallet } from "lucide-react";
import { useTransactions } from "@/sika/useTransactions";
import { formatGhs } from "@/sika/format";

function MetricCard({ title, value, icon, tone }: { title: string; value: string; icon: React.ReactNode; tone: "income" | "cost" | "net" }) {
  return (
    <Card className={"rounded-3xl border-border p-4 shadow-soft " + (tone === "income" ? "bg-primary/10" : tone === "cost" ? "bg-destructive/10" : "bg-foreground text-background")}>
      <div className="flex items-start justify-between gap-3">
        <div>
          <p className={"text-xs font-semibold tracking-wide " + (tone === "net" ? "text-background/70" : "text-muted-foreground")}>{title}</p>
          <p className={"mt-2 text-3xl font-extrabold tracking-tight " + (tone === "net" ? "text-background" : "text-foreground")}>{value}</p>
        </div>
        <div className={"rounded-2xl border border-border p-2 shadow-soft " + (tone === "net" ? "bg-background/10 text-background" : "bg-background/70")}>{icon}</div>
      </div>
    </Card>
  );
}

export function SummaryCards() {
  const { totals } = useTransactions();
  const profitLabel = useMemo(() => totals.profit >= 0 ? "Net Profit" : "Net Loss", [totals.profit]);
  return (
    <div className="grid grid-cols-2 gap-3">
      <MetricCard tone="income" title="Sales" value={formatGhs(totals.sales)} icon={<TrendingUp />} />
      <MetricCard tone="cost" title="Costs" value={formatGhs(totals.costs)} icon={<TrendingDown />} />
      <div className="col-span-2"><MetricCard tone="net" title={profitLabel} value={formatGhs(totals.profit)} icon={<Wallet />} /></div>
    </div>
  );
}
