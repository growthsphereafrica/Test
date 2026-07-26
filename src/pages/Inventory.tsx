import { useCallback, useEffect, useMemo, useState } from "react";
import { useLocation } from "react-router-dom";
import AppShell from "@/components/sika/AppShell";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { labels } from "@/sika/labels";
import { useInventory } from "@/sika/useInventory";
import { formatGhs } from "@/sika/format";

import { useRegisterPageActions } from "@/sika/usePageActions";
import { GuidedVoiceSheet } from "@/components/sika/GuidedVoiceSheet";
import { Search, Plus, Minus, Mic } from "lucide-react";
import {
  Drawer,
  DrawerContent,
  DrawerHeader,
  DrawerTitle,
} from "@/components/ui/drawer";

type Mode = "in" | "out";

function StockDot({ qty }: { qty: number }) {
  const color =
    qty > 20 ? "bg-green-500" : qty > 5 ? "bg-yellow-500" : "bg-red-500";
  return <span className={`inline-block h-2.5 w-2.5 rounded-full ${color}`} />;
}

function AddStockDialog({
  open,
  onOpenChange,
  onSubmit,
  list,
}: {
  open: boolean;
  onOpenChange: (v: boolean) => void;
  onSubmit: (data: { name: string; costPerUnit?: number; qty: number; mode: Mode }) => void;
  list: { id: string; name: string; qty: number; costPerUnit?: number }[];
}) {
  const [mode, setMode] = useState<Mode>("in");
  const [name, setName] = useState("");
  const [cost, setCost] = useState("");
  const [qty, setQty] = useState(1);

  const handleSubmit = () => {
    if (!name.trim() || qty <= 0) return;
    onSubmit({
      name: name.trim(),
      costPerUnit: cost.trim() ? Number(cost) : undefined,
      qty,
      mode,
    });
    setName("");
    setCost("");
    setQty(1);
    onOpenChange(false);
  };

  return (
    <Drawer open={open} onOpenChange={onOpenChange}>
      <DrawerContent className="px-3 pb-3">
        <DrawerHeader className="px-0 py-1">
          <DrawerTitle className="text-sm font-extrabold tracking-tight">
            {mode === "in" ? "Fa gu so / Add Stock" : "Yi fi mu / Remove Stock"}
          </DrawerTitle>
        </DrawerHeader>

        <div className="grid grid-cols-2 gap-1.5">
          <Button
            type="button"
            variant={mode === "in" ? "default" : "secondary"}
            className="h-8 rounded-xl text-xs"
            onClick={() => setMode("in")}
          >
            <Plus className="mr-1 h-3 w-3" /> Add
          </Button>
          <Button
            type="button"
            variant={mode === "out" ? "default" : "secondary"}
            className="h-8 rounded-xl text-xs"
            onClick={() => setMode("out")}
          >
            <Minus className="mr-1 h-3 w-3" /> Remove
          </Button>
        </div>

        <div className="space-y-2 mt-2">
          <div>
            <label className="text-[10px] font-extrabold tracking-[0.15em] text-muted-foreground">
              NNEƐMA / ITEM
            </label>
            <Input
              list="dlg-items"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="e.g. Rice 50kg"
              className="mt-0.5 h-9 rounded-xl text-sm font-semibold"
            />
            <datalist id="dlg-items">
              {list.map((i) => (
                <option key={i.id} value={i.name} />
              ))}
            </datalist>
          </div>

          <div className="grid grid-cols-2 gap-2">
            <div>
              <label className="text-[10px] font-extrabold tracking-[0.15em] text-muted-foreground">
                BOƆ / PRICE
              </label>
              <Input
                inputMode="decimal"
                value={cost}
                onChange={(e) => setCost(e.target.value)}
                placeholder="GHS"
                className="mt-0.5 h-9 rounded-xl text-sm font-semibold"
              />
            </div>
            <div>
              <label className="text-[10px] font-extrabold tracking-[0.15em] text-muted-foreground">
                DODOƆ / QTY
              </label>
              <div className="mt-0.5 flex items-center gap-1">
                <Button
                  type="button"
                  variant="secondary"
                  size="icon"
                  className="h-9 w-9 rounded-xl shrink-0"
                  onClick={() => setQty(Math.max(1, qty - 1))}
                >
                  −
                </Button>
                <Input
                  inputMode="numeric"
                  value={String(qty)}
                  onChange={(e) => {
                    const n = Number(e.target.value.replace(/[^0-9]/g, ""));
                    setQty(Number.isFinite(n) && n > 0 ? n : 1);
                  }}
                  className="h-9 rounded-xl text-center text-sm font-extrabold flex-1 min-w-0"
                />
                <Button
                  type="button"
                  variant="secondary"
                  size="icon"
                  className="h-9 w-9 rounded-xl shrink-0"
                  onClick={() => setQty(qty + 1)}
                >
                  +
                </Button>
              </div>
            </div>
          </div>
        </div>

        <Button
          type="button"
          className="mt-2.5 h-9 w-full rounded-xl text-sm font-extrabold"
          onClick={handleSubmit}
          disabled={!name.trim() || qty <= 0}
        >
          {labels.cta.save}
        </Button>
      </DrawerContent>
    </Drawer>
  );
}

