<?php

namespace Tests\Feature\Transactions;

use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TransactionCrudTest extends TestCase
{
    public function test_list_transactions_returns_paginated_data(): void
    {
        $user = $this->actingAsUser();

        Transaction::create([
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 100.00,
            'description' => 'Morning tea sales',
            'category' => 'food',
            'source' => 'manual',
        ]);

        Transaction::create([
            'user_id' => $user->id,
            'type' => 'cost',
            'amount' => 50.00,
            'description' => 'Transport',
            'category' => 'logistics',
            'source' => 'manual',
        ]);

        $response = $this->getJson('/api/transactions');

        $response->assertOk()
            ->assertJsonPath('meta.total', 2)
            ->assertJsonStructure([
                'data' => [
                    '*' => ['id', 'type', 'amount', 'description', 'category', 'source'],
                ],
                'meta' => ['current_page', 'per_page', 'total', 'last_page'],
            ]);
    }

    public function test_list_transactions_filters_by_type(): void
    {
        $user = $this->actingAsUser();

        Transaction::create(['user_id' => $user->id, 'type' => 'sale', 'amount' => 100]);
        Transaction::create(['user_id' => $user->id, 'type' => 'cost', 'amount' => 50]);

        $response = $this->getJson('/api/transactions?type=sale');

        $response->assertOk()
            ->assertJsonPath('meta.total', 1);
    }

    public function test_list_transactions_filters_by_category(): void
    {
        $user = $this->actingAsUser();

        Transaction::create(['user_id' => $user->id, 'type' => 'sale', 'amount' => 100, 'category' => 'food']);
        Transaction::create(['user_id' => $user->id, 'type' => 'sale', 'amount' => 200, 'category' => 'logistics']);

        $response = $this->getJson('/api/transactions?category=food');

        $response->assertOk()
            ->assertJsonPath('meta.total', 1);
    }

    public function test_list_transactions_only_returns_own(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        Transaction::create(['user_id' => $user1->id, 'type' => 'sale', 'amount' => 100]);
        Transaction::create(['user_id' => $user2->id, 'type' => 'sale', 'amount' => 200]);

        $response = $this->getJson('/api/transactions');

        $response->assertOk()
            ->assertJsonPath('meta.total', 1);
    }

    public function test_store_transaction_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->postJson('/api/transactions', [
            'type' => 'sale',
            'amount' => 150.50,
            'description' => 'Evening sales',
            'category' => 'food',
            'source' => 'voice',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Transaction created successfully',
            ])
            ->assertJsonStructure([
                'data' => ['id', 'type', 'amount', 'description', 'category', 'source'],
            ]);

        $this->assertDatabaseHas('transactions', [
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 150.50,
        ]);
    }

    public function test_store_transaction_defaults_to_manual_source(): void
    {
        $user = $this->actingAsUser();

        $this->postJson('/api/transactions', [
            'type' => 'cost',
            'amount' => 25.00,
        ])->assertStatus(201);

        $this->assertDatabaseHas('transactions', [
            'user_id' => $user->id,
            'source' => 'manual',
        ]);
    }

    public function test_store_transaction_without_type_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/transactions', [
            'amount' => 100,
        ]);

        $response->assertStatus(422);
        $this->assertArrayHasKey('type', $response->json('error.details'));
    }

    public function test_store_transaction_without_amount_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/transactions', [
            'type' => 'sale',
        ]);

        $response->assertStatus(422);
        $this->assertArrayHasKey('amount', $response->json('error.details'));
    }

    public function test_store_transaction_with_zero_amount_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/transactions', [
            'type' => 'sale',
            'amount' => 0,
        ]);

        $response->assertStatus(422);
    }

    public function test_store_invalid_type_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/transactions', [
            'type' => 'invalid',
            'amount' => 100,
        ]);

        $response->assertStatus(422);
    }

    public function test_show_transaction_succeeds(): void
    {
        $user = $this->actingAsUser();

        $tx = Transaction::create([
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 300,
        ]);

        $response = $this->getJson("/api/transactions/{$tx->id}");

        $response->assertOk()
            ->assertJsonPath('data.id', $tx->id);
    }

    public function test_show_other_users_transaction_fails(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $tx = Transaction::create([
            'user_id' => $user2->id,
            'type' => 'sale',
            'amount' => 300,
        ]);

        $response = $this->getJson("/api/transactions/{$tx->id}");

        $response->assertStatus(404);
    }

    public function test_show_nonexistent_transaction_fails(): void
    {
        $this->actingAsUser();

        $response = $this->getJson('/api/transactions/nonexistent-id');

        $response->assertStatus(404);
    }

    public function test_delete_transaction_succeeds(): void
    {
        $user = $this->actingAsUser();

        $tx = Transaction::create([
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 100,
        ]);

        $response = $this->deleteJson("/api/transactions/{$tx->id}");

        $response->assertNoContent();
        $this->assertDatabaseMissing('transactions', ['id' => $tx->id]);
    }

    public function test_delete_other_users_transaction_fails(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $tx = Transaction::create([
            'user_id' => $user2->id,
            'type' => 'sale',
            'amount' => 100,
        ]);

        $response = $this->deleteJson("/api/transactions/{$tx->id}");

        $response->assertStatus(404);
        $this->assertDatabaseHas('transactions', ['id' => $tx->id]);
    }

    public function test_clear_all_transactions_succeeds(): void
    {
        $user = $this->actingAsUser();

        Transaction::create(['user_id' => $user->id, 'type' => 'sale', 'amount' => 100]);
        Transaction::create(['user_id' => $user->id, 'type' => 'cost', 'amount' => 50]);

        $response = $this->deleteJson('/api/transactions');

        $response->assertNoContent();
        $this->assertDatabaseCount('transactions', 0);
    }

    public function test_clear_all_only_clears_own_transactions(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        Transaction::create(['user_id' => $user1->id, 'type' => 'sale', 'amount' => 100]);
        Transaction::create(['user_id' => $user2->id, 'type' => 'sale', 'amount' => 200]);

        $this->deleteJson('/api/transactions')->assertNoContent();

        $this->assertDatabaseCount('transactions', 1);
        $this->assertDatabaseHas('transactions', ['user_id' => $user2->id]);
    }

    public function test_bulk_store_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->postJson('/api/transactions/bulk', [
            'transactions' => [
                ['type' => 'sale', 'amount' => 100, 'description' => 'Item 1'],
                ['type' => 'cost', 'amount' => 50, 'description' => 'Item 2'],
                ['type' => 'sale', 'amount' => 200, 'category' => 'food'],
            ],
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => '3 transactions created successfully',
            ]);

        $this->assertDatabaseCount('transactions', 3);
    }

    public function test_bulk_store_empty_array_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/transactions/bulk', [
            'transactions' => [],
        ]);

        $response->assertStatus(422);
    }

    public function test_daily_transactions_returns_only_today(): void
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
            'amount' => 200,
            'created_at' => now()->subDays(2),
        ]);

        $response = $this->getJson('/api/transactions/daily');

        $response->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_unauthenticated_transactions_returns_401(): void
    {
        $response = $this->getJson('/api/transactions');

        $response->assertStatus(401);
    }

    public function test_list_transactions_respects_from_filter(): void
    {
        $user = $this->actingAsUser();

        Transaction::create([
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 100,
            'created_at' => now()->subDays(10),
        ]);

        Transaction::create([
            'user_id' => $user->id,
            'type' => 'sale',
            'amount' => 200,
            'created_at' => now(),
        ]);

        $from = now()->subDays(5)->toIso8601String();
        $response = $this->getJson("/api/transactions?from={$from}");

        $response->assertOk()
            ->assertJsonPath('meta.total', 1);
    }

    public function test_list_transactions_respects_period_month(): void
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
            'amount' => 200,
            'created_at' => now()->subMonths(2),
        ]);

        $response = $this->getJson('/api/transactions?period=month');

        $response->assertOk()
            ->assertJsonPath('meta.total', 1);
    }
}
