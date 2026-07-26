import { createContext, PropsWithChildren, useCallback, useContext, useEffect, useMemo, useRef, useState } from "react";
import { getRoutePrompt, ALL_ROUTE_PATHS } from "@/sika/routePrompts";

type VoiceMode = "auto" | "akan" | "english";
export type SpeakerGender = "female" | "male";

// GhanaNLP Twi speaker IDs. Female is explicit; Male uses the original API default voice.
export const SPEAKER_IDS: Record<SpeakerGender, string | undefined> = {
  female: "twi_speaker_5",
  male: undefined,
};

export type SoundSettings = {
  rate: number;
  pitch: number;
  voiceMode: VoiceMode;
  speaker: SpeakerGender;
};

type SoundCtx = {
  enabled: boolean;
  toggle: () => void;
  speak: (text: string) => void;
  playUrl: (url: string) => void;
  stop: () => void;
  settings: SoundSettings;
  setSettings: (next: Partial<SoundSettings>) => void;
};

const SoundContext = createContext<SoundCtx | null>(null);

const SETTINGS_KEY = "sika:sound-settings:v4";
const TTS_URL = `${import.meta.env.VITE_SUPABASE_URL}/functions/v1/ghananlp-tts`;
const ANON = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY as string;

const defaultSettings: SoundSettings = {
  // Slightly slower than 1.0 sounds noticeably more human and gives the
  // listener time to process each Twi word + the "Mia — N —" pauses.
  rate: 0.92,
  pitch: 1.0,
  voiceMode: "auto",
  speaker: "male",
};

// Cache audio blobs per (lang|speaker|text) to avoid re-fetching repeated phrases
const audioCache = new Map<string, string>();

// When the GhanaNLP quota is exhausted (or upstream is down), the edge function
// returns 200 + { fallback: true }. We latch that for the rest of the session so
// we stop hammering the prefetch loop and avoid playing the wrong browser voice.
let quotaExhausted = false;

/** TTS fetch result: either a playable URL or an upstream-unavailable signal. */
type TtsResult = { url: string } | { fallback: true };

/**
 * Split a Twi prompt into prosody-aware segments. Single-sentence input yields
 * exactly one segment whose `text` equals the input (preserves cache + payload
 * tests). Multi-sentence input is broken at sentence terminators so we can:
 *   • insert a small silence between sentences (more human cadence), and
 *   • slow down the "Mia — N —" number-to-press callouts so they stand out.
 */
export type ProsodySegment = { text: string; rateMul: number; pauseAfterMs: number };
export function splitForProsody(text: string): ProsodySegment[] {
  const trimmed = text.trim();
  if (!trimmed) return [];
  const matches = trimmed.match(/[^.!?]+[.!?]+|[^.!?]+$/g);
  const sentences = (matches ?? [trimmed]).map((s) => s.trim()).filter(Boolean);
  // Single-sentence fast-path — keep text identical to input for cache stability.
  if (sentences.length <= 1) {
    return [{ text: trimmed, rateMul: 1, pauseAfterMs: 0 }];
  }
  return sentences.map((s, i) => {
    const isNumberInstr = /Mia\s*[—-]/i.test(s);
    return {
      text: s,
      rateMul: isNumberInstr ? 0.88 : 1.0,
      pauseAfterMs: i === sentences.length - 1 ? 0 : isNumberInstr ? 220 : 110,
    };
  });
}

