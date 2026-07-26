import { useMemo } from "react";
import { useTransactions } from "@/sika/useTransactions";
import { TransactionRow } from "@/components/sika/TransactionRow";
import { Button } from "@/components/ui/button";
import { labels } from "@/sika/labels";

export function TransactionsList({ limit }: { limit?: number }) {
  const { txs, remove } = useTransactions();
  const list = useMemo(() => (limit ? txs.slice(0, limit) : txs), [txs, limit]);

  return (
    <section aria-label="Transactions" className="space-y-3">
      <div className="flex items-end justify-between">
        <div><h2 className="text-sm font-semibold tracking-tight">Recent</h2><p className="text-xs text-muted-foreground">Your latest entries</p></div>
        <Button asChild variant="outline" className="rounded-full"><a href="/history">{labels.cta.seeAll}</a></Button>
      </div>
      {list.length ? (
        <div className="space-y-3">{list.map((tx) => <TransactionRow key={tx.id} tx={tx} onDelete={limit ? undefined : remove} />)}</div>
      ) : (
        <div className="rounded-3xl border border-border bg-card/70 p-5 text-sm text-muted-foreground shadow-soft">No transactions yet.</div>
      )}
    </section>
  );
}
