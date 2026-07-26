import { useCallback, useEffect, useMemo } from "react";
import { useNavigate } from "react-router-dom";
import AppShell from "@/components/sika/AppShell";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { TrendingDown, TrendingUp, Wallet, ChevronLeft, ChevronRight, Shield } from "lucide-react";
import { useTransactions } from "@/sika/useTransactions";
import { useInventory } from "@/sika/useInventory";
import { useDateFilter, type DateFilterPeriod } from "@/sika/useDateFilter";
import { formatGhs } from "@/sika/format";
import { labels } from "@/sika/labels";

import {
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";

import { useRegisterPageActions } from "@/sika/usePageActions";
import { useSubscription } from "@/sika/useSubscription";
import { usePension } from "@/sika/usePension";
import { DailyTransactions } from "@/components/sika/DailyTransactions";

export default function Dashboard() {
  const { txs } = useTransactions();
  const { totals: stockTotals } = useInventory();
  const navigate = useNavigate();
  
  const { isPaid } = useSubscription();
  const { totalContributed, monthCount, monthlyAmount, ensureCurrentMonth } = usePension();
  const {
    filtered,
    period,
    setPeriod,
    selectedDate,
    periodLabel,
    canGoBack,
    canGoForward,
    goBack,
    goForward,
  } = useDateFilter(txs);

  const totals = useMemo(() => {
    const sales = filtered
      .filter((t) => t.type === "sale")
      .reduce((sum, t) => sum + t.amount, 0);
    const txCosts = filtered
      .filter((t) => t.type === "cost")
      .reduce((sum, t) => sum + t.amount, 0);
    const costs = txCosts + stockTotals.totalValue;
    return { sales, costs, profit: sales - costs };
  }, [filtered, stockTotals.totalValue]);

  const profitTwi = totals.profit >= 0 ? "Mfasoɔ" : "Asɛeɛ";
  const profitEn = totals.profit >= 0 ? "Net Profit" : "Net Loss";

  // Auto-accumulate pension for paid users
  useEffect(() => {
    if (isPaid) ensureCurrentMonth();
  }, [isPaid, ensureCurrentMonth]);

  // Narration handled by RouteSoundPrompter

  const setMonth = useCallback(() => setPeriod("month"), [setPeriod]);
  const setYear = useCallback(() => setPeriod("year"), [setPeriod]);
  const setAll = useCallback(() => setPeriod("all"), [setPeriod]);

  // Register page-local actions
  useRegisterPageActions([
    { key: "1", label: "Bosome/Month", action: setMonth },
    { key: "2", label: "Afe/Year", action: setYear },
    { key: "3", label: "Nyinaa/All Time", action: setAll },
  ], [setMonth, setYear, setAll]);

  const yearSeries = useMemo(() => {
    if (period !== "year") return [];
    const year = selectedDate.getFullYear();
    const months = Array.from({ length: 12 }, (_, i) => i);
    const monthLabel = (m: number) =>
      new Date(year, m, 1).toLocaleDateString("en-GH", { month: "short" });

    return months.map((m) => {
      const monthTxs = txs.filter((t) => {
        const d = new Date(t.createdAt);
        return d.getFullYear() === year && d.getMonth() === m;
      });
      const sales = monthTxs.filter((t) => t.type === "sale").reduce((sum, t) => sum + t.amount, 0);
      const costs = monthTxs.filter((t) => t.type === "cost").reduce((sum, t) => sum + t.amount, 0);
      return { month: monthLabel(m), sales, costs, profit: sales - costs };
    });
  }, [period, selectedDate, txs]);

  return (
    <AppShell>
      <header className="flex items-end justify-between gap-4">
        <div className="flex items-center gap-2">
          <NumberBadge n="1" highlight />
          <h1 className="text-xl font-semibold tracking-tight">Adwuma Ho Nsɛm / Dashboard</h1>
        </div>
        <div className="text-xs font-semibold tracking-widest text-muted-foreground">AMANNEƐ / REPORT</div>
      </header>

      <div className="mt-4 flex items-center justify-between gap-2">
        <div className="flex gap-2">
          {([
            { p: "month" as DateFilterPeriod, label: "Bosome / Month", n: "1" },
            { p: "year" as DateFilterPeriod, label: "Afe / Year", n: "2" },
            { p: "all" as DateFilterPeriod, label: "Nyinaa / All", n: "3" },
          ]).map(({ p, label, n }) => (
            <Button
              key={p}
              type="button"
              variant={period === p ? "default" : "outline"}
              size="sm"
              className="rounded-full text-xs"
              onClick={() => setPeriod(p)}
            >
              <NumberBadge n={n} size="sm" highlight={period === p} />
              <span className="ml-1">{label}</span>
            </Button>
          ))}
        </div>
        {period !== "all" && (
          <div className="flex items-center gap-1">
            <Button type="button" variant="ghost" size="icon" className="h-8 w-8 rounded-full" onClick={goBack} disabled={!canGoBack}>
              <ChevronLeft className="h-4 w-4" />
            </Button>
            <Button type="button" variant="ghost" size="icon" className="h-8 w-8 rounded-full" onClick={goForward} disabled={!canGoForward}>
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        )}
      </div>

      <div className="mt-3 text-center">
        <p className="text-sm font-semibold text-muted-foreground">{periodLabel}</p>
      </div>

      <section className="mt-4 space-y-4">
        <div className="grid grid-cols-2 gap-3">
          <Card className="rounded-3xl border-border bg-primary/10 p-4 shadow-soft">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-xs font-semibold tracking-wide text-muted-foreground">Nneɛma wotɔn / Sales</p>
                <p className="mt-2 text-3xl font-extrabold tracking-tight text-foreground">{formatGhs(totals.sales)}</p>
              </div>
              <div className="rounded-2xl border border-border bg-background/70 p-2 shadow-soft"><TrendingUp className="h-5 w-5" /></div>
            </div>
          </Card>

          <Card className="rounded-3xl border-border bg-destructive/10 p-4 shadow-soft">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-xs font-semibold tracking-wide text-muted-foreground">Ka wobo / Costs</p>
                <p className="mt-2 text-3xl font-extrabold tracking-tight text-foreground">{formatGhs(totals.costs)}</p>
              </div>
              <div className="rounded-2xl border border-border bg-background/70 p-2 shadow-soft"><TrendingDown className="h-5 w-5" /></div>
            </div>
          </Card>

          <div className="col-span-2">
            <Card className="rounded-3xl border-border bg-foreground p-4 text-background shadow-soft">
              <div className="flex items-start justify-between gap-3">
                <div>
                  <p className="text-xs font-semibold tracking-wide text-background/70">{profitTwi} / {profitEn}</p>
                  <p className="mt-2 text-3xl font-extrabold tracking-tight text-background">{formatGhs(totals.profit)}</p>
                </div>
                <div className="rounded-2xl border border-border bg-background/10 p-2 text-background shadow-soft"><Wallet className="h-5 w-5" /></div>
              </div>
            </Card>
          </div>

          <div className="col-span-2">
              <Card className="rounded-3xl border-border bg-primary/10 p-4 shadow-soft">
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <p className="text-xs font-semibold tracking-wide text-muted-foreground">Pension ne Insurance / Pension & Insurance</p>
                    <p className="mt-2 text-3xl font-extrabold tracking-tight text-foreground">{formatGhs(totalContributed)}</p>
                    <p className="mt-1 text-xs font-semibold text-muted-foreground">
                      GHS {monthlyAmount}/bosome · Abosome {monthCount} / GHS {monthlyAmount}/month · {monthCount} months
                    </p>
                    <p className="mt-0.5 text-xs text-muted-foreground">
                      Afe yi / This year: GHS {Math.min(monthCount, 12) * monthlyAmount} · Bosome yi / This month: GHS {monthCount > 0 ? monthlyAmount : 0}
                    </p>
                  </div>
                  <div className="rounded-2xl border border-border bg-background/70 p-2 shadow-soft"><Shield className="h-5 w-5" /></div>
                </div>
              </Card>
            </div>
        </div>
      </section>

      <div className="mt-6">
        <DailyTransactions />
      </div>

      <div className="mt-6">
        <a href="/" className="flex w-full items-center justify-center gap-2 rounded-full border border-border bg-card/60 px-6 py-4 text-sm font-semibold tracking-widest text-primary shadow-soft">
          <NumberBadge n="0" size="sm" />
          {labels.cta.goBack}
        </a>
      </div>
    </AppShell>
  );
}