async function fetchTtsUrl(text: string, language: string, speakerId?: string): Promise<TtsResult> {
  if (quotaExhausted) return { fallback: true };
  const key = `${language}|${speakerId ?? "default"}|${text}`;
  const hit = audioCache.get(key);
  if (hit) return { url: hit };
  const r = await fetch(TTS_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      apikey: ANON,
      Authorization: `Bearer ${ANON}`,
    },
    body: JSON.stringify({ text, language, ...(speakerId ? { speaker_id: speakerId } : {}) }),
  });
  if (!r.ok) {
    const err = await r.text().catch(() => `HTTP ${r.status}`);
    throw new Error(err);
  }
  // Edge function returns JSON with { fallback: true } when quota/upstream fails.
  const ct = r.headers.get("Content-Type") ?? "";
  if (ct.includes("application/json")) {
    const data = await r.json().catch(() => null);
    if (data && data.fallback) {
      quotaExhausted = true;
      // eslint-disable-next-line no-console
      console.warn("[ghananlp-tts] quota/upstream unavailable — narration paused to avoid wrong browser voice:", data?.reason);
      return { fallback: true };
    }
    throw new Error(typeof data?.error === "string" ? data.error : "Unexpected JSON from TTS");
  }
  const blob = await r.blob();
  const url = URL.createObjectURL(blob);
  audioCache.set(key, url);
  return { url };
}

