<?php

namespace Tests\Feature\Transactions;

use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TransactionSummaryTest extends TestCase
{
    public function test_summary_returns_sales_costs_profit(): void
    {
        $user = $this->actingAsUser();

        Transaction::create(['user_id' => $user->id, 'type' => 'sale', 'amount' => 500]);
        Transaction::create(['user_id' => $user->id, 'type' => 'sale', 'amount' => 300]);
        Transaction::create(['user_id' => $user->id, 'type' => 'cost', 'amount' => 200]);

        $response = $this->getJson('/api/transactions/summary');

        $response->assertOk();

        $data = $response->json('data');
        $this->assertEqualsWithDelta(800.0, $data['sales'], 0.01);
        $this->assertEqualsWithDelta(200.0, $data['costs'], 0.01);
        $this->assertEqualsWithDelta(600.0, $data['profit'], 0.01);
    }

    public function test_summary_with_no_transactions(): void
    {
        $this->actingAsUser();

        $response = $this->getJson('/api/transactions/summary');

        $response->assertOk();

        $data = $response->json('data');
        $this->assertEqualsWithDelta(0, $data['sales'], 0.01);
        $this->assertEqualsWithDelta(0, $data['costs'], 0.01);
        $this->assertEqualsWithDelta(0, $data['profit'], 0.01);
    }

    public function test_summary_filters_by_period_month(): void
    {
        $user = $this->actingAsUser();

        Transaction::create([
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 100,
            'created_at' => now(),
        ]);

        Transaction::create([
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 500,
            'created_at' => now()->subMonths(2),
        ]);

        $response = $this->getJson('/api/transactions/summary?period=month');

        $response->assertOk();

        $data = $response->json('data');
        $this->assertEqualsWithDelta(100.0, $data['sales'], 0.01);
    }

    public function test_summary_only_returns_own(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        Transaction::create(['user_id' => $user1->id, 'type' => 'sale', 'amount' => 100]);
        Transaction::create(['user_id' => $user2->id, 'type' => 'sale', 'amount' => 999]);

        $response = $this->getJson('/api/transactions/summary');

        $response->assertOk();

        $data = $response->json('data');
        $this->assertEqualsWithDelta(100.0, $data['sales'], 0.01);
    }

    public function test_summary_with_negative_profit(): void
    {
        $user = $this->actingAsUser();

        Transaction::create(['user_id' => $user->id, 'type' => 'sale', 'amount' => 100]);
        Transaction::create(['user_id' => $user->id, 'type' => 'cost', 'amount' => 300]);

        $response = $this->getJson('/api/transactions/summary');

        $response->assertOk();

        $data = $response->json('data');
        $this->assertEqualsWithDelta(-200.0, $data['profit'], 0.01);
    }

    public function test_unauthenticated_summary_returns_401(): void
    {
        $response = $this->getJson('/api/transactions/summary');

        $response->assertStatus(401);
    }
}
