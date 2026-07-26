<?php

namespace App\Observers;

use App\Models\Profile;
use App\Models\Subscription;
use App\Models\User;
use App\Models\UserRole;
use App\Enums\SubscriptionPlan;
use App\Enums\BillingCycle;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class UserObserver
{
    public function created(User $user): void
    {
        try {
            $userCode = DB::select("SELECT nextval('public.user_code_seq') as code")[0]->code;

            Profile::create([
                'user_id' => $user->id,
                'phone' => $user->phone,
                'user_code' => 'BP-' . $userCode,
            ]);

            Subscription::create([
                'user_id' => $user->id,
                'plan' => SubscriptionPlan::Free,
                'billing_cycle' => BillingCycle::Monthly,
                'trial_started_at' => now(),
                'price_monthly' => 200.00,
                'price_yearly' => 2000.00,
            ]);

            UserRole::create([
                'user_id' => $user->id,
                'role' => 'user',
            ]);
        } catch (\Throwable $e) {
            Log::error('UserObserver::created failed', [
                'user_id' => $user->id,
                'error' => $e->getMessage(),
            ]);
        }
    }
}
