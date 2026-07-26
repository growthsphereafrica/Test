import { useEffect } from "react";
import { useLocation } from "react-router-dom";
import { useSound } from "@/sika/sound";
import { getRoutePrompt } from "@/sika/routePrompts";
import { getRouteAudio } from "@/sika/routeAudio";

export function RouteSoundPrompter() {
  const location = useLocation();
  const { enabled, speak, playUrl } = useSound();

  useEffect(() => {
    if (!enabled) return;
    // Prefer pre-recorded audio for this route; fall back to GhanaNLP TTS.
    const audioUrl = getRouteAudio(location.pathname);
    if (audioUrl) {
      playUrl(audioUrl);
      return;
    }
    const text = getRoutePrompt(location.pathname);
    if (text) speak(text);
  }, [location.pathname, enabled]);

  return null;
}
