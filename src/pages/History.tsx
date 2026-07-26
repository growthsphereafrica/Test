import AppShell from "@/components/sika/AppShell";
import { TransactionsList } from "@/components/sika/TransactionsList";
import { Button } from "@/components/ui/button";
import { useTransactions } from "@/sika/useTransactions";
import { useToast } from "@/hooks/use-toast";
import { labels } from "@/sika/labels";

export default function History() {
  const { clear, txs } = useTransactions();
  const { toast } = useToast();

  return (
    <AppShell>
      <header className="flex items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Nsɛm a Atwam</h1>
        </div>
        <div className="text-xs font-semibold tracking-widest text-muted-foreground">HISTORY</div>
      </header>

      <section className="mt-6 space-y-4">
        {txs.length ? (
          <>
            <div className="flex items-center justify-between">
              <div className="text-xs font-semibold tracking-widest text-muted-foreground">
                {txs.length} ENTRIES
              </div>
              <Button
                type="button"
                variant="outline"
                className="rounded-full"
                onClick={() => {
                  clear();
                  toast({ title: "Cleared", description: "All local entries removed." });
                }}
              >
                {labels.cta.clear}
              </Button>
            </div>
            <TransactionsList />
          </>
        ) : (
          <div className="rounded-3xl border border-dashed border-border bg-card p-6 text-center shadow-soft">
            <p className="text-sm text-muted-foreground">No transactions recorded yet.</p>
            <p className="mt-2 text-sm text-muted-foreground">Start by recording a voice note.</p>
          </div>
        )}

        <a
          href="/"
          className="block w-full rounded-full border border-border bg-primary/10 px-6 py-4 text-center text-sm font-semibold tracking-widest text-primary shadow-soft"
        >
          {labels.cta.goBack}
        </a>
      </section>
    </AppShell>
  );
}
