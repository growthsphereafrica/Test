import { useCallback, useEffect, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { Mic, MicOff, HelpCircle } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog";
import { useToast } from "@/hooks/use-toast";
import { useSound } from "@/sika/sound";
import { useWebSpeechDictation } from "@/sika/useWebSpeechDictation";
import { usePageActions } from "@/sika/usePageActions";

function normalize(text: string) {
  return text.toLowerCase().replace(/[.,!?;:]/g, " ").replace(/\s+/g, " ").trim();
}

/** Maps spoken words to digit strings */
const WORD_TO_NUMBER: Record<string, string> = {
  zero: "0", one: "1", two: "2", three: "3", four: "4",
  five: "5", six: "6", seven: "7", eight: "8", nine: "9",
  // Twi number words
  hwee: "0", baako: "1", mmienu: "2", mmiɛnsa: "3", anan: "4",
  anum: "5", nsia: "6", nson: "7", nwɔtwe: "8", nkron: "9",
};

export function parseCommand(raw: string): { type: "press"; key: string } | { type: "keyword"; key: string } | null {
  const t = normalize(raw);
  if (!t) return null;

  // "mia X" pattern (Twi for "press X")
  const pressMatch = t.match(/\bmia\s+([0-9]|k)\b/);
  if (pressMatch?.[1]) return { type: "press", key: pressMatch[1] };

  // Spoken number words: "mia one" or just "one" / "baako"
  for (const [word, digit] of Object.entries(WORD_TO_NUMBER)) {
    if (t.includes(`mia ${word}`)) return { type: "press", key: digit };
  }

  // Direct number at start or end: "5" or "go to 3"
  const directNum = t.match(/\b([0-9])\b/);
  if (directNum?.[1]) return { type: "press", key: directNum[1] };

  // Spoken number words standalone
  for (const [word, digit] of Object.entries(WORD_TO_NUMBER)) {
    if (t.includes(word)) return { type: "press", key: digit };
  }

  // Keywords
  if (t.includes("kasa")) return { type: "keyword", key: "kasa" };
  if (t.includes("receipt") || t.includes("risit")) return { type: "press", key: "5" };
  if (t.includes("referral") || t.includes("frɛfrɛ")) return { type: "press", key: "6" };
  if (t.includes("help") || t.includes("mboa")) return { type: "press", key: "7" };
  if (t.includes("dashboard") || t.includes("abakɔsɛm")) return { type: "press", key: "1" };
  if (t.includes("stock") || t.includes("inventory")) return { type: "press", key: "2" };
  if (t.includes("cost") || t.includes("ka")) return { type: "press", key: "3" };
  if (t.includes("sale") || t.includes("tɔn")) return { type: "press", key: "4" };
  if (t.includes("home") || t.includes("fie")) return { type: "press", key: "0" };
  if (t.includes("back") || t.includes("akyi")) return { type: "press", key: "0" };

  return null;
}

export function VoiceCommandMic({ floatingButton = true }: { floatingButton?: boolean }) {
  const { toast } = useToast();
  const navigate = useNavigate();
  const location = useLocation();
  const { toggle, speak, stop } = useSound();
  const dictation = useWebSpeechDictation({ lang: "ak-GH" });
  const { actions: pageActions } = usePageActions();

  const [open, setOpen] = useState(false);
  const [history, setHistory] = useState<string[]>([]);

  useEffect(() => {
    const onToggle = () => setOpen((v) => !v);
    window.addEventListener("sika:voice-toggle", onToggle);
    return () => window.removeEventListener("sika:voice-toggle", onToggle);
  }, []);

  const handleCommand = useCallback(
    (raw: string) => {
      const cmd = parseCommand(raw);
      if (!cmd) {
        toast({ title: "Mente aseɛ", description: `"${raw}" — try saying a number (e.g. "mia 1")` });
        return;
      }
      // Stop any ongoing narration immediately before acting
      stop();
      if (cmd.type === "keyword" && cmd.key === "kasa") { toggle(); return; }
      if (cmd.type === "press") {
        const k = cmd.key;

        // Check page-local actions first (except 0 which is always "back")
        if (k !== "0" && pageActions.length > 0) {
          const localAction = pageActions.find((a) => a.key === k);
          if (localAction) { localAction.action(); return; }
        }

        if (k === "0") { navigate(-1); return; }
        if (k === "1") { navigate("/dashboard"); return; }
        if (k === "2") { navigate("/inventory"); return; }
        if (k === "3") { navigate("/record/cost"); return; }
        if (k === "4") { navigate("/record/sale"); return; }
        if (k === "5") { navigate("/receipt"); return; }
        if (k === "6") { navigate("/referral"); return; }
        if (k === "7") {
          if (location.pathname === "/record/sale") {
            window.dispatchEvent(new CustomEvent("sika:shortcut", { detail: "sale-kasa" }));
            return;
          }
          navigate("/help");
          return;
        }
        if (k === "8") {
          if (location.pathname === "/record/cost") {
            window.dispatchEvent(new CustomEvent("sika:shortcut", { detail: "cost-kasa" }));
            return;
          }
        }
        if (k.toLowerCase() === "k") { toggle(); return; }
      }
    },
    [location.pathname, navigate, toggle, toast, pageActions],
  );

  // Process dictation results
  useEffect(() => {
    if (!dictation.finalText.trim()) return;
    const text = dictation.finalText.trim();
    setHistory((h) => [text, ...h].slice(0, 10));
    handleCommand(text);
  }, [dictation.finalText, handleCommand]);

  const helpText = "Mia 0: Kɔ Akyi. Mia 1: Adwuma Ho Nsɛm. Mia 2: Stock. Mia 3: Cost. Mia 4: Sales. Mia 5: Risit. Mia 6: Nkamfo. Mia 7: Help. Mia K: KASA.";

  return (
    <>
      {open && (
        <Card className="absolute bottom-[5.5rem] right-4 left-4 z-30 rounded-3xl border-border bg-card/95 p-4 shadow-pop backdrop-blur">
          <div className="flex items-center justify-between gap-3">
            <div className="min-w-0">
              <div className="text-sm font-extrabold tracking-tight">VOICE / NNE</div>
              <div className="mt-1 truncate text-xs font-semibold text-muted-foreground">
                {dictation.isListening ? "Ɔte ase… (listening)" : "Agyina (stopped)"}
              </div>
            </div>
            <div className="flex items-center gap-2">
              <Dialog>
                <DialogTrigger asChild>
                  <Button type="button" variant="secondary" size="icon" className="h-10 w-10 rounded-2xl" aria-label="Voice help">
                    <HelpCircle className="h-5 w-5" />
                  </Button>
                </DialogTrigger>
                <DialogContent className="max-w-md">
                  <DialogHeader><DialogTitle>Voice Commands / Nne Mfomsoɔ</DialogTitle></DialogHeader>
                  <div className="space-y-3 text-sm">
                    <p className="text-muted-foreground">Ka nɔma anaa din na wɔde wo akɔ hɔ. / Say a number or name to navigate.</p>
                    <ul className="list-disc space-y-1 pl-5">
                      <li><strong>Mia 0</strong> — Back / Kɔ Akyi</li>
                      <li><strong>Mia 1</strong> — Dashboard / Adwuma Ho Nsɛm</li>
                      <li><strong>Mia 2</strong> — Stock / Inventory</li>
                      <li><strong>Mia 3</strong> — Record Cost / Twerɛ Ka</li>
                      <li><strong>Mia 4</strong> — Record Sales / Twerɛ Tɔn</li>
                      <li><strong>Mia 5</strong> — Receipt / Risit</li>
                      <li><strong>Mia 6</strong> — Referral / Nkamfo</li>
                      <li><strong>Mia 7</strong> — Help / Mboa</li>
                      <li><strong>KASA</strong> — Toggle voice on/off</li>
                    </ul>
                    <p className="text-xs text-muted-foreground">You can also say English words like "dashboard", "sales", "receipt", "help"</p>
                    <Button type="button" className="w-full rounded-2xl" onClick={() => speak(helpText)}>🔊 Play example</Button>
                  </div>
                </DialogContent>
              </Dialog>
              {dictation.isListening ? (
                <Button type="button" variant="secondary" className="h-10 rounded-2xl" onClick={dictation.stop}>
                  <MicOff className="mr-2 h-4 w-4" /> Stop
                </Button>
              ) : (
                <Button type="button" className="h-10 rounded-2xl" onClick={dictation.start}>
                  <Mic className="mr-2 h-4 w-4" /> Start
                </Button>
              )}
              <Button type="button" variant="ghost" className="h-10 rounded-2xl" onClick={() => setOpen(false)}>Close</Button>
            </div>
          </div>
          <div className="mt-3 rounded-2xl border border-border bg-background p-3">
            <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">SYSTEM HEARD</div>
            <div className="mt-1 min-h-6 text-base font-semibold">{dictation.partial || dictation.finalText || "…"}</div>
          </div>
          {history.length > 0 && (
            <div className="mt-3">
              <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">HISTORY</div>
              <div className="mt-2 space-y-2">
                {history.map((h, idx) => (
                  <div key={`${h}-${idx}`} className="rounded-2xl border border-border bg-muted/20 px-3 py-2 text-sm">{h}</div>
                ))}
              </div>
            </div>
          )}
        </Card>
      )}
      {floatingButton && (
        <Button type="button" onClick={() => setOpen((v) => !v)} className="absolute bottom-[1.25rem] right-4 z-40 h-14 rounded-full px-5 text-base font-extrabold shadow-pop" aria-label="Open voice commands">
          <Mic className="mr-2 h-5 w-5" /> VOICE
        </Button>
      )}
    </>
  );
}
