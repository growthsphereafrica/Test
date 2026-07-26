import { useCallback, useEffect, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/sika/useAuth";

export interface ProfileData {
  phone: string;
  momo: string;
  referralCode: string;
  userCode: string;
}

export function useProfile() {
  const { user } = useAuth();
  const [profile, setProfile] = useState<ProfileData>({
    phone: "",
    momo: "",
    referralCode: "",
    userCode: "",
  });
  const [loading, setLoading] = useState(true);

  const fetchProfile = useCallback(async () => {
    if (!user) return;
    const { data } = await supabase
      .from("profiles")
      .select("phone, momo, referral_code, user_code")
      .eq("user_id", user.id)
      .maybeSingle();

    if (data) {
      setProfile({
        phone: data.phone ?? "",
        momo: data.momo ?? "",
        referralCode: data.referral_code ?? "",
        userCode: data.user_code ?? "",
      });
    }
    setLoading(false);
  }, [user]);

  useEffect(() => {
    fetchProfile();
  }, [fetchProfile]);

  const updateProfile = useCallback(
    async (updates: { phone?: string; momo?: string; referralCode?: string }) => {
      if (!user) return { error: "Not authenticated" };

      const dbUpdates: Record<string, string> = {};
      if (updates.phone !== undefined) dbUpdates.phone = updates.phone.trim();
      if (updates.momo !== undefined) dbUpdates.momo = updates.momo.trim();
      if (updates.referralCode !== undefined) dbUpdates.referral_code = updates.referralCode.trim();

      const { error } = await supabase
        .from("profiles")
        .update(dbUpdates)
        .eq("user_id", user.id);

      if (error) return { error: error.message };

      await fetchProfile();
      return { error: null };
    },
    [user, fetchProfile]
  );

  return {
    profile,
    loading,
    updateProfile,
    refresh: fetchProfile,
  };
}
