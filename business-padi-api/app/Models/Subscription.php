<?php

namespace App\Models;

use App\Enums\BillingCycle;
use App\Enums\SubscriptionPlan;
use App\Traits\HasUuid;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Subscription extends Model
{
    use HasFactory, HasUuid;

    protected $fillable = [
        'user_id',
        'plan',
        'billing_cycle',
        'trial_started_at',
        'paid_at',
        'price_monthly',
        'price_yearly',
        'payment_reference',
        'next_billing_date',
    ];

    protected function casts(): array
    {
        return [
            'plan' => SubscriptionPlan::class,
            'billing_cycle' => BillingCycle::class,
            'trial_started_at' => 'datetime',
            'paid_at' => 'datetime',
            'next_billing_date' => 'date',
            'price_monthly' => 'decimal:2',
            'price_yearly' => 'decimal:2',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function isPaid(): bool
    {
        return $this->plan === SubscriptionPlan::Paid;
    }

    public function isTrialExpired(): bool
    {
        if ($this->isPaid()) {
            return false;
        }

        $trialEnd = $this->trial_started_at->copy()->addMonths(3);

        return now()->greaterThan($trialEnd);
    }

    public function daysRemainingInTrial(): int
    {
        $trialEnd = $this->trial_started_at->copy()->addMonths(3);
        $remaining = now()->diffInDays($trialEnd, false);

        return max(0, (int) $remaining);
    }

    public function currentPrice(): float
    {
        return $this->billing_cycle === BillingCycle::Yearly
            ? (float) $this->price_yearly
            : (float) $this->price_monthly;
    }
}
