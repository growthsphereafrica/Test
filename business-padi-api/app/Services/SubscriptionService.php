<?php

namespace App\Services;

use App\Enums\BillingCycle;
use App\Enums\SubscriptionPlan;
use App\Models\Subscription;
use Illuminate\Support\Facades\DB;

class SubscriptionService
{
    public function getOrCreateForUser(string $userId): Subscription
    {
        return Subscription::firstOrCreate(
            ['user_id' => $userId],
            [
                'plan' => SubscriptionPlan::Free,
                'billing_cycle' => BillingCycle::Monthly,
                'trial_started_at' => now(),
                'price_monthly' => 0,
                'price_yearly' => 0,
            ]
        );
    }

    public function getTrialInfo(Subscription $sub): array
    {
        $daysRemaining = $sub->daysRemainingInTrial();
        $isInTrial = !$sub->isPaid() && !$sub->isTrialExpired();
        $trialExpired = $sub->isTrialExpired();
        $warningThreshold = 7;

        return [
            'plan' => $sub->plan->value,
            'is_paid' => $sub->isPaid(),
            'is_in_trial' => $isInTrial,
            'trial_expired' => $trialExpired,
            'days_remaining' => $daysRemaining,
            'should_show_warning' => $isInTrial && $daysRemaining <= $warningThreshold,
            'trial_started_at' => $sub->trial_started_at?->toISOString(),
            'paid_at' => $sub->paid_at?->toISOString(),
            'next_billing_date' => $sub->next_billing_date?->toDateString(),
            'billing_cycle' => $sub->billing_cycle?->value,
        ];
    }

    public function updatePlan(string $userId, string $plan): Subscription
    {
        $subscription = $this->getOrCreateForUser($userId);

        $subscription->update([
            'plan' => SubscriptionPlan::tryFrom($plan) ?? SubscriptionPlan::Paid,
            'paid_at' => $subscription->paid_at ?? now(),
        ]);

        return $subscription->fresh();
    }

    public function updateBillingCycle(string $userId, string $cycle): Subscription
    {
        $subscription = $this->getOrCreateForUser($userId);

        $subscription->update([
            'billing_cycle' => BillingCycle::tryFrom($cycle) ?? BillingCycle::Monthly,
        ]);

        return $subscription->fresh();
    }

    public function isLocked(string $userId): bool
    {
        $subscription = $this->getOrCreateForUser($userId);

        if ($subscription->isPaid()) {
            return false;
        }

        return $subscription->isTrialExpired();
    }

    public function getCurrentPrice(Subscription $sub): float
    {
        return $sub->currentPrice();
    }
}
