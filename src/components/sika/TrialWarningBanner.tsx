import { Card } from "@/components/ui/card";
import { AlertTriangle } from "lucide-react";

interface Props {
  daysRemaining: number;
}

export function TrialWarningBanner({ daysRemaining }: Props) {
  if (daysRemaining > 30) return null;

  const isUrgent = daysRemaining <= 7;

  return (
    <Card className={`rounded-2xl border p-3 shadow-soft ${isUrgent ? "border-destructive/50 bg-destructive/10" : "border-accent bg-accent/20"}`}>
      <div className="flex items-center gap-2">
        <AlertTriangle className={`h-5 w-5 shrink-0 ${isUrgent ? "text-destructive" : "text-accent-foreground"}`} />
        <div className="min-w-0 flex-1">
          <p className={`text-xs font-extrabold ${isUrgent ? "text-destructive" : "text-foreground"}`}>
            {daysRemaining <= 0
              ? "Wo trial no awie! / Trial expired!"
              : `Nna ${daysRemaining} nkutoo ka! / ${daysRemaining} day${daysRemaining === 1 ? "" : "s"} left!`}
          </p>
          <p className="text-[10px] text-muted-foreground">
            Tua ka na kɔ so di app no dwuma. / Subscribe to keep using the app.
          </p>
        </div>
      </div>
    </Card>
  );
}
