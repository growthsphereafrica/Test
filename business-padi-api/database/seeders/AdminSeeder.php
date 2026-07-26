<?php

namespace Database\Seeders;

use App\Enums\SubscriptionPlan;
use App\Enums\BillingCycle;
use App\Models\Profile;
use App\Models\Subscription;
use App\Models\User;
use App\Models\UserRole;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::firstOrCreate(
            ['phone' => '+233000000000'],
            [
                'email' => 'admin@businesspadi.com',
                'name' => 'Admin',
                'password' => Hash::make('admin123'),
            ]
        );

        $userCode = DB::select("SELECT nextval('public.user_code_seq') as code")[0]->code;

        Profile::firstOrCreate(
            ['user_id' => $admin->id],
            [
                'phone' => $admin->phone,
                'user_code' => 'BP-' . $userCode,
            ]
        );

        Subscription::firstOrCreate(
            ['user_id' => $admin->id],
            [
                'plan' => SubscriptionPlan::Free,
                'billing_cycle' => BillingCycle::Monthly,
                'trial_started_at' => now(),
                'price_monthly' => 0,
                'price_yearly' => 0,
            ]
        );

        UserRole::firstOrCreate(
            ['user_id' => $admin->id, 'role' => 'admin'],
            ['user_id' => $admin->id, 'role' => 'admin']
        );
    }
}
