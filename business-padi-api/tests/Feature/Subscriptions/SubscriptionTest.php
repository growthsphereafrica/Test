<?php

namespace Tests\Feature\Subscriptions;

use App\Models\Subscription;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SubscriptionTest extends TestCase
{
    public function test_show_subscription_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/subscription');

        $response->assertOk()
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonStructure([
                'data' => ['plan', 'billing_cycle', 'trial_started_at'],
            ]);
    }

    public function test_show_subscription_returns_default_free(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/subscription');

        $response->assertOk()
            ->assertJsonPath('data.plan', 'free')
            ->assertJsonPath('data.billing_cycle', 'monthly');
    }

    public function test_update_plan_to_paid_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->putJson('/api/subscription/plan', [
            'plan' => 'paid',
        ]);

        $response->assertOk()
            ->assertJson([
                'success' => true,
                'message' => 'Plan updated successfully',
            ])
            ->assertJsonPath('data.plan', 'paid');

        $this->assertDatabaseHas('subscriptions', [
            'user_id' => $user->id,
            'plan' => 'paid',
        ]);
    }

    public function test_update_plan_sets_paid_at(): void
    {
        $user = $this->actingAsUser();

        $this->putJson('/api/subscription/plan', ['plan' => 'paid'])
            ->assertOk();

        $this->assertDatabaseHas('subscriptions', [
            'user_id' => $user->id,
            'plan' => 'paid',
            'paid_at' => now()->format('Y-m-d H:i:s'),
        ]);
    }

    public function test_update_plan_with_invalid_value_fails(): void
    {
        $this->actingAsUser();

        $response = $this->putJson('/api/subscription/plan', [
            'plan' => 'invalid',
        ]);

        $response->assertStatus(422);
    }

    public function test_update_billing_cycle_to_yearly_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->putJson('/api/subscription/billing', [
            'billing_cycle' => 'yearly',
        ]);

        $response->assertOk()
            ->assertJsonPath('data.billing_cycle', 'yearly');

        $this->assertDatabaseHas('subscriptions', [
            'user_id' => $user->id,
            'billing_cycle' => 'yearly',
        ]);
    }

    public function test_update_billing_cycle_with_invalid_value_fails(): void
    {
        $this->actingAsUser();

        $response = $this->putJson('/api/subscription/billing', [
            'billing_cycle' => 'weekly',
        ]);

        $response->assertStatus(422);
    }

    public function test_trial_endpoint_returns_trial_info(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/subscription/trial');

        $response->assertOk()
            ->assertJsonStructure([
                'data' => [
                    'plan',
                    'is_paid',
                    'is_in_trial',
                    'trial_expired',
                    'days_remaining',
                    'should_show_warning',
                ],
            ]);
    }

    public function test_trial_not_expired_for_new_user(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/subscription/trial');

        $response->assertOk()
            ->assertJsonPath('data.trial_expired', false)
            ->assertJsonPath('data.is_paid', false);
    }

    public function test_trial_expired_for_old_free_user(): void
    {
        $user = $this->actingAsUser();

        Subscription::where('user_id', $user->id)->update([
            'trial_started_at' => now()->subMonths(4),
        ]);

        $response = $this->getJson('/api/subscription/trial');

        $response->assertOk()
            ->assertJsonPath('data.trial_expired', true)
            ->assertJsonPath('data.days_remaining', 0);
    }

    public function test_unauthenticated_subscription_returns_401(): void
    {
        $response = $this->getJson('/api/subscription');

        $response->assertStatus(401);
    }

    public function test_subscription_plans_returns_prices(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/subscription');

        $response->assertOk()
            ->assertJsonStructure([
                'data' => ['price_monthly', 'price_yearly'],
            ]);
    }
}
