import { useCallback, useEffect, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/sika/useAuth";

export type Plan = "free" | "paid";
export type BillingCycle = "monthly" | "yearly";

export interface SubscriptionData {
  plan: Plan;
  billing_cycle: BillingCycle;
  trial_started_at: string;
  paid_at: string | null;
  price_monthly: number;
  price_yearly: number;
}

function getTrialInfo(trialStartedAt: string) {
  const start = new Date(trialStartedAt);
  const now = new Date();
  const diffMs = now.getTime() - start.getTime();
  const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24));
  const diffMonths = diffDays / 30.44; // avg days per month

  const trialEndDate = new Date(start);
  trialEndDate.setMonth(trialEndDate.getMonth() + 3);
  const daysRemaining = Math.max(0, Math.ceil((trialEndDate.getTime() - now.getTime()) / (1000 * 60 * 60 * 24)));

  return {
    daysSinceStart: diffDays,
    monthsSinceStart: diffMonths,
    isInTrial: diffMonths < 3,
    trialExpired: diffMonths >= 3,
    daysRemaining,
    trialEndDate,
    // Notification phase: month 2+ = start showing warnings
    shouldShowWarning: diffMonths >= 2,
    // Weekly notice phase: month 2-3
    isWeeklyNoticePhase: diffMonths >= 2 && diffMonths < 3,
  };
}

export function useSubscription() {
  const { user } = useAuth();
  const [sub, setSub] = useState<SubscriptionData | null>(null);
  const [loading, setLoading] = useState(true);

  const fetchSub = useCallback(async () => {
    if (!user) return;
    const { data } = await supabase
      .from("subscriptions")
      .select("plan, billing_cycle, trial_started_at, paid_at, price_monthly, price_yearly")
      .eq("user_id", user.id)
      .maybeSingle();
    if (data) {
      setSub(data as SubscriptionData);
    } else {
      // Auto-create if missing (for existing users before migration)
      await supabase.from("subscriptions").insert({ user_id: user.id });
      const { data: newData } = await supabase
        .from("subscriptions")
        .select("plan, billing_cycle, trial_started_at, paid_at, price_monthly, price_yearly")
        .eq("user_id", user.id)
        .maybeSingle();
      if (newData) setSub(newData as SubscriptionData);
    }
    setLoading(false);
  }, [user]);

  useEffect(() => { fetchSub(); }, [fetchSub]);

  const trial = sub ? getTrialInfo(sub.trial_started_at) : null;
  const isPaid = sub?.plan === "paid";
  const isLocked = !isPaid && (trial?.trialExpired ?? false);

  const updatePlan = useCallback(async (plan: Plan) => {
    if (!user) return;
    const updates: any = { plan, updated_at: new Date().toISOString() };
    if (plan === "paid") updates.paid_at = new Date().toISOString();
    await supabase.from("subscriptions").update(updates).eq("user_id", user.id);
    await fetchSub();
  }, [user, fetchSub]);

  const updateBillingCycle = useCallback(async (cycle: BillingCycle) => {
    if (!user) return;
    await supabase.from("subscriptions").update({ billing_cycle: cycle, updated_at: new Date().toISOString() }).eq("user_id", user.id);
    await fetchSub();
  }, [user, fetchSub]);

  const currentPrice = sub
    ? (sub.billing_cycle === "yearly" ? sub.price_yearly : sub.price_monthly)
    : 200;

  return {
    sub,
    loading,
    isPaid,
    isLocked,
    trial,
    currentPrice,
    updatePlan,
    updateBillingCycle,
  };
}
