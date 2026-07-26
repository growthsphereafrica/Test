// Pre-recorded Twi narrations per route. When a route has an audio asset here,
// RouteSoundPrompter plays it directly instead of synthesizing via GhanaNLP TTS.
// Settings, History, and number-entry narrations will be added later.
import home from "@/assets/narration/home.ogg";
import dashboard from "@/assets/narration/dashboard.ogg";
import stock from "@/assets/narration/stock.ogg";
import cost from "@/assets/narration/cost.ogg";
import sales from "@/assets/narration/sales.ogg";
import receipt from "@/assets/narration/receipt.ogg";
import referral from "@/assets/narration/referral.ogg";
import help from "@/assets/narration/help.ogg";
import settings from "@/assets/narration/settings.ogg";
import history from "@/assets/narration/history.ogg";
import numberEntry from "@/assets/narration/number-entry.ogg";

export const ROUTE_AUDIO: Record<string, string> = {
  "/": home,
  "/dashboard": dashboard,
  "/inventory": stock,
  "/record/cost": cost,
  "/record/sale": sales,
  "/receipt": receipt,
  "/referral": referral,
  "/help": help,
  "/settings": settings,
  "/history": history,
  "/login": numberEntry,
  "/type": numberEntry,
};

export function getRouteAudio(pathname: string): string | undefined {
  return ROUTE_AUDIO[pathname];
}