export function SoundProvider({ children }: PropsWithChildren) {
  const [enabled, setEnabled] = useState(false);
  const [settings, _setSettings] = useState<SoundSettings>(defaultSettings);
  const settingsRef = useRef(settings);
  settingsRef.current = settings;
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const reqIdRef = useRef(0);

  useEffect(() => {
    try {
      const raw = window.localStorage.getItem(SETTINGS_KEY);
      if (!raw) return;
      const parsed = JSON.parse(raw) as Partial<SoundSettings>;
      _setSettings({ ...defaultSettings, ...parsed });
    } catch {
      // ignore
    }
  }, []);

  const stopAudio = useCallback(() => {
    reqIdRef.current += 1; // invalidate any in-flight request
    const a = audioRef.current;
    if (a) {
      try {
        a.pause();
        a.currentTime = 0;
      } catch {
        // ignore
      }
    }
  }, []);

  // Stop narration on any click/tap so buttons always feel responsive
  useEffect(() => {
    const handler = () => stopAudio();
    document.addEventListener("pointerdown", handler, true);
    return () => document.removeEventListener("pointerdown", handler, true);
  }, [stopAudio]);

  // When KASA is on (or speaker changes while on), warm the route prompt
  // cache so navigation narration plays instantly without a network round-trip.
  const lastPrefetchedSpeakerRef = useRef<string | undefined | null>(null);
  useEffect(() => {
    if (!enabled) return;
    const speakerId = SPEAKER_IDS[settings.speaker];
    if (lastPrefetchedSpeakerRef.current === speakerId) return;
    lastPrefetchedSpeakerRef.current = speakerId;

    // Build the full prefetch queue: each route's full prompt + its segments.
    // Drop the full-prompt prefetch — speak() always plays segment-by-segment,
    // so warming the joined text just doubles the upstream load and was the
    // main cause of WORKER_RESOURCE_LIMIT / IDLE_TIMEOUT spikes.
    const queue: string[] = [];
    for (const p of ALL_ROUTE_PATHS) {
      const text = getRoutePrompt(p);
      if (!text) continue;
      for (const seg of splitForProsody(text)) queue.push(seg.text);
    }

    // Throttle to 2 in-flight requests so we never overwhelm the edge worker.
    let cancelled = false;
    const CONCURRENCY = 2;
    let i = 0;
    const worker = async () => {
      while (!cancelled && !quotaExhausted && i < queue.length) {
        const text = queue[i++];
        try { await fetchTtsUrl(text, "tw", speakerId); } catch { /* ignore */ }
      }
    };
    void Promise.all(Array.from({ length: CONCURRENCY }, worker));
    return () => { cancelled = true; };
  }, [enabled, settings.speaker]);

  const setSettings = useCallback((next: Partial<SoundSettings>) => {
    _setSettings((prev) => {
      const merged = { ...prev, ...next };
      try {
        window.localStorage.setItem(SETTINGS_KEY, JSON.stringify(merged));
      } catch {
        // ignore
      }
      return merged;
    });
  }, []);

  const toggle = useCallback(() => {
    setEnabled((v) => {
      const next = !v;
      if (!next) {
        stopAudio();
      } else {
        // Unlock audio inside the user gesture so later .play() calls are allowed.
        // We deliberately do NOT speak an "Akwaaba" confirmation here — the
        // RouteSoundPrompter watches `enabled` and will narrate the current page
        // immediately, which is what the user expects when they hit KASA.
        try {
          const a = new Audio();
          a.muted = true;
          a.play().catch(() => {});
          audioRef.current = a;
        } catch {
          // ignore
        }
      }
      return next;
    });
  }, [stopAudio]);

  const speak = useCallback(
    async (text: string) => {
      if (!text?.trim()) return;
      // Always use GhanaNLP TTS — never browser SpeechSynthesis (avoids voice conflict).
      try { window.speechSynthesis?.cancel(); } catch { /* ignore */ }

      stopAudio();
      const myId = ++reqIdRef.current;
      const speakerId = SPEAKER_IDS[settings.speaker];
      const baseRate = Math.max(0.5, Math.min(2, settings.rate));
      const segments = splitForProsody(text);

      try {
        // Fetch every segment up-front (cache makes this near-instant on repeat).
        const results = await Promise.all(
          segments.map((s) => fetchTtsUrl(s.text, "tw", speakerId)),
        );
        if (myId !== reqIdRef.current) return; // superseded

        // Chain playback with micro-pauses + per-segment rate variation so the
        // overall delivery sounds like a person rather than one flat blob.
        for (let i = 0; i < segments.length; i++) {
          if (myId !== reqIdRef.current) return;
          const seg = segments[i];
          const res = results[i];
          if ("fallback" in res) {
            // Quota exhausted / upstream down — do not use browser TTS because
            // it can sound like the wrong female voice. Wait for GhanaNLP quota/key.
            continue;
          } else {
            const a = new Audio(res.url);
            a.playbackRate = Math.max(0.5, Math.min(2, baseRate * seg.rateMul));
            audioRef.current = a;
            await new Promise<void>((resolve) => {
              const done = () => resolve();
              a.addEventListener("ended", done, { once: true });
              a.addEventListener("error", done, { once: true });
              a.play().catch(() => resolve());
            });
          }
          if (myId !== reqIdRef.current) return;
          if (seg.pauseAfterMs > 0) {
            await new Promise((r) => setTimeout(r, seg.pauseAfterMs));
          }
        }
      } catch (err) {
        // eslint-disable-next-line no-console
        console.warn("[ghananlp-tts] failed:", err);
      }
    },
    [settings, stopAudio],
  );

  const stop = useCallback(() => stopAudio(), [stopAudio]);

  // Play a static audio file URL (e.g. a pre-recorded route narration .ogg).
  // Uses the same audioRef + reqId machinery so click-to-stop and toggle work.
  const playUrl = useCallback(
    (url: string) => {
      if (!url) return;
      try { window.speechSynthesis?.cancel(); } catch { /* ignore */ }
      stopAudio();
      const myId = ++reqIdRef.current;
      const a = new Audio(url);
      a.playbackRate = Math.max(0.5, Math.min(2, settingsRef.current.rate));
      audioRef.current = a;
      a.play().catch(() => {});
      // If a newer request comes in, stopAudio() will pause this one.
      void myId;
    },
    [stopAudio],
  );

  const value = useMemo(
    () => ({ enabled, toggle, speak, playUrl, stop, settings, setSettings }),
    [enabled, toggle, speak, playUrl, stop, settings, setSettings],
  );

  return <SoundContext.Provider value={value}>{children}</SoundContext.Provider>;
}

export function useSound() {
  const ctx = useContext(SoundContext);
  if (!ctx) {
    return {
      enabled: false,
      toggle: () => {},
      speak: () => {},
      playUrl: () => {},
      stop: () => {},
      settings: defaultSettings,
      setSettings: () => {},
    };
  }
  return ctx;
}