export default function Inventory() {
  const location = useLocation();
  const { list, totals, upsertItem, addMove } = useInventory();
  

  const [search, setSearch] = useState("");
  const [addOpen, setAddOpen] = useState(false);
  const [voiceOpen, setVoiceOpen] = useState(false);

  const filtered = useMemo(() => {
    if (!search.trim()) return list;
    const q = search.toLowerCase();
    return list.filter((i) => i.name.toLowerCase().includes(q));
  }, [list, search]);

  // Narration handled by RouteSoundPrompter

  // Prefill from navigation state
  useEffect(() => {
    const s: any = (location as any).state;
    const prefill = s?.prefill;
    if (!prefill) return;
    setAddOpen(true);
    window.history.replaceState({}, "");
  }, [location]);

  const openAdd = useCallback(() => setAddOpen(true), []);
  const openVoice = useCallback(() => setVoiceOpen(true), []);

  useRegisterPageActions(
    [
      { key: "1", label: "Fa gu so / Add stock", action: openAdd },
      { key: "2", label: "Kasa stock / Voice stock", action: openVoice },
    ],
    [openAdd, openVoice]
  );

  const submitStock = async (data: {
    name: string;
    costPerUnit?: number;
    qty: number;
    mode: Mode;
  }) => {
    const created = await upsertItem({
      name: data.name,
      unit: "pcs",
      costPerUnit: data.costPerUnit,
    });
    if (!created) return;
    const delta = data.mode === "in" ? data.qty : -data.qty;
    await addMove({ itemId: created.id, qtyDelta: delta });
  };

  return (
    <AppShell>
      {/* Header */}
      <header className="flex items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <NumberBadge n="2" highlight />
          <h1 className="text-lg font-semibold tracking-tight">{labels.inventory.title}</h1>
        </div>
        <div className="flex gap-1.5">
          <Button
            variant="outline"
            size="icon"
            className="h-9 w-9 rounded-xl"
            onClick={openVoice}
          >
            <Mic className="h-4 w-4" />
          </Button>
          <Button
            size="icon"
            className="h-9 w-9 rounded-xl"
            onClick={openAdd}
          >
            <Plus className="h-4 w-4" />
          </Button>
        </div>
      </header>

      {/* Search */}
      <div className="relative mt-3">
        <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
        <Input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Search inventory..."
          className="h-10 rounded-2xl pl-9 text-sm"
        />
      </div>

      {/* Table */}
      <div className="mt-3 overflow-hidden rounded-2xl border border-border bg-card shadow-soft">
        {/* Table header */}
        <div className="grid grid-cols-[1fr_auto_auto_auto_auto] items-center gap-x-2 border-b border-border bg-muted/40 px-3 py-2 text-[10px] font-extrabold tracking-[0.15em] text-muted-foreground">
          <span>ITEM</span>
          <span className="w-12 text-right">STK</span>
          <span className="w-14 text-right">COST</span>
          <span className="w-16 text-right">TOTAL</span>
          <span className="w-4" />
        </div>

        {filtered.length === 0 ? (
          <div className="px-4 py-6 text-center text-sm text-muted-foreground">
            {list.length === 0
              ? labels.inventory.noneYet
              : "No results found."}
          </div>
        ) : (
          <div className="max-h-[45vh] overflow-y-auto">
            {filtered.map((i) => (
              <div
                key={i.id}
                className="grid grid-cols-[1fr_auto_auto_auto_auto] items-center gap-x-2 border-b border-border/50 px-3 py-2.5 last:border-b-0"
              >
                <span className="truncate text-sm font-bold">{i.name}</span>
                <span className="w-12 text-right text-sm font-semibold tabular-nums">
                  {i.qty}
                </span>
                <span className="w-14 text-right text-xs font-semibold tabular-nums text-muted-foreground">
                  {i.costPerUnit != null ? formatGhs(i.costPerUnit) : "—"}
                </span>
                <span className="w-16 text-right text-sm font-extrabold tabular-nums">
                  {formatGhs(i.value)}
                </span>
                <span className="w-4 flex justify-center">
                  <StockDot qty={i.qty} />
                </span>
              </div>
            ))}
          </div>
        )}

        {/* Total row */}
        <div className="grid grid-cols-[1fr_auto] items-center gap-x-2 border-t border-border bg-muted/40 px-3 py-2.5">
          <span className="text-xs font-extrabold tracking-wide">
            💰 Total Inventory Value
          </span>
          <span className="text-base font-extrabold tabular-nums">
            {formatGhs(totals.totalValue)}
          </span>
        </div>
      </div>

      {/* Action buttons */}
      <div className="mt-3 grid grid-cols-2 gap-2">
        <Button
          variant="outline"
          className="h-10 rounded-2xl text-xs"
          onClick={openAdd}
        >
          <NumberBadge n="1" size="sm" />
          <span className="ml-1.5">Fa gu so / Add</span>
        </Button>
        <Button
          variant="outline"
          className="h-10 rounded-2xl text-xs"
          onClick={openVoice}
        >
          <NumberBadge n="2" size="sm" />
          <span className="ml-1.5">Kasa / Voice</span>
        </Button>
      </div>

      {/* Dialogs */}
      <AddStockDialog
        open={addOpen}
        onOpenChange={setAddOpen}
        onSubmit={submitStock}
        list={list}
      />

      <GuidedVoiceSheet
        mode="stock"
        open={voiceOpen}
        onOpenChange={setVoiceOpen}
        onComplete={(r) => {
          if (!r.itemName || !r.qty) return;
          submitStock({
            name: r.itemName,
            costPerUnit: r.costPerUnit,
            qty: r.qty,
            mode: "in",
          });
        }}
      />
    </AppShell>
  );
}
