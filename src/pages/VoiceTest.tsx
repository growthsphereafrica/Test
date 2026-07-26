import { useState } from "react";
import AppShell from "@/components/sika/AppShell";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { useSound, SPEAKER_IDS, type SpeakerGender } from "@/sika/sound";
import { ALL_ROUTE_PATHS, getRoutePrompt } from "@/sika/routePrompts";
import { Play, Square, Volume2 } from "lucide-react";

const ROUTE_LABELS: Record<string, string> = {
  "/": "Fiase / Home",
  "/dashboard": "Adwuma Ho Nsɛm / Dashboard",
  "/inventory": "Stock / Inventory",
  "/record/cost": "Twerɛ Ka / Record Cost",
  "/record/sale": "Twerɛ Tɔn / Record Sale",
  "/receipt": "Risit / Receipt",
  "/referral": "Nkamfo / Referral",
  "/help": "Mboa / Help",
  "/settings": "Nhyehyɛeɛ / Settings",
  "/history": "Nsɛm a Atwam / History",
  "/login": "Bra Mu / Login",
};

export default function VoiceTest() {
  const { speak, stop, settings, setSettings } = useSound();
  const [playing, setPlaying] = useState<string | null>(null);

  const play = async (path: string, gender: SpeakerGender) => {
    const text = getRoutePrompt(path);
    if (!text) return;
    if (settings.speaker !== gender) setSettings({ speaker: gender });
    const tag = `${path}|${gender}`;
    setPlaying(tag);
    await Promise.resolve();
    speak(text);
    // Clear "playing" indicator after the prompt's rough duration
    window.setTimeout(() => setPlaying((p) => (p === tag ? null : p)), 1500);
  };

  return (
    <AppShell>
      <header className="flex items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Voice Test / Nne Sɔhwɛ</h1>
          <p className="mt-1 text-sm text-muted-foreground">
            Sɔ hwɛ Twi nne no wɔ pages nyinaa so, ɔbaa ne ɔbarima. /
            Test the Twi narration for every page with female and male voices.
          </p>
        </div>
        <Volume2 className="h-6 w-6 text-primary" aria-hidden />
      </header>

      <div className="mt-3 flex items-center justify-between rounded-2xl border border-border bg-muted/40 px-3 py-2 text-xs">
        <span className="font-semibold">
          Current speaker: <span className="text-primary">{settings.speaker}</span> ({SPEAKER_IDS[settings.speaker] ?? "GhanaNLP default"})
        </span>
        <Button type="button" variant="secondary" size="sm" className="h-8 rounded-xl" onClick={stop}>
          <Square className="mr-1 h-3 w-3" /> Stop
        </Button>
      </div>

      <div className="mt-4 space-y-2">
        {ALL_ROUTE_PATHS.map((path) => {
          const label = ROUTE_LABELS[path] ?? path;
          const text = getRoutePrompt(path) ?? "";
          return (
            <Card key={path} className="rounded-2xl border-border p-3">
              <div className="flex items-start justify-between gap-3">
                <div className="min-w-0 flex-1">
                  <div className="text-sm font-extrabold tracking-tight">{label}</div>
                  <div className="mt-0.5 text-[10px] font-mono text-muted-foreground">{path}</div>
                  <p className="mt-1.5 line-clamp-3 text-xs text-muted-foreground">{text}</p>
                </div>
                <div className="flex shrink-0 flex-col gap-1.5">
                  <Button
                    type="button"
                    size="sm"
                    variant={playing === `${path}|female` ? "secondary" : "default"}
                    className="h-8 rounded-xl px-2 text-xs"
                    onClick={() => play(path, "female")}
                  >
                    <Play className="mr-1 h-3 w-3" /> Ɔbaa
                  </Button>
                  <Button
                    type="button"
                    size="sm"
                    variant={playing === `${path}|male` ? "secondary" : "default"}
                    className="h-8 rounded-xl px-2 text-xs"
                    onClick={() => play(path, "male")}
                  >
                    <Play className="mr-1 h-3 w-3" /> Ɔbarima
                  </Button>
                </div>
              </div>
            </Card>
          );
        })}
      </div>
    </AppShell>
  );
}
