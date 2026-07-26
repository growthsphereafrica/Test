import { useCallback, useEffect, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/sika/useAuth";

export interface ReferralStats {
  totalReferred: number;
  recentReferrals: { id: string; referred_user_id: string; created_at: string }[];
}

function generateCode(): string {
  const rand = Math.random().toString(36).slice(2, 8).toUpperCase();
  return `BP-${rand}`;
}

export function useReferral() {
  const { user } = useAuth();
  const [referralCode, setReferralCode] = useState<string>("");
  const [stats, setStats] = useState<ReferralStats>({ totalReferred: 0, recentReferrals: [] });
  const [loading, setLoading] = useState(true);

  const fetchProfile = useCallback(async () => {
    if (!user) return;
    const { data } = await supabase
      .from("profiles")
      .select("referral_code")
      .eq("user_id", user.id)
      .maybeSingle();

    if (data?.referral_code) {
      setReferralCode(data.referral_code);
    } else {
      const newCode = generateCode();
      await supabase
        .from("profiles")
        .update({ referral_code: newCode })
        .eq("user_id", user.id);
      setReferralCode(newCode);
    }
    setLoading(false);
  }, [user]);

  const fetchStats = useCallback(async () => {
    if (!user) return;
    const { data } = await supabase
      .from("referrals")
      .select("id, referred_user_id, created_at")
      .eq("referrer_user_id", user.id)
      .order("created_at", { ascending: false })
      .limit(50);

    if (data) {
      setStats({
        totalReferred: data.length,
        recentReferrals: data,
      });
    }
  }, [user]);

  useEffect(() => {
    fetchProfile();
    fetchStats();
  }, [fetchProfile, fetchStats]);

  return {
    referralCode,
    stats,
    loading,
    refresh: () => {
      fetchProfile();
      fetchStats();
    },
  };
}
