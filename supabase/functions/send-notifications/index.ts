import { createClient } from "https://esm.sh/@supabase/supabase-js@2.95.3";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, serviceKey);

    const now = new Date();
    const currentHour = now.getUTCHours(); // Ghana is UTC+0
    const today = now.toISOString().slice(0, 10);

    // Get all users
    const { data: subs } = await supabase
      .from("subscriptions")
      .select("user_id, plan, trial_started_at, billing_cycle");

    if (!subs || subs.length === 0) {
      return new Response(JSON.stringify({ message: "No users" }), {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    let notificationsSent = 0;

    for (const sub of subs) {
      const userId = sub.user_id;
      const isPaid = sub.plan === "paid";

      // --- Daily reminders ---
      // 9 AM: Record costs and sales
      if (currentHour === 9) {
        await supabase.rpc("insert_notification", {
          p_user_id: userId,
          p_title: "Twerɛ wo ka ne wo tɔn / Record Costs & Sales",
          p_body: "Ɛyɛ anɔpa! Twerɛ wo ka ne nneɛma a wotɔn nnɛ. / Good morning! Record your costs and sales today.",
          p_type: "reminder",
        });
        notificationsSent++;
      }

      // 5 PM: End of day reminder
      if (currentHour === 17) {
        await supabase.rpc("insert_notification", {
          p_user_id: userId,
          p_title: "Twerɛ wo transaction / Record Transactions",
          p_body: "Ɛyɛ anwummerɛ! Twerɛ wo transaction a ɛka nnɛ ho. / Good evening! Record today's remaining transactions.",
          p_type: "reminder",
        });
        notificationsSent++;
      }

      // --- Trial & payment notifications ---
      const trialStart = new Date(sub.trial_started_at);
      const trialEnd = new Date(trialStart);
      trialEnd.setMonth(trialEnd.getMonth() + 3);
      const daysToTrialEnd = Math.ceil((trialEnd.getTime() - now.getTime()) / (1000 * 60 * 60 * 24));
      const monthsSinceStart = (now.getTime() - trialStart.getTime()) / (1000 * 60 * 60 * 24 * 30.44);

      if (!isPaid) {
        // Weekly notices during month 2-3
        if (monthsSinceStart >= 2 && monthsSinceStart < 3 && now.getDay() === 1 && currentHour === 9) {
          await supabase.rpc("insert_notification", {
            p_user_id: userId,
            p_title: "Wo trial bɛwie! / Trial ending soon!",
            p_body: `Nna ${daysToTrialEnd} nkutoo ka wo trial. Tua ka na kɔ so. / ${daysToTrialEnd} days left in your free trial. Subscribe to continue.`,
            p_type: "warning",
          });
          notificationsSent++;
        }

        // 1 month before (approx day 60)
        if (daysToTrialEnd === 30 && currentHour === 9) {
          await supabase.rpc("insert_notification", {
            p_user_id: userId,
            p_title: "Bosome 1 ka! / 1 month left!",
            p_body: "Wo trial bɛwie bosome 1 mu. Tua ka seesei. / Your trial ends in 1 month. Subscribe now.",
            p_type: "payment",
          });
          notificationsSent++;
        }
      }

      // --- Payment reminders for paid users ---
      if (isPaid) {
        // End of month payment reminders: 7 days, 3 days, 1 day before
        const endOfMonth = new Date(now.getFullYear(), now.getMonth() + 1, 0);
        const daysToEndOfMonth = Math.ceil((endOfMonth.getTime() - now.getTime()) / (1000 * 60 * 60 * 24));

        if ([7, 3, 1].includes(daysToEndOfMonth) && currentHour === 9) {
          const price = sub.billing_cycle === "yearly" ? "GHS 2,000/afe" : "GHS 200/bosome";
          await supabase.rpc("insert_notification", {
            p_user_id: userId,
            p_title: `Nna ${daysToEndOfMonth} ka payment! / ${daysToEndOfMonth} day${daysToEndOfMonth === 1 ? "" : "s"} to payment!`,
            p_body: `Wo payment (${price}) bɛba nna ${daysToEndOfMonth} mu. / Your payment of ${price} is due in ${daysToEndOfMonth} day${daysToEndOfMonth === 1 ? "" : "s"}.`,
            p_type: "payment",
          });
          notificationsSent++;
        }

        // Auto-accumulate pension for the current month
        const monthYear = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, "0")}`;
        if (currentHour === 0) {
          await supabase.from("pension_contributions").upsert(
            { user_id: userId, amount: 500, month_year: monthYear },
            { onConflict: "user_id,month_year" }
          );
        }
      }
    }

    return new Response(
      JSON.stringify({ message: `Sent ${notificationsSent} notifications`, timestamp: now.toISOString() }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (error) {
    console.error("Error:", error);
    return new Response(
      JSON.stringify({ error: error instanceof Error ? error.message : "Unknown error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
