import { PropsWithChildren, useEffect } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { LogOut, Volume2 } from "lucide-react";
import { useSound } from "@/sika/sound";
import marketBanner from "@/assets/market-fabrics-phone.png";
import businessPadiLogo from "@/assets/business-padi-logo.png";
import { VoiceCommandMic } from "@/components/sika/VoiceCommandMic";
import { SoundSettingsSheet } from "@/components/sika/SoundSettingsSheet";
import { NotificationBell } from "@/components/sika/NotificationBell";
import { TrialWarningBanner } from "@/components/sika/TrialWarningBanner";
import { TrialLockScreen } from "@/components/sika/TrialLockScreen";
import { labels } from "@/sika/labels";
import { useAuth } from "@/sika/useAuth";
import { usePageActions } from "@/sika/usePageActions";
import { useSubscription } from "@/sika/useSubscription";

export default function AppShell({
  children,
  showHomeBanner = true,
}: PropsWithChildren<{ title?: string; subtitle?: string; showHomeBanner?: boolean }>) {
  const { toggle, enabled, stop, speak } = useSound();
  const navigate = useNavigate();
  const location = useLocation();
  const isHome = location.pathname === "/";
  const { user, loading: authLoading, signOut } = useAuth();
  const { isLocked, trial, currentPrice, loading: subLoading } = useSubscription();

  useEffect(() => {
    if (authLoading) return;
    if (location.pathname === "/login") return;
    if (!user) navigate("/login");
  }, [location.pathname, navigate, user, authLoading]);

  const { actions: pageActions } = usePageActions();

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      const target = e.target as HTMLElement | null;
      const tag = target?.tagName?.toLowerCase();
      if (tag === "input" || tag === "textarea" || (target as any)?.isContentEditable) return;

      const navKeys = ["0","1","2","3","4","5","6","7","8","9","k","K"];
      if (navKeys.includes(e.key)) stop();

      if (e.key.toLowerCase() === "k") { e.preventDefault(); toggle(); return; }

      if (e.key !== "0" && pageActions.length > 0) {
        const localAction = pageActions.find((a) => a.key === e.key);
        if (localAction) {
          e.preventDefault();
          if (enabled) speak(localAction.label);
          localAction.action();
          return;
        }
      }

      if (e.key === "7") { if (location.pathname === "/record/sale") { e.preventDefault(); window.dispatchEvent(new CustomEvent("sika:shortcut", { detail: "sale-kasa" })); return; } e.preventDefault(); navigate("/help"); return; }
      if (e.key === "8") { if (location.pathname === "/record/cost") { e.preventDefault(); window.dispatchEvent(new CustomEvent("sika:shortcut", { detail: "cost-kasa" })); return; } e.preventDefault(); navigate("/settings"); return; }
      if (e.key === "9") { e.preventDefault(); navigate("/referral"); return; }
      if (e.key === "0") { e.preventDefault(); navigate(-1); return; }
      if (e.key === "1") { e.preventDefault(); navigate("/dashboard"); return; }
      if (e.key === "2") { e.preventDefault(); navigate("/inventory"); return; }
      if (e.key === "3") { e.preventDefault(); navigate("/record/cost"); return; }
      if (e.key === "4") { e.preventDefault(); navigate("/record/sale"); return; }
      if (e.key === "5") { e.preventDefault(); navigate("/receipt"); return; }
      if (e.key === "6") { e.preventDefault(); navigate("/referral"); return; }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [navigate, toggle, stop, speak, enabled, location.pathname, pageActions]);

  // Show lock screen if trial expired and not paid (but allow /settings and /login)
  const allowedWhenLocked = ["/settings", "/login"];
  if (!subLoading && isLocked && !allowedWhenLocked.includes(location.pathname)) {
    return <TrialLockScreen daysRemaining={trial?.daysRemaining ?? 0} currentPrice={currentPrice} />;
  }

  return (
    <div className="min-h-screen bg-hero">
      <div className="pointer-events-none fixed inset-0 hidden md:block" aria-hidden>
        <div className="absolute inset-0 opacity-20" style={{ backgroundImage: `url(${marketBanner})`, backgroundSize: "cover", backgroundPosition: "center", filter: "blur(18px)" }} />
      </div>
      <div className="relative mx-auto h-dvh w-full max-w-md overflow-hidden border-border bg-background md:my-6 md:rounded-[2rem] md:border md:shadow-pop">
        <div className="flex h-full flex-col">
          <header className="z-10 border-b border-border bg-primary">
            <div className="mx-auto flex w-full max-w-md items-center gap-3 px-4 py-3">
              <div className="grid h-12 w-12 place-items-center overflow-hidden rounded-xl bg-primary-foreground/15">
                <img src={businessPadiLogo} alt="Business Padi logo" className="h-full w-full object-contain p-1" loading="eager" />
              </div>
              <div className="min-w-0 flex-1">
                <div className="text-base font-extrabold tracking-tight text-primary-foreground">Business Padi</div>
                <div className="text-[11px] font-semibold tracking-[0.22em] text-primary-foreground/70">Sika Kasa</div>
              </div>
              <div className="flex items-center gap-2">
                {enabled && (
                  <Badge variant="secondary" className="h-8 rounded-full bg-primary-foreground/15 px-3 text-[11px] font-extrabold tracking-[0.18em] text-primary-foreground">KASA ON</Badge>
                )}
                <Button type="button" onClick={toggle} className="h-10 rounded-full bg-accent px-4 text-[11px] font-extrabold tracking-wide text-accent-foreground shadow-soft hover:bg-accent/90" aria-label={labels.a11y.kasaToggle}>
                  <span className="inline-flex items-center gap-2"><Volume2 className="h-4 w-4" /> KASA</span>
                </Button>
              </div>
              <NotificationBell />
              {user && (
                <Button type="button" variant="ghost" size="icon" className="relative h-10 w-10 rounded-full bg-primary-foreground/10 text-primary-foreground hover:bg-primary-foreground/15" aria-label="Sign out" onClick={signOut}>
                  <LogOut className="h-5 w-5" />
                </Button>
              )}
              <SoundSettingsSheet />
            </div>
          </header>
          <main className="min-h-0 flex-1 overflow-auto px-4 pt-5 pb-4">
            {/* Trial warning banner */}
            {trial?.shouldShowWarning && !isLocked && (
              <div className="mb-3">
                <TrialWarningBanner daysRemaining={trial.daysRemaining} />
              </div>
            )}
            {children}
            {isHome && showHomeBanner && (
              <section className="mt-6 overflow-hidden rounded-3xl border border-border bg-card shadow-soft">
                <div className="relative h-[22rem] w-full">
                  <img src={marketBanner} alt="Market trader with colorful fabrics using a phone" loading="lazy" className="absolute inset-0 h-full w-full object-cover" />
                  <div className="absolute inset-0" style={{ background: "linear-gradient(180deg, hsl(var(--card) / 0.0) 0%, hsl(var(--card) / 0.0) 55%, hsl(var(--card) / 0.85) 100%)" }} aria-hidden />
                </div>
              </section>
            )}
          </main>
          <footer className="px-4 pb-[calc(env(safe-area-inset-bottom)+0.5rem)] pt-3">
            <div className="grid grid-cols-4 gap-1.5">
              {([
                { n: "0", label: "Akyi", onClick: () => navigate(-1), variant: "secondary" as const },
                { n: "1", label: "Adwuma", onClick: () => navigate("/dashboard"), variant: "default" as const },
                { n: "2", label: "Nneɛma", onClick: () => navigate("/inventory"), variant: "default" as const },
                { n: "3", label: "Ka Wobo", onClick: () => navigate("/record/cost"), variant: "default" as const },
                { n: "4", label: "Tɔn", onClick: () => navigate("/record/sale"), variant: "default" as const },
                { n: "5", label: "Risit", onClick: () => navigate("/receipt"), variant: "default" as const },
                { n: "6", label: "Nkamfo", onClick: () => navigate("/referral"), variant: "default" as const },
                { n: "7", label: "Mboa", onClick: () => navigate("/help"), variant: "default" as const },
                { n: "8", label: "Nhyehyɛeɛ", onClick: () => navigate("/settings"), variant: "secondary" as const },
              ] as const).map(({ n, label, onClick, variant }) => (
                <Button key={n} type="button" variant={variant ?? "default"} className="h-10 rounded-xl px-1.5" onClick={onClick} aria-label={`${n} ${label}`}>
                  <span className="flex w-full items-center gap-0.5">
                    <span className="shrink-0 text-sm font-black">{n}</span>
                    <span className="min-w-0 truncate text-[9px] font-extrabold leading-tight">{label}</span>
                  </span>
                </Button>
              ))}
              <Button type="button" variant="secondary" className="h-10 rounded-xl px-1.5" onClick={() => navigate("/type")} aria-label={labels.nav.keypad}>
                <span className="text-[9px] font-extrabold leading-tight">KEYPAD</span>
              </Button>
              <Button type="button" className="h-10 rounded-xl px-1.5" onClick={() => { if (location.pathname === "/record/sale") { window.dispatchEvent(new CustomEvent("sika:shortcut", { detail: "sale-kasa" })); return; } navigate("/"); }} aria-label="FIE">
                <span className="flex w-full items-center gap-0.5">
                  <span className="shrink-0 text-sm font-black">⌂</span>
                  <span className="min-w-0 text-[9px] font-extrabold leading-tight">Fie</span>
                </span>
              </Button>
            </div>
          </footer>
        </div>
        <VoiceCommandMic floatingButton={false} />
      </div>
    </div>
  );
}
