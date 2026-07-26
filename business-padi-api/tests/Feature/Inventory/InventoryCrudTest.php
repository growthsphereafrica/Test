<?php

namespace Tests\Feature\Inventory;

use App\Models\InventoryItem;
use App\Models\StockMove;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class InventoryCrudTest extends TestCase
{
    public function test_list_inventory_returns_items(): void
    {
        $user = $this->actingAsUser();

        InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
            'unit' => 'kg',
            'cost_per_unit' => 15.00,
        ]);

        InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Sugar',
            'unit' => 'kg',
            'cost_per_unit' => 8.00,
        ]);

        $response = $this->getJson('/api/inventory');

        $response->assertOk()
            ->assertJsonCount(2, 'data');
    }

    public function test_list_inventory_only_returns_own(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        InventoryItem::create(['user_id' => $user1->id, 'name' => 'Rice']);
        InventoryItem::create(['user_id' => $user2->id, 'name' => 'Sugar']);

        $response = $this->getJson('/api/inventory');

        $response->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_store_inventory_item_succeeds(): void
    {
        $user = $this->actingAsUser();

        $response = $this->postJson('/api/inventory', [
            'name' => 'Cassava',
            'unit' => 'tubers',
            'cost_per_unit' => 5.00,
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Item created successfully',
            ]);

        $this->assertDatabaseHas('inventory_items', [
            'user_id' => $user->id,
            'name' => 'Cassava',
        ]);
    }

    public function test_store_inventory_item_without_name_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/inventory', [
            'unit' => 'kg',
        ]);

        $response->assertStatus(422);
        $this->assertArrayHasKey('name', $response->json('error.details'));
    }

    public function test_store_duplicate_name_updates_existing(): void
    {
        $user = $this->actingAsUser();

        InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
            'unit' => 'kg',
            'cost_per_unit' => 15.00,
        ]);

        $response = $this->postJson('/api/inventory', [
            'name' => 'Rice',
            'unit' => 'bags',
            'cost_per_unit' => 20.00,
        ]);

        $response->assertOk()
            ->assertJson([
                'message' => 'Item updated successfully',
            ]);

        $this->assertDatabaseHas('inventory_items', [
            'user_id' => $user->id,
            'name' => 'Rice',
            'unit' => 'bags',
            'cost_per_unit' => 20.00,
        ]);
    }

    public function test_store_case_insensitive_duplicate_updates(): void
    {
        $user = $this->actingAsUser();

        InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
            'unit' => 'kg',
            'cost_per_unit' => 15.00,
        ]);

        $this->postJson('/api/inventory', [
            'name' => 'rice',
            'unit' => 'bags',
        ])->assertOk();

        $this->assertDatabaseCount('inventory_items', 1);
    }

    public function test_update_inventory_item_succeeds(): void
    {
        $user = $this->actingAsUser();

        $item = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
            'unit' => 'kg',
            'cost_per_unit' => 15.00,
        ]);

        $response = $this->putJson("/api/inventory/{$item->id}", [
            'name' => 'Premium Rice',
            'cost_per_unit' => 25.00,
        ]);

        $response->assertOk()
            ->assertJson(['message' => 'Item updated successfully']);

        $this->assertDatabaseHas('inventory_items', [
            'id' => $item->id,
            'name' => 'Premium Rice',
            'cost_per_unit' => 25.00,
        ]);
    }

    public function test_update_nonexistent_item_fails(): void
    {
        $this->actingAsUser();

        $response = $this->putJson('/api/inventory/nonexistent-id', [
            'name' => 'Test',
        ]);

        $response->assertStatus(404);
    }

    public function test_update_other_users_item_fails(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $item = InventoryItem::create([
            'user_id' => $user2->id,
            'name' => 'Sugar',
        ]);

        $response = $this->putJson("/api/inventory/{$item->id}", [
            'name' => 'Stolen Sugar',
        ]);

        $response->assertStatus(404);
    }

    public function test_delete_inventory_item_succeeds(): void
    {
        $user = $this->actingAsUser();

        $item = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
        ]);

        $response = $this->deleteJson("/api/inventory/{$item->id}");

        $response->assertNoContent();
        $this->assertDatabaseMissing('inventory_items', ['id' => $item->id]);
    }

    public function test_delete_other_users_item_fails(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $item = InventoryItem::create([
            'user_id' => $user2->id,
            'name' => 'Sugar',
        ]);

        $response = $this->deleteJson("/api/inventory/{$item->id}");

        $response->assertStatus(404);
        $this->assertDatabaseHas('inventory_items', ['id' => $item->id]);
    }

    public function test_list_inventory_with_since_filter(): void
    {
        $user = $this->actingAsUser();

        $old = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Old Item',
            'created_at' => now()->subDays(10),
        ]);

        $new = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'New Item',
        ]);

        $since = now()->subDays(5)->toIso8601String();
        $response = $this->getJson("/api/inventory?since={$since}");

        $response->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_unauthenticated_inventory_returns_401(): void
    {
        $response = $this->getJson('/api/inventory');

        $response->assertStatus(401);
    }
}
