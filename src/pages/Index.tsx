import AppShell from "@/components/sika/AppShell";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { HelpCircle, LayoutDashboard, Mic, Package, Receipt, Users, Settings } from "lucide-react";
import { labels } from "@/sika/labels";


function BigCard({
  to,
  n,
  title,
  icon,
  highlight,
}: {
  to: string;
  n: string;
  title: string;
  icon: React.ReactNode;
  highlight?: boolean;
}) {
  return (
    <a
      href={to}
      className={
        "flex w-full items-center gap-2 rounded-2xl border border-border px-2.5 py-2 shadow-soft transition will-change-transform active:translate-y-[1px] " +
        (highlight ? "bg-primary text-primary-foreground" : "bg-card")
      }
      aria-label={`${n} ${title}`}
    >
      <NumberBadge n={n} highlight={highlight} size="md" />

      <div className="min-w-0 flex-1">
        <div className={"text-xs font-extrabold tracking-tight " + (highlight ? "text-primary-foreground" : "text-foreground")}>
          {title}
        </div>
      </div>

      <div className={highlight ? "text-primary-foreground" : "text-primary"} aria-hidden>
        {icon}
      </div>
    </a>
  );
}

export default function Index() {

  return (
    <AppShell showHomeBanner={false}>
      <header className="pt-1 text-center">
        <h1 className="text-2xl font-black tracking-tight">Mia Dea Wopɛ</h1>
        <p className="mt-1 text-xs font-semibold tracking-[0.35em] text-muted-foreground">PAW / SELECT</p>
      </header>

      <section className="mt-3 space-y-1.5">
        <BigCard to="/dashboard" n="1" title={labels.homeCards.dashboard} icon={<LayoutDashboard className="h-5 w-5" />} highlight />
        <BigCard to="/inventory" n="2" title={labels.homeCards.inventory} icon={<Package className="h-5 w-5" />} />
        <BigCard to="/record/cost" n="3" title={labels.homeCards.recordCost} icon={<Mic className="h-5 w-5" />} />
        <BigCard to="/record/sale" n="4" title={labels.homeCards.recordSales} icon={<Mic className="h-5 w-5" />} />
        <BigCard to="/receipt" n="5" title={labels.homeCards.receipt} icon={<Receipt className="h-5 w-5" />} />
        <BigCard to="/referral" n="6" title={labels.homeCards.referral} icon={<Users className="h-5 w-5" />} />
        <BigCard to="/help" n="7" title={labels.homeCards.help} icon={<HelpCircle className="h-5 w-5" />} />
        <BigCard to="/settings" n="8" title={labels.homeCards.settings} icon={<Settings className="h-5 w-5" />} />
      </section>
    </AppShell>
  );
}
