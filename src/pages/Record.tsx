import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Mic, Keyboard } from "lucide-react";
import { useLocation, useNavigate, useParams } from "react-router-dom";
import AppShell from "@/components/sika/AppShell";
import { Card } from "@/components/ui/card";
import { NumberBadge } from "@/components/sika/NumberBadge";
import marketBanner from "@/assets/market-fabrics-phone.png";
import type { TransactionType } from "@/sika/types";
import { GuidedVoiceSheet } from "@/components/sika/GuidedVoiceSheet";
import { useTransactions } from "@/sika/useTransactions";
import { useInventory } from "@/sika/useInventory";
import { useToast } from "@/hooks/use-toast";
import { TypedTransactionSheet } from "@/components/sika/TypedTransactionSheet";
import { useRegisterPageActions } from "@/sika/usePageActions";

export default function Record() {
  const params = useParams();
  const location = useLocation();
  const navigate = useNavigate();
  const [type, setType] = useState<TransactionType>("sale");
  const kasaBtnRef = useRef<HTMLButtonElement | null>(null);
  const [voiceOpen, setVoiceOpen] = useState(false);
  const [typedOpen, setTypedOpen] = useState(false);
  const [typedText, setTypedText] = useState<string>("");
  const { add } = useTransactions();
  const { upsertItem, addMove, list: inventoryList } = useInventory();
  const { toast } = useToast();

  const openVoice = useCallback(() => { setVoiceOpen(true); }, []);
  const openTyped = useCallback(() => { setTypedText(""); setTypedOpen(true); }, []);

  // Register page-local actions: 1=Voice, 2=Typed
  useRegisterPageActions([
    { key: "1", label: "Kasa/Voice", action: openVoice },
    { key: "2", label: "Kyerɛw/Type", action: openTyped },
  ], [openVoice, openTyped]);

  // Narration handled by RouteSoundPrompter

  useEffect(() => {
    const p = params.type;
    if (p === "sale" || p === "cost") setType(p);
  }, [params.type]);

  useEffect(() => {
    const s: any = (location as any).state;
    if (typeof s?.typedText !== "string") return;
    setTypedText(s.typedText);
    setTypedOpen(true);
    navigate(location.pathname, { replace: true, state: null });
  }, [location.pathname, location, navigate]);

  useEffect(() => {
    const onShortcut = (e: Event) => {
      const ce = e as CustomEvent<string>;
      if (ce.detail === "sale-kasa" && type === "sale") kasaBtnRef.current?.click();
      if (ce.detail === "cost-kasa" && type === "cost") kasaBtnRef.current?.click();
    };

    window.addEventListener("sika:shortcut", onShortcut as EventListener);
    return () => window.removeEventListener("sika:shortcut", onShortcut as EventListener);
  }, [type]);

  const typeLabel = type === "sale" ? "Twerɛ nneɛma a woatɔn/Sales" : "Twerɛ ka a wobo/Cost";
  const kasaNum = type === "sale" ? "7" : "8";
  const kasaCta = type === "sale" ? "KASA na twerɛ nneɛma a woatɔn" : "KASA na twerɛ ka a wobo";

  return (
    <AppShell>
      <GuidedVoiceSheet
        mode={type === "sale" ? "sale" : "cost"}
        open={voiceOpen}
        onOpenChange={setVoiceOpen}
        onComplete={(r) => {
          if (type === "sale") {
            if (!r.qty || !r.itemName) return;
            const unitPrice = r.costPerUnit ?? 0;
            const amount = r.amount ?? r.qty * unitPrice;
            add({
              type: "sale",
              amount,
              description: `${r.itemName} × ${r.qty}`,
              category: "Inventory",
              source: "voice",
              rawText: `${r.itemName} ${r.qty}`,
            });
            // Decrement stock if matched inventory
            if (r.itemId) {
              addMove({ itemId: r.itemId, qtyDelta: -r.qty });
            }
            toast({ title: "✓ Sale saved", description: `GHS ${amount.toFixed(2)} — ${r.itemName}` });
          } else {
            if (!r.amount) return;
            add({
              type: "cost",
              amount: r.amount,
              description: r.description ?? "",
              category: "Other",
              source: "voice",
              rawText: `${r.description ?? ""} ${r.amount}`,
            });
            toast({ title: "✓ Cost saved", description: `GHS ${r.amount.toFixed(2)}` });
          }
        }}
      />

      <TypedTransactionSheet
        open={typedOpen}
        onOpenChange={setTypedOpen}
        type={type}
        title={type === "sale" ? "Kyerɛw Tɔn/Record Sales (Type)" : "Kyerɛw Ka/Record Cost (Type)"}
        initialText={typedText}
      />

      <header className="flex items-end justify-between gap-4">
        <div className="flex items-center gap-2">
          <NumberBadge n={type === "sale" ? "4" : "3"} highlight />
          <h1 className="text-xl font-semibold tracking-tight">{typeLabel}</h1>
        </div>
        <div className="text-xs font-semibold tracking-widest text-muted-foreground">KASA/RECORD</div>
      </header>

      <section className="mt-4 space-y-3">
        <div className="grid place-items-center pt-1">
          <div className="grid h-44 w-44 place-items-center rounded-full bg-primary/10">
            <div className="grid h-32 w-32 place-items-center rounded-full bg-background shadow-soft">
              <div className="text-primary" aria-hidden>
                <Mic className="h-12 w-12" />
              </div>
            </div>
          </div>

          <button
            ref={kasaBtnRef}
            type="button"
            onClick={openVoice}
            className="mt-4 flex w-full items-center justify-center gap-3 rounded-full bg-primary px-6 py-4 text-xl font-extrabold tracking-widest text-primary-foreground shadow-pop"
            aria-label={`${typeLabel} — ${kasaCta}`}
          >
            <NumberBadge n="1" highlight size="md" />
            <Mic className="h-6 w-6" aria-hidden />
            KASA / Voice
          </button>

          <button
            type="button"
            onClick={openTyped}
            className="mt-3 flex w-full items-center justify-center gap-3 rounded-full border border-border bg-card px-6 py-4 text-lg font-extrabold tracking-widest text-foreground shadow-soft"
            aria-label={`${typeLabel} — Kyerɛw/Type`}
          >
            <NumberBadge n="2" size="md" />
            <Keyboard className="h-6 w-6" aria-hidden />
            KYERƐW / Type
          </button>
        </div>

        <Card className="overflow-hidden rounded-3xl border-border bg-card shadow-soft">
          <div className="relative h-[22rem] w-full">
            <img
              src={marketBanner}
              alt="Market trader with colorful fabrics using a phone"
              loading="lazy"
              className="absolute inset-0 h-full w-full object-cover"
            />
            <div
              className="absolute inset-0"
              style={{
                background:
                  "linear-gradient(180deg, hsl(var(--card) / 0.0) 0%, hsl(var(--card) / 0.0) 55%, hsl(var(--card) / 0.85) 100%)",
              }}
              aria-hidden
            />
            <div className="absolute bottom-0 left-0 right-0 p-4">
              <div className="rounded-2xl border border-border bg-background/80 p-3 shadow-soft backdrop-blur">
                <div className="text-sm font-extrabold tracking-tight">{typeLabel}</div>
                <div className="mt-1 text-xs text-muted-foreground">
                  Mia 1: Kasa/Voice. Mia 2: Kyerɛw/Type. Mia 0: Kɔ Akyi/Back.
                </div>
              </div>
            </div>
          </div>
        </Card>
      </section>
    </AppShell>
  );
}
