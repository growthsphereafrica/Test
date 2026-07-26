// GhanaNLP Translation proxy
// Docs: https://translation.ghananlp.org/api-details#api=ghananlp-translation-webservice-api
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

    const body = await req.json().catch(() => ({}));
    const text = (body.text ?? body.in ?? "").toString().trim();
    const lang = (body.lang ?? "en-tw").toString(); // e.g. en-tw, tw-en, en-ee, en-gaa

    if (!text) {
      return new Response(JSON.stringify({ error: "Missing 'text'" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const r = await fetch("https://translation-api.ghananlp.org/v1/translate", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Cache-Control": "no-cache",
        "Ocp-Apim-Subscription-Key": KEY,
      },
      body: JSON.stringify({ in: text, lang }),
    });

    const raw = await r.text();
    return new Response(raw, {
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
