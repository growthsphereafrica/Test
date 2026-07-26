import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import AppShell from "@/components/sika/AppShell";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { useTransactions } from "@/sika/useTransactions";
import { loadLocalProfile } from "@/sika/useLocalProfile";
import { formatGhs, formatTime } from "@/sika/format";
import { Share2, MessageCircle, Download, Image } from "lucide-react";
import { useToast } from "@/hooks/use-toast";

import { useRegisterPageActions } from "@/sika/usePageActions";
import type { Transaction } from "@/sika/types";
import html2canvas from "html2canvas";

function groupByDate(txs: Transaction[]) {
  const groups = new Map<string, Transaction[]>();
  for (const tx of txs) {
    const day = new Date(tx.createdAt).toLocaleDateString("en-GH", {
      year: "numeric",
      month: "short",
      day: "numeric",
    });
    const arr = groups.get(day) ?? [];
    arr.push(tx);
    groups.set(day, arr);
  }
  return groups;
}

export default function Receipt() {
  const { txs } = useTransactions();
  const { toast } = useToast();
  
  const profile = loadLocalProfile();
  const receiptRef = useRef<HTMLDivElement>(null);
  const [sharing, setSharing] = useState(false);

  const sales = useMemo(() => txs.filter((t) => t.type === "sale"), [txs]);
  const grouped = useMemo(() => groupByDate(sales), [sales]);
  const totalSales = useMemo(() => sales.reduce((s, t) => s + t.amount, 0), [sales]);

  const todaySales = useMemo(() => {
    const today = new Date().toDateString();
    return sales.filter((t) => new Date(t.createdAt).toDateString() === today);
  }, [sales]);

  // Narration handled by RouteSoundPrompter

  const captureReceiptImage = useCallback(async (): Promise<Blob | null> => {
    if (!receiptRef.current) return null;
    try {
      const canvas = await html2canvas(receiptRef.current, {
        backgroundColor: "#ffffff",
        scale: 2,
        useCORS: true,
        logging: false,
      });
      return new Promise((resolve) => canvas.toBlob((blob) => resolve(blob), "image/png"));
    } catch {
      return null;
    }
  }, []);

  const shareReceiptImage = useCallback(async () => {
    if (todaySales.length === 0) {
      toast({ title: "Hwee nni hɔ", description: "Twerɛ wo nneɛma wotɔn ansa. / No sales to share yet." });
      return;
    }
    setSharing(true);
    try {
      const blob = await captureReceiptImage();
      if (!blob) throw new Error("Could not capture");

      if (navigator.share && navigator.canShare) {
        const file = new File([blob], "receipt.png", { type: "image/png" });
        const shareData = { files: [file], title: "Business Padi Receipt" };
        if (navigator.canShare(shareData)) {
          await navigator.share(shareData);
          setSharing(false);
          return;
        }
      }

      // Fallback: download the image
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = `receipt-${new Date().toISOString().slice(0, 10)}.png`;
      a.click();
      URL.revokeObjectURL(url);
      toast({ title: "Ayi adi! / Downloaded!", description: "Risit picture ayi adi. Kyɛ wɔ WhatsApp. / Receipt image saved. Share on WhatsApp." });
    } catch (e: any) {
      if (e.name !== "AbortError") {
        toast({ title: "Asɛm bi aba / Error", description: "Ɛntumi anyɛ picture. / Could not create image." });
      }
    } finally {
      setSharing(false);
    }
  }, [todaySales, captureReceiptImage, toast]);

  const downloadReceiptImage = useCallback(async () => {
    if (todaySales.length === 0) {
      toast({ title: "Hwee nni hɔ", description: "Twerɛ wo nneɛma wotɔn ansa. / No sales yet." });
      return;
    }
    setSharing(true);
    try {
      const blob = await captureReceiptImage();
      if (!blob) throw new Error("fail");
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = `receipt-${new Date().toISOString().slice(0, 10)}.png`;
      a.click();
      URL.revokeObjectURL(url);
      toast({ title: "Ayi adi! / Saved!", description: "Risit picture ayi adi. / Receipt image downloaded." });
    } catch {
      toast({ title: "Asɛm bi aba / Error", description: "Ɛntumi anyɛ picture. / Could not create image." });
    } finally {
      setSharing(false);
    }
  }, [todaySales, captureReceiptImage, toast]);

  useRegisterPageActions([
    { key: "1", label: "Kyɛ picture wɔ WhatsApp", action: shareReceiptImage },
    { key: "2", label: "Save picture", action: downloadReceiptImage },
  ], [shareReceiptImage, downloadReceiptImage]);

  return (
    <AppShell>
      <header className="text-center">
        <div className="flex items-center justify-center gap-2">
          <NumberBadge n="5" highlight />
          <h1 className="text-2xl font-black tracking-tight">RISIT / RECEIPT</h1>
        </div>
        <p className="mt-2 text-xs font-semibold tracking-[0.35em] text-muted-foreground">
          RISIT A ƐBA HO ARA / AUTO RECEIPT
        </p>
      </header>

      <section className="mt-6 space-y-4">
        {/* Share as image buttons */}
        <Card className="rounded-3xl border-border p-5 shadow-soft">
          <div className="flex items-center justify-between">
            <div>
              <div className="text-sm font-extrabold tracking-wide">Ɛnnɛ / Today</div>
              <div className="mt-1 text-2xl font-black text-primary">{formatGhs(todaySales.reduce((s, t) => s + t.amount, 0))}</div>
              <div className="text-xs text-muted-foreground">{todaySales.length} adwuma / sale{todaySales.length !== 1 ? "s" : ""}</div>
            </div>
          </div>

          <div className="mt-4 grid grid-cols-2 gap-2">
            <Button
              onClick={shareReceiptImage}
              disabled={sharing}
              className="h-12 rounded-2xl text-sm font-extrabold tracking-wide"
            >
              <NumberBadge n="1" highlight size="sm" />
              <Image className="mx-1 h-4 w-4" />
              {sharing ? "..." : "Kyɛ / Share"}
            </Button>
            <Button
              variant="secondary"
              onClick={downloadReceiptImage}
              disabled={sharing}
              className="h-12 rounded-2xl text-sm font-extrabold tracking-wide"
            >
              <NumberBadge n="2" size="sm" />
              <Download className="mx-1 h-4 w-4" />
              {sharing ? "..." : "Save / Download"}
            </Button>
          </div>
        </Card>

        {/* Receipt card — this gets captured as image */}
        <div
          ref={receiptRef}
          className="overflow-hidden rounded-3xl border border-border bg-white shadow-soft"
          style={{ padding: "28px 24px" }}
        >
          <div className="text-center">
            <div className="text-xl font-black tracking-tight text-gray-900">🧾 Business Padi</div>
            <div className="mt-1 text-xs font-medium text-gray-500">
              {new Date().toLocaleDateString("en-GH", { weekday: "long", year: "numeric", month: "long", day: "numeric" })}
            </div>
            {profile?.phone && <div className="mt-0.5 text-xs text-gray-500">📞 {profile.phone}</div>}
            {profile?.momo && <div className="text-xs text-gray-500">💰 MoMo: {profile.momo}</div>}
          </div>

          <div className="my-4 border-t-2 border-dashed border-gray-300" />

          {todaySales.length > 0 ? (
            <div className="space-y-3">
              {todaySales.map((s) => (
                <div key={s.id} className="flex items-start justify-between gap-3 text-sm">
                  <span className="font-semibold text-gray-800" style={{ wordBreak: "break-word" }}>
                    {s.description || s.category}
                  </span>
                  <span className="shrink-0 font-extrabold text-gray-900">{formatGhs(s.amount)}</span>
                </div>
              ))}
              <div className="border-t-2 border-dashed border-gray-300 pt-3">
                <div className="flex items-center justify-between text-base font-black">
                  <span className="text-gray-900">BOƆ NYINAA / TOTAL</span>
                  <span className="text-green-600">{formatGhs(todaySales.reduce((s, t) => s + t.amount, 0))}</span>
                </div>
              </div>
            </div>
          ) : (
            <div className="py-6 text-center text-sm text-gray-400">
              Hwee nni hɔ seesei. Twerɛ wo nneɛma wotɔn ansa.
              <br />
              No sales today yet. Record a sale first.
            </div>
          )}

          <div className="mt-4 text-center text-[10px] font-medium text-gray-400">Powered by Business Padi 🟢</div>
        </div>



        {/* All sales history grouped */}
        {Array.from(grouped.entries()).length > 0 && (
          <Card className="rounded-3xl border-border p-5 shadow-soft">
            <div className="mb-3 text-sm font-extrabold tracking-wide">Nyinaa / All Receipts</div>
            <div className="space-y-4">
              {Array.from(grouped.entries()).map(([day, dayTxs]) => (
                <div key={day}>
                  <div className="mb-1 text-xs font-bold text-muted-foreground">{day}</div>
                  <div className="space-y-1">
                    {dayTxs.map((t) => (
                      <div key={t.id} className="flex items-center justify-between text-sm">
                        <div className="min-w-0">
                          <span className="truncate font-semibold">{t.description || t.category}</span>
                          <span className="ml-2 text-[10px] text-muted-foreground">{formatTime(t.createdAt)}</span>
                        </div>
                        <span className="shrink-0 font-extrabold">{formatGhs(t.amount)}</span>
                      </div>
                    ))}
                  </div>
                </div>
              ))}
            </div>
          </Card>
        )}

        {/* Total summary */}
        <Card className="rounded-3xl border-primary/20 bg-primary/5 p-5 shadow-soft">
          <div className="flex items-center justify-between">
            <div className="text-sm font-extrabold">Tɔn Nyinaa / Total Sales</div>
            <div className="text-xl font-black text-primary">{formatGhs(totalSales)}</div>
          </div>
        </Card>

        <div className="grid gap-3">
          <a
            href="/"
            className="flex h-14 w-full items-center justify-center gap-2 rounded-2xl border border-border bg-secondary text-base font-extrabold tracking-wide text-secondary-foreground shadow-soft"
          >
            <NumberBadge n="0" size="sm" />
            SAN KƆ AKYI / GO BACK
          </a>
        </div>
      </section>
    </AppShell>
  );
}
