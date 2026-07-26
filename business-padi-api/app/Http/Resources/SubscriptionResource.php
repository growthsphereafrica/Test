<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SubscriptionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'plan' => $this->plan?->value,
            'billing_cycle' => $this->billing_cycle?->value,
            'trial_started_at' => $this->trial_started_at?->toISOString(),
            'paid_at' => $this->paid_at?->toISOString(),
            'price_monthly' => $this->price_monthly,
            'price_yearly' => $this->price_yearly,
            'payment_reference' => $this->payment_reference,
            'next_billing_date' => $this->next_billing_date?->toDateString(),
            'current_price' => $this->currentPrice(),
            'days_remaining_in_trial' => $this->daysRemainingInTrial(),
            'is_paid' => $this->isPaid(),
            'is_trial_expired' => $this->isTrialExpired(),
        ];
    }
}
