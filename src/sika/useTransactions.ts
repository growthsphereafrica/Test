import { useCallback, useEffect, useMemo, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import type { Transaction, TransactionType, TxCategory } from "@/sika/types";

export function useTransactions() {
  const [txs, setTxs] = useState<Transaction[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchTxs = useCallback(async () => {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) { setTxs([]); setLoading(false); return; }

    const { data, error } = await supabase
      .from("transactions")
      .select("*")
      .eq("user_id", user.id)
      .order("created_at", { ascending: false });

    if (!error && data) {
      setTxs(
        data.map((r: any) => ({
          id: r.id,
          type: r.type as TransactionType,
          amount: Number(r.amount),
          description: r.description,
          category: r.category as TxCategory,
          createdAt: r.created_at,
          source: r.source as "voice" | "manual" | undefined,
          rawText: r.raw_text ?? undefined,
        }))
      );
    }
    setLoading(false);
  }, []);

  useEffect(() => { fetchTxs(); }, [fetchTxs]);

  // Realtime subscription
  useEffect(() => {
    const channel = supabase
      .channel(`transactions_changes_${Math.random().toString(36).slice(2)}`)
      .on("postgres_changes", { event: "*", schema: "public", table: "transactions" }, () => {
        fetchTxs();
      })
      .subscribe();

    return () => { supabase.removeChannel(channel); };
  }, [fetchTxs]);

  const add = useCallback(
    async (input: Omit<Transaction, "id" | "createdAt"> & { createdAt?: string }) => {
      const { data: { user } } = await supabase.auth.getUser();
      if (!user) return null;

      const { data, error } = await supabase
        .from("transactions")
        .insert({
          user_id: user.id,
          type: input.type,
          amount: input.amount,
          description: input.description,
          category: input.category,
          source: input.source ?? "manual",
          raw_text: input.rawText ?? null,
          created_at: input.createdAt ?? new Date().toISOString(),
        })
        .select()
        .single();

      if (error) { console.error("Insert tx error:", error); return null; }
      await fetchTxs();
      return data;
    },
    [fetchTxs],
  );

  const remove = useCallback(
    async (id: string) => {
      await supabase.from("transactions").delete().eq("id", id);
      await fetchTxs();
    },
    [fetchTxs],
  );

  const clear = useCallback(async () => {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return;
    await supabase.from("transactions").delete().eq("user_id", user.id);
    await fetchTxs();
  }, [fetchTxs]);

  const totals = useMemo(() => {
    const sales = txs.filter((t) => t.type === "sale").reduce((sum, t) => sum + (Number.isFinite(t.amount) ? t.amount : 0), 0);
    const costs = txs.filter((t) => t.type === "cost").reduce((sum, t) => sum + (Number.isFinite(t.amount) ? t.amount : 0), 0);
    return { sales, costs, profit: sales - costs };
  }, [txs]);

  const byCategory = useMemo(() => {
    const agg = new Map<TxCategory, number>();
    for (const t of txs) {
      const prev = agg.get(t.category) ?? 0;
      agg.set(t.category, prev + t.amount);
    }
    return Array.from(agg.entries()).map(([name, value]) => ({ name, value }));
  }, [txs]);

  return { txs, add, remove, clear, totals, byCategory, loading };
}
