import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { ArrowDownRight, ArrowUpRight, Trash2 } from "lucide-react";
import type { Transaction } from "@/sika/types";
import { formatGhs, formatTime } from "@/sika/format";
import { cn } from "@/lib/utils";
import { labels } from "@/sika/labels";

export function TransactionRow({ tx, onDelete }: { tx: Transaction; onDelete?: (id: string) => void }) {
  const isSale = tx.type === "sale";
  return (
    <Card className="rounded-3xl border-border bg-card/80 p-4 shadow-soft backdrop-blur">
      <div className="flex items-start gap-3">
        <div className={cn("mt-0.5 flex h-10 w-10 items-center justify-center rounded-2xl border border-border bg-background/70 shadow-soft")} aria-hidden>
          {isSale ? <ArrowUpRight className="h-5 w-5" /> : <ArrowDownRight className="h-5 w-5" />}
        </div>
        <div className="min-w-0 flex-1">
          <div className="flex items-start justify-between gap-2">
            <div className="min-w-0"><p className="truncate text-sm font-semibold">{tx.description || "(no description)"}</p><p className="mt-1 text-xs text-muted-foreground">{formatTime(tx.createdAt)}</p></div>
            <p className="shrink-0 font-serif text-lg font-semibold">{formatGhs(tx.amount)}</p>
          </div>
          <div className="mt-3 flex flex-wrap items-center gap-2">
            <Badge variant="secondary" className="rounded-xl">{tx.category}</Badge>
            <Badge variant="outline" className="rounded-xl">{isSale ? "Sale" : "Cost"}</Badge>
            {tx.source && <Badge variant="outline" className="rounded-xl">{tx.source}</Badge>}
            {onDelete && <Button type="button" size="icon" variant="ghost" onClick={() => onDelete(tx.id)} className="ml-auto rounded-xl" aria-label={labels.cta.delete}><Trash2 /></Button>}
          </div>
        </div>
      </div>
    </Card>
  );
}
