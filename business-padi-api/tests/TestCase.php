<?php

namespace Tests;

use App\Enums\BillingCycle;
use App\Enums\SubscriptionPlan;
use App\Models\Notification;
use App\Models\Profile;
use App\Models\StockMove;
use App\Models\Subscription;
use App\Models\User;
use App\Models\UserRole;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;

abstract class TestCase extends BaseTestCase
{
    use RefreshDatabase;

    protected function createUser(array $overrides = []): User
    {
        $phone = $overrides['phone'] ?? ('024' . str_pad(mt_rand(1, 99999999), 8, '0', STR_PAD_LEFT));
        unset($overrides['phone']);

        $user = User::create(array_merge([
            'phone' => $phone,
            'email' => 'bp' . preg_replace('/\D/', '', $phone) . '@businesspadi.com',
            'password' => Hash::make($phone),
        ], $overrides));

        Profile::create([
            'user_id' => $user->id,
            'phone' => $user->phone,
            'user_code' => 'BP-' . mt_rand(100001, 999999),
            'referral_code' => strtoupper(Str::random(8)),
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

        return $user;
    }

    protected function createAdmin(array $overrides = []): User
    {
        $user = $this->createUser($overrides);

        UserRole::create([
            'user_id' => $user->id,
            'role' => 'admin',
        ]);

        return $user;
    }

    protected function actingAsUser(?User $user = null): User
    {
        $user ??= $this->createUser();
        Sanctum::actingAs($user);

        return $user;
    }

    protected function actingAsAdmin(?User $user = null): User
    {
        $user ??= $this->createAdmin();
        Sanctum::actingAs($user);

        return $user;
    }

    protected function createNotification(User $user, array $overrides = []): Notification
    {
        return Notification::create(array_merge([
            'user_id' => $user->id,
            'title' => 'Test Notification',
            'body' => 'This is a test notification body.',
            'type' => 'info',
            'read' => false,
        ], $overrides));
    }
}
