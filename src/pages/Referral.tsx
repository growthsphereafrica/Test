import { useCallback, useMemo, useState } from "react";
import AppShell from "@/components/sika/AppShell";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { useToast } from "@/hooks/use-toast";

import { useRegisterPageActions } from "@/sika/usePageActions";
import { Copy, MessageCircle, Share2, Users, Download } from "lucide-react";
import { useReferral } from "@/sika/useReferral";
import { QRCodeCanvas } from "qrcode.react";

export default function Referral() {
  const { toast } = useToast();
  const { referralCode: code, stats, loading } = useReferral();

  const [copied, setCopied] = useState(false);

  const signupLink = `${window.location.origin}/login?ref=${encodeURIComponent(code)}`;
  const shareText = `🟢 Try *Business Padi* — the easiest way to track your sales & costs!\n\nSign up free with my link:\n👉 ${signupLink}\n\nReferral code: *${code}*\n\n📱 Works on any phone. Voice commands in Twi! 🇬🇭`;

  const shareOnWhatsApp = useCallback(() => {
    const encoded = encodeURIComponent(shareText);
    window.open(`https://wa.me/?text=${encoded}`, "_blank");
  }, [shareText]);

  const copyCode = useCallback(async () => {
    try {
      await navigator.clipboard.writeText(code);
      setCopied(true);
      toast({ title: "Ayi adi! / Copied!", description: "Referral code ayi adi. / Code copied." });
      setTimeout(() => setCopied(false), 2000);
    } catch {
      toast({ title: "Asɛm bi aba / Error", description: "Ɛntumi anyi. Kyɛ mu mmom. / Could not copy." });
    }
  }, [code, toast]);

  const copyMessage = useCallback(async () => {
    try {
      await navigator.clipboard.writeText(shareText);
      toast({ title: "Ayi adi! / Copied!", description: "Nkra ayi adi — fa to baabiara. / Message copied." });
    } catch {
      toast({ title: "Asɛm bi aba / Error", description: "Ɛntumi anyi adi. / Could not copy." });
    }
  }, [shareText, toast]);

  const nativeShare = useCallback(async () => {
    if (navigator.share) {
      try {
        await navigator.share({ title: "Business Padi", text: shareText });
      } catch {}
    } else {
      copyMessage();
    }
  }, [shareText, copyMessage]);

  useRegisterPageActions([
    { key: "1", label: "Kyɛ wɔ WhatsApp", action: shareOnWhatsApp },
    { key: "2", label: "Kyɛ wɔ apps foforɔ", action: nativeShare },
    { key: "3", label: "Copy nkra", action: copyMessage },
  ], [shareOnWhatsApp, nativeShare, copyMessage]);

  return (
    <AppShell>
      <header className="text-center">
        <div className="flex items-center justify-center gap-2">
          <NumberBadge n="6" highlight />
          <h1 className="text-2xl font-black tracking-tight">FRƐFRƐ / REFERRAL</h1>
        </div>
        <p className="mt-2 text-xs font-semibold tracking-[0.35em] text-muted-foreground">
          KYƐ NA NYA / SHARE & EARN
        </p>
      </header>

      <section className="mt-6 space-y-4">
        {/* Download QR code */}
        <Card className="rounded-3xl border-border p-6 shadow-soft text-center">
          <div className="mx-auto grid h-14 w-14 place-items-center rounded-full bg-primary/10">
            <Download className="h-7 w-7 text-primary" />
          </div>
          <h2 className="mt-3 text-sm font-extrabold tracking-tight">
            Download Business Padi
          </h2>
          <p className="mt-1 text-xs text-muted-foreground">
            Scan wo QR code no na wo download app no. / Scan to download the app.
          </p>
          <div className="mt-3 grid place-items-center">
            <div className="rounded-2xl border border-border bg-background p-2.5 shadow-soft">
              <QRCodeCanvas value={signupLink} size={150} includeMargin />
            </div>
          </div>
          <div className="mt-3 flex justify-center gap-2">
            <a href="#" className="rounded-xl bg-foreground px-4 py-2 text-[10px] font-extrabold tracking-wide text-background">
              ▶ Google Play
            </a>
            <a href="#" className="rounded-xl bg-foreground px-4 py-2 text-[10px] font-extrabold tracking-wide text-background">
               App Store
            </a>
          </div>
        </Card>

        {/* Referral code display */}
        <Card className="rounded-3xl border-border p-5 shadow-soft text-center">
          <div className="mx-auto grid h-12 w-12 place-items-center rounded-full bg-primary/10">
            <Users className="h-6 w-6 text-primary" />
          </div>

          <div className="mt-4 text-sm font-extrabold tracking-wide text-muted-foreground">
            Wo Referral Code / Your Code
          </div>

          <div className="mt-2 inline-flex items-center gap-2 rounded-2xl border-2 border-dashed border-primary/40 bg-primary/5 px-6 py-3">
            <span className="text-2xl font-black tracking-widest text-primary">{code}</span>
            <Button
              size="sm"
              variant="ghost"
              onClick={copyCode}
              className="h-8 w-8 rounded-full p-0"
              aria-label="Yi code adi / Copy code"
            >
              <Copy className="h-4 w-4" />
            </Button>
          </div>
          {copied && <div className="mt-1 text-xs font-bold text-primary">Ayi adi! / Copied! ✓</div>}
        </Card>

        {/* Share buttons */}
        <Card className="rounded-3xl border-border p-5 shadow-soft">
          <div className="text-sm font-extrabold tracking-wide">
            Kyɛ ma wo nnamfoɔ / Share with friends
          </div>
          <p className="mt-1 text-xs text-muted-foreground">
            Frɛ wo nnamfoɔ na wɔn nso bedi Business Padi ho dwuma.
          </p>

          <div className="mt-4 grid gap-3">
            <Button
              onClick={shareOnWhatsApp}
              className="h-14 rounded-2xl text-base font-extrabold tracking-wide"
            >
              <NumberBadge n="1" highlight size="sm" />
              <MessageCircle className="mx-2 h-5 w-5" />
              Kyɛ wɔ WhatsApp / Share on WhatsApp
            </Button>

            <Button
              variant="secondary"
              onClick={nativeShare}
              className="h-12 rounded-2xl text-sm font-extrabold tracking-wide"
            >
              <NumberBadge n="2" size="sm" />
              <Share2 className="mx-2 h-4 w-4" />
              Kyɛ wɔ apps foforɔ / Share via apps
            </Button>

            <Button
              variant="secondary"
              onClick={copyMessage}
              className="h-12 rounded-2xl text-sm font-extrabold tracking-wide"
            >
              <NumberBadge n="3" size="sm" />
              <Copy className="mx-2 h-4 w-4" />
              Yi nkra adi / Copy message
            </Button>
          </div>
        </Card>

        {/* Preview of what gets shared */}
        <Card className="rounded-3xl border-border p-5 shadow-soft">
          <div className="mb-2 text-sm font-extrabold tracking-wide">
            Deɛ wɔbɛhwɛ / Preview
          </div>
          <div className="whitespace-pre-wrap rounded-2xl bg-muted/30 p-4 text-sm leading-relaxed text-foreground">
            {shareText}
          </div>
        </Card>

        <div className="grid gap-3">
          <a
            href="/"
            className="flex h-14 w-full items-center justify-center gap-2 rounded-2xl border border-border bg-secondary text-base font-extrabold tracking-wide text-secondary-foreground shadow-soft"
          >
            <NumberBadge n="0" size="sm" />
            SAN KƆ AKYI / GO BACK
          </a>
        </div>
      </section>
    </AppShell>
  );
}
