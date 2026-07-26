import { useRef, useState } from "react";
import AppShell from "@/components/sika/AppShell";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { supabase } from "@/integrations/supabase/client";
import { useToast } from "@/hooks/use-toast";

const FN_BASE = `${import.meta.env.VITE_SUPABASE_URL}/functions/v1`;
const ANON = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY as string;

export default function GhanaNlpTest() {
  const { toast } = useToast();

  // TTS
  const [ttsText, setTtsText] = useState("Akwaaba! Wo ho te sɛn?");
  const [ttsLang, setTtsLang] = useState("tw");
  const [ttsUrl, setTtsUrl] = useState<string | null>(null);
  const [ttsLoading, setTtsLoading] = useState(false);

  // Translate
  const [trText, setTrText] = useState("Good morning, how are you?");
  const [trLang, setTrLang] = useState("en-tw");
  const [trOut, setTrOut] = useState("");
  const [trLoading, setTrLoading] = useState(false);

  // ASR
  const [asrLang, setAsrLang] = useState("tw");
  const [asrText, setAsrText] = useState("");
  const [asrLoading, setAsrLoading] = useState(false);
  const [recording, setRecording] = useState(false);
  const mediaRef = useRef<MediaRecorder | null>(null);
  const chunksRef = useRef<Blob[]>([]);

  async function runTts() {
    setTtsLoading(true);
    setTtsUrl(null);
    try {
      const r = await fetch(`${FN_BASE}/ghananlp-tts`, {
        method: "POST",
        headers: { "Content-Type": "application/json", apikey: ANON, Authorization: `Bearer ${ANON}` },
        body: JSON.stringify({ text: ttsText, language: ttsLang }),
      });
      if (!r.ok) {
        const j = await r.json().catch(() => ({ error: r.statusText }));
        throw new Error(j.error || `HTTP ${r.status}`);
      }
      const blob = await r.blob();
      setTtsUrl(URL.createObjectURL(blob));
    } catch (e: any) {
      toast({ title: "TTS failed", description: e.message, variant: "destructive" });
    } finally {
      setTtsLoading(false);
    }
  }

  async function runTranslate() {
    setTrLoading(true);
    setTrOut("");
    try {
      const r = await fetch(`${FN_BASE}/ghananlp-translate`, {
        method: "POST",
        headers: { "Content-Type": "application/json", apikey: ANON, Authorization: `Bearer ${ANON}` },
        body: JSON.stringify({ text: trText, lang: trLang }),
      });
      const raw = await r.text();
      if (!r.ok) throw new Error(raw);
      // API may return string or { translation }
      try {
        const j = JSON.parse(raw);
        setTrOut(typeof j === "string" ? j : (j.translation ?? j.out ?? JSON.stringify(j)));
      } catch {
        setTrOut(raw);
      }
    } catch (e: any) {
      toast({ title: "Translate failed", description: e.message, variant: "destructive" });
    } finally {
      setTrLoading(false);
    }
  }

  async function startRec() {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      const mr = new MediaRecorder(stream);
      chunksRef.current = [];
      mr.ondataavailable = (e) => e.data.size > 0 && chunksRef.current.push(e.data);
      mr.onstop = async () => {
        stream.getTracks().forEach((t) => t.stop());
        const blob = new Blob(chunksRef.current, { type: mr.mimeType || "audio/webm" });
        await sendAsr(blob);
      };
      mr.start();
      mediaRef.current = mr;
      setRecording(true);
    } catch (e: any) {
      toast({ title: "Mic error", description: e.message, variant: "destructive" });
    }
  }

  function stopRec() {
    mediaRef.current?.stop();
    setRecording(false);
  }

  async function sendAsr(blob: Blob) {
    setAsrLoading(true);
    setAsrText("");
    try {
      const r = await fetch(`${FN_BASE}/ghananlp-asr?language=${asrLang}`, {
        method: "POST",
        headers: { "Content-Type": blob.type || "audio/webm", apikey: ANON, Authorization: `Bearer ${ANON}` },
        body: blob,
      });
      const raw = await r.text();
      if (!r.ok) throw new Error(raw);
      try {
        const j = JSON.parse(raw);
        setAsrText(typeof j === "string" ? j : (j.text ?? j.transcript ?? JSON.stringify(j)));
      } catch {
        setAsrText(raw);
      }
    } catch (e: any) {
      toast({ title: "ASR failed", description: e.message, variant: "destructive" });
    } finally {
      setAsrLoading(false);
    }
  }

  return (
    <AppShell>
      <header className="mb-4">
        <h1 className="text-xl font-semibold tracking-tight">GhanaNLP API Test</h1>
        <p className="text-sm text-muted-foreground">Test TTS, ASR and Translation against the public API.</p>
      </header>

      <div className="grid gap-4">
        {/* TTS */}
        <Card className="p-4 space-y-3">
          <h2 className="font-bold">1. Text-to-Speech</h2>
          <Textarea value={ttsText} onChange={(e) => setTtsText(e.target.value)} rows={3} />
          <div className="flex gap-2">
            <Input value={ttsLang} onChange={(e) => setTtsLang(e.target.value)} placeholder="language code (tw, ee, gaa, ki, ...)" />
            <Button onClick={runTts} disabled={ttsLoading || !ttsText.trim()}>
              {ttsLoading ? "Generating…" : "Speak"}
            </Button>
          </div>
          {ttsUrl && <audio controls src={ttsUrl} className="w-full" />}
        </Card>

        {/* Translate */}
        <Card className="p-4 space-y-3">
          <h2 className="font-bold">2. Translate</h2>
          <Textarea value={trText} onChange={(e) => setTrText(e.target.value)} rows={3} />
          <div className="flex gap-2">
            <Input value={trLang} onChange={(e) => setTrLang(e.target.value)} placeholder="lang pair (en-tw, tw-en, en-ee, ...)" />
            <Button onClick={runTranslate} disabled={trLoading || !trText.trim()}>
              {trLoading ? "Translating…" : "Translate"}
            </Button>
          </div>
          {trOut && <div className="rounded-md bg-muted p-3 text-sm">{trOut}</div>}
        </Card>

        {/* ASR */}
        <Card className="p-4 space-y-3">
          <h2 className="font-bold">3. Speech-to-Text</h2>
          <div className="flex gap-2 items-center">
            <Input value={asrLang} onChange={(e) => setAsrLang(e.target.value)} placeholder="language (tw, ee, ...)" />
            {!recording ? (
              <Button onClick={startRec} disabled={asrLoading}>🎤 Record</Button>
            ) : (
              <Button onClick={stopRec} variant="destructive">⏹ Stop & Send</Button>
            )}
          </div>
          {asrLoading && <p className="text-sm text-muted-foreground">Transcribing…</p>}
          {asrText && <div className="rounded-md bg-muted p-3 text-sm">{asrText}</div>}
        </Card>
      </div>
    </AppShell>
  );
}
