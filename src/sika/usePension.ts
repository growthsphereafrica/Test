import { useEffect, useState, useCallback } from "react";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/sika/useAuth";

const MONTHLY_AMOUNT = 50;

function currentMonthYear() {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}`;
}

export function usePension() {
  const { user } = useAuth();
  const [totalContributed, setTotalContributed] = useState(0);
  const [monthCount, setMonthCount] = useState(0);
  const [loading, setLoading] = useState(true);

  const fetchContributions = useCallback(async () => {
    if (!user) return;
    const { data } = await supabase
      .from("pension_contributions")
      .select("amount, month_year")
      .eq("user_id", user.id);
    if (data) {
      setTotalContributed(data.reduce((sum, r) => sum + Number(r.amount), 0));
      setMonthCount(data.length);
    }
    setLoading(false);
  }, [user]);

  // Auto-accumulate: ensure current month has a contribution
  const ensureCurrentMonth = useCallback(async () => {
    if (!user) return;
    const my = currentMonthYear();
    await supabase
      .from("pension_contributions")
      .upsert({ user_id: user.id, amount: MONTHLY_AMOUNT, month_year: my }, { onConflict: "user_id,month_year" });
    await fetchContributions();
  }, [user, fetchContributions]);

  useEffect(() => {
    fetchContributions();
  }, [fetchContributions]);

  return { totalContributed, monthCount, monthlyAmount: MONTHLY_AMOUNT, loading, ensureCurrentMonth };
}
