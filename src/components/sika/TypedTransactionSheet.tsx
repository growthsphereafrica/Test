import { useEffect, useMemo, useState } from "react";
import { z } from "zod";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Sheet, SheetContent, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { useToast } from "@/hooks/use-toast";
import { useTransactions } from "@/sika/useTransactions";
import type { TransactionType } from "@/sika/types";
import { parseTransactionFromText } from "@/sika/parseTransactionFromText";
import { labels } from "@/sika/labels";

const typedSchema = z.string().trim().min(1, { message: "Type something" }).max(500, { message: "Too long (max 500 chars)" });

export function TypedTransactionSheet({ open, onOpenChange, title, type, initialText }: { open: boolean; onOpenChange: (v: boolean) => void; title: string; type: TransactionType; initialText: string }) {
  const { toast } = useToast();
  const { add } = useTransactions();
  const [text, setText] = useState(initialText);
  useEffect(() => { if (open) setText(initialText); }, [open, initialText]);
  const validation = useMemo(() => typedSchema.safeParse(text), [text]);
  const parsed = useMemo(() => parseTransactionFromText({ text: validation.success ? validation.data : "", type }), [type, validation]);

  return (
    <Sheet open={open} onOpenChange={onOpenChange}>
      <SheetContent side="bottom" className="rounded-t-3xl !left-1/2 !right-auto w-[min(28rem,calc(100vw-1.5rem))] -translate-x-1/2">
        <SheetHeader><SheetTitle>{title}</SheetTitle></SheetHeader>
        <div className="mt-6 space-y-4">
          <div>
            <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">TYPE REQUEST</div>
            <textarea value={text} onChange={(e) => setText(e.target.value)} placeholder={type === "sale" ? "e.g. sale 50 rice" : "e.g. cost 20 transport"} className="mt-2 min-h-24 w-full rounded-2xl border border-border bg-background p-3 text-base font-semibold outline-none" maxLength={500} />
            {!validation.success && <p className="mt-2 text-sm font-semibold text-destructive">{validation.error.issues[0]?.message}</p>}
          </div>
          <Card className="rounded-3xl border-border p-4 shadow-soft">
            <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">PREVIEW</div>
            <div className="mt-3 grid grid-cols-2 gap-3 text-sm">
              <div><div className="text-xs font-semibold text-muted-foreground">{labels.preview.amount}</div><div className="mt-1 text-base font-extrabold">{parsed.amount}</div></div>
              <div><div className="text-xs font-semibold text-muted-foreground">{labels.preview.category}</div><div className="mt-1 text-base font-extrabold">{parsed.category}</div></div>
              <div className="col-span-2"><div className="text-xs font-semibold text-muted-foreground">{labels.preview.description}</div><div className="mt-1 text-base font-semibold">{parsed.description}</div></div>
            </div>
          </Card>
          <Button type="button" className="h-12 w-full rounded-2xl" disabled={!validation.success} onClick={() => {
            if (!validation.success) return;
            const p = parseTransactionFromText({ text: validation.data, type });
            add({ type, amount: p.amount, description: p.description, category: p.category, source: "manual", rawText: p.rawText });
            toast({ title: "Saved", description: type === "sale" ? "Saved sale." : "Saved cost." });
            onOpenChange(false);
          }}>{labels.cta.save}</Button>
          <Button type="button" variant="secondary" className="h-12 w-full rounded-2xl" onClick={() => setText("")}>{labels.cta.clear}</Button>
        </div>
      </SheetContent>
    </Sheet>
  );
}
