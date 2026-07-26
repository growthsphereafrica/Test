import { useCallback, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import AppShell from "@/components/sika/AppShell";
import { Button } from "@/components/ui/button";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { useSound } from "@/sika/sound";
import { useRegisterPageActions } from "@/sika/usePageActions";
import { labels } from "@/sika/labels";
import { Card } from "@/components/ui/card";
import { Play, LayoutDashboard, Package, Mic, Receipt, Users, HelpCircle, Settings } from "lucide-react";

const HELP_TWI =
  "Akwaaba. Hwɛ video ahorow yi na sua sɛnea wobɛdi Business Padi ho dwuma. Wɔ ahyɛnsodeɛ kɔ tɔn twerɛ nyinaa wɔ Twi mu.";

type VideoCard = {
  id: string;
  title: string;
  twiTitle: string;
  icon: React.ReactNode;
  description: string;
};

const helpVideos: VideoCard[] = [
  {
    id: "dashboard",
    title: "Dashboard",
    twiTitle: "Adwuma Ho Nsɛm",
    icon: <LayoutDashboard className="h-5 w-5" />,
    description: "Sɛnea wobɛhwɛ wo sales, costs, ne profit nyinaa. / How to view your sales, costs & profit.",
  },
  {
    id: "inventory",
    title: "Inventory / Stock",
    twiTitle: "Stock",
    icon: <Package className="h-5 w-5" />,
    description: "Sɛnea wobɛfa nneɛma agu mu na woayi afi mu. / How to add and remove stock items.",
  },
  {
    id: "record-cost",
    title: "Record Cost",
    twiTitle: "Twerɛ Ka",
    icon: <Mic className="h-5 w-5" />,
    description: "Sɛnea wobɛtwerɛ ka a wode bɔ nneɛma mu. / How to record a cost with voice or typing.",
  },
  {
    id: "record-sale",
    title: "Record Sales",
    twiTitle: "Twerɛ Tɔn",
    icon: <Mic className="h-5 w-5" />,
    description: "Sɛnea wobɛtwerɛ nneɛma a wotɔn. / How to record a sale with voice or typing.",
  },
  {
    id: "receipt",
    title: "Receipt",
    twiTitle: "Risit",
    icon: <Receipt className="h-5 w-5" />,
    description: "Sɛnea wobɛyɛ risit ama wo customer. / How to generate a receipt for your customer.",
  },
  {
    id: "referral",
    title: "Referral",
    twiTitle: "Nkamfo",
    icon: <Users className="h-5 w-5" />,
    description: "Sɛnea wobɛkyɛ app no ama wo nnamfoɔ. / How to share the app with friends.",
  },
  {
    id: "settings",
    title: "Settings",
    twiTitle: "Nhyehyɛeɛ",
    icon: <Settings className="h-5 w-5" />,
    description: "Sɛnea wobɛsakra wo nhyehyɛeɛ. / How to change your settings.",
  },
];

export default function Help() {
  const { speak } = useSound();
  const navigate = useNavigate();

  // Narration handled by RouteSoundPrompter

  const playHelp = useCallback(() => speak(HELP_TWI), [speak]);
  const goSettings = useCallback(() => navigate("/settings"), [navigate]);

  useRegisterPageActions([
    { key: "1", label: "Bɔ mboa / Play help", action: playHelp },
    { key: "2", label: "Nhyehyɛeɛ / Settings", action: goSettings },
  ], [playHelp, goSettings]);

  return (
    <AppShell>
      <header className="flex items-end justify-between gap-4">
        <div className="flex items-center gap-2">
          <NumberBadge n="7" highlight />
          <h1 className="text-xl font-semibold tracking-tight">Mboa / Help</h1>
        </div>
        <div className="text-xs font-semibold tracking-widest text-muted-foreground">TWI VIDEOS</div>
      </header>

      <p className="mt-3 text-xs text-muted-foreground">
        Hwɛ video ahorow yi na sua sɛnea wobɛdi Business Padi ho dwuma. / Watch these Twi tutorials to learn each section.
      </p>

      <section className="mt-4 space-y-2.5">
        {helpVideos.map((v) => (
          <Card key={v.id} className="rounded-2xl border-border p-0 shadow-soft overflow-hidden">
            {/* Video thumbnail placeholder */}
            <div className="relative aspect-video bg-muted/40 grid place-items-center">
              <div className="flex flex-col items-center gap-1.5">
                <div className="grid h-12 w-12 place-items-center rounded-full bg-primary text-primary-foreground shadow-md">
                  <Play className="h-5 w-5 ml-0.5" />
                </div>
                <span className="text-[10px] font-bold tracking-wide text-muted-foreground">
                  VIDEO · TWI
                </span>
              </div>
              {/* Section icon badge */}
              <div className="absolute top-2.5 left-2.5 flex items-center gap-1.5 rounded-full bg-background/80 backdrop-blur-sm px-2.5 py-1 text-foreground shadow-sm">
                {v.icon}
                <span className="text-[11px] font-extrabold">{v.twiTitle}</span>
              </div>
            </div>
            <div className="px-4 py-3">
              <h3 className="text-sm font-extrabold tracking-tight">{v.title}</h3>
              <p className="mt-0.5 text-xs text-muted-foreground leading-relaxed">{v.description}</p>
            </div>
          </Card>
        ))}
      </section>

      <div className="mt-6 space-y-2.5">
        <Button
          type="button"
          variant="secondary"
          className="w-full rounded-2xl"
          onClick={playHelp}
          aria-label="Bɔ mboa nne / Play help audio"
        >
          <NumberBadge n="1" size="sm" />
          <span className="ml-2">🔊 TIE MBOA / PLAY HELP</span>
        </Button>

        <a
          href="/"
          className="flex w-full items-center justify-center gap-2 rounded-full border border-border bg-primary/10 px-6 py-4 text-sm font-semibold tracking-widest text-primary shadow-soft"
        >
          <NumberBadge n="0" size="sm" />
          {labels.cta.goHome}
        </a>
      </div>
    </AppShell>
  );
}
