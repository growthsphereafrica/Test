import { useEffect, useMemo, useState } from "react";
import { Link, Navigate } from "react-router-dom";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/sika/useAuth";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Download, ArrowLeft, Loader2 } from "lucide-react";
import { toast } from "sonner";

type Row = {
  id: string;
  user_id: string;
  type: string;
  amount: number;
  category: string | null;
  description: string | null;
  source: string | null;
  raw_text: string | null;
  created_at: string;
  phone?: string | null;
  user_code?: string | null;
};

type StockRow = {
  id: string;
  user_id: string;
  item_name: string;
  unit: string;
  qty_delta: number;
  created_at: string;
  phone?: string | null;
  user_code?: string | null;
};

type BalanceRow = {
  user_id: string;
  phone: string | null;
  user_code: string | null;
  item_name: string;
  unit: string;
  on_hand: number;
};

export default function AdminExport() {
  const { user, loading: authLoading } = useAuth();
  const [isAdmin, setIsAdmin] = useState<boolean | null>(null);
  const [rows, setRows] = useState<Row[]>([]);
  const [stockRows, setStockRows] = useState<StockRow[]>([]);
  const [balances, setBalances] = useState<BalanceRow[]>([]);
  const [loading, setLoading] = useState(true);
  const [downloading, setDownloading] = useState<"csv" | "xlsx" | null>(null);

  useEffect(() => {
    if (!user) return;
    (async () => {
      const { data } = await supabase
        .from("user_roles")
        .select("role")
        .eq("user_id", user.id)
        .eq("role", "admin")
        .maybeSingle();
      setIsAdmin(!!data);
    })();
  }, [user]);

  useEffect(() => {
    if (!isAdmin) return;
    (async () => {
      setLoading(true);
      const { data: txs, error } = await supabase
        .from("transactions")
        .select("*")
        .order("created_at", { ascending: false });
      if (error) {
        toast.error("Failed to load transactions");
        setLoading(false);
        return;
      }
      const userIds = Array.from(new Set((txs ?? []).map((t) => t.user_id)));
      const { data: profiles } = await supabase
        .from("profiles")
        .select("user_id, phone, user_code")
        .in("user_id", userIds.length ? userIds : ["00000000-0000-0000-0000-000000000000"]);
      const phoneMap = new Map((profiles ?? []).map((p: any) => [p.user_id, p.phone]));
      const codeMap = new Map((profiles ?? []).map((p: any) => [p.user_id, p.user_code]));
      setRows(
        (txs ?? []).map((t: any) => ({
          ...t,
          amount: Number(t.amount),
          phone: phoneMap.get(t.user_id) ?? null,
          user_code: codeMap.get(t.user_id) ?? null,
        })),
      );

      // Stock moves joined with inventory item names
      const { data: moves } = await supabase
        .from("stock_moves")
        .select("id, user_id, item_id, qty_delta, created_at, inventory_items(name, unit)")
        .order("created_at", { ascending: false });
      setStockRows(
        (moves ?? []).map((m: any) => ({
          id: m.id,
          user_id: m.user_id,
          item_name: m.inventory_items?.name ?? "—",
          unit: m.inventory_items?.unit ?? "",
          qty_delta: Number(m.qty_delta),
          created_at: m.created_at,
          phone: phoneMap.get(m.user_id) ?? null,
          user_code: codeMap.get(m.user_id) ?? null,
        })),
      );

      // Compute on-hand balance per (user, item) by summing qty_delta across ALL moves
      const balMap = new Map<string, BalanceRow>();
      for (const m of (moves ?? []) as any[]) {
        const key = `${m.user_id}::${m.item_id}`;
        const existing = balMap.get(key);
        if (existing) {
          existing.on_hand += Number(m.qty_delta);
        } else {
          balMap.set(key, {
            user_id: m.user_id,
            phone: phoneMap.get(m.user_id) ?? null,
            user_code: codeMap.get(m.user_id) ?? null,
            item_name: m.inventory_items?.name ?? "—",
            unit: m.inventory_items?.unit ?? "",
            on_hand: Number(m.qty_delta),
          });
        }
      }
      // Also include items with zero movement (so admin sees full catalogue)
      const { data: items } = await supabase
        .from("inventory_items")
        .select("id, user_id, name, unit");
      for (const it of (items ?? []) as any[]) {
        const key = `${it.user_id}::${it.id}`;
        if (!balMap.has(key)) {
          balMap.set(key, {
            user_id: it.user_id,
            phone: phoneMap.get(it.user_id) ?? null,
            user_code: codeMap.get(it.user_id) ?? null,
            item_name: it.name,
            unit: it.unit,
            on_hand: 0,
          });
        }
      }
      setBalances(
        Array.from(balMap.values()).sort((a, b) =>
          (a.phone ?? "").localeCompare(b.phone ?? "") || a.item_name.localeCompare(b.item_name),
        ),
      );
      setLoading(false);
    })();
  }, [isAdmin]);

  const totals = useMemo(() => {
    const sales = rows.filter((r) => r.type === "sale").reduce((s, r) => s + r.amount, 0);
    const costs = rows.filter((r) => r.type === "cost").reduce((s, r) => s + r.amount, 0);
    return { sales, costs, count: rows.length, users: new Set(rows.map((r) => r.user_id)).size };
  }, [rows]);

  function toCsv(): string {
    const headers = ["id", "user_code", "phone", "type", "amount", "category", "description", "source", "raw_text", "created_at"];
    const esc = (v: any) => {
      const s = v == null ? "" : String(v);
      return /[",\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
    };
    const lines = [headers.join(",")];
    for (const r of rows) {
      lines.push(headers.map((h) => esc((r as any)[h])).join(","));
    }
    return lines.join("\n");
  }

  function downloadBlob(blob: Blob, name: string) {
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = name;
    a.click();
    URL.revokeObjectURL(url);
  }

  async function handleCsv() {
    setDownloading("csv");
    try {
      const csv = toCsv();
      downloadBlob(new Blob([csv], { type: "text/csv;charset=utf-8" }), `transactions-${new Date().toISOString().slice(0, 10)}.csv`);
    } finally {
      setDownloading(null);
    }
  }

  async function handleXlsx() {
    setDownloading("xlsx");
    try {
      const XLSX = await import("xlsx");
      const wb = XLSX.utils.book_new();
      XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(rows), "Transactions");
      XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(stockRows), "Stock");
      XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(balances), "Inventory balances");
      XLSX.writeFile(wb, `sika-export-${new Date().toISOString().slice(0, 10)}.xlsx`);
    } catch (e) {
      toast.error("Excel export failed");
    } finally {
      setDownloading(null);
    }
  }

  if (authLoading) return <div className="p-8 text-center">Loading…</div>;
  if (!user) return <Navigate to="/login" replace />;
  if (isAdmin === null) return <div className="p-8 text-center">Checking access…</div>;
  if (!isAdmin) {
    return (
      <div className="p-8 max-w-md mx-auto text-center space-y-4">
        <h1 className="text-2xl font-bold">Access denied</h1>
        <p className="text-muted-foreground">This page is for admins only.</p>
        <Button asChild variant="outline"><Link to="/"><ArrowLeft className="mr-2 h-4 w-4" />Back</Link></Button>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-background p-4 md:p-8 max-w-6xl mx-auto space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <Button asChild variant="ghost" size="sm" className="mb-2">
            <Link to="/"><ArrowLeft className="mr-2 h-4 w-4" />Back</Link>
          </Button>
          <h1 className="text-2xl md:text-3xl font-bold">Admin · Export Transactions</h1>
          <p className="text-sm text-muted-foreground">All users · live data</p>
        </div>
        <div className="flex gap-2">
          <Button onClick={handleCsv} disabled={!!downloading || !rows.length} variant="outline">
            {downloading === "csv" ? <Loader2 className="h-4 w-4 animate-spin" /> : <Download className="h-4 w-4" />}
            CSV
          </Button>
          <Button onClick={handleXlsx} disabled={!!downloading || !rows.length}>
            {downloading === "xlsx" ? <Loader2 className="h-4 w-4 animate-spin" /> : <Download className="h-4 w-4" />}
            Excel
          </Button>
        </div>
      </div>

      <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
        <Card className="p-4"><div className="text-xs text-muted-foreground">Rows</div><div className="text-xl font-bold">{totals.count}</div></Card>
        <Card className="p-4"><div className="text-xs text-muted-foreground">Users</div><div className="text-xl font-bold">{totals.users}</div></Card>
        <Card className="p-4"><div className="text-xs text-muted-foreground">Sales</div><div className="text-xl font-bold">₵{totals.sales.toFixed(2)}</div></Card>
        <Card className="p-4"><div className="text-xs text-muted-foreground">Costs</div><div className="text-xl font-bold">₵{totals.costs.toFixed(2)}</div></Card>
      </div>

      <Card className="overflow-hidden">
        {loading ? (
          <div className="p-8 text-center text-muted-foreground"><Loader2 className="h-5 w-5 animate-spin inline mr-2" />Loading…</div>
        ) : rows.length === 0 ? (
          <div className="p-8 text-center text-muted-foreground">No transactions yet.</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead className="bg-muted">
                <tr className="text-left">
                  <th className="p-2">Date</th>
                  <th className="p-2">User Code</th>
                  <th className="p-2">Phone</th>
                  <th className="p-2">Type</th>
                  <th className="p-2 text-right">Amount</th>
                  <th className="p-2">Category</th>
                  <th className="p-2">Description</th>
                  <th className="p-2">Source</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((r) => (
                  <tr key={r.id} className="border-t">
                    <td className="p-2 whitespace-nowrap">{new Date(r.created_at).toLocaleString()}</td>
                    <td className="p-2 font-mono">{r.user_code ?? "—"}</td>
                    <td className="p-2">{r.phone ?? "—"}</td>
                    <td className="p-2 capitalize">{r.type}</td>
                    <td className="p-2 text-right">₵{r.amount.toFixed(2)}</td>
                    <td className="p-2">{r.category ?? "—"}</td>
                    <td className="p-2">{r.description ?? "—"}</td>
                    <td className="p-2">{r.source ?? "—"}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      <div>
        <h2 className="text-lg font-semibold mb-2">Stock movements</h2>
        <Card className="overflow-hidden">
          {stockRows.length === 0 ? (
            <div className="p-8 text-center text-muted-foreground">No stock movements yet.</div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead className="bg-muted">
                  <tr className="text-left">
                    <th className="p-2">Date</th>
                    <th className="p-2">User Code</th>
                    <th className="p-2">Phone</th>
                    <th className="p-2">Item</th>
                    <th className="p-2 text-right">Qty change</th>
                    <th className="p-2">Unit</th>
                  </tr>
                </thead>
                <tbody>
                  {stockRows.map((s) => (
                    <tr key={s.id} className="border-t">
                      <td className="p-2 whitespace-nowrap">{new Date(s.created_at).toLocaleString()}</td>
                      <td className="p-2 font-mono">{s.user_code ?? "—"}</td>
                      <td className="p-2">{s.phone ?? "—"}</td>
                      <td className="p-2">{s.item_name}</td>
                      <td className={`p-2 text-right font-medium ${s.qty_delta < 0 ? "text-destructive" : ""}`}>
                        {s.qty_delta > 0 ? "+" : ""}{s.qty_delta}
                      </td>
                      <td className="p-2">{s.unit}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </Card>
      </div>

      <div>
        <h2 className="text-lg font-semibold mb-2">Inventory balances</h2>
        <p className="text-xs text-muted-foreground mb-2">On-hand quantity per item per user (sum of all stock movements).</p>
        <Card className="overflow-hidden">
          {balances.length === 0 ? (
            <div className="p-8 text-center text-muted-foreground">No inventory yet.</div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead className="bg-muted">
                  <tr className="text-left">
                    <th className="p-2">User Code</th>
                    <th className="p-2">Phone</th>
                    <th className="p-2">Item</th>
                    <th className="p-2 text-right">On hand</th>
                    <th className="p-2">Unit</th>
                  </tr>
                </thead>
                <tbody>
                  {balances.map((b, i) => (
                    <tr key={`${b.user_id}-${b.item_name}-${i}`} className="border-t">
                      <td className="p-2 font-mono">{b.user_code ?? "—"}</td>
                      <td className="p-2">{b.phone ?? "—"}</td>
                      <td className="p-2">{b.item_name}</td>
                      <td className={`p-2 text-right font-medium ${b.on_hand < 0 ? "text-destructive" : ""}`}>
                        {b.on_hand}
                      </td>
                      <td className="p-2">{b.unit}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </Card>
      </div>
    </div>
  );
}
