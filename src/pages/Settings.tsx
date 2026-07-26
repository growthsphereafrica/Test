import { useCallback, useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import AppShell from "@/components/sika/AppShell";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { Switch } from "@/components/ui/switch";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { useToast } from "@/hooks/use-toast";
import { labels } from "@/sika/labels";
import { useSound } from "@/sika/sound";
import { useRegisterPageActions } from "@/sika/usePageActions";
import { useAuth } from "@/sika/useAuth";
import { useSubscription } from "@/sika/useSubscription";
import { usePension } from "@/sika/usePension";
import { formatGhs } from "@/sika/format";
import { supabase } from "@/integrations/supabase/client";
import { Shield, Crown } from "lucide-react";

type Lang = "twi" | "en" | "both";
const LS_LANG_KEY = "sika_lang_pref";
function loadLang(): Lang {
  try { const v = localStorage.getItem(LS_LANG_KEY); if (v === "twi" || v === "en" || v === "both") return v; } catch {} return "both";
}
function saveLang(lang: Lang) { localStorage.setItem(LS_LANG_KEY, lang); }

export default function Settings() {
  const navigate = useNavigate();
  const { toast } = useToast();
  const { enabled, toggle } = useSound();
  const { user } = useAuth();
  const { sub, isPaid, trial, currentPrice, updatePlan, updateBillingCycle } = useSubscription();
  const { totalContributed, monthCount, monthlyAmount, ensureCurrentMonth } = usePension();

  const [phone, setPhone] = useState("");
  const [momo, setMomo] = useState("");
  const [lang, setLang] = useState<Lang>(loadLang);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user) return;
    supabase.from("profiles").select("phone, momo").eq("user_id", user.id).maybeSingle().then(({ data }) => {
      if (data) { setPhone(data.phone ?? ""); setMomo(data.momo ?? ""); }
      setLoading(false);
    });
  }, [user]);

  useEffect(() => {
    if (isPaid) ensureCurrentMonth();
  }, [isPaid, ensureCurrentMonth]);

  const handleSave = useCallback(async () => {
    if (!user) return;
    const { error } = await supabase.from("profiles").update({ phone: phone.trim(), momo: momo.trim() }).eq("user_id", user.id);
    if (error) { toast({ variant: "destructive", title: "Error", description: error.message }); return; }
    saveLang(lang);
    toast({ title: "✓ Asie / Saved", description: "Wo nhyehyɛeɛ no asie. / Settings saved." });
  }, [phone, momo, lang, toast, user]);

  const handleToggleSound = useCallback(() => toggle(), [toggle]);

  const handleUpgrade = useCallback(async () => {
    await updatePlan("paid");
    toast({ title: "✓ Wɔatua ka / Upgraded", description: "Wɔatua ka ma Pension ne Insurance. / Upgraded to Paid." });
  }, [updatePlan, toast]);

  const handleDowngrade = useCallback(async () => {
    await updatePlan("free");
    toast({ title: "✓ Wɔasakra / Downgraded", description: "Wɔasakra kɔ Free. / Downgraded to Free." });
  }, [updatePlan, toast]);

  useRegisterPageActions([
    { key: "1", label: "Sie / Save", action: handleSave },
    { key: "2", label: "Nne / Sound", action: handleToggleSound },
  ], [handleSave, handleToggleSound]);

  return (
    <AppShell>
      <header className="flex items-end justify-between gap-4">
        <div className="flex items-center gap-2">
          <NumberBadge n="⚙" highlight />
          <h1 className="text-xl font-semibold tracking-tight">Nhyehyɛeɛ / Settings</h1>
        </div>
        <div className="text-xs font-semibold tracking-widest text-muted-foreground">SETTINGS</div>
      </header>

      <section className="mt-5 space-y-4">
        {/* Subscription Card */}
        <Card className="rounded-3xl border-border bg-card p-5 shadow-soft">
          <div className="flex items-center gap-3">
            <div className={`rounded-2xl p-2.5 ${isPaid ? "bg-primary/15 text-primary" : "bg-muted text-muted-foreground"}`}>
              {isPaid ? <Crown className="h-6 w-6" /> : <Shield className="h-6 w-6" />}
            </div>
            <div className="flex-1">
              <h2 className="text-sm font-semibold tracking-tight">Tua Ka / Subscription</h2>
              <p className="mt-0.5 text-xs text-muted-foreground">
                {isPaid
                  ? "Wɔatua ka — Pension ne Insurance wɔ mu. / Paid — Pension & Insurance included."
                  : "Kwan a ɛyɛ kwa. / Free plan."}
              </p>
            </div>
          </div>

          {/* Trial info */}
          {!isPaid && trial && (
            <div className="mt-3 rounded-2xl border border-border bg-accent/10 p-3">
              <p className="text-xs font-semibold">
                {trial.isInTrial
                  ? `Nna ${trial.daysRemaining} ka wo trial. / ${trial.daysRemaining} days left in trial.`
                  : "Wo trial no awie! / Trial expired!"}
              </p>
            </div>
          )}

          {/* Billing cycle toggle */}
          <div className="mt-3">
            <p className="text-xs font-semibold text-muted-foreground mb-2">Bɛre a wɔtua ka / Billing cycle</p>
            <div className="grid grid-cols-2 gap-2">
              <Button
                type="button"
                variant={sub?.billing_cycle === "monthly" ? "default" : "secondary"}
                className="h-12 rounded-2xl flex-col"
                onClick={() => updateBillingCycle("monthly")}
              >
                <span className="text-sm font-extrabold">Bosome / Monthly</span>
                <span className="text-[10px] opacity-80">{formatGhs(sub?.price_monthly ?? 200)}</span>
              </Button>
              <Button
                type="button"
                variant={sub?.billing_cycle === "yearly" ? "default" : "secondary"}
                className="h-12 rounded-2xl flex-col"
                onClick={() => updateBillingCycle("yearly")}
              >
                <span className="text-sm font-extrabold">Afe / Yearly</span>
                <span className="text-[10px] opacity-80">{formatGhs(sub?.price_yearly ?? 2000)}</span>
              </Button>
            </div>
          </div>

          <div className="mt-3 flex items-center justify-between">
            <span className={`inline-block rounded-full px-3 py-1 text-xs font-extrabold tracking-wide ${isPaid ? "bg-primary/15 text-primary" : "bg-muted text-muted-foreground"}`}>
              {isPaid ? "PAID / WƆATUA KA" : "FREE / KWA"}
            </span>
            <Button type="button" variant={isPaid ? "secondary" : "default"} className="h-10 rounded-2xl text-sm font-extrabold" onClick={isPaid ? handleDowngrade : handleUpgrade}>
              {isPaid ? "Sakra kɔ Free / Downgrade" : "Tua ka / Upgrade"}
            </Button>
          </div>
        </Card>

        {/* Pension & Insurance — paid only */}
        {isPaid && (
          <Card className="rounded-3xl border-border bg-accent/20 p-5 shadow-soft">
            <h2 className="text-sm font-semibold tracking-tight">Pension ne Insurance / Pension & Insurance</h2>
            <p className="mt-1 text-xs text-muted-foreground">
              Sika a wɔde to Pension ne Insurance mu bosome biara: GHS {monthlyAmount}. / Monthly contribution: GHS {monthlyAmount}.
            </p>
            <div className="mt-3 grid grid-cols-2 gap-3">
              <div className="rounded-2xl border border-border bg-background/70 p-3 text-center">
                <p className="text-xs font-semibold text-muted-foreground">Sika Nyinaa / Total</p>
                <p className="mt-1 text-2xl font-extrabold tracking-tight text-foreground">{formatGhs(totalContributed)}</p>
              </div>
              <div className="rounded-2xl border border-border bg-background/70 p-3 text-center">
                <p className="text-xs font-semibold text-muted-foreground">Abosome / Months</p>
                <p className="mt-1 text-2xl font-extrabold tracking-tight text-foreground">{monthCount}</p>
              </div>
            </div>
          </Card>
        )}

        {/* Language */}
        <Card className="rounded-3xl border-border bg-card p-5 shadow-soft">
          <h2 className="text-sm font-semibold tracking-tight">Kasa / Language</h2>
          <p className="mt-1 text-xs text-muted-foreground">Paw kasa a wopɛ. / Choose your language preference.</p>
          <div className="mt-3 grid grid-cols-3 gap-2">
            {([
              { value: "twi" as Lang, label: "Twi" },
              { value: "en" as Lang, label: "English" },
              { value: "both" as Lang, label: "Twi + Eng" },
            ]).map((opt) => (
              <Button key={opt.value} type="button" variant={lang === opt.value ? "default" : "secondary"} className="h-11 rounded-2xl text-sm font-extrabold" onClick={() => setLang(opt.value)}>
                {opt.label}
              </Button>
            ))}
          </div>
        </Card>

        {/* Sound */}
        <Card className="rounded-3xl border-border bg-card p-5 shadow-soft">
          <div className="flex items-center justify-between">
            <div>
              <h2 className="text-sm font-semibold tracking-tight">Nne / Sound (KASA)</h2>
              <p className="mt-1 text-xs text-muted-foreground">Sɔ anaa dum voice narration. / Toggle voice prompts.</p>
            </div>
            <Switch checked={enabled} onCheckedChange={toggle} aria-label="Toggle sound" />
          </div>
        </Card>

        {/* Phone & MoMo */}
        <Card className="rounded-3xl border-border bg-card p-5 shadow-soft">
          <h2 className="text-sm font-semibold tracking-tight">Telefon ne MoMo / Phone & MoMo</h2>
          <p className="mt-1 text-xs text-muted-foreground">Sesa wo nɔma. / Update your numbers.</p>
          <div className="mt-3 space-y-3">
            <div>
              <label className="text-xs font-semibold tracking-wide text-muted-foreground">{labels.login.phone}</label>
              <Input value={phone} onChange={(e) => setPhone(e.target.value)} inputMode="tel" placeholder="024 000 0000" className="mt-1 rounded-2xl" />
            </div>
            <div>
              <label className="text-xs font-semibold tracking-wide text-muted-foreground">{labels.login.momo}</label>
              <Input value={momo} onChange={(e) => setMomo(e.target.value)} inputMode="tel" placeholder="024 000 0000" className="mt-1 rounded-2xl" />
            </div>
          </div>
        </Card>

        <Card className="rounded-3xl border-border bg-card p-5 shadow-soft">
          <h2 className="text-sm font-semibold tracking-tight">Email</h2>
          <p className="mt-1 text-xs text-muted-foreground">{user?.email ?? "—"}</p>
        </Card>

        <Button type="button" className="w-full rounded-2xl h-12" onClick={handleSave}>
          <NumberBadge n="1" size="sm" highlight />
          <span className="ml-2">SIE / SAVE</span>
        </Button>

        <a href="/" className="flex w-full items-center justify-center gap-2 rounded-full border border-border bg-card/60 px-6 py-4 text-sm font-semibold tracking-widest text-primary shadow-soft">
          <NumberBadge n="0" size="sm" />
          {labels.cta.goBack}
        </a>
      </section>
    </AppShell>
  );
}
