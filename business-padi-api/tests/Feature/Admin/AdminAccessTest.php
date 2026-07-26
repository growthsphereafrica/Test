<?php

namespace Tests\Feature\Admin;

use App\Models\UserRole;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminAccessTest extends TestCase
{
    public function test_non_admin_gets_403_on_admin_routes(): void
    {
        $this->actingAsUser();

        $response = $this->getJson('/api/admin/users');

        $response->assertStatus(403)
            ->assertJson([
                'success' => false,
            ]);
    }

    public function test_admin_can_access_admin_routes(): void
    {
        $this->actingAsAdmin();

        $response = $this->getJson('/api/admin/users');

        $response->assertOk()
            ->assertJson([
                'success' => true,
            ]);
    }

    public function test_admin_stats_returns_data(): void
    {
        $this->actingAsAdmin();

        $response = $this->getJson('/api/admin/stats');

        $response->assertOk()
            ->assertJsonStructure([
                'success',
                'data',
            ]);
    }

    public function test_unauthenticated_admin_route_returns_401(): void
    {
        $response = $this->getJson('/api/admin/users');

        $response->assertStatus(401);
    }
}
