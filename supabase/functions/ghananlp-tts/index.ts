// GhanaNLP Text-to-Speech proxy with Primary/Secondary key fallback
// Docs: https://translation.ghananlp.org/api-details#api=ghananlp-text-to-speech-api
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

async function callTts(key: string, body: unknown, signal?: AbortSignal) {
  return await fetch("https://translation-api.ghananlp.org/tts/v1/tts", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Cache-Control": "no-cache",
      "Ocp-Apim-Subscription-Key": key,
    },
    body: JSON.stringify(body),
    signal,
  });
}

// Hard cap on a single upstream attempt so we never hold a worker for the
// full 150s idle limit if GhanaNLP is slow/hung.
const UPSTREAM_TIMEOUT_MS = 25_000;
function withTimeout(ms: number) {
  const ctrl = new AbortController();
  const t = setTimeout(() => ctrl.abort(), ms);
  return { signal: ctrl.signal, clear: () => clearTimeout(t) };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: corsHeaders });

  try {
    const PRIMARY = Deno.env.get("GHANANLP_API_KEY");
    const SECONDARY = Deno.env.get("GHANANLP_API_KEY_SECONDARY");
    if (!PRIMARY && !SECONDARY) throw new Error("No GhanaNLP API keys configured");

    const { text, language = "tw", speaker_id } = await req.json();
    if (!text || typeof text !== "string") {
      return new Response(JSON.stringify({ error: "Missing 'text'" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const payload: Record<string, unknown> = { text, language };
    if (speaker_id) payload.speaker_id = speaker_id;

    let r: Response | null = null;
    let usedKey: "primary" | "secondary" | null = null;

    if (PRIMARY) {
      const t = withTimeout(UPSTREAM_TIMEOUT_MS);
      try {
        r = await callTts(PRIMARY, payload, t.signal);
      } catch (_e) {
        r = null;
      } finally {
        t.clear();
      }
      usedKey = "primary";
    }
    // Fallback to secondary on auth/quota failure or upstream timeout/error
    if ((!r || [401, 403, 429, 500, 502, 503, 504].includes(r.status)) && SECONDARY) {
      const t = withTimeout(UPSTREAM_TIMEOUT_MS);
      try {
        r = await callTts(SECONDARY, payload, t.signal);
      } catch (_e) {
        // keep r as previous
      } finally {
        t.clear();
      }
      usedKey = "secondary";
    }

    if (!r) {
      // Upstream timed out on both keys — signal fallback (200) so the client
      // pauses narration instead of surfacing a 504 error / blank screen.
      return new Response(
        JSON.stringify({
          fallback: true,
          reason: "UPSTREAM_TIMEOUT",
          usedKey,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (!r.ok) {
      const errText = await r.text();
      // Quota / auth / upstream-degraded → return 200 with a fallback signal so
      // the client switches to browser SpeechSynthesis instead of crashing.
      const isQuota = r.status === 403 || r.status === 429;
      const isUpstreamDown = r.status >= 500;
      if (isQuota || isUpstreamDown) {
        return new Response(
          JSON.stringify({
            fallback: true,
            reason: isQuota ? "QUOTA_EXCEEDED" : "SERVICE_UNAVAILABLE",
            upstreamStatus: r.status,
            usedKey,
            message: errText,
          }),
          { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }
      return new Response(
        JSON.stringify({ error: `GhanaNLP ${r.status}: ${errText}`, usedKey }),
        { status: r.status, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const audio = await r.arrayBuffer();
    return new Response(audio, {
      status: 200,
      headers: {
        ...corsHeaders,
        "Content-Type": r.headers.get("Content-Type") ?? "audio/wav",
        "X-Used-Key": usedKey ?? "unknown",
      },
    });
  } catch (e) {
    const msg = e instanceof Error ? e.message : "Unknown error";
    return new Response(JSON.stringify({ error: msg }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
