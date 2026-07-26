import { useCallback, useEffect, useState } from "react";
import { useNavigate, useSearchParams } from "react-router-dom";
import AppShell from "@/components/sika/AppShell";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { useToast } from "@/hooks/use-toast";
import { supabase } from "@/integrations/supabase/client";

export default function Login() {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const { toast } = useToast();
  const [phone, setPhone] = useState("");
  const [referralCode, setReferralCode] = useState("");
  const [isSignUp, setIsSignUp] = useState(false);
  const [busy, setBusy] = useState(false);

  // Auto-fill referral code from URL and switch to sign-up mode
  useEffect(() => {
    const ref = searchParams.get("ref");
    if (ref) {
      setReferralCode(ref.toUpperCase());
      setIsSignUp(true);
    }
  }, [searchParams]);

  const digits = phone.replace(/\D/g, "");
  const valid = digits.length >= 9;

  const handleSubmit = useCallback(async () => {
    if (!valid) {
      toast({ title: "Check number", description: "Enter a valid phone number." });
      return;
    }
    setBusy(true);

    try {
      const body: Record<string, string> = { digits, action: isSignUp ? "signup" : "signin" };
      if (isSignUp && referralCode.trim()) {
        body.referralCode = referralCode.trim().toUpperCase();
      }

      const { data, error } = await supabase.functions.invoke("phone-auth", { body });

      if (error || data?.error) {
        toast({ variant: "destructive", title: isSignUp ? "Sign up failed" : "Login failed", description: data?.error || error?.message || "Unknown error" });
        setBusy(false);
        return;
      }

      if (data?.session) {
        await supabase.auth.setSession({
          access_token: data.session.access_token,
          refresh_token: data.session.refresh_token,
        });
      }

      toast({ title: isSignUp ? "✓ Account created" : "✓ Welcome back!" });
      navigate("/");
    } catch (e: any) {
      toast({ variant: "destructive", title: "Error", description: e.message });
    } finally {
      setBusy(false);
    }
  }, [phone, digits, valid, isSignUp, referralCode, toast, navigate]);

  return (
    <AppShell showHomeBanner={false}>
      <header className="pt-2 text-center">
        <h1 className="text-3xl font-black tracking-tight">{isSignUp ? "Yɛ Account / Sign Up" : "Bra mu / Login"}</h1>
        <p className="mt-2 text-xs font-semibold tracking-[0.35em] text-muted-foreground">BUSINESS PADI</p>
      </header>

      <section className="mt-5 space-y-3">
        <Card className="rounded-3xl border-border bg-card p-5 shadow-soft">
          <div className="space-y-3">
            <div>
              <label className="text-xs font-semibold tracking-wide text-muted-foreground">Telefon Nɔma / Phone Number</label>
              <Input
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                type="tel"
                inputMode="tel"
                placeholder="024 000 0000"
                className="mt-1 rounded-2xl text-lg tracking-wider"
              />
              <p className="mt-1 text-[10px] text-muted-foreground">Wo nɔma no yɛ wo password. / Your number is your password.</p>
            </div>

            {isSignUp && (
              <div>
                <label className="text-xs font-semibold tracking-wide text-muted-foreground">Referral Code (optional)</label>
                <Input
                  value={referralCode}
                  onChange={(e) => setReferralCode(e.target.value)}
                  placeholder="BP-XXXX"
                  className="mt-1 rounded-2xl text-lg tracking-wider uppercase"
                />
                <p className="mt-1 text-[10px] text-muted-foreground">Sɛ obi akyɛ wo code a, fa to ha. / Enter a friend's code if you have one.</p>
              </div>
            )}

            <Button
              type="button"
              className="w-full rounded-full"
              disabled={busy || !valid}
              onClick={handleSubmit}
            >
              <NumberBadge n="1" size="sm" highlight />
              <span className="ml-2">{busy ? "..." : isSignUp ? "Yɛ Account / Sign Up" : "Bra mu / Login"}</span>
            </Button>

            <button
              type="button"
              className="w-full text-center text-sm font-semibold text-primary"
              onClick={() => setIsSignUp((p) => !p)}
            >
              {isSignUp ? "Wo wɔ account? Bra mu / Already have account? Login" : "Yɛ account foforɔ / Create new account"}
            </button>
          </div>
        </Card>
      </section>
    </AppShell>
  );
}
