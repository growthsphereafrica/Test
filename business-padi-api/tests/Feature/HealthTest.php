<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class HealthTest extends TestCase
{
    public function test_health_endpoint_returns_ok(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/health');

        $response->assertOk()
            ->assertJson([
                'status' => 'ok',
            ])
            ->assertJsonStructure(['status', 'timestamp']);
    }

    public function test_health_requires_auth(): void
    {
        $response = $this->getJson('/api/health');

        $response->assertStatus(401);
    }
}
