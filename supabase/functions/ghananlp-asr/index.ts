// GhanaNLP Automatic Speech Recognition proxy
// Docs: https://translation.ghananlp.org/api-details#api=ghananlp-automatic-speech-recognition-api-v1
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: corsHeaders });

  try {
    const KEY = Deno.env.get("GHANANLP_API_KEY");
    if (!KEY) throw new Error("GHANANLP_API_KEY is not configured");

    const url = new URL(req.url);
    const language = url.searchParams.get("language") ?? "tw";

    const audio = await req.arrayBuffer();
    if (!audio.byteLength) {
      return new Response(JSON.stringify({ error: "Empty audio body" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const contentType = req.headers.get("Content-Type") ?? "audio/wav";

    const r = await fetch(
      `https://translation-api.ghananlp.org/asr/v1/transcribe?language=${encodeURIComponent(language)}`,
      {
        method: "POST",
        headers: {
          "Content-Type": contentType,
          "Cache-Control": "no-cache",
          "Ocp-Apim-Subscription-Key": KEY,
        },
        body: audio,
      },
    );

    const text = await r.text();
    return new Response(text, {
      status: r.status,
      headers: {
        ...corsHeaders,
        "Content-Type": r.headers.get("Content-Type") ?? "application/json",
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
