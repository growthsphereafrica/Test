<?php

namespace Tests\Feature\Inventory;

use App\Models\InventoryItem;
use App\Models\StockMove;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class InventoryStockMoveTest extends TestCase
{
    public function test_store_stock_move_succeeds(): void
    {
        $user = $this->actingAsUser();

        $item = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
            'unit' => 'kg',
        ]);

        $response = $this->postJson('/api/inventory/moves', [
            'item_id' => $item->id,
            'qty_delta' => 50,
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Stock move recorded successfully',
            ]);

        $this->assertDatabaseHas('stock_moves', [
            'user_id' => $user->id,
            'item_id' => $item->id,
            'qty_delta' => 50,
        ]);
    }

    public function test_store_negative_stock_move_succeeds(): void
    {
        $user = $this->actingAsUser();

        $item = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
        ]);

        $this->postJson('/api/inventory/moves', [
            'item_id' => $item->id,
            'qty_delta' => 50,
        ])->assertStatus(201);

        $response = $this->postJson('/api/inventory/moves', [
            'item_id' => $item->id,
            'qty_delta' => -20,
        ]);

        $response->assertStatus(201);
    }

    public function test_store_stock_move_without_item_id_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/inventory/moves', [
            'qty_delta' => 10,
        ]);

        $response->assertStatus(422);
        $this->assertArrayHasKey('item_id', $response->json('error.details'));
    }

    public function test_store_stock_move_with_nonexistent_item_fails(): void
    {
        $this->actingAsUser();

        $response = $this->postJson('/api/inventory/moves', [
            'item_id' => 'nonexistent-id',
            'qty_delta' => 10,
        ]);

        $response->assertStatus(422);
        $this->assertArrayHasKey('item_id', $response->json('error.details'));
    }

    public function test_list_stock_moves_succeeds(): void
    {
        $user = $this->actingAsUser();

        $item = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
        ]);

        StockMove::create(['user_id' => $user->id, 'item_id' => $item->id, 'qty_delta' => 50]);
        StockMove::create(['user_id' => $user->id, 'item_id' => $item->id, 'qty_delta' => -10]);

        $response = $this->getJson("/api/inventory/{$item->id}/moves");

        $response->assertOk()
            ->assertJsonPath('meta.total', 2);
    }

    public function test_list_moves_for_other_users_item_fails(): void
    {
        $user1 = $this->actingAsUser();
        $user2 = $this->createUser();

        $item = InventoryItem::create([
            'user_id' => $user2->id,
            'name' => 'Sugar',
        ]);

        $response = $this->getJson("/api/inventory/{$item->id}/moves");

        $response->assertStatus(404);
    }

    public function test_inventory_totals_computes_correctly(): void
    {
        $user = $this->actingAsUser();

        $item = InventoryItem::create([
            'user_id' => $user->id,
            'name' => 'Rice',
            'cost_per_unit' => 10.00,
        ]);

        StockMove::create(['user_id' => $user->id, 'item_id' => $item->id, 'qty_delta' => 100]);
        StockMove::create(['user_id' => $user->id, 'item_id' => $item->id, 'qty_delta' => -20]);

        $response = $this->getJson('/api/inventory/totals');

        $response->assertOk();

        $data = $response->json('data');
        $this->assertEquals(1, $data['total_items']);
        $this->assertEqualsWithDelta(800.0, $data['total_value'], 0.01);
    }

    public function test_inventory_totals_with_no_items(): void
    {
        $this->actingAsUser();

        $response = $this->getJson('/api/inventory/totals');

        $response->assertOk();

        $data = $response->json('data');
        $this->assertEquals(0, $data['total_items']);
        $this->assertEqualsWithDelta(0, $data['total_value'], 0.01);
    }

    public function test_unauthenticated_stock_moves_returns_401(): void
    {
        $response = $this->postJson('/api/inventory/moves', [
            'item_id' => 'test',
            'qty_delta' => 1,
        ]);

        $response->assertStatus(401);
    }
}
