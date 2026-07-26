import { useMemo } from "react";
import { useTransactions } from "@/sika/useTransactions";
import { TransactionRow } from "@/components/sika/TransactionRow";
import { Card } from "@/components/ui/card";
import { TrendingUp, TrendingDown, Wallet } from "lucide-react";
import { formatGhs } from "@/sika/format";
import type { Transaction } from "@/sika/types";

function isWithin24Hours(createdAt: string) {
  const txTime = new Date(createdAt).getTime();
  const now = Date.now();
  return now - txTime < 24 * 60 * 60 * 1000;
}

function Section({ title, subtitle, txs, onDelete }: { title: string; subtitle: string; txs: Transaction[]; onDelete: (id: string) => void }) {
  if (!txs.length) return null;
  return (
    <div className="space-y-2">
      <div>
        <h3 className="text-sm font-semibold tracking-tight">{title}</h3>
        <p className="text-xs text-muted-foreground">{subtitle}</p>
      </div>
      <div className="space-y-2">
        {txs.map((tx) => (
          <TransactionRow key={tx.id} tx={tx} onDelete={onDelete} />
        ))}
      </div>
    </div>
  );
}

export function DailyTransactions() {
  const { txs, remove } = useTransactions();

  const dailySales = useMemo(
    () => txs.filter((t) => t.type === "sale" && isWithin24Hours(t.createdAt)),
    [txs]
  );

  const dailyCosts = useMemo(
    () => txs.filter((t) => t.type === "cost" && isWithin24Hours(t.createdAt)),
    [txs]
  );

  const dailyTotals = useMemo(() => {
    const sales = dailySales.reduce((s, t) => s + t.amount, 0);
    const costs = dailyCosts.reduce((s, t) => s + t.amount, 0);
    return { sales, costs, profit: sales - costs };
  }, [dailySales, dailyCosts]);

  if (!dailySales.length && !dailyCosts.length) return null;

  return (
    <section className="space-y-4">
      <div>
        <h2 className="text-sm font-semibold tracking-tight">Ɛnnɛ Adetɔn / Today's Transactions</h2>
        <p className="text-xs text-muted-foreground">Last 24 hours — delete mistakes before they expire</p>
      </div>

      <div className="grid grid-cols-3 gap-2">
        <Card className="rounded-2xl border-border bg-primary/10 p-3 shadow-soft">
          <p className="text-[10px] font-semibold tracking-wide text-muted-foreground">Sales</p>
          <p className="mt-1 text-lg font-extrabold tracking-tight text-foreground">{formatGhs(dailyTotals.sales)}</p>
        </Card>
        <Card className="rounded-2xl border-border bg-destructive/10 p-3 shadow-soft">
          <p className="text-[10px] font-semibold tracking-wide text-muted-foreground">Costs</p>
          <p className="mt-1 text-lg font-extrabold tracking-tight text-foreground">{formatGhs(dailyTotals.costs)}</p>
        </Card>
        <Card className={`rounded-2xl border-border p-3 shadow-soft ${dailyTotals.profit >= 0 ? "bg-primary/10" : "bg-destructive/10"}`}>
          <p className="text-[10px] font-semibold tracking-wide text-muted-foreground">{dailyTotals.profit >= 0 ? "Profit" : "Loss"}</p>
          <p className="mt-1 text-lg font-extrabold tracking-tight text-foreground">{formatGhs(dailyTotals.profit)}</p>
        </Card>
      </div>

      <Section
        title="Nneɛma wotɔn / Sales"
        subtitle={`${dailySales.length} entr${dailySales.length === 1 ? "y" : "ies"}`}
        txs={dailySales}
        onDelete={remove}
      />
      <Section
        title="Ka wobo / Costs"
        subtitle={`${dailyCosts.length} entr${dailyCosts.length === 1 ? "y" : "ies"}`}
        txs={dailyCosts}
        onDelete={remove}
      />
    </section>
  );
}
