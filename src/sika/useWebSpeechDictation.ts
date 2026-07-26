import { useCallback, useEffect, useMemo, useRef, useState } from "react";

type SpeechRecognitionType = typeof window & {
  SpeechRecognition?: any;
  webkitSpeechRecognition?: any;
};

function pickLang(preferred: string): string {
  // Chrome's recognition service is much more reliable with en-US/en-GB.
  // en-GH can start and then immediately abort on some devices.
  if (preferred === "en-US" || preferred === "en-GB") return preferred;
  return "en-US";
}

export function useWebSpeechDictation({ lang }: { lang: string }) {
  const recognitionRef = useRef<any>(null);
  const isListeningRef = useRef(false);
  const manualStopRef = useRef(false);
  const transcriptRef = useRef("");
  const finalTextRef = useRef("");
  const heardSpeechRef = useRef(false);
  const finalizeTimerRef = useRef<number | null>(null);

  const [isSupported] = useState(() => {
    const w = window as SpeechRecognitionType;
    return Boolean(w.SpeechRecognition || w.webkitSpeechRecognition);
  });
  const [isListening, setIsListening] = useState(false);
  const [partial, setPartial] = useState("");
  const [finalText, setFinalText] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [confidence, setConfidence] = useState<number | null>(null);
  const [status, setStatus] = useState<"idle" | "starting" | "listening" | "hearing" | "done" | "error">("idle");

  // Cleanup on unmount
  useEffect(() => {
    return () => {
      isListeningRef.current = false;
      manualStopRef.current = true;
      if (finalizeTimerRef.current != null) window.clearTimeout(finalizeTimerRef.current);
      try { recognitionRef.current?.abort?.(); } catch { /* ignore */ }
    };
  }, []);

  const promoteBestTranscript = useCallback(() => {
    const best = (finalTextRef.current || transcriptRef.current).trim();
    if (!best) return false;
    setPartial("");
    setFinalText(best);
    setStatus("done");
    return true;
  }, []);

  const clearFinalizeTimer = useCallback(() => {
    if (finalizeTimerRef.current == null) return;
    window.clearTimeout(finalizeTimerRef.current);
    finalizeTimerRef.current = null;
  }, []);

  const createAndBind = useCallback(() => {
    const w = window as SpeechRecognitionType;
    const Ctor = w.SpeechRecognition || w.webkitSpeechRecognition;
    if (!Ctor) return null;

    const rec = new Ctor();
    rec.lang = pickLang(lang);
    rec.interimResults = true;
    rec.continuous = false;
    rec.maxAlternatives = 1;

    rec.onstart = () => {
      if (recognitionRef.current !== rec) return;
      console.log("[Voice] recognition started, lang:", rec.lang);
      setStatus("listening");
      setIsListening(true);
    };

    rec.onaudiostart = () => {
      if (recognitionRef.current !== rec) return;
      console.log("[Voice] audio input started");
      setStatus("hearing");
    };

    rec.onspeechstart = () => {
      if (recognitionRef.current !== rec) return;
      console.log("[Voice] speech detected");
      heardSpeechRef.current = true;
      setStatus("hearing");
    };

    const scheduleFinalize = () => {
      clearFinalizeTimer();
      finalizeTimerRef.current = window.setTimeout(() => {
        if (recognitionRef.current !== rec || !isListeningRef.current || manualStopRef.current) return;
        try { rec.stop(); } catch { /* ignore */ }
      }, 900);
    };

    rec.onspeechend = () => {
      if (recognitionRef.current !== rec) return;
      console.log("[Voice] speech ended, finalizing");
      scheduleFinalize();
    };

    rec.onsoundend = () => {
      if (recognitionRef.current !== rec) return;
      if (transcriptRef.current.trim()) scheduleFinalize();
    };

    rec.onend = () => {
      if (recognitionRef.current !== rec) return;
      console.log("[Voice] recognition ended, shouldRestart:", isListeningRef.current);
      clearFinalizeTimer();
      isListeningRef.current = false;
      setIsListening(false);
      const hadTranscript = promoteBestTranscript();
      if (!hadTranscript) {
        if (heardSpeechRef.current) {
          setStatus("error");
          setError("I heard your voice, but could not turn it into words. Tap again and speak clearly.");
        } else {
          setStatus((current) => (current === "error" || current === "done" ? current : "idle"));
        }
      }
    };

    rec.onnomatch = () => {
      if (recognitionRef.current !== rec) return;
      console.log("[Voice] speech heard but no words matched");
      if (promoteBestTranscript()) return;
      setStatus("error");
      setError("I heard your voice, but could not turn it into words. Tap again and speak clearly.");
    };

    rec.onerror = (e: any) => {
      if (recognitionRef.current !== rec) return;
      const code = e?.error ?? "speech_error";
      console.warn("[Voice] error:", code);

      if (code === "not-allowed" || code === "service-not-allowed") {
        isListeningRef.current = false;
        setIsListening(false);
        setStatus("error");
        setError("Mic permission denied. Check browser settings.");
        return;
      }
      if (code === "no-speech") {
        if (promoteBestTranscript()) return;
        isListeningRef.current = false;
        setIsListening(false);
        setStatus("error");
        setError(heardSpeechRef.current ? "I heard sound, but could not turn it into words. Tap again and speak clearly." : "I didn’t hear anything. Tap to speak again.");
        return;
      }
      if (code === "aborted") {
        isListeningRef.current = false;
        setIsListening(false);
        if (!manualStopRef.current) {
          setStatus("error");
          setError("Voice stopped before hearing speech. Tap again and speak after the mic opens.");
        }
        return;
      }
      if (code === "network") {
        // Network issue — try to continue
        console.warn("[Voice] network error, will retry on next restart");
        setStatus("error");
        setError("Voice service is not reachable. Check your internet and try again.");
        return;
      }
      setStatus("error");
      setError(String(code));
    };

    rec.onresult = (e: any) => {
      if (recognitionRef.current !== rec) return;
      let interim = "";
      let final = "";
      let maxConf = 0;
      for (let i = 0; i < e.results.length; i++) {
        const r = e.results[i];
        const alt = r?.[0];
        const t = alt?.transcript ?? "";
        const c = typeof alt?.confidence === "number" ? alt.confidence : 0;
        if (c > maxConf) maxConf = c;
        if (r.isFinal) final += t;
        else interim += t;
      }
      const fullTranscript = `${final} ${interim}`.trim();
      if (fullTranscript) transcriptRef.current = fullTranscript;
      if (final.trim()) finalTextRef.current = final.trim();
      if (fullTranscript) console.log("[Voice] transcript:", fullTranscript);
      if (maxConf > 0) setConfidence(maxConf);
      if (interim) setPartial(interim.trim());
      if (final) {
        setPartial("");
        setStatus("done");
        setFinalText(final.trim());
      }
    };

    return rec;
  }, [clearFinalizeTimer, lang, promoteBestTranscript]);

  /** Must be called from a direct user gesture (click/tap handler). */
  const start = useCallback(() => {
    if (!isSupported) return;
    if (isListeningRef.current) return;

    setError(null);
    setPartial("");
    setFinalText("");
    transcriptRef.current = "";
    finalTextRef.current = "";
    heardSpeechRef.current = false;
    clearFinalizeTimer();
    setConfidence(null);
    setStatus("starting");

    const rec = createAndBind();
    if (!rec) return;
    recognitionRef.current = rec;
    manualStopRef.current = false;
    isListeningRef.current = true;

    try {
      rec.start();
    } catch (err: any) {
      console.error("[Voice] start failed:", err);
      setError("Could not start voice. Try again.");
      isListeningRef.current = false;
      setIsListening(false);
      setStatus("error");
    }
  }, [clearFinalizeTimer, createAndBind, isSupported]);

  const stop = useCallback(() => {
    console.log("[Voice] stop requested");
    manualStopRef.current = true;
    isListeningRef.current = false;
    clearFinalizeTimer();
    try {
      recognitionRef.current?.stop?.();
    } catch {
      // ignore
    }
    const hadTranscript = promoteBestTranscript();
    if (!hadTranscript && heardSpeechRef.current) {
      window.setTimeout(() => {
        if (finalTextRef.current || transcriptRef.current) return;
        setStatus("error");
        setError("I heard your voice, but could not turn it into words. Tap again and speak clearly.");
      }, 1200);
    }
    setIsListening(false);
    setStatus((current) => (current === "done" ? "done" : "idle"));
  }, [clearFinalizeTimer, promoteBestTranscript]);

  const reset = useCallback(() => {
    transcriptRef.current = "";
    finalTextRef.current = "";
    heardSpeechRef.current = false;
    clearFinalizeTimer();
    setPartial("");
    setFinalText("");
    setError(null);
    setConfidence(null);
    setStatus("idle");
  }, [clearFinalizeTimer]);

  return useMemo(
    () => ({ isSupported, isListening, partial, finalText, error, confidence, status, start, stop, reset }),
    [isSupported, isListening, partial, finalText, error, confidence, status, start, stop, reset],
  );
}
