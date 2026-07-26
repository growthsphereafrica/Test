import { useCallback, useEffect, useMemo, useState } from "react";
import { z } from "zod";
import { useNavigate } from "react-router-dom";

import AppShell from "@/components/sika/AppShell";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { labels } from "@/sika/labels";
import { useRegisterPageActions } from "@/sika/usePageActions";
import { useSound } from "@/sika/sound";
import { useTransactions } from "@/sika/useTransactions";
import { useToast } from "@/hooks/use-toast";
import { parseTransactionFromText } from "@/sika/parseTransactionFromText";

const requestSchema = z
  .string()
  .trim()
  .min(1, { message: "Type something / Kyerɛw biribi" })
  .max(500, { message: "Too long (max 500 chars) / Ɛware (500 chars max)" });

type Intent = "sale" | "cost" | "stock";

function setIntentPrefix(current: string, next: Intent) {
  const trimmed = current.trimStart();
  const rest = trimmed.replace(/^(sale|cost|stock)\b\s*/i, "");
  return `${next} ${rest}`.replace(/\s+/g, " ");
}

function normalize(text: string) {
  return text
    .toLowerCase()
    .normalize("NFKD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

function detectIntent(text: string): Intent {
  const t = normalize(text);
  if (t.match(/\b(stock|inventory|gu so|fa gu so|nneema|nneɛma)\b/)) return "stock";
  if (t.match(/\b(cost|expense|ka|tua ka|ka ho)\b/)) return "cost";
  if (t.match(/\b(sale|sell|ton|tɔn|tɔn sika)\b/)) return "sale";
  return "sale";
}

function parseStockTyped(text: string) {
  const raw = text.trim();
  const cleaned = raw.replace(/\s+/g, " ");

  const qtyMatch = cleaned.match(/\b(\d{1,6})\b/);
  const qty = qtyMatch ? Math.max(1, Number(qtyMatch[1])) : 1;

  const costMatch = cleaned.match(/\b(cost|price|boɔ|boo)\s*(\d+(?:\.\d+)?)\b/i);
  const costPerUnit = costMatch ? Number(costMatch[2]) : undefined;

  const unitMatch = cleaned.match(/\b(pcs?|bags?|crates?|kg|kilo|litre|liter|ltr|box|boxes|pack|packs)\b/i);
  const unit = unitMatch ? unitMatch[0].toLowerCase() : "pcs";

  let name = cleaned
    .replace(/\b(stock|inventory|add|remove|in|out|gu so|fa gu so)\b/gi, " ")
    .replace(/\b(cost|price|boɔ|boo)\b/gi, " ")
    .replace(/\b\d+(?:\.\d+)?\b/g, " ")
    .replace(/\b(pcs?|bags?|crates?|kg|kilo|litre|liter|ltr|box|boxes|pack|packs)\b/gi, " ")
    .replace(/\s+/g, " ")
    .trim();

  if (!name) name = cleaned.trim();
  return { name, qty, unit, costPerUnit };
}

export default function TypeRequest() {
  const navigate = useNavigate();
  const [text, setText] = useState("");
  const { enabled, speak } = useSound();
  const { add } = useTransactions();
  const { toast } = useToast();

  const validation = useMemo(() => requestSchema.safeParse(text), [text]);
  const intent = useMemo(() => detectIntent(text), [text]);
  const parsed = useMemo(
    () => validation.success ? parseTransactionFromText({ text: validation.data, type: intent === "stock" ? "sale" : intent }) : null,
    [validation, intent]
  );

  const handleConfirm = useCallback(() => {
    if (!validation.success) return;
    const cleaned = validation.data;
    const nextIntent = detectIntent(cleaned);

    if (nextIntent === "stock") {
      const p = parseStockTyped(cleaned);
      navigate("/inventory", {
        state: {
          prefill: {
            mode: "in" as const,
            name: p.name,
            qty: p.qty,
            unit: p.unit,
            costPerUnit: p.costPerUnit,
          },
        },
      });
      return;
    }

    // Save transaction directly
    const p = parseTransactionFromText({ text: cleaned, type: nextIntent });
    add({ type: nextIntent, amount: p.amount, description: p.description, category: p.category, source: "manual", rawText: p.rawText });
    toast({ title: "✓ Saved", description: nextIntent === "sale" ? "Sale saved." : "Cost saved." });
    setText("");
  }, [validation, add, toast, navigate]);

  const setSale = useCallback(() => setText((t) => setIntentPrefix(t, "sale")), []);
  const setCost = useCallback(() => setText((t) => setIntentPrefix(t, "cost")), []);
  const setStock = useCallback(() => setText((t) => setIntentPrefix(t, "stock")), []);

  useRegisterPageActions([
    { key: "1", label: "Tɔn / Sales", action: setSale },
    { key: "2", label: "Ka / Cost", action: setCost },
    { key: "3", label: "Adeɛ / Stock", action: setStock },
  ], [setSale, setCost, setStock]);

  useEffect(() => {
    if (!enabled) return;
    speak("Kyerɛw wo asɛm. Mia 1: Tɔn. Mia 2: Ka. Mia 3: Adeɛ. Mia 0: Kɔ Akyi.");
  }, [enabled]);

  return (
    <AppShell>
      <header className="flex items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Kyerɛw / Type</h1>
        </div>
        <div className="text-xs font-semibold tracking-widest text-muted-foreground">TYPE</div>
      </header>

      <section className="mt-4 space-y-4">
        <Card className="rounded-3xl border-border bg-card p-4 shadow-soft">
          <div className="text-sm font-semibold">Type what you want to do (Sales, Cost, or Stock).</div>
          <div className="mt-1 text-sm text-muted-foreground">Kyerɛw wo asɛm (Twi/English). Yɛbɛhyɛ mu na wo asi so.</div>

          <div className="mt-3">
            <textarea
              value={text}
              onChange={(e) => setText(e.target.value)}
              maxLength={500}
              aria-label="Type request"
              placeholder="sale 50 rice • cost 20 transport • stock rice 5 pcs cost 12"
              className="min-h-28 w-full rounded-2xl border border-input bg-background p-3 text-base font-semibold outline-none ring-offset-background placeholder:text-muted-foreground focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2"
              inputMode="text"
            />
            {!validation.success && text.length > 0 && (
              <p className="mt-2 text-sm font-semibold text-destructive">{validation.error.issues[0]?.message}</p>
            )}
            <p className="mt-2 text-xs font-semibold tracking-wide text-muted-foreground">
              Detected: <span className="font-extrabold">{intent.toUpperCase()}</span>
            </p>
          </div>

          {parsed && validation.success && (
            <div className="mt-3 rounded-2xl border border-border bg-muted/40 p-3">
              <div className="text-[10px] font-extrabold tracking-[0.22em] text-muted-foreground">PREVIEW</div>
              <div className="mt-2 grid grid-cols-2 gap-2 text-sm">
                <div><span className="text-xs text-muted-foreground">Amount:</span> <span className="font-extrabold">{parsed.amount}</span></div>
                <div><span className="text-xs text-muted-foreground">Category:</span> <span className="font-extrabold">{parsed.category}</span></div>
                <div className="col-span-2"><span className="text-xs text-muted-foreground">Desc:</span> <span className="font-semibold">{parsed.description}</span></div>
              </div>
            </div>
          )}
        </Card>

        <div className="grid grid-cols-3 gap-2">
          <Button type="button" variant={intent === "sale" ? "default" : "secondary"} className="h-12 rounded-2xl" onClick={setSale}>
            <NumberBadge n="1" size="sm" highlight={intent === "sale"} />
            <span className="ml-1">Nneɛma Wotɔn</span>
          </Button>
          <Button type="button" variant={intent === "cost" ? "default" : "secondary"} className="h-12 rounded-2xl" onClick={setCost}>
            <NumberBadge n="2" size="sm" highlight={intent === "cost"} />
            <span className="ml-1">Ka Wobo</span>
          </Button>
          <Button type="button" variant={intent === "stock" ? "default" : "secondary"} className="h-12 rounded-2xl" onClick={setStock}>
            <NumberBadge n="3" size="sm" highlight={intent === "stock"} />
            <span className="ml-1">Nneɛma</span>
          </Button>
        </div>

        <div className="grid grid-cols-2 gap-2">
          <Button type="button" variant="secondary" className="h-12 rounded-2xl" onClick={() => setText("")}>Clear</Button>
          <Button type="button" className="h-12 rounded-2xl" onClick={handleConfirm} disabled={!validation.success}>Confirm / Save</Button>
        </div>

        <a href="/" className="flex w-full items-center justify-center gap-2 rounded-full border border-border bg-card/60 px-6 py-4 text-sm font-semibold tracking-widest text-primary shadow-soft">
          <NumberBadge n="0" size="sm" />
          {labels.cta.goBack}
        </a>
      </section>
    </AppShell>
  );
}
