import AppShell from "@/components/sika/AppShell";
import { Button } from "@/components/ui/button";
import { Pause, Play, RotateCcw, VolumeX } from "lucide-react";
import { useState } from "react";
import { labels } from "@/sika/labels";

export default function Live() {
  const [running, setRunning] = useState(false);

  return (
    <AppShell>
      <div className="rounded-3xl border border-border bg-card p-6 shadow-pop">
        <div className="flex items-center justify-between">
          <div className="text-sm font-extrabold tracking-tight">ASSISTANT</div>
          <a href="/" className="text-muted-foreground" aria-label="Close">✕</a>
        </div>

        <div className="mt-6 grid place-items-center">
          <div className="grid h-28 w-28 place-items-center rounded-full bg-primary text-primary-foreground shadow-soft">
            <span className="text-4xl" aria-hidden>🎙</span>
          </div>

          <h1 className="mt-5 text-2xl font-black tracking-tight">Kasa kyere me</h1>
          <p className="mt-2 text-xs font-semibold tracking-[0.28em] text-muted-foreground">ASK ABOUT YOUR MONEY</p>
        </div>

        <div className="mt-6 grid grid-cols-3 gap-3">
          <Button
            type="button"
            className="col-span-1 h-14 rounded-2xl bg-foreground text-background shadow-soft hover:bg-foreground/90"
            onClick={() => setRunning((v) => !v)}
          >
            {running ? (
              <span className="inline-flex items-center gap-2"><Pause /> {labels.cta.pause}</span>
            ) : (
              <span className="inline-flex items-center gap-2"><Play /> {labels.cta.play}</span>
            )}
          </Button>

          <Button type="button" variant="outline" className="h-14 rounded-2xl">
            <span className="inline-flex flex-col items-center gap-1 text-[11px] font-extrabold">
              <RotateCcw />
              {labels.cta.restart}
            </span>
          </Button>

          <Button type="button" variant="outline" className="h-14 rounded-2xl">
            <span className="inline-flex flex-col items-center gap-1 text-[11px] font-extrabold">
              <VolumeX />
              {labels.cta.mute}
            </span>
          </Button>
        </div>

        <div className="mt-5 rounded-2xl border border-border bg-muted/30 p-4">
          <div className="flex items-center justify-between text-[11px] font-extrabold text-muted-foreground">
            <span>VOLUME</span>
            <span className="text-primary">100%</span>
          </div>
          <div className="mt-3 h-2 w-full rounded-full bg-border">
            <div className="h-2 w-[100%] rounded-full bg-primary" />
          </div>
        </div>

        <a href="/" className="mt-6 block w-full rounded-full bg-foreground px-6 py-5 text-center text-base font-extrabold tracking-widest text-background">
          {labels.cta.done}
        </a>
      </div>
    </AppShell>
  );
}
