<?php

namespace Tests\Feature\Auth;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class RefreshLogoutMeTest extends TestCase
{
    public function test_refresh_returns_new_tokens(): void
    {
        $user = $this->actingAsUser();

        $response = $this->postJson('/api/auth/refresh');

        $response->assertOk()
            ->assertJson([
                'success' => true,
                'message' => 'Token refreshed successfully',
            ])
            ->assertJsonStructure([
                'data' => ['access_token', 'refresh_token'],
            ]);
    }

    public function test_refresh_invalidates_old_token(): void
    {
        $user = $this->createUser();
        $oldToken = $user->createToken('test-token')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer ' . $oldToken)
            ->postJson('/api/auth/refresh');

        $this->assertDatabaseMissing('personal_access_tokens', [
            'token' => hash('sha256', substr($oldToken, strpos($oldToken, '|') + 1)),
        ]);
    }

    public function test_logout_returns_no_content(): void
    {
        $user = $this->actingAsUser();

        $response = $this->postJson('/api/auth/logout');

        $response->assertStatus(204);
    }

    public function test_logout_invalidates_token(): void
    {
        $user = $this->createUser();
        $token = $user->createToken('test-token')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/auth/logout')
            ->assertStatus(204);

        $this->assertDatabaseMissing('personal_access_tokens', [
            'token' => hash('sha256', substr($token, strpos($token, '|') + 1)),
        ]);
    }

    public function test_me_returns_current_user(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/auth/me');

        $response->assertOk()
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonPath('data.id', $user->id)
            ->assertJsonPath('data.phone', $user->phone);
    }

    public function test_me_includes_profile_and_subscription(): void
    {
        $user = $this->actingAsUser();

        $response = $this->getJson('/api/auth/me');

        $response->assertOk()
            ->assertJsonStructure([
                'data' => [
                    'id',
                    'phone',
                    'email',
                    'profile' => ['user_code', 'phone'],
                    'subscription' => ['plan', 'billing_cycle'],
                    'roles',
                ],
            ]);
    }

    public function test_unauthenticated_me_returns_401(): void
    {
        $response = $this->getJson('/api/auth/me');

        $response->assertStatus(401);
    }

    public function test_unauthenticated_refresh_returns_401(): void
    {
        $response = $this->postJson('/api/auth/refresh');

        $response->assertStatus(401);
    }

    public function test_unauthenticated_logout_returns_401(): void
    {
        $response = $this->postJson('/api/auth/logout');

        $response->assertStatus(401);
    }
}
