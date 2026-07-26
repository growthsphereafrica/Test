import { useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Lock } from "lucide-react";
import { formatGhs } from "@/sika/format";

interface Props {
  daysRemaining: number;
  currentPrice: number;
}

export function TrialLockScreen({ daysRemaining, currentPrice }: Props) {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen bg-hero">
      <div className="relative mx-auto flex h-dvh w-full max-w-md flex-col items-center justify-center px-6 border-border bg-background md:my-6 md:rounded-[2rem] md:border md:shadow-pop">
        <div className="rounded-full bg-destructive/15 p-5">
          <Lock className="h-10 w-10 text-destructive" />
        </div>
        <h1 className="mt-6 text-2xl font-black tracking-tight text-center">
          Wo trial no awie / Your trial has ended
        </h1>
        <p className="mt-3 text-center text-sm text-muted-foreground leading-relaxed max-w-xs">
          Wo abosome 3 a ɛyɛ kwa no awie. Tua ka na kɔ so di app no dwuma.
          <br />
          Your 3-month free trial has ended. Subscribe to continue using the app.
        </p>

        <Card className="mt-6 w-full rounded-3xl border-border bg-card p-5 shadow-soft">
          <div className="text-center">
            <p className="text-xs font-semibold text-muted-foreground">Bosome biara / Monthly</p>
            <p className="mt-1 text-3xl font-extrabold tracking-tight">{formatGhs(currentPrice)}</p>
            <p className="mt-1 text-xs text-muted-foreground">anaa / or {formatGhs(currentPrice * 10)} afe biara / yearly</p>
          </div>
        </Card>

        <Button
          type="button"
          className="mt-6 h-14 w-full rounded-2xl text-base font-extrabold"
          onClick={() => navigate("/settings")}
        >
          Tua ka seesei / Subscribe Now
        </Button>

        <p className="mt-4 text-xs text-muted-foreground text-center">
          Kɔ Settings na paw wo nhyehyɛeɛ. / Go to Settings to choose your plan.
        </p>
      </div>
    </div>
  );
}
