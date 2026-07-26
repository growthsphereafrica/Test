/**
 * Per-route Twi narration prompts.
 * Extracted so both RouteSoundPrompter and the prefetcher can share them.
 *
 * Pause technique: GhanaNLP TTS doesn't parse SSML, but it honours punctuation.
 * We wrap each "Mea <number>" with em-dashes + commas so the TTS engine inserts
 * a short natural pause around the number-to-press, making it stand out.
 */

const M = (n: string) => `Mea — ${n} —`;

export function getRoutePrompt(pathname: string): string | null {
  if (pathname === "/") {
    return (
      "Akwaaba. Yɛma w'akwaaba ba Business Padi so. Mea nea wopɛ. " +
      `Sɛ wopɛ Adwuma Ho Nsɛm a, ${M("baako")}. ` +
      `Sɛ wopɛ Stock a, ${M("mmienu")}. ` +
      `Sɛ wopɛ sɛ wotua ka a, ${M("mmiɛnsa")}. ` +
      `Sɛ wopɛ sɛ wotwerɛ nneɛma a woatɔn a, ${M("anan")}. ` +
      `Sɛ wopɛ Receipt a, ${M("nnum")}. ` +
      `Sɛ wopɛ sɛ wode Business Padi ho nkɔmmɔ kyerɛ obi a, ${M("nsia")}. ` +
      `Sɛ wopɛ Mboa a, ${M("nson")}. ` +
      `Sɛ wopɛ Nhyehyɛeɛ a ɛfa Business Padi ho a, ${M("nwɔtwe")}. ` +
      `${M("K")}, sɛ wopɛ sɛ wokasa anaa wodum nne no a.`
    );
  }
  if (pathname === "/dashboard") {
    return (
      "W'adwuma ho nsɛm. Sika a w'anya, ɛka a w'abɔ, ne mfasoɔ a w'anya. " +
      `${M("baako")}, na hwɛ bosome yi mu. ` +
      `${M("mmienu")}, na hwɛ afe yi mu. ` +
      `${M("mmiɛnsa")}, na hwɛ ne nyinaa. ` +
      `${M("zero")}, na san kɔ w'akyi.`
    );
  }
  if (pathname === "/inventory") {
    return (
      "Stock ne nneɛma a wowɔ hɔ. Wo nneɛma nyinaa wowɔ ha. " +
      `${M("baako")}, na fa nneɛma foforɔ gu mu. ` +
      `${M("mmienu")}, na kasa fa stock no ho. ` +
      `${M("zero")}, na san kɔ akyi.`
    );
  }
  if (pathname === "/record/cost") {
    return (
      "Twerɛ ka a wobo. " +
      `${M("baako")}, na kasa ma yɛntwerɛ. ` +
      `${M("mmienu")}, na woankasa kyerɛ. ` +
      `${M("zero")}, na san kɔ akyi.`
    );
  }
  if (pathname === "/record/sale") {
    return (
      "Twerɛ nneɛma a woatɔn. " +
      `${M("baako")}, na kasa ma yɛntwerɛ. ` +
      `${M("mmienu")}, na woankasa kyerɛ. ` +
      `${M("zero")}, na san kɔ akyi.`
    );
  }
  if (pathname === "/receipt") {
    return (
      "Receipt. Wo receipt nyinaa wɔ ha. " +
      `${M("baako")}, na fa picture no kɔ WhatsApp so. ` +
      `${M("mmienu")}, na save picture no. ` +
      `${M("zero")}, na san kɔ akyi.`
    );
  }
  if (pathname === "/referral") {
    return (
      "Nkamfo. Fa wo referral code ma wo nnamfoɔ. " +
      `${M("baako")}, na fa kɔ WhatsApp so. ` +
      `${M("mmienu")}, na fa kɔ app foforɔ so. ` +
      `${M("mmiɛnsa")}, na copy code no. ` +
      `${M("zero")}, na san kɔ akyi.`
    );
  }
  if (pathname === "/help") {
    return (
      "Mboa. Hwɛ video yi na sua sɛnea wobɛdi Business Padi ho dwuma. " +
      `${M("baako")}, na frɛ mboa. ` +
      `${M("mmienu")}, na kɔ Nhyehyɛeɛ a ɛfa Business Padi ho. ` +
      `${M("zero")}, na san kɔ w'akyi.`
    );
  }
  if (pathname === "/settings") {
    return (
      "Nhyehyɛeɛ. Sesa wo kasa, subscription, ne phone nnoɔma. " +
      `${M("baako")}, na save nsakraeɛ no. ` +
      `${M("mmienu")}, na sɔ anaa dum nne no. ` +
      `${M("zero")}, na san kɔ akyi.`
    );
  }
  if (pathname === "/history") {
    return `Nsɛm a atwam. Wo transactions nyinaa wɔ ha. ${M("zero")}, na san kɔ akyi.`;
  }
  if (pathname === "/login") {
    return `Bɔ wo phone number. ${M("baako")}, na bra mu.`;
  }
  return null;
}

export const ALL_ROUTE_PATHS = [
  "/",
  "/dashboard",
  "/inventory",
  "/record/cost",
  "/record/sale",
  "/receipt",
  "/referral",
  "/help",
  "/settings",
  "/history",
  "/login",
] as const;
