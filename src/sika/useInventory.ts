import { useCallback, useEffect, useMemo, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import type { InventoryItem, StockMove } from "@/sika/inventoryTypes";

export function useInventory() {
  const [items, setItems] = useState<InventoryItem[]>([]);
  const [moves, setMoves] = useState<StockMove[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchAll = useCallback(async () => {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) { setItems([]); setMoves([]); setLoading(false); return; }

    const [itemsRes, movesRes] = await Promise.all([
      supabase.from("inventory_items").select("*").eq("user_id", user.id).order("created_at", { ascending: false }),
      supabase.from("stock_moves").select("*").eq("user_id", user.id).order("created_at", { ascending: false }),
    ]);

    if (itemsRes.data) {
      setItems(itemsRes.data.map((r: any) => ({
        id: r.id,
        name: r.name,
        unit: r.unit,
        costPerUnit: r.cost_per_unit != null ? Number(r.cost_per_unit) : undefined,
        createdAt: r.created_at,
      })));
    }

    if (movesRes.data) {
      setMoves(movesRes.data.map((r: any) => ({
        id: r.id,
        itemId: r.item_id,
        qtyDelta: Number(r.qty_delta),
        createdAt: r.created_at,
      })));
    }

    setLoading(false);
  }, []);

  useEffect(() => { fetchAll(); }, [fetchAll]);

  useEffect(() => {
    const ch = supabase
      .channel(`inventory_changes_${Math.random().toString(36).slice(2)}`)
      .on("postgres_changes", { event: "*", schema: "public", table: "inventory_items" }, () => fetchAll())
      .on("postgres_changes", { event: "*", schema: "public", table: "stock_moves" }, () => fetchAll())
      .subscribe();
    return () => { supabase.removeChannel(ch); };
  }, [fetchAll]);

  const upsertItem = useCallback(
    async (input: { name: string; unit?: string; costPerUnit?: number }) => {
      const { data: { user } } = await supabase.auth.getUser();
      if (!user) return null;

      const name = input.name.trim();
      if (!name) return null;
      const unit = (input.unit ?? "pcs").trim() || "pcs";

      // Check existing
      const existing = items.find((i) => i.name.toLowerCase() === name.toLowerCase());
      if (existing) {
        await supabase.from("inventory_items").update({
          unit,
          cost_per_unit: Number.isFinite(input.costPerUnit) ? input.costPerUnit : existing.costPerUnit ?? null,
        }).eq("id", existing.id);
        await fetchAll();
        return { ...existing, unit, costPerUnit: input.costPerUnit ?? existing.costPerUnit };
      }

      const { data, error } = await supabase.from("inventory_items").insert({
        user_id: user.id,
        name,
        unit,
        cost_per_unit: Number.isFinite(input.costPerUnit) ? input.costPerUnit : null,
      }).select().single();

      if (error) { console.error("Insert item error:", error); return null; }
      await fetchAll();
      return { id: data.id, name: data.name, unit: data.unit, costPerUnit: data.cost_per_unit != null ? Number(data.cost_per_unit) : undefined, createdAt: data.created_at };
    },
    [items, fetchAll],
  );

  const addMove = useCallback(async (input: { itemId: string; qtyDelta: number; createdAt?: string }) => {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return null;
    if (!input.itemId || !Number.isFinite(input.qtyDelta) || input.qtyDelta === 0) return null;

    const { error } = await supabase.from("stock_moves").insert({
      user_id: user.id,
      item_id: input.itemId,
      qty_delta: input.qtyDelta,
      created_at: input.createdAt ?? new Date().toISOString(),
    });

    if (error) { console.error("Insert move error:", error); return null; }
    await fetchAll();
    return true;
  }, [fetchAll]);

  const stockByItemId = useMemo(() => {
    const map = new Map<string, number>();
    for (const m of moves) {
      map.set(m.itemId, (map.get(m.itemId) ?? 0) + m.qtyDelta);
    }
    return map;
  }, [moves]);

  const list = useMemo(() => {
    return items.map((i) => {
      const qty = stockByItemId.get(i.id) ?? 0;
      const value = (i.costPerUnit ?? 0) * qty;
      return { ...i, qty, value };
    }).sort((a, b) => b.qty - a.qty);
  }, [items, stockByItemId]);

  const totals = useMemo(() => {
    const totalValue = list.reduce((sum, i) => sum + (Number.isFinite(i.value) ? i.value : 0), 0);
    const totalItems = list.length;
    return { totalValue, totalItems };
  }, [list]);

  return { items, moves, list, totals, upsertItem, addMove, loading };
}
