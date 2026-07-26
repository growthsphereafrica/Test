import { SlidersHorizontal, Volume2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle, SheetTrigger } from "@/components/ui/sheet";
import { Slider } from "@/components/ui/slider";
import { Label } from "@/components/ui/label";
import { useSound, type SpeakerGender } from "@/sika/sound";

const TEST_PHRASE = "Akwaaba. Business Padi reyɛ adwuma seesei.";

export function SoundSettingsSheet() {
  const { settings, setSettings, speak } = useSound();

  const testVoice = (gender: SpeakerGender) => {
    setSettings({ speaker: gender });
    // Defer so the new speaker takes effect before the speak call uses it
    setTimeout(() => speak(TEST_PHRASE), 0);
  };

  return (
    <Sheet>
      <SheetTrigger asChild>
        <Button type="button" variant="ghost" size="icon" className="h-10 w-10 rounded-full bg-primary-foreground/10 text-primary-foreground hover:bg-primary-foreground/15" aria-label="Sound settings">
          <SlidersHorizontal className="h-5 w-5" />
        </Button>
      </SheetTrigger>
      <SheetContent side="bottom" className="rounded-t-3xl !left-1/2 !right-auto w-[min(28rem,calc(100vw-1.5rem))] -translate-x-1/2 px-4 pb-6 pt-4">
        <SheetHeader>
          <SheetTitle>Voice settings</SheetTitle>
          <SheetDescription>Twi narration via GhanaNLP. Choose voice and test.</SheetDescription>
        </SheetHeader>
        <div className="mt-5 space-y-5">
          <div className="space-y-2">
            <Label>Twi voice / Nne</Label>
            <div className="grid grid-cols-2 gap-2">
              <Button
                type="button"
                variant={settings.speaker === "female" ? "default" : "secondary"}
                className="h-12 rounded-2xl text-sm font-extrabold"
                onClick={() => setSettings({ speaker: "female" })}
              >
                Ɔbaa / Female
              </Button>
              <Button
                type="button"
                variant={settings.speaker === "male" ? "default" : "secondary"}
                className="h-12 rounded-2xl text-sm font-extrabold"
                onClick={() => setSettings({ speaker: "male" })}
              >
                Ɔbarima / Male
              </Button>
            </div>
          </div>

          <div className="space-y-2">
            <Label>Sɔ hwɛ / Test voice</Label>
            <div className="grid grid-cols-2 gap-2">
              <Button type="button" variant="secondary" className="h-12 rounded-2xl" onClick={() => testVoice("female")}>
                <Volume2 className="mr-2 h-4 w-4" /> Test Female
              </Button>
              <Button type="button" variant="secondary" className="h-12 rounded-2xl" onClick={() => testVoice("male")}>
                <Volume2 className="mr-2 h-4 w-4" /> Test Male
              </Button>
            </div>
          </div>

          <div className="space-y-2">
            <div className="flex items-center justify-between"><Label>Speech speed</Label><div className="text-xs font-semibold text-muted-foreground">{settings.rate.toFixed(2)}x</div></div>
            <Slider value={[settings.rate]} min={0.7} max={1.2} step={0.05} onValueChange={(v) => setSettings({ rate: v[0] ?? settings.rate })} />
          </div>
          <div className="space-y-2">
            <div className="flex items-center justify-between"><Label>Pitch</Label><div className="text-xs font-semibold text-muted-foreground">{settings.pitch.toFixed(2)}</div></div>
            <Slider value={[settings.pitch]} min={0.8} max={1.3} step={0.05} onValueChange={(v) => setSettings({ pitch: v[0] ?? settings.pitch })} />
          </div>
        </div>
      </SheetContent>
    </Sheet>
  );
}
